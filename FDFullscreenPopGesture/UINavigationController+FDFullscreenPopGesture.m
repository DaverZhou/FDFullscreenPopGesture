// The MIT License (MIT)
//
// Copyright (c) 2015-2016 forkingdog ( https://github.com/forkingdog )
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

#import "UINavigationController+FDFullscreenPopGesture.h"
#import <objc/runtime.h>

static void FDSwizzleInstanceMethod(Class cls, SEL original, SEL replacement)
{
    Method originalMethod = class_getInstanceMethod(cls, original);
    Method replacementMethod = class_getInstanceMethod(cls, replacement);
    if (class_addMethod(cls, original, method_getImplementation(replacementMethod),
                        method_getTypeEncoding(replacementMethod))) {
        class_replaceMethod(cls, replacement, method_getImplementation(originalMethod),
                            method_getTypeEncoding(originalMethod));
    } else {
        method_exchangeImplementations(originalMethod, replacementMethod);
    }
}

@interface UINavigationController (FDFullscreenPopGesturePrivate)

- (void)fd_installFullscreenPopGestureIfNeeded;

@end

@interface _FDFullscreenPopGestureRecognizerDelegate : NSObject <UIGestureRecognizerDelegate>

@property (nonatomic, weak) UINavigationController *navigationController;

@end

@implementation _FDFullscreenPopGestureRecognizerDelegate

- (BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer
{
    UINavigationController *navigationController = self.navigationController;
    UIViewController *topViewController = navigationController.topViewController;
    if (navigationController.viewControllers.count < 2 || topViewController.fd_interactivePopDisabled ||
        navigationController.transitionCoordinator) {
        return NO;
    }

    UIView *hostView = gestureRecognizer.view;
    BOOL rightToLeft = hostView.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    CGPoint translation = [gestureRecognizer translationInView:hostView];
    CGFloat forwardTranslation = rightToLeft ? -translation.x : translation.x;
    if (forwardTranslation <= fabs(translation.y)) {
        return NO;
    }

    CGFloat limit = topViewController.fd_interactivePopMaxAllowedInitialDistanceToLeftEdge;
    if (limit > 0) {
        CGFloat initialX = [gestureRecognizer locationInView:hostView].x - translation.x;
        CGRect bounds = hostView.bounds;
        CGFloat distance = rightToLeft ? CGRectGetMaxX(bounds) - initialX : initialX - CGRectGetMinX(bounds);
        return distance <= limit;
    }
    return YES;
}

@end

@implementation UIViewController (FDFullscreenPopGesturePrivate)

+ (void)load
{
    FDSwizzleInstanceMethod(self, @selector(viewWillAppear:), @selector(fd_viewWillAppear:));
}

- (void)fd_viewWillAppear:(BOOL)animated
{
    [self fd_viewWillAppear:animated];

    UINavigationController *navigationController = self.navigationController;
    if (navigationController.topViewController != self) {
        return;
    }

    [navigationController fd_installFullscreenPopGestureIfNeeded];
    if (!navigationController.fd_viewControllerBasedNavigationBarAppearanceEnabled) {
        return;
    }

    [navigationController setNavigationBarHidden:self.fd_prefersNavigationBarHidden animated:animated];

    id<UIViewControllerTransitionCoordinator> coordinator = navigationController.transitionCoordinator;
    if (coordinator.initiallyInteractive && [coordinator viewControllerForKey:UITransitionContextToViewControllerKey] == self) {
        __weak UINavigationController *weakNavigationController = navigationController;
        [coordinator animateAlongsideTransition:nil completion:^(id<UIViewControllerTransitionCoordinatorContext> context) {
            UINavigationController *navigationController = weakNavigationController;
            UIViewController *topViewController = navigationController.topViewController;
            if (topViewController && navigationController.fd_viewControllerBasedNavigationBarAppearanceEnabled) {
                [navigationController setNavigationBarHidden:topViewController.fd_prefersNavigationBarHidden animated:NO];
            }
        }];
    }
}

@end

static id FDNavigationTransitionTarget(UIGestureRecognizer *edgeGesture, SEL action)
{
    @try {
        // UIKit does not expose the legacy edge gesture's transition target.
        NSArray *targets = [edgeGesture valueForKey:@"targets"];
        if ([targets isKindOfClass:NSArray.class]) {
            for (id targetEntry in targets) {
                id target = [targetEntry valueForKey:@"target"];
                if ([target respondsToSelector:action]) {
                    return target;
                }
            }
        }
    } @catch (NSException *exception) {
        if (![exception.name isEqualToString:NSUndefinedKeyException]) {
            @throw;
        }
    }
    return nil;
}

@implementation UINavigationController (FDFullscreenPopGesture)

+ (void)load
{
    FDSwizzleInstanceMethod(self, @selector(pushViewController:animated:), @selector(fd_pushViewController:animated:));
    FDSwizzleInstanceMethod(self, @selector(setViewControllers:animated:), @selector(fd_setViewControllers:animated:));
}

- (void)fd_pushViewController:(UIViewController *)viewController animated:(BOOL)animated
{
    if (![self.viewControllers containsObject:viewController]) {
        [self fd_pushViewController:viewController animated:animated];
        [self fd_installFullscreenPopGestureIfNeeded];
    }
}

- (void)fd_setViewControllers:(NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated
{
    [self fd_setViewControllers:viewControllers animated:animated];
    [self fd_installFullscreenPopGestureIfNeeded];
}

- (void)fd_installFullscreenPopGestureIfNeeded
{
    if (!self.isViewLoaded || self.viewControllers.count < 2) {
        return;
    }

    UIGestureRecognizer *edgeGesture = self.interactivePopGestureRecognizer;
    UIView *hostView = edgeGesture.view;
    if (!hostView) {
        return;
    }

    UIPanGestureRecognizer *panGesture = self.fd_fullscreenPopGestureRecognizer;
    BOOL installed = [objc_getAssociatedObject(panGesture, _cmd) boolValue];
    if (!installed || panGesture.view != hostView) {
        SEL action = NSSelectorFromString(@"handleNavigationTransition:");
        id target = FDNavigationTransitionTarget(edgeGesture, action);
        if (!target) {
            return;
        }

        [panGesture removeTarget:nil action:action];
        [panGesture addTarget:target action:action];
        if (!installed) {
            panGesture.delegate = self.fd_popGestureRecognizerDelegate;
            objc_setAssociatedObject(panGesture, _cmd, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        if (panGesture.view != hostView) {
            [hostView addGestureRecognizer:panGesture];
        }
    }

    edgeGesture.enabled = NO;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 260000
    if (@available(iOS 26.0, *)) {
        self.interactiveContentPopGestureRecognizer.enabled = NO;
    }
#endif
}

- (_FDFullscreenPopGestureRecognizerDelegate *)fd_popGestureRecognizerDelegate
{
    _FDFullscreenPopGestureRecognizerDelegate *delegate = objc_getAssociatedObject(self, _cmd);
    
    if (!delegate) {
        delegate = [[_FDFullscreenPopGestureRecognizerDelegate alloc] init];
        delegate.navigationController = self;
        
        objc_setAssociatedObject(self, _cmd, delegate, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return delegate;
}

- (UIPanGestureRecognizer *)fd_fullscreenPopGestureRecognizer
{
    UIPanGestureRecognizer *panGestureRecognizer = objc_getAssociatedObject(self, _cmd);
    
    if (!panGestureRecognizer) {
        panGestureRecognizer = [[UIPanGestureRecognizer alloc] init];
        panGestureRecognizer.maximumNumberOfTouches = 1;
        
        objc_setAssociatedObject(self, _cmd, panGestureRecognizer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return panGestureRecognizer;
}

- (BOOL)fd_viewControllerBasedNavigationBarAppearanceEnabled
{
    NSNumber *enabled = objc_getAssociatedObject(self, _cmd);
    return enabled ? enabled.boolValue : YES;
}

- (void)setFd_viewControllerBasedNavigationBarAppearanceEnabled:(BOOL)enabled
{
    SEL key = @selector(fd_viewControllerBasedNavigationBarAppearanceEnabled);
    objc_setAssociatedObject(self, key, @(enabled), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end

@implementation UIViewController (FDFullscreenPopGesture)

- (BOOL)fd_interactivePopDisabled
{
    return [objc_getAssociatedObject(self, _cmd) boolValue];
}

- (void)setFd_interactivePopDisabled:(BOOL)disabled
{
    objc_setAssociatedObject(self, @selector(fd_interactivePopDisabled), @(disabled), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (BOOL)fd_prefersNavigationBarHidden
{
    return [objc_getAssociatedObject(self, _cmd) boolValue];
}

- (void)setFd_prefersNavigationBarHidden:(BOOL)hidden
{
    objc_setAssociatedObject(self, @selector(fd_prefersNavigationBarHidden), @(hidden), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}


- (CGFloat)fd_interactivePopMaxAllowedInitialDistanceToLeftEdge
{
#if CGFLOAT_IS_DOUBLE
    return [objc_getAssociatedObject(self, _cmd) doubleValue];
#else
    return [objc_getAssociatedObject(self, _cmd) floatValue];
#endif
}

- (void)setFd_interactivePopMaxAllowedInitialDistanceToLeftEdge:(CGFloat)distance
{
    SEL key = @selector(fd_interactivePopMaxAllowedInitialDistanceToLeftEdge);
    objc_setAssociatedObject(self, key, @(MAX(0, distance)), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
