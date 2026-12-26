#include "domain/protocol/switch_command.hpp"
#include <cassert>

void switchCommandTests() {
  using namespace nintendo;
  Commands sender;
  assert(!sender.build(Model::Other, Command::Motion, 1));
  assert(!sender.build(Model::Left, Command::Lights, 16));
  assert(!sender.build(Model::Right, Command::Vibration, 2));
  assert(!sender.build(Model::Pro, Command::Full, 0));
  for (int i = 0; i < 33; ++i) {
    auto packet = sender.build(Model::Pro, Command::Full, 0x30);
    assert(packet && packet->front() == 1 && packet->at(1) == (i & 15));
    assert(packet->at(10) == 3 && packet->at(11) == 0x30);
  }
  Bytes data(49);
  data[0] = 0x21;
  data[14] = 0x40;
  assert(reply(Command::Motion, data) == Reply::Rejected);
  data[13] = 128;
  assert(reply(Command::Motion, data) == Reply::Accepted);
  assert(reply(Command::Vibration, data) == Reply::Waiting);
  ResponseWindow session(Command::Motion);
  assert(!session.receive(data));
  data[1] = 254;
  assert(!session.receive(data));
  session.arm();
  assert(!session.receive(data));
  data[1] = 0;
  assert(!session.receive(data) && session.result() == Reply::Waiting);
  data[1] = 1;
  data[14] = 0x48;
  assert(!session.receive(data));
  data[14] = 0x40;
  assert(session.receive(data));
  data[13] = 0;
  assert(!session.receive(data) && session.result() == Reply::Accepted);
  ResponseWindow wrap(Command::Motion);
  data[1] = 255;
  assert(!wrap.receive(data));
  wrap.arm();
  data[1] = 0;
  assert(wrap.receive(data) && wrap.result() == Reply::Rejected);
  Commands resumed(31);
  assert(resumed.build(Model::Pro, Command::Full, 0x30)->at(1) == 15);
  data.pop_back();
  assert(reply(Command::Motion, data) == Reply::Waiting);
}
