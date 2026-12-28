#pragma once

#include "SDL_compat.h"

namespace MacStreamControls {

void show(Uint32 windowId, int viewOnlyEventCode, int audioMuteEventCode);
void update(bool viewOnly, bool audioMuted, bool manuallyMuted);
void hide();

}
