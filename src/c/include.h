#pragma once

#include "protocols/wlr-layer-shell/wlr-layer-shell-protocol.h"
#include "protocols/xdg-shell/xdg-shell-client-protocol.h"
#include <wayland-client.h>

#ifdef WABLY_XKB
      #include <xkbcommon/xkbcommon-keysyms.h>
      #include <xkbcommon/xkbcommon.h>
#endif
