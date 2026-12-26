#include <CoreFoundation/CoreFoundation.h>
#include <filesystem>
#include <iostream>
#include <libproc.h>
#include <mach-o/dyld.h>
#include <string>
#include <unistd.h>
#include <vector>

namespace {
bool alreadyRunning(const std::filesystem::path &app) {
  auto url = CFURLCreateFromFileSystemRepresentation(nullptr, reinterpret_cast<const UInt8 *>(app.c_str()),
                                                     app.string().size(), true);
  auto bundle = url ? CFBundleCreate(nullptr, url) : nullptr;
  if (url)
    CFRelease(url);
  auto binary = bundle ? CFBundleCopyExecutableURL(bundle) : nullptr;
  if (bundle)
    CFRelease(bundle);
  UInt8 buffer[PATH_MAX]{};
  bool valid = binary && CFURLGetFileSystemRepresentation(binary, true, buffer, sizeof buffer);
  if (binary)
    CFRelease(binary);
  if (!valid)
    throw std::runtime_error("No se encontró el ejecutable del paquete");
  auto target = std::filesystem::canonical(reinterpret_cast<const char *>(buffer));
  if (target.parent_path() != app / "Contents/MacOS" || access(target.c_str(), X_OK) != 0)
    throw std::runtime_error("Ejecutable de aplicación inválido");
  int size = proc_listallpids(nullptr, 0);
  if (size <= 0)
    throw std::runtime_error("No se pudieron consultar los procesos");
  std::vector<pid_t> pids(size + 128);
  int count = proc_listallpids(pids.data(), pids.size() * sizeof(pid_t));
  if (count < 0)
    throw std::runtime_error("No se pudieron consultar los procesos");
  for (int i = 0; i < count; i++) {
    char path[PROC_PIDPATHINFO_MAXSIZE]{};
    if (proc_pidpath(pids[i], path, sizeof path) > 0 && target == path)
      return true;
  }
  return false;
}
} // namespace

int main(int argc, char **argv) try {
  namespace fs = std::filesystem;
  if (argc != 2 || fs::path(argv[1]).extension() != ".app") {
    std::cerr << "Uso: controller-usb /ruta/Juego.app\n";
    return 2;
  }
  auto app = fs::canonical(argv[1]);
  if (app.extension() != ".app" || !fs::is_regular_file(app / "Contents/Info.plist"))
    throw std::runtime_error("Paquete de aplicación inválido");
  char executable[4096];
  uint32_t capacity = sizeof executable;
  if (_NSGetExecutablePath(executable, &capacity))
    return 1;
  auto root = fs::canonical(executable).parent_path();
  if (root.filename() == "MacOS" && root.parent_path().filename() == "Contents")
    root = root.parent_path() / "Resources";
  const auto libs = root / "usb-adapter" / "lib";
  if (libs.string().find(':') != std::string::npos)
    return 1;
  if (!fs::is_regular_file(fs::path(libs) / "libusb-1.0.dylib")) {
    std::cerr << "UDC adapter missing\n";
    return 1;
  }
  std::string setting = std::string("DYLD_FALLBACK_LIBRARY_PATH=") + libs.string();

  if (alreadyRunning(app)) {
    std::cerr << app.filename()
              << " ya está abierto. Guarda la partida, sal con Cmd+Q y vuelve a ejecutar el "
                 "lanzador USB. No se modificó la sesión activa.\n";
    return 3;
  }
  execl("/usr/bin/open", "open", "-a", app.c_str(), "--env", setting.c_str(), nullptr);
  perror("open");
  return 1;
} catch (const std::exception &error) {

  std::cerr << error.what() << "\n";
  return 1;
}
