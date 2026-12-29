//
//  FDDemoScrollView.m
//  FDFullscreenPopGestureDemo
//
//  Created by afantree on 2016/10/13.
//  Copyright © 2016年 forkingdog. All rights reserved.
//

#import "FDDemoScrollView.h"
#import "UINavigationController+FDFullscreenPopGesture.h"

@implementation FDDemoScrollView

- (BOOL)fd_isPopGesture:(UIGestureRecognizer *)gestureRecognizer
{
    for (UIResponder *responder = self.nextResponder; responder; responder = responder.nextResponder) {
        if ([responder isKindOfClass:UIViewController.class]) {
            UINavigationController *navigationController = ((UIViewController *)responder).navigationController;
            if (navigationController) {
                return gestureRecognizer == navigationController.fd_fullscreenPopGestureRecognizer;
            }
        }
    }
    return NO;
}

- (BOOL)fd_isAtLeadingScrollBoundary
{
    UIEdgeInsets insets = self.adjustedContentInset;
    CGFloat minOffset = -insets.left;
    CGFloat maxOffset = MAX(minOffset, self.contentSize.width - CGRectGetWidth(self.bounds) + insets.right);
    BOOL rightToLeft = self.effectiveUserInterfaceLayoutDirection == UIUserInterfaceLayoutDirectionRightToLeft;
    CGFloat pixel = 1.0 / MAX(self.traitCollection.displayScale, 1.0);
    return rightToLeft ? self.contentOffset.x >= maxOffset - pixel : self.contentOffset.x <= minOffset + pixel;
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
    shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return gestureRecognizer == self.panGestureRecognizer && [self fd_isPopGesture:otherGestureRecognizer] &&
        [self fd_isAtLeadingScrollBoundary];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer
    shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return gestureRecognizer == self.panGestureRecognizer && [self fd_isPopGesture:otherGestureRecognizer] &&
        ![self fd_isAtLeadingScrollBoundary];
}

@end
