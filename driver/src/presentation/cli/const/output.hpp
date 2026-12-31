#pragma once

namespace cliText {
inline constexpr char noDevices[] = "No USB devices visible. Check sandbox permissions.\n";
inline constexpr char usage[] =
    "Usage: controllerctl bluetooth pulse REGISTRY_ID | benchmark | signing status | transport | protocol "
    "| joycon-lab LEFT_ID RIGHT_ID [left|right|rigid] "
    "| doctor | permissions | export-diagnostics | "
    "devices [--all] [--json --identified "
    "--bluetooth] | "
    "inspect|diagnose|capabilities|descriptors|share|lab|monitor|capture|initialize|test|serve --device ID "
    "| "
    "serve | "
    "profiles [validate|reload|generate --device ID] | protocols | native|virtual status | native "
    "test|monitor REGISTRY_ID";
} // namespace cliText
