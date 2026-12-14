#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <substrate.h>

// Compatibility candidate based on the original SpotCC hook behavior.
// Private SpringBoard APIs can change between iOS releases; runtime checks
// prevent calls when the expected class or selectors are unavailable.

typedef BOOL (*SpotCCGestureIMP)(id, SEL, UIGestureRecognizer *);
static SpotCCGestureIMP origGestureShouldBegin = NULL;

static void SpotCCPresentControlCenter(void) {
    Class ccClass = NSClassFromString(@"SBControlCenterController");
    if (!ccClass) return;

    SEL sharedSel = NSSelectorFromString(@"sharedInstance");
    SEL presentSel = NSSelectorFromString(@"presentAnimated:");
    if (![ccClass respondsToSelector:sharedSel]) return;

    id controller = ((id (*)(id, SEL))objc_msgSend)(ccClass, sharedSel);
    if (!controller || ![controller respondsToSelector:presentSel]) return;

    ((void (*)(id, SEL, BOOL))objc_msgSend)(controller, presentSel, YES);
}

static BOOL SpotCCGestureShouldBegin(id self, SEL cmd, UIGestureRecognizer *gesture) {
    BOOL shouldBegin = origGestureShouldBegin
        ? origGestureShouldBegin(self, cmd, gesture)
        : NO;

    if (shouldBegin) {
        SpotCCPresentControlCenter();
        return NO; // Consume the gesture instead of opening Spotlight.
    }
    return shouldBegin;
}

%ctor {
    @autoreleasepool {
        Class searchClass = NSClassFromString(@"SBSearchScrollView");
        SEL selector = NSSelectorFromString(@"gestureRecognizerShouldBegin:");
        if (searchClass && class_getInstanceMethod(searchClass, selector)) {
            MSHookMessageEx(searchClass, selector,
                            (IMP)SpotCCGestureShouldBegin,
                            (IMP *)&origGestureShouldBegin);
        }
    }
}
