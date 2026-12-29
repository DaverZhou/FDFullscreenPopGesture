# FDFullscreenPopGesture
A UINavigationController category that enables fullscreen swipe-to-pop on iOS 15 and later.

# Overview

![snapshot](https://raw.githubusercontent.com/forkingdog/FDFullscreenPopGesture/master/Snapshots/snapshot0.gif)

这个扩展来自 @J_雨 同学的这个很天才的思路，他的文章地址：[http://www.jianshu.com/p/d39f7d22db6c](http://www.jianshu.com/p/d39f7d22db6c)

# Usage

Link the library to your app target to enable fullscreen pop automatically on navigation controllers. You can also add the two library files directly to your target.

To disable this pop gesture of a navigation controller:  

``` objc
navigationController.fd_fullscreenPopGestureRecognizer.enabled = NO;
```

To disable this pop gesture of a view controller:  

``` objc
viewController.fd_interactivePopDisabled = YES;
```

To limit where a return swipe can start, set `fd_interactivePopMaxAllowedInitialDistanceToLeftEdge` in points. The limit is measured from the leading edge in the navigation controller's layout direction. The default value of `0` allows swipes to start anywhere.

The library leaves UIKit's gestures in place if it cannot install the fullscreen gesture. In that case UIKit controls whether its gestures can begin.

# View Controller Based Navigation Bar Appearance

The library manages navigation bar visibility during pushes and pops. It reads each view controller's `fd_prefersNavigationBarHidden` setting.

- with bar -> without bar
- without bar -> with bar
- without bar -> without bar

![snapshot with bar states](https://raw.githubusercontent.com/forkingdog/FDFullscreenPopGesture/master/Snapshots/snapshot1.gif)

To hide the navigation bar for a particular view controller:

``` objc
- (void)viewDidLoad {
    [super viewDidLoad];
    self.fd_prefersNavigationBarHidden = YES;
}
```

The default is **NO**. Set `navigationController.fd_viewControllerBasedNavigationBarAppearanceEnabled = NO` before displaying the navigation controller if your app manages the bar itself.

# View Controller With ScrollView

For horizontal paging, let the scroll view pan take priority until it reaches its leading boundary. At that boundary, let the fullscreen pop gesture take priority. The [demo scroll view](FDFullscreenPopGestureDemo/FDFullscreenPopGestureDemo/FDDemoScrollView.m) identifies the pop gesture using `fd_fullscreenPopGestureRecognizer` and accounts for adjusted content insets and right-to-left layouts.

# Installation

## Swift Package Manager

In Xcode, choose **File → Add Package Dependencies**, enter the [fork repository URL](https://github.com/DaverZhou/FDFullscreenPopGesture.git), and select a branch or tag that contains `Package.swift`. Add the `FDFullscreenPopGesture` product to your **app target**. To use a local checkout, choose **Add Local** and select the repository root.

Fullscreen pop is enabled automatically when the library is linked. To access its settings, import the module in Swift or Objective-C.

```swift
import FDFullscreenPopGesture
```

```objc
@import FDFullscreenPopGesture;
```

## CocoaPods

Use CocoaPods with a local checkout of this fork:

``` ruby
pod 'FDFullscreenPopGesture', :path => '../FDFullscreenPopGesture'
```
# Release Notes

**1.1** - View controller based navigation bar appearance and transition.  
**1.0** - Fullscreen pop gesture.  

# License  
MIT
