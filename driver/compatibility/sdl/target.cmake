
# Pulso's modified SDL3 build uses the same C++ calibration engine as USB.
enable_language(CXX)
target_sources(SDL3-shared PRIVATE
  "${PULSO_ROOT}/driver/compatibility/sdl/bluetooth.cpp"
  "${PULSO_ROOT}/driver/compatibility/sdl/nintendo_motion.cpp"
  "${PULSO_ROOT}/driver/src/domain/configuration.cpp")
target_include_directories(SDL3-shared PRIVATE "${PULSO_ROOT}/driver/src" "${PULSO_ROOT}/driver/compatibility/sdl")
target_compile_features(SDL3-shared PRIVATE cxx_std_20)
set_target_properties(SDL3-shared PROPERTIES CXX_VISIBILITY_PRESET hidden)

# Cocoa registers Objective-C classes process-wide, even with separate SDL libraries.
foreach(class IN ITEMS
    Cocoa_PasteboardDataProvider SDL3AppDelegate SDL3Application SDL3Cocoa_WindowListener
    SDL3METAL_PaletteData SDL3METAL_RenderData SDL3METAL_TextureData SDL3MessageBoxPresenter
    SDL3OpenGLContext SDL3TranslatorResponder SDL3View SDL3Window SDL3_RumbleContext
    SDL3_RumbleMotor SDL3_cocoametalview SDLCaptureVideoDataOutputSampleBufferDelegate
    SDLMenuDelegate SDLNotificationDelegate SDLPrivateCameraData SDLTrayCallbackHandler
    SDL_CocoaVideoData SDL_CocoaWindowData)
  target_compile_definitions(SDL3-shared PRIVATE "$<$<COMPILE_LANGUAGE:OBJC>:${class}=Pulso${class}>")
endforeach()
