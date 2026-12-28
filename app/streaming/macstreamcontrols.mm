#import <AppKit/AppKit.h>

#include "macstreamcontrols.h"

@interface MoonlightStreamMenuTarget : NSObject
@property (nonatomic, assign) Uint32 windowId;
- (void)toggle:(NSMenuItem*)sender;
@end

@implementation MoonlightStreamMenuTarget
- (void)toggle:(NSMenuItem*)sender
{
    // Let the streaming event loop change capture and playback after the menu closes.
    SDL_Event event = {};
    event.type = SDL_USEREVENT;
    event.user.windowID = self.windowId;
    event.user.code = (Sint32)sender.tag;
    SDL_PushEvent(&event);
}
@end

namespace MacStreamControls {

static NSStatusItem* statusItem;
static MoonlightStreamMenuTarget* menuTarget;

void show(Uint32 windowId, int viewOnlyEventCode, int audioMuteEventCode)
{
    menuTarget = [[MoonlightStreamMenuTarget alloc] init];
    menuTarget.windowId = windowId;
    statusItem = [[[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength] retain];

    NSMenu* menu = [[NSMenu alloc] initWithTitle:@"Moonlight Stream"];
    NSMenuItem* viewOnly = [menu addItemWithTitle:@"View-only Mode"
                                          action:@selector(toggle:) keyEquivalent:@""];
    viewOnly.target = menuTarget;
    viewOnly.tag = viewOnlyEventCode;
    viewOnly.toolTip = @"Control + Option + Shift + W";

    NSMenuItem* mute = [menu addItemWithTitle:@"Mute Stream Audio"
                                       action:@selector(toggle:) keyEquivalent:@""];
    mute.target = menuTarget;
    mute.tag = audioMuteEventCode;
    mute.toolTip = @"Control + Option + Shift + A";

    statusItem.menu = menu;
    [menu release];
}

void update(bool viewOnly, bool audioMuted, bool manuallyMuted)
{
    NSString* controlStatus = viewOnly ? @"View only" : @"Control on";
    NSString* audioStatus = audioMuted ? @"Audio muted" : @"Audio on";
    statusItem.button.title = [NSString stringWithFormat:@"%@ · %@", controlStatus, audioStatus];
    statusItem.button.toolTip = @"Moonlight stream controls";
    [statusItem.menu itemAtIndex:0].state = viewOnly ? NSControlStateValueOn : NSControlStateValueOff;
    [statusItem.menu itemAtIndex:1].state = manuallyMuted ? NSControlStateValueOn : NSControlStateValueOff;
}

void hide()
{
    [[NSStatusBar systemStatusBar] removeStatusItem:statusItem];
    [statusItem release];
    statusItem = nil;
    [menuTarget release];
    menuTarget = nil;
}

}
