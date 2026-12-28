#pragma once

#include "SDL_compat.h"

namespace MacStreamControls {

void show(SDL_Window* streamWindow, int viewOnlyEventCode, int audioMuteEventCode);
void update(bool viewOnly, bool audioMuted);
void hide();

}
