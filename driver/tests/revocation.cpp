#include "infrastructure/share/server.hpp"
#include <cassert>
#include <crt_externs.h>
#include <spawn.h>
#include <sys/wait.h>

int activeWriter(uint64_t session) {
  using namespace share;
  auto addr = address(session, InputFormat::Extended);
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  assert(fd >= 0 && !connect(fd, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)));
  Reader reader;
  assert(reader.read(fd, true) && reader.packet.type() == Message::Hello);
  assert(reader.packet.bytes[Packet::header] == uint8_t(Access::Rumble));
  Frame frame;
  frame.length = 13;
  frame.data = {9, 0, 1, 9, 0, 15, 0, 0, 25, 25, 100, 0, 0};
  Packet p;
  p.encode(frame, Message::Output, 1);
  assert(p.sendTo(fd));
  pollfd event{fd, POLLIN, 0};
  assert(poll(&event, 1, 3000) == 1);
  uint8_t byte;
  assert(recv(fd, &byte, 1, 0) == 0);
  close(fd);
  return 0;
}

void revocationTests() {
  int pipes[2];
  assert(!pipe(pipes));
  for (int fd : pipes)
    assert(!fcntl(fd, F_SETFD, FD_CLOEXEC));
  auto path = std::filesystem::canonical((*_NSGetArgv())[0]).string();
  auto grant = path + "\n";
  assert(write(pipes[1], grant.data(), grant.size()) == ssize_t(grant.size()));
  auto session = (uint64_t(getpid()) << 32) + 408;
  auto key = std::to_string(session);
  unsigned starts{}, stops{};
  {
    share::Server server(
        session,
        [&](auto packet) {
          if (packet[8]) {
            ++starts;
            assert(!close(pipes[1]));
          } else {
            ++stops;
            assert(!packet[6] && !packet[7] && !packet[9]);
          }
        },
        0, pipes[0]);
    std::string mode = "active-writer";
    char *args[] = {path.data(), mode.data(), key.data(), nullptr};
    pid_t pid{};
    assert(!posix_spawn(&pid, path.c_str(), nullptr, nullptr, args, *_NSGetEnviron()));
    int status{};
    assert(waitpid(pid, &status, 0) == pid && WIFEXITED(status) && !WEXITSTATUS(status));
  }
  assert(starts == 1 && stops == 1);
  close(pipes[0]);
}
