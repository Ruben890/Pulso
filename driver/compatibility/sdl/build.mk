PULSO_SDL_REV = c7d312e3b2b3fc5cd68019c9e511631fc4ed1f25
PULSO_SDL_HASH = d76174bf0c91605162098f5481bd23b37aad25c9c8d94aa85baa64ebce65d393
PULSO_SDL_SOURCE = build/sdl-$(PULSO_SDL_REV)
PULSO_SDL_LIBRARY = build/sdl-out/libSDL3.dylib
PULSO_SDL = driver/compatibility/sdl
PULSO_SDL_TESTS = driver/tests/compatibility/sdl

$(PULSO_SDL_SOURCE).tar.gz: | build
	curl -fsSL https://codeload.github.com/libsdl-org/SDL/tar.gz/$(PULSO_SDL_REV) -o $@.part
	echo "$(PULSO_SDL_HASH)  $@.part" | shasum -a 256 -c -
	mv $@.part $@

$(PULSO_SDL_SOURCE)/.configured: $(PULSO_SDL_SOURCE).tar.gz $(PULSO_SDL)/pulso.patch $(PULSO_SDL)/target.cmake $(PULSO_SDL)/build.mk
	echo "$(PULSO_SDL_HASH)  $<" | shasum -a 256 -c -
	mkdir -p $(PULSO_SDL_SOURCE)
	tar -xzf $< --strip-components=1 -C $(PULSO_SDL_SOURCE)
	patch -d $(PULSO_SDL_SOURCE) -p1 < $(PULSO_SDL)/pulso.patch
	cat $(PULSO_SDL)/target.cmake >> $(PULSO_SDL_SOURCE)/CMakeLists.txt
	cmake -S $(PULSO_SDL_SOURCE) -B build/sdl-out -G Ninja -DCMAKE_BUILD_TYPE=Release -DSDL_SHARED=ON -DSDL_STATIC=OFF -DSDL_TEST_LIBRARY=OFF -DSDL_TESTS=OFF -DPULSO_ROOT="$(CURDIR)"
	touch $@

$(PULSO_SDL_LIBRARY): $(PULSO_SDL_SOURCE)/.configured $(wildcard $(PULSO_SDL)/const/*.hpp $(PULSO_SDL)/dto/*.hpp $(PULSO_SDL)/enum/*.hpp) driver/shared/const/environment.hpp $(PULSO_SDL)/live.hpp $(PULSO_SDL)/stick_motion.hpp $(PULSO_SDL)/pulso_motion_state.h $(PULSO_SDL)/bluetooth.cpp $(PULSO_SDL)/nintendo_motion.cpp $(PULSO_SDL)/nintendo_motion.h driver/src/domain/configuration.cpp driver/src/domain/model.hpp $(wildcard driver/src/domain/enum/*.hpp)
	cmake --build build/sdl-out --target SDL3-shared --parallel 5
	touch -h $@

.PHONY: bluetooth-games
bluetooth-games: $(PULSO_SDL_LIBRARY)

.PHONY: bluetooth-game-test
bluetooth-game-test: | build
	$(CXX) $(CXXFLAGS) -fsanitize=address,undefined -fno-sanitize-recover=all $(PULSO_SDL)/bluetooth.cpp -I$(PULSO_SDL) $(PULSO_SDL_TESTS)/test.cpp driver/src/domain/configuration.cpp -o build/bluetooth-game-test
	build/bluetooth-game-test

build/pulso-haptics: $(PULSO_SDL)/haptics.cpp $(PULSO_SDL)/const/sdlHint.hpp $(PULSO_SDL)/motor.hpp $(PULSO_SDL_LIBRARY) driver/src/domain/haptics.hpp driver/src/features/haptics/play.hpp driver/src/infrastructure/hid/haptic_session.hpp
	$(CXX) $(CXXFLAGS) -I$(PULSO_SDL_SOURCE)/include $< $(PULSO_SDL_LIBRARY) -Wl,-headerpad_max_install_names -o $@
	install_name_tool -change @rpath/libSDL3.0.dylib @executable_path/../Frameworks/PulsoSDL3.dylib $@
	codesign --force --sign - $@

.PHONY: nintendo-motion-test
nintendo-motion-test: $(PULSO_SDL_LIBRARY)
	$(CXX) $(CXXFLAGS) -fsanitize=address,undefined -fno-sanitize-recover=all $(PULSO_SDL)/nintendo_motion.cpp -I$(PULSO_SDL) $(PULSO_SDL_TESTS)/nintendo_test.cpp -o build/nintendo-profile-test
	build/nintendo-profile-test
	$(CXX) $(CXXFLAGS) -I$(PULSO_SDL_SOURCE)/include driver/tests/virtual/nintendo_sensor.cpp -Lbuild/sdl-out -lSDL3 -Wl,-rpath,@executable_path/sdl-out -o build/nintendo-sensor-test
	build/nintendo-sensor-test
