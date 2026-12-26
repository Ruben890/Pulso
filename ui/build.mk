UI_SOURCES = $(shell find ui/Sources -name "*.swift" | sort)
PULSO_APP ?= build/preview.noindex/Pulso.app
PULSO = $(PULSO_APP)/Contents
.PHONY: pulso
build/Pulso: $(UI_SOURCES) ui/build.mk | build
	swiftc -module-cache-path build/swift-cache -parse-as-library -O $(UI_SOURCES) -o $@
build/Pulso.icns: ui/Pulso.png | build
	mkdir -p build/Pulso.iconset
	for n in 16 32 128 256 512; do sips -z $$n $$n $< --out build/Pulso.iconset/icon_$${n}x$${n}.png >/dev/null; sips -z $$((2*n)) $$((2*n)) $< --out build/Pulso.iconset/icon_$${n}x$${n}@2x.png >/dev/null; done
	iconutil -c icns build/Pulso.iconset -o $@
pulso: usb-compat adapter build/controllerctl build/Pulso build/Pulso.icns
	mkdir -p $(PULSO)/MacOS $(PULSO)/Resources/profiles $(PULSO)/Helpers
	ditto build/usb-adapter $(PULSO)/Resources/usb-adapter
	cp ui/Info.plist $(PULSO)/
	cp build/Pulso build/controllerctl $(PULSO)/MacOS/
	cp build/Pulso.icns ui/Assets/*.png $(PULSO)/Resources/
	ditto ui/Resources $(PULSO)/Resources
	ditto shared/profiles $(PULSO)/Resources/profiles
	if [ -n "$(SIGNED_ADAPTER)" ]; then codesign --verify --strict "$(SIGNED_ADAPTER)" && ditto "$(SIGNED_ADAPTER)" $(PULSO)/Helpers/ControllerAdapter.app; else ditto build/ControllerAdapter.app $(PULSO)/Helpers/ControllerAdapter.app && codesign --force --sign - $(PULSO)/Helpers/ControllerAdapter.app; fi
	codesign --force --sign - $(PULSO_APP)
	codesign --verify --deep --strict $(PULSO_APP)

.PHONY: ui-test
ui-test: build/ui-tests
	build/ui-tests
build/ui-tests: $(wildcard ui/Tests/*.swift ui/Sources/Domain/*.swift) ui/Sources/Infrastructure/Persistence/ProfileCatalog.swift ui/Sources/Infrastructure/Persistence/ControllerRemoval.swift ui/Sources/Features/Calibration/Center.swift ui/Sources/Features/Calibration/Travel.swift | build
	swiftc -module-cache-path build/swift-cache -parse-as-library $^ -o $@
