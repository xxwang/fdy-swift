import UIKit

// MARK: - 皮肤管理器实现
@MainActor
public final class NCSkinManager {
    /// 存储皮肤观察者的弱引用集合(自动清理已释放对象)
    private let observers = NSHashTable<AnyObject>.weakObjects()

    /// 全局共享实例
    public static let shared = NCSkinManager()

    /// 私有初始化,确保单例
    private init() {}
}

// MARK: - 观察者管理
public extension NCSkinManager {
    /// 注册一个皮肤观察者
    /// - Parameter observer: 观察者
    func register(observer: NCSkinable) {
        observers.add(observer)
    }

    /// 移除一个皮肤观察者
    /// - Parameter observer: 观察者
    func remove(observer: NCSkinable) {
        observers.remove(observer)
    }

    /// 刷新所有已注册观察者的皮肤样式
    func updateSkin() {
        let active = observers.allObjects.compactMap { $0 as? NCSkinable }
        active.forEach { $0.updateSkin() }
    }
}
