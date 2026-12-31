COMPATIBILITY_FILES = $(wildcard shared/compatibility/*.json)
BREW ?= /opt/homebrew
PREFIX ?= $(HOME)/.local/udc
CXXFLAGS = -O2 -std=c++20 -Wall -Wextra -Werror -Idriver/src -isystem $(BREW)/include
LDLIBS = -L$(BREW)/lib -lusb-1.0 -ljson-c -framework Security -framework IOKit -framework CoreFoundation
APP_LIBS = $(BREW)/lib/libusb-1.0.a $(BREW)/lib/libjson-c.a -framework Security -framework IOKit -framework CoreFoundation
SRC = $(filter-out driver/src/infrastructure/dsu/bridge.cpp,$(wildcard driver/src/*/*.cpp driver/src/*/*/*.cpp))
HEADERS = $(wildcard driver/shared/*/*.hpp driver/shared/*/*/*.hpp driver/src/*/*.hpp driver/src/*/*/*.hpp driver/src/*/*/*/*.hpp driver/src/domain/protocol/hid/*/*.hpp)
all: adapter build/controllerctl
.PHONY: usb-compat
usb-compat: build/controller-usb
build:
	mkdir -p build
build/controllerctl: $(SRC) $(HEADERS) driver/build.mk | build
	$(CXX) $(CXXFLAGS) $(SRC) $(APP_LIBS) -o $@
build/tests: driver/compatibility/usb/filter.cpp driver/compatibility/usb/udc.h $(filter-out driver/src/presentation/cli/main.cpp,$(SRC)) $(HEADERS) $(wildcard driver/tests/*.cpp driver/tests/fixtures/const/*.hpp) | build
	$(CXX) $(CXXFLAGS) $(filter %.cpp,$^) $(LDLIBS) -o $@
test: build/tests build/controllerctl
	build/tests
	build/controllerctl profiles validate
install: all usb-compat
	install -d "$(PREFIX)/bin" "$(PREFIX)/compatibility"
	install -d "$(PREFIX)/bin/usb-adapter/lib" "$(PREFIX)/bin/usb-adapter/compatibility"
	install $(USB_LIBRARY) "$(PREFIX)/bin/usb-adapter/lib/"
	install -m 644 $(USB_PRIVATE)/COPYING "$(PREFIX)/bin/usb-adapter/"
	install -m 644 $(COMPATIBILITY_FILES) "$(PREFIX)/bin/usb-adapter/compatibility/"
	install build/controller-usb "$(PREFIX)/bin/"
	install build/controllerctl "$(PREFIX)/bin/controllerctl"
	install -m 644 $(COMPATIBILITY_FILES) "$(PREFIX)/compatibility/"
uninstall:
	rm -f "$(PREFIX)/bin/usb-adapter/lib/libusb-1.0.dylib" "$(PREFIX)/bin/usb-adapter/COPYING" $(foreach f,$(COMPATIBILITY_FILES),"$(PREFIX)/bin/usb-adapter/compatibility/$(notdir $(f))")
	-rmdir "$(PREFIX)/bin/usb-adapter/lib" "$(PREFIX)/bin/usb-adapter/compatibility" "$(PREFIX)/bin/usb-adapter"
	rm -f "$(PREFIX)/bin/controller-usb" "$(PREFIX)/bin/controllerctl" "$(PREFIX)/bin/gamecontroller" "$(PREFIX)/bin/sdl2" "$(PREFIX)/bin/sdl3" $(foreach f,$(COMPATIBILITY_FILES),"$(PREFIX)/compatibility/$(notdir $(f))")
	-rmdir "$(PREFIX)/bin" "$(PREFIX)/compatibility" "$(PREFIX)"
probes: build/corehid build/gamecontroller build/sdl2 build/sdl3
build/gamecontroller: driver/probes/gamecontroller.cpp driver/probes/const/gameProbe.hpp | build
	$(CXX) $(CXXFLAGS) $< -framework GameController -framework Foundation -framework CoreFoundation -lobjc -o $@
build/sdl2: driver/probes/sdl2.cpp driver/probes/const/gameProbe.hpp | build
	$(CXX) $(CXXFLAGS) $< -L$(BREW)/lib -lSDL2 -o $@
build/sdl3: driver/probes/sdl3.cpp driver/probes/const/gameProbe.hpp | build
	$(CXX) $(CXXFLAGS) $< -L$(BREW)/lib -lSDL3 -o $@
.PHONY: all install uninstall probes test
install-probes: probes
	install -d "$(PREFIX)/bin"
	install build/gamecontroller build/sdl2 build/sdl3 "$(PREFIX)/bin/"

USB_LIB_DIR = $(BREW)/opt/libusb/lib
build/controller-usb: driver/tools/usb-launcher.cpp driver/tools/const/launcher.hpp driver/shared/const/layout.hpp build/usb-adapter/lib/libusb-1.0.dylib | build
	$(CXX) $(CXXFLAGS) $< -framework CoreFoundation -o $@
ADAPTER = build/ControllerAdapter.app/Contents
ADAPTER_SRC = $(filter-out driver/src/presentation/cli/main.cpp driver/src/infrastructure/diagnostics/compatibility.cpp,$(SRC))
.PHONY: adapter
adapter: $(ADAPTER)/MacOS/controller-adapter
$(ADAPTER)/MacOS/controller-adapter: driver/tools/controller-adapter.cpp driver/tools/const/adapter.hpp $(ADAPTER_SRC) $(HEADERS) driver/build.mk driver/signing/Info.plist $(COMPATIBILITY_FILES)
	mkdir -p $(ADAPTER)/MacOS $(ADAPTER)/Resources/compatibility
	cp driver/signing/Info.plist $(ADAPTER)/Info.plist
	plutil -replace CFBundleIdentifier -string local.udc.controlleradapter $(ADAPTER)/Info.plist
	cp $(COMPATIBILITY_FILES) $(ADAPTER)/Resources/compatibility/
	$(CXX) $(CXXFLAGS) $(filter %.cpp,$^) $(APP_LIBS) -o $@

# Diagnostic only. The launcher and adapter never use this library.
build/axis-test/libusb-1.0.dylib: driver/probes/axes/usb.cpp driver/probes/axes/clock.hpp driver/probes/axes/target.hpp driver/probes/axes/const/axisProbe.hpp driver/src/domain/protocol/gip.cpp $(HEADERS)
	mkdir -p build/axis-test
	$(CXX) $(CXXFLAGS) -dynamiclib driver/probes/axes/usb.cpp driver/src/domain/protocol/gip.cpp -Wl,-reexport_library,$(USB_LIB_DIR)/libusb-1.0.dylib -install_name @rpath/libusb-1.0.dylib -o $@.new
	mv $@.new $@
build/axis-test/compare: driver/probes/axes/main.cpp driver/probes/axes/clock.hpp driver/probes/axes/target.hpp driver/probes/axes/const/axisProbe.hpp build/axis-test/libusb-1.0.dylib
	$(CXX) $(CXXFLAGS) $< -L$(BREW)/lib -lSDL3 -o $@

build/replay-axes: driver/probes/axes/replay.cpp driver/probes/axes/target.hpp driver/probes/axes/const/axisProbe.hpp driver/compatibility/usb/filter.cpp driver/src/infrastructure/profiles/profiles.cpp driver/src/domain/configuration.cpp driver/src/infrastructure/hid/report.cpp $(wildcard driver/src/domain/protocol/*.cpp) $(HEADERS) | build
	$(CXX) $(CXXFLAGS) $(filter %.cpp,$^) $(LDLIBS) -o $@

USB_ARCHIVE = build/libusb-1.0.30.tar.bz2
USB_SOURCE = build/udc-libusb
USB_PRIVATE = build/usb-adapter
USB_LIBRARY = $(USB_PRIVATE)/lib/libusb-1.0.dylib
USB_FILTER = driver/compatibility/usb/filter.cpp
USB_ADAPTER_SRC = driver/compatibility/usb/client.cpp driver/compatibility/usb/device.cpp $(USB_FILTER) driver/src/infrastructure/calibration/calibration.cpp driver/src/infrastructure/profiles/profiles.cpp driver/src/domain/configuration.cpp driver/src/infrastructure/hid/native.cpp driver/src/domain/protocol/gip.cpp driver/src/domain/protocol/x360.cpp
$(USB_ARCHIVE): | build
	curl -fsSL https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2 -o $@.part
	mv $@.part $@
$(USB_SOURCE)/.configured: $(USB_ARCHIVE) driver/compatibility/usb/libusb.patch driver/compatibility/usb/udc.h
	echo "fea36f34f9156400209595e300840767ab1a385ede1dc7ee893015aea9c6dbaf  $(USB_ARCHIVE)" | shasum -a 256 -c -
	mkdir -p $(USB_SOURCE)
	tar -xjf $(USB_ARCHIVE) --strip-components=1 -C $(USB_SOURCE)
	cd $(USB_SOURCE) && patch -p1 < ../../driver/compatibility/usb/libusb.patch
	cp driver/compatibility/usb/udc.h $(USB_SOURCE)/libusb/
	cd $(USB_SOURCE) && ./configure --disable-shared --enable-static > configure.log
	touch $@
$(USB_LIBRARY): driver/build.mk $(USB_SOURCE)/.configured $(USB_ADAPTER_SRC) driver/compatibility/usb/const/usbTrace.hpp $(HEADERS) $(COMPATIBILITY_FILES)
	$(MAKE) -C $(USB_SOURCE)/libusb
	mkdir -p $(USB_PRIVATE)/lib $(USB_PRIVATE)/compatibility
	cp $(USB_SOURCE)/COPYING $(USB_PRIVATE)/COPYING
	cp $(COMPATIBILITY_FILES) $(USB_PRIVATE)/compatibility/
	$(CXX) $(CXXFLAGS) -fvisibility=hidden -dynamiclib $(USB_ADAPTER_SRC) -Wl,-force_load,$(USB_SOURCE)/libusb/.libs/libusb-1.0.a $(BREW)/lib/libjson-c.a -framework Security -framework IOKit -framework CoreFoundation -lobjc -install_name @rpath/libusb-1.0.dylib -o $@.new
	mv $@.new $@


build/corehid: driver/probes/corehid.swift | build
	swiftc -module-cache-path build/swift-cache $< -o $@

.PHONY: virtual-test
virtual-test: build/virtual-test
	$<
build/virtual-test: driver/compatibility/sdl/motor.hpp driver/tests/virtual/motors.hpp driver/tests/virtual/soak.hpp driver/tests/virtual/main.cpp driver/tests/virtual/virtual_pad.hpp driver/tests/virtual/reentry.hpp driver/compatibility/usb/client.cpp driver/src/infrastructure/share/server.cpp driver/compatibility/usb/udc.h $(HEADERS) | build
	$(CXX) $(CXXFLAGS) $(filter %.cpp,$^) -L$(BREW)/lib -lSDL3 -framework Security -framework IOKit -framework CoreFoundation -o $@

.PHONY: sanitize fuzz libfuzzer
SANITIZER ?= address,undefined
sanitize: | build
	$(CXX) $(CXXFLAGS) -O1 -g -fno-omit-frame-pointer -fsanitize=$(SANITIZER) -fno-sanitize-recover=all driver/compatibility/usb/filter.cpp $(filter-out driver/src/presentation/cli/main.cpp,$(SRC)) $(wildcard driver/tests/*.cpp) $(LDLIBS) -o build/tests-$(SANITIZER)
	build/tests-$(SANITIZER)

FUZZ_RUNS ?= 20000
FUZZ_ENGINE ?=
FUZZ_SANITIZER = $(if $(FUZZ_ENGINE),fuzzer-no-link,fuzzer)
libfuzzer: | build
	$(CXX) $(CXXFLAGS) -O1 -g -fsanitize=$(FUZZ_SANITIZER),address,undefined -fno-sanitize-recover=all driver/tests/fuzz/parsers.cpp driver/src/domain/protocol/gip.cpp driver/src/domain/protocol/x360.cpp $(FUZZ_ENGINE) -o build/fuzz-parsers
	build/fuzz-parsers -artifact_prefix=build/ -runs=$(FUZZ_RUNS) -max_len=2048

fuzz: | build
	$(CXX) $(CXXFLAGS) -O1 -g -fsanitize=address,undefined -fno-sanitize-recover=all driver/tests/fuzz/*.cpp driver/src/domain/protocol/gip.cpp driver/src/domain/protocol/x360.cpp -o build/mutate-parsers
	build/mutate-parsers

CLANG_FORMAT ?= clang-format
CLANG_TIDY ?= clang-tidy
CHECK_SOURCES = $(wildcard driver/src/domain/*.cpp driver/src/domain/protocol/*.cpp) driver/src/infrastructure/hid/paired.cpp driver/compatibility/usb/client.cpp
.PHONY: protocol-header-test
protocol-header-test:
	@set -e; for header in $(filter driver/src/domain/%,$(HEADERS)); do \
	  $(CXX) $(CXXFLAGS) -x c++-header -fsyntax-only "$$header"; \
	done

.PHONY: format-check analyze tidy
format-check:
	find driver -type f \( -name '*.cpp' -o -name '*.hpp' -o -name '*.mm' -o -name '*.h' \) -exec $(CLANG_FORMAT) --dry-run --Werror {} +
analyze:
	@set -e; for file in $(CHECK_SOURCES); do \
	  $(CXX) $(CXXFLAGS) -Wpedantic -Wshadow -Wformat=2 --analyze -Xanalyzer -analyzer-output=text "$$file"; \
	done
tidy:
	$(CLANG_TIDY) $(CHECK_SOURCES) -- $(CXXFLAGS) -isysroot $$(xcrun --show-sdk-path)

.PHONY: coverage architecture-test
architecture-test:
	bash driver/tests/test-layout.sh
	bash driver/tests/domain-boundaries.sh
	@if grep -REin '^[[:space:]]*#[[:space:]]*include.*(dto/|application/|infrastructure/|presentation/|features/|IOKit/|libusb|json-c|sys/socket)' driver/src/domain; then echo "Protocol dependency violation"; exit 1; else test $$? -eq 1; fi
	@if grep -REn '^[[:space:]]*#[[:space:]]*include.*presentation/' driver/src/features driver/src/infrastructure; then echo "Presentation dependency violation"; exit 1; else test $$? -eq 1; fi
	@if grep -REn '^import (SwiftUI|AppKit|IOKit|CoreBluetooth)' ui/Sources/Domain ui/shared; then echo "UI domain dependency violation"; exit 1; else test $$? -eq 1; fi

coverage: architecture-test | build
	mkdir -p build/coverage
	$(CXX) $(CXXFLAGS) -O0 -g -fprofile-instr-generate -fcoverage-mapping driver/compatibility/usb/filter.cpp $(filter-out driver/src/presentation/cli/main.cpp,$(SRC)) $(wildcard driver/tests/*.cpp) $(LDLIBS) -o build/tests-coverage
	@set -e; data=$$(mktemp -d build/coverage/run.XXXXXX); \
	LLVM_PROFILE_FILE="$$data/%p.profraw" build/tests-coverage; \
	xcrun llvm-profdata merge -sparse "$$data"/*.profraw -o "$$data/core.profdata"; \
	xcrun llvm-cov report build/tests-coverage -instr-profile="$$data/core.profdata" driver/src > build/coverage/report.txt; \
	xcrun llvm-cov show build/tests-coverage -instr-profile="$$data/core.profdata" -format=html -output-dir=build/coverage/html driver/src; \
	cat build/coverage/report.txt

.PHONY: benchmark stress
benchmark: build/virtual-test
	sw_vers
	uname -m
	$(CXX) --version
	@echo "$(CXXFLAGS)"
	build/virtual-test --paced

STRESS_RUNS ?= 10
stress: build/virtual-test
	@set -e; test "$(STRESS_RUNS)" -gt 0; i=0; while [ $$i -lt "$(STRESS_RUNS)" ]; do \
	  build/virtual-test; i=$$((i + 1)); \
	done

.PHONY: soak
SOAK_CYCLES ?= 100
soak: build/virtual-test
	build/virtual-test --soak "$(SOAK_CYCLES)"

.PHONY: signing-test
signing-test:
	zsh driver/tests/signing-policy.zsh
test: signing-test architecture-test

.PHONY: game-rumble-test
game-rumble-test: driver/tests/virtual/game_rumble.cpp driver/compatibility/usb/client.cpp driver/src/infrastructure/share/server.cpp | build
	$(CXX) $(CXXFLAGS) -DPULSO_SDL2 $^ -L$(BREW)/lib -lSDL2 -framework Security -framework IOKit -framework CoreFoundation -o build/game-rumble-2
	build/game-rumble-2
	$(CXX) $(CXXFLAGS) $^ -L$(BREW)/lib -lSDL3 -framework Security -framework IOKit -framework CoreFoundation -o build/game-rumble-3
	build/game-rumble-3

PORTABLE_TESTS = gip gip_session xbox receiver sony switch switch_commands motion inertial dsu

.PHONY: portable-test
portable-test: driver/tests/portable/main.cpp $(addprefix driver/tests/,$(addsuffix .cpp,$(PORTABLE_TESTS))) driver/src/domain/protocol/gip.cpp driver/src/domain/protocol/x360.cpp | build
	$(CXX) -std=c++20 -Wall -Wextra -Werror -Idriver/src $^ -o build/portable-tests
	build/portable-tests

.PHONY: dsu-test
dsu-test: | build
	$(CXX) $(CXXFLAGS) -fsanitize=address,undefined -fno-sanitize-recover=all driver/tests/dsu/loopback.cpp driver/src/infrastructure/dsu/bridge.cpp -lz -o build/dsu-loopback
	build/dsu-loopback

.PHONY: motion-soak
motion-soak: | build
	$(CXX) $(CXXFLAGS) driver/tests/dsu/soak.cpp -o build/motion-soak
	build/motion-soak
