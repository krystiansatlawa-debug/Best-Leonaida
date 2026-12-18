# Experimental NMVI client
Requires official NMVI 0.2.0 SDK (https://github.com/sjackp/nmvi).
Build on Windows x64: cmake -S . -B build -A x64 -DNMVI_INCLUDE_DIR=C:/path/to/nmvi/sdk
Then cmake --build build --config Release.
This is source only, not an installable mod. A verified original recipe producing nui_vi_autolust.zmt is still required. Bind AUTOLUST_FOCUS_1 through 7, AUTOLUST_PICK_1 through 7 and AUTOLUST_BACK. Do not install the declaration until the screen is available. Ctrl+Shift+F9 is the intended test shortcut. No purchase, camera or Luau bridge is implemented here. Do not replace VISE 0.8.0 provider without compatibility testing.
