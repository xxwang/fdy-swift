import Foundation

// MARK: - 全局入口
public let ncG = NCGlobal()

// MARK: - 全局工具聚合器
public final class NCGlobal {
    /// 设备辅助信息（UI 相关成员为 ``@MainActor``）
    public var helper: NCHelper {
        NCHelper.shared
    }

    /// 权限管理
    public var perChecker: NCPermissionChecker {
        NCPermissionChecker.shared
    }

    /// 任务队列
    public var queue: NCQueue {
        NCQueue.shared
    }

    /// 屏幕信息（必须在主线程使用）
    @MainActor public var screen: NCScreen {
        NCScreen.shared
    }

    /// SF Symbol 图标
    public var symbol: NCSymbol {
        NCSymbol.shared
    }

    /// 沙盒路径
    public var path: NCPath {
        NCPath.shared
    }

    /// 触觉反馈（必须在主线程使用）
    @MainActor public var haptic: NCHaptic {
        NCHaptic.shared
    }

    /// 全局 UI 外观（App 启动时的**一次性**默认样式，走 `UIAppearance` 代理；必须在主线程使用）
    @MainActor public var appearance: NCAppearance {
        NCAppearance.shared
    }

    /// 主题皮肤管理器（**运行期**主题切换，广播给已注册的 ``NCSkinable``，必须在主线程使用）
    @MainActor public var skinManager: NCSkinManager {
        NCSkinManager.shared
    }

    /// 屏幕录制 / 截屏监听（必须在主线程使用）
    @MainActor public var screenCaptureMonitor: NCScreenCaptureMonitor {
        NCScreenCaptureMonitor.shared
    }

    /// `.plist` 文件读写
    public var plist: NCPlist {
        NCPlist.shared
    }
}
