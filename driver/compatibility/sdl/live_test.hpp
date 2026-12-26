#pragma once
#include <cassert>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <string>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>
#include <uuid/uuid.h>

struct LiveTest {
  std::string folder;

  explicit LiveTest() {
    uuid_t uuid{};
    uuid_generate_random(uuid);
    char token[37]{};
    uuid_unparse_upper(uuid, token);
    folder = std::string("/private/tmp/pulso-live-") + token;
    assert(!mkdir(folder.c_str(), 0700));
    assert(!setenv("PULSO_LIVE_V1", token, 1));
    publish("invalid");
  }

  void publish(const std::string &content) {
    auto temp = folder + "/new";
    std::ofstream(temp) << content;
    assert(!rename(temp.c_str(), (folder + "/settings").c_str()));
  }

  ~LiveTest() {
    unlink((folder + "/settings").c_str());
    rmdir(folder.c_str());
  }
};
