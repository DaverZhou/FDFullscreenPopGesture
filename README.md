# FDFullscreenPopGesture

为 UIKit 的 `UINavigationController` 提供全屏交互式侧滑返回，支持 **iOS 15.0+**，可在 Swift 和 Objective-C 项目中使用。将库链接到 App target 后，符合条件的导航栈会自动启用手势。

![全屏侧滑返回演示](Snapshots/snapshot0.gif)

## 安装

### Swift Package Manager

在 Xcode 中选择 **File → Add Package Dependencies**，使用 [DaverZhou/FDFullscreenPopGesture](https://github.com/DaverZhou/FDFullscreenPopGesture.git)。将依赖规则选为 **Branch → master**，然后把 **FDFullscreenPopGesture** 产品加入 App target。使用本地 checkout 时，可以选 **Add Local** 并指定仓库根目录。

如果需要在代码中配置手势或导航栏，先导入模块。

Swift

```swift
import FDFullscreenPopGesture
```

Objective-C

```objc
@import FDFullscreenPopGesture;
```

### CocoaPods

在 Podfile 中指定此 fork 的仓库和分支。

```ruby
pod 'FDFullscreenPopGesture',
    :git => 'https://github.com/DaverZhou/FDFullscreenPopGesture.git',
    :branch => 'master'
```

本地开发时也可以使用 `:path => '../FDFullscreenPopGesture'`。手动集成时，将 [库源码目录](FDFullscreenPopGesture/) 中的 `.h` 和 `.m` 文件加入 App target。

## 全屏返回

手势从布局的起始方向向结束方向滑动，横向位移需要大于纵向位移。根页面和导航转场进行期间不会触发库的全屏返回手势。起滑距离按手指最初的触点计算，在从左到右的布局中从左边缘量起，在 RTL 布局中从右边缘量起。

| 配置 | 作用 |
| --- | --- |
| `navigationController.fd_fullscreenPopGestureRecognizer.enabled = false` | 关闭该导航控制器的全屏返回手势。 |
| `viewController.fd_interactivePopDisabled = true` | 关闭当前页面的全屏返回手势。 |
| `viewController.fd_interactivePopMaxAllowedInitialDistanceToLeftEdge = 80` | 仅允许从距离起始边缘 80 pt 以内起滑。默认值 `0` 表示不限距离。 |

全屏手势通过 UIKit 的私有转场处理器驱动返回动画。如果无法安装，库会保留 UIKit 原有手势，是否允许返回由 UIKit 决定。

## 导航栏显隐

导航控制器默认按栈顶页面的 `fd_prefersNavigationBarHidden` 设置管理导航栏，默认显示。要隐藏某个页面的导航栏，在页面显示前设置该属性，例如在 `viewDidLoad()` 中设置。

```swift
fd_prefersNavigationBarHidden = true
```

交互返回完成或取消后，库会按最终栈顶页面的配置恢复导航栏显隐。如果 App 自己控制导航栏，可以在显示导航控制器之前关闭库的托管。

```swift
navigationController.fd_viewControllerBasedNavigationBarAppearanceEnabled = false
```

## 横向滚动与 Demo

横向分页可以先让滚动视图处理手势，直到内容到达起始边界，再把下一次返回方向的滑动交给全屏返回。示例通过公开的 `fd_fullscreenPopGestureRecognizer` 识别返回手势，计算边界时考虑 `adjustedContentInset` 和 RTL 布局。 [FDDemoScrollView.m](FDFullscreenPopGestureDemo/FDFullscreenPopGestureDemo/FDDemoScrollView.m)

打开 Demo 工程并运行，可以体验带导航栏的页面、隐藏导航栏的页面和横向滚动页面。 [FDFullscreenPopGestureDemo.xcodeproj](FDFullscreenPopGestureDemo/FDFullscreenPopGestureDemo.xcodeproj)

## 来源与许可

本仓库基于 [forkingdog/FDFullscreenPopGesture](https://github.com/forkingdog/FDFullscreenPopGesture)。原始实现思路来自 [@J_雨](https://www.jianshu.com/p/d39f7d22db6c)。项目采用 [MIT 许可证](LICENSE)。
