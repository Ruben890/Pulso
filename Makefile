.DEFAULT_GOAL := all
include driver/build.mk
include ui/build.mk
test: ui-test
include driver/compatibility/sdl/build.mk
