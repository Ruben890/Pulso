#pragma once
#include "../../../shared/const/environment.hpp"
#include "dto/live_paths.hpp"
#include <cassert>
#include <cstdlib>
#include <fstream>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <uuid/uuid.h>

struct LiveTest {
  live::Paths paths;

  explicit LiveTest() {
    uuid_t uuid{};
    uuid_generate_random(uuid);
    char token[live::contract::tokenLength + 1]{};
    uuid_unparse_upper(uuid, token);
    paths = live::Paths::fromToken(token).value();
    assert(!mkdir(paths.directory.c_str(), 0700));
    assert(!setenv(pulso::env::live, token, 1));
    publish("invalid");
  }

  void publish(const std::string &content) {
    constexpr char stagingName[] = "new";
    auto temp = paths.directory / stagingName;
    std::ofstream(temp) << content;
    assert(!rename(temp.c_str(), paths.settings.c_str()));
  }

  ~LiveTest() {
    unlink(paths.settings.c_str());
    rmdir(paths.directory.c_str());
  }
};
