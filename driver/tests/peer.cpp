#include "infrastructure/share/launch_registry.hpp"
#include "infrastructure/share/server.hpp"
#include <cassert>
#include <crt_externs.h>
#include <spawn.h>
#include <sys/wait.h>

int probePeer(uint64_t session, bool expected) {
  auto addr = share::address(session);
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0 || connect(fd, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)))
    return 2;
  share::Reader reader;
  if (!reader.read(fd, true)) {
    close(fd);
    return expected ? 3 : 0;
  }
  if (!expected)
    return 5;
  auto image = std::filesystem::canonical((*_NSGetArgv())[0]);
  if (share::signedExecutable(fd, &image) != image) {
    close(fd);
    return 6;
  }
  bool writable = reader.packet.bytes[share::Packet::header] == uint8_t(share::Access::Rumble);
  close(fd);
  return writable == expected ? 0 : 4;
}

void peerTests() {
  using namespace share;
  assert(sameTeam(nullptr, nullptr));
  assert(!sameTeam(nullptr, CFSTR("TEAM")));
  assert(!sameTeam(CFSTR("TEAM"), nullptr));
  assert(!sameTeam(CFSTR("TEAM"), CFSTR("OTHER")));
  assert(!sameTeam(CFSTR(""), CFSTR("")));
  assert(sameTeam(CFSTR("TEAM"), CFSTR("TEAM")));
  assert(trustedLocation("/App/Contents/Resources/usb-adapter/lib/libusb-1.0.dylib",
                         "/App/Contents/MacOS/controllerctl"));
  assert(!trustedLocation("/App/Contents/MacOS/controllerctl", "/tmp/controllerctl"));
  int sessionPipe[2];
  assert(pipe(sessionPipe) == 0);
  LaunchRegistry registry(sessionPipe[0]);
  assert(write(sessionPipe[1], "/app\n", 5) == 5);
  assert(registry.permits("/app"));
  close(sessionPipe[1]);
  assert(!registry.permits("/app"));
  close(sessionPipe[0]);
  int pipes[2];
  assert(pipe(pipes) == 0);
  auto session = (uint64_t(getpid()) << 32) + 405;
  Server server(session, [](auto) { assert(false); }, 0, pipes[0]);
  auto path = std::filesystem::canonical((*_NSGetArgv())[0]).string();
  auto key = std::to_string(session);
  for (bool registered : {false, true}) {
    if (registered) {
      auto line = path + "\n";
      assert(write(pipes[1], line.data(), line.size()) == ssize_t(line.size()));
    }
    std::string mode = registered ? "grant" : "read";
    char *args[] = {path.data(), mode.data(), key.data(), nullptr};
    pid_t pid{};
    assert(!posix_spawn(&pid, path.c_str(), nullptr, nullptr, args, *_NSGetEnviron()));
    int status{};
    assert(waitpid(pid, &status, 0) == pid && WIFEXITED(status) && WEXITSTATUS(status) == 0);
  }
  close(pipes[0]);
  close(pipes[1]);
}
