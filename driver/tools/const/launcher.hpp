#pragma once

namespace launcher {
inline constexpr char missingExecutable[] = "Bundle executable not found";
inline constexpr char invalidExecutable[] = "Invalid application executable";
inline constexpr char processError[] = "Unable to list processes";
inline constexpr char invalidBundle[] = "Invalid application bundle";
inline constexpr char usage[] = "Usage: controller-usb /path/Game.app\n";
inline constexpr char extension[] = ".app";
inline constexpr char missingAdapter[] = "UDC adapter missing\n";
inline constexpr char fallbackPath[] = "DYLD_FALLBACK_LIBRARY_PATH=";
inline constexpr char openPath[] = "/usr/bin/open";
inline constexpr char openCommand[] = "open";
inline constexpr char appFlag[] = "-a";
inline constexpr char envFlag[] = "--env";
inline constexpr char bundleBinary[] = "Contents/MacOS";
inline constexpr char bundleInfo[] = "Contents/Info.plist";
inline constexpr char alreadyOpen[] = " is already running. Save your game, quit with Cmd+Q and run the USB "
                                      "launcher again. The active session was left unchanged.\n";
} // namespace launcher
