#import <AppKit/AppKit.h>

#include <SDL_syswm.h>

#include "macstreamcontrols.h"

@interface MoonlightStreamTitlebarController : NSTitlebarAccessoryViewController
- (instancetype)initWithWindowId:(Uint32)windowId
              viewOnlyEventCode:(int)viewOnlyEventCode
             audioMuteEventCode:(int)audioMuteEventCode;
- (void)updateViewOnly:(bool)viewOnly audioMuted:(bool)audioMuted;
@end

@implementation MoonlightStreamTitlebarController {
    Uint32 _windowId;
    NSButton* _viewOnlyButton;
    NSButton* _audioButton;
}

- (instancetype)initWithWindowId:(Uint32)windowId
              viewOnlyEventCode:(int)viewOnlyEventCode
             audioMuteEventCode:(int)audioMuteEventCode
{
    self = [super initWithNibName:nil bundle:nil];
    if (!self) {
        return nil;
    }

    _windowId = windowId;
    self.layoutAttribute = NSLayoutAttributeRight;

    NSView* controls = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 222, 24)];
    _viewOnlyButton = [NSButton buttonWithTitle:@"View only" target:self action:@selector(toggle:)];
    _viewOnlyButton.frame = NSMakeRect(0, 1, 100, 22);
    _viewOnlyButton.tag = viewOnlyEventCode;
    _viewOnlyButton.toolTip = @"Toggle input to the host (Control + Option + Shift + W)";
    [controls addSubview:_viewOnlyButton];

    _audioButton = [NSButton buttonWithTitle:@"Audio on" target:self action:@selector(toggle:)];
    _audioButton.frame = NSMakeRect(106, 1, 108, 22);
    _audioButton.tag = audioMuteEventCode;
    _audioButton.toolTip = @"Toggle stream audio on this Mac (Control + Option + Shift + A)";
    [controls addSubview:_audioButton];

    for (NSButton* button in @[_viewOnlyButton, _audioButton]) {
        button.bezelStyle = NSBezelStyleAccessoryBarAction;
        button.autoresizingMask = NSViewMinYMargin | NSViewMaxYMargin;
    }

    self.view = controls;
    [controls release];
    return self;
}

- (void)updateViewOnly:(bool)viewOnly audioMuted:(bool)audioMuted
{
    _viewOnlyButton.title = viewOnly ? @"View only" : @"Control on";
    _audioButton.title = audioMuted ? @"Audio muted" : @"Audio on";
}

- (void)toggle:(NSButton*)sender
{
    // Run capture and playback changes in the streaming event loop.
    SDL_Event event = {};
    event.type = SDL_USEREVENT;
    event.user.windowID = _windowId;
    event.user.code = (Sint32)sender.tag;
    SDL_PushEvent(&event);
}
@end

namespace MacStreamControls {

static NSWindow* cocoaWindow;
static MoonlightStreamTitlebarController* titlebarControls;

void show(SDL_Window* streamWindow, int viewOnlyEventCode, int audioMuteEventCode)
{
    SDL_SysWMinfo info;
    SDL_VERSION(&info.version);
    if (!SDL_GetWindowWMInfo(streamWindow, &info) || info.subsystem != SDL_SYSWM_COCOA) {
        SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION, "Unable to attach Moonlight stream title bar controls");
        return;
    }

    cocoaWindow = [info.info.cocoa.window retain];
    titlebarControls = [[MoonlightStreamTitlebarController alloc]
        initWithWindowId:SDL_GetWindowID(streamWindow)
        viewOnlyEventCode:viewOnlyEventCode
        audioMuteEventCode:audioMuteEventCode];
    [cocoaWindow addTitlebarAccessoryViewController:titlebarControls];
}

void update(bool viewOnly, bool audioMuted)
{
    [titlebarControls updateViewOnly:viewOnly audioMuted:audioMuted];
}

void hide()
{
    NSUInteger index = [cocoaWindow.titlebarAccessoryViewControllers indexOfObjectIdenticalTo:titlebarControls];
    if (cocoaWindow && index != NSNotFound) {
        [cocoaWindow removeTitlebarAccessoryViewControllerAtIndex:index];
    }

    [titlebarControls release];
    titlebarControls = nil;
    [cocoaWindow release];
    cocoaWindow = nil;
}

}
