import UIKit

// MARK: - 主题可响应协议
/// 主题皮肤可响应协议。实现方在收到 ``NCSkinManager`` 广播时更新自身样式。
public protocol NCSkinable: AnyObject {
    /// 更新主题样式
    func updateSkin()
}

// MARK: - 提供对全局皮肤管理器的快捷访问
@MainActor
public extension NCSkinable where Self: UITraitEnvironment {
    /// 全局皮肤管理器实例,用于注册/移除观察者或触发刷新
    var skinManager: NCSkinManager {
        NCSkinManager.shared
    }
}
