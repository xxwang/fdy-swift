import Combine
import UIKit

// MARK: - UIView 手势发布者
public extension UIView {
    /// 已添加手势的缓存键（避免重复添加同一手势）
    private nonisolated(unsafe) static var nc_gestureCacheKey: UInt8 = 0

    private var nc_gestureCache: [String: UIGestureRecognizer] {
        get {
            let cache: [String: UIGestureRecognizer] = nc_GetAO(forKey: &Self.nc_gestureCacheKey) ?? [:]
            return cache
        }
        set { nc_SetAO(newValue, forKey: &Self.nc_gestureCacheKey) }
    }

    /// 获取或创建并缓存手势识别器（同一 key 复用，不重复添加）
    private func nc_cachedGesture<G: UIGestureRecognizer>(key: String, make: () -> G) -> G {
        if let existing = nc_gestureCache[key] as? G {
            return existing
        }
        let recognizer = make()
        addGestureRecognizer(recognizer)
        var cache = nc_gestureCache
        cache[key] = recognizer
        nc_gestureCache = cache
        return recognizer
    }

    /// 将手势识别器包装为 `NCControlEvent`（订阅取消时移除 target）
    ///
    /// - Note: 同一识别器上多个订阅者各挂一个 `ClosureTarget`，一次手势会向所有订阅者各投递一次。
    private func nc_event<G: UIGestureRecognizer>(_ recognizer: G) -> NCControlEvent<G> {
        let publisher = SubscribePublisher<G> { [recognizer] (subscriber: AnySubscriber<G, Never>) in
            let subscription = NCControlEventSubscription { target in
                recognizer.removeTarget(target, action: #selector(ClosureTarget.invoke))
            }
            subscription.deliver = { [weak recognizer] in
                guard let recognizer else { return .none }
                return subscriber.receive(recognizer)
            }
            subscriber.receive(subscription: subscription)
            guard !subscription.cancelled else { return }
            recognizer.addTarget(subscription.target, action: #selector(ClosureTarget.invoke))
        }.eraseToAnyPublisher()
        return NCControlEvent(publisher)
    }

    // MARK: 具体手势

    /// 点击手势，`numberOfTaps` 取 1 即单击；不同次数各自缓存一个识别器，互不干扰
    /// - Parameter numberOfTaps: 点击次数,默认为 `1`
    /// - Returns: 控件事件发布者
    func nc_tapGesturePublisher(numberOfTaps: Int = 1) -> NCControlEvent<UITapGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "tap-\(numberOfTaps)") {
            let recognizer = UITapGestureRecognizer()
            recognizer.numberOfTapsRequired = numberOfTaps
            return recognizer
        })
    }

    /// 轻扫手势（可指定方向，不同方向各自缓存）
    /// - Parameter direction: 手势方向,默认为 `.right`
    /// - Returns: 控件事件发布者
    func nc_swipeGesturePublisher(_ direction: UISwipeGestureRecognizer.Direction = .right) -> NCControlEvent<UISwipeGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "swipe-\(direction.rawValue)") {
            let recognizer = UISwipeGestureRecognizer()
            recognizer.direction = direction
            return recognizer
        })
    }

    /// 长按手势
    /// - Returns: 控件事件发布者
    var nc_longPressGesturePublisher: NCControlEvent<UILongPressGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "longPress") { UILongPressGestureRecognizer() })
    }

    /// 拖动手势
    /// - Returns: 控件事件发布者
    var nc_panGesturePublisher: NCControlEvent<UIPanGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "pan") { UIPanGestureRecognizer() })
    }

    /// 捏合手势
    /// - Returns: 控件事件发布者
    var nc_pinchGesturePublisher: NCControlEvent<UIPinchGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "pinch") { UIPinchGestureRecognizer() })
    }

    /// 旋转手势
    /// - Returns: 控件事件发布者
    var nc_rotationGesturePublisher: NCControlEvent<UIRotationGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "rotation") { UIRotationGestureRecognizer() })
    }

    /// 屏幕边缘拖动手势
    /// - Returns: 控件事件发布者
    var nc_screenEdgePanGesturePublisher: NCControlEvent<UIScreenEdgePanGestureRecognizer> {
        isUserInteractionEnabled = true
        return nc_event(nc_cachedGesture(key: "screenEdgePan") { UIScreenEdgePanGestureRecognizer() })
    }
}
