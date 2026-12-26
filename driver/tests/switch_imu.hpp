#pragma once
#include "domain/protocol/switch_command.hpp"
#include "domain/protocol/switch_imu.hpp"
#include <cassert>

inline void switchImuTests() {
  using namespace nintendo;
  Commands commands;
  auto request = commands.build(Model::Left, Command::Factory, 0x20);
  assert(request && (*request)[10] == 0x10 && (*request)[12] == 0x60 && (*request)[15] == 24);
  assert(!commands.build(Model::Left, Command::Factory, 0));
  Bytes packet(49);
  packet[0] = 0x21;
  packet[13] = 0x90;
  packet[14] = 0x10;
  packet[15] = 0x20;
  packet[16] = 0x60;
  packet[19] = 24;
  for (size_t i = 0; i < 3; i++) {
    packet[27 + 2 * i] = 64;
    packet[32 + 2 * i] = 10;
    packet[38 + 2 * i] = 10;
    packet[39 + 2 * i] = 48;
  }
  auto scale = Calibration::factory(packet);
  assert(scale);
  for (size_t i = 0; i < packet.size(); i++)
    assert(!Calibration::factory({packet.data(), i}));
  packet[39] = 0;
  assert(!Calibration::factory(packet));
  packet[39] = 48;
  packet[15] = 0;
  assert(!Calibration::factory(packet));
  Reading report{};
  for (int i = 0; i < 3; ++i) {
    report.motion[i].rotation = {10, 10, int16_t(10 + 1024 * i)};
    report.motion[i].acceleration = {4096, 4096, 0};
  }
  Imu imu{};
  imu.calibration = *scale;
  auto first = imu.process(Model::Left, report, 30000);
  assert(first[0].micros == 20000 && first[1].micros == 25000 && first[2].micros == 30000);
  assert(first[0].reading.milliDegrees[1] == 156000 && first[1].reading.milliDegrees[1] == 78000 &&
         first[2].reading.milliDegrees[1] == 0);
  auto second = imu.process(Model::Right, report, 31000);
  assert(second.front().micros > first.back().micros && second.front().reading.milliGravity[0] == 1000);
  CombinedImu pair;
  assert(!pair.submit(Model::Right, Source::Left, second));
  assert(pair.submit(Model::Left, Source::Left, first));
  assert(!pair.submit(Model::Left, Source::Rigid, first));
  auto fused = pair.submit(Model::Right, Source::Rigid, second);
  assert(fused && fused->front().reading.milliGravity[0] == 0);
  assert(!pair.submit(Model::Left, Source::Rigid, first));
  assert(!pair.submit(Model::Right, Source::Rigid, imu.process(Model::Right, report, 80000)));
}
