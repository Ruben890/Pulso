UI_SOURCES = $(shell find ui/Sources -name "*.swift" | sort)
PULSO_APP ?= build/preview.noindex/Pulso.app
PULSO = $(PULSO_APP)/Contents
.PHONY: pulso
build/Pulso: $(UI_SOURCES) build/PulsoRadio.o build/ControllerLink.o build/MotionServer.o ui/build.mk | build
	swiftc -module-cache-path build/swift-cache -parse-as-library -O -import-objc-header driver/bluetooth/PulsoRadio.h $(UI_SOURCES) build/PulsoRadio.o build/ControllerLink.o build/MotionServer.o -framework IOKit -framework GameController -framework CoreBluetooth -framework IOBluetooth -lc++ -o $@
build/Pulso.icns: ui/Pulso.png | build
	mkdir -p build/Pulso.iconset
	for n in 16 32 128 256 512; do sips -z $$n $$n $< --out build/Pulso.iconset/icon_$${n}x$${n}.png >/dev/null; sips -z $$((2*n)) $$((2*n)) $< --out build/Pulso.iconset/icon_$${n}x$${n}@2x.png >/dev/null; done
	iconutil -c icns build/Pulso.iconset -o $@
THUMBNAILS = $(patsubst ui/Assets/%.png,build/thumbnails/Small%.png,$(wildcard ui/Assets/Views*.png))
build/thumbnails/Small%.png: ui/Assets/%.png ui/build.mk | build
	mkdir -p build/thumbnails
	sips -Z 384 "$<" --out "$@" >/dev/null

build/Camouflage.bin: ui/Tools/GenerateCamouflage.swift ui/Sources/Infrastructure/Artwork/Camouflage.swift | build
	swiftc -O -module-cache-path build/swift-cache -parse-as-library $^ -o build/generate-camouflage
	build/generate-camouflage build

pulso: build/pulso-haptics bluetooth-games build/Camouflage.bin $(THUMBNAILS) usb-compat adapter build/controllerctl build/Pulso build/Pulso.icns
	mkdir -p $(PULSO)/MacOS $(PULSO)/Resources/compatibility $(PULSO)/Helpers
	mkdir -p $(PULSO)/Frameworks
	cp -L $(PULSO_SDL_LIBRARY) $(PULSO)/Frameworks/PulsoSDL3.dylib
	codesign --force --sign - $(PULSO)/Frameworks/PulsoSDL3.dylib
	cp $(PULSO_SDL_SOURCE)/LICENSE.txt $(PULSO)/Resources/SDL3-LICENSE.txt
	ditto build/usb-adapter $(PULSO)/Resources/usb-adapter
	cp $(BREW)/opt/libusb/COPYING $(PULSO)/Resources/libusb-COPYING.txt
	cp $(BREW)/opt/json-c/COPYING $(PULSO)/Resources/json-c-COPYING.txt
	cp THIRD_PARTY_NOTICES.md LICENSE $(PULSO)/Resources/
	zsh driver/tools/sbom.zsh "$(BREW)" "$(PULSO_SDL_REV)" "$(USB_ARCHIVE)" "$(PULSO)" > $(PULSO)/Resources/sbom.cdx.json
	cp ui/Info.plist $(PULSO)/
	cp build/Pulso build/controllerctl build/pulso-haptics $(PULSO)/MacOS/
	cp build/Pulso.icns build/Camouflage.bin ui/Assets/*.png $(THUMBNAILS) $(PULSO)/Resources/
	ditto ui/Resources $(PULSO)/Resources
	ditto shared/compatibility $(PULSO)/Resources/compatibility
	if [ -n "$(SIGNED_ADAPTER)" ]; then codesign --verify --strict "$(SIGNED_ADAPTER)" && ditto "$(SIGNED_ADAPTER)" $(PULSO)/Helpers/ControllerAdapter.app; else ditto build/ControllerAdapter.app $(PULSO)/Helpers/ControllerAdapter.app && codesign --force --sign - $(PULSO)/Helpers/ControllerAdapter.app; fi
	codesign --force --sign - $(PULSO_APP)
	codesign --verify --deep --strict $(PULSO_APP)

.PHONY: ui-test
ui-test: build/ui-tests
	build/ui-tests
SWIFT_TEST_SOURCES = ui/Sources/Features/Lab/LabShortcuts.swift $(wildcard ui/Tests/*.swift ui/Sources/Domain/*.swift) ui/Sources/Infrastructure/Persistence/ProfileCatalog.swift ui/Sources/Infrastructure/Persistence/ControllerRemoval.swift ui/Sources/Infrastructure/Persistence/ProfileRecovery.swift ui/Sources/Features/Calibration/Center.swift ui/Sources/Features/Calibration/Travel.swift
build/ui-tests: $(SWIFT_TEST_SOURCES) | build
	swiftc -module-cache-path build/swift-cache -parse-as-library $^ -o $@

build/PulsoRadio.o: driver/bluetooth/PulsoRadio.mm driver/bluetooth/PulsoRadio.h driver/src/domain/bluetooth.hpp | build
	$(CXX) $(CXXFLAGS) -fobjc-arc -c $< -o $@

build/ControllerLink.o: driver/bluetooth/ControllerLink.mm driver/bluetooth/PulsoRadio.h driver/src/domain/bluetooth.hpp | build
	$(CXX) $(CXXFLAGS) -fobjc-arc -c $< -o $@

.PHONY: swift-coverage
swift-coverage: | build
	mkdir -p build/swift-coverage
	swiftc -module-cache-path build/swift-cache -parse-as-library -profile-generate -profile-coverage-mapping $(SWIFT_TEST_SOURCES) -o build/swift-coverage/tests
	LLVM_PROFILE_FILE=build/swift-coverage/tests.profraw build/swift-coverage/tests
	xcrun llvm-profdata merge -sparse build/swift-coverage/tests.profraw -o build/swift-coverage/tests.profdata
	xcrun llvm-cov report build/swift-coverage/tests -instr-profile=build/swift-coverage/tests.profdata ui/Sources > build/swift-coverage/report.txt
	xcrun llvm-cov show build/swift-coverage/tests -instr-profile=build/swift-coverage/tests.profdata -format=html -output-dir=build/swift-coverage/html ui/Sources
	cat build/swift-coverage/report.txt

.PHONY: motion-comparison
motion-comparison: | build
	swiftc -module-cache-path build/swift-cache -parse-as-library -O ui/Sources/Domain/LabSensors.swift ui/Tools/MotionComparison.swift -o build/motion-comparison
	build/motion-comparison

build/MotionServer.o: driver/src/infrastructure/dsu/bridge.cpp driver/src/infrastructure/dsu/bridge.h driver/src/infrastructure/dsu/server.hpp $(wildcard driver/src/domain/inertial/*.hpp driver/src/domain/dsu/*.hpp) | build
	$(CXX) $(CXXFLAGS) -c $< -o $@
