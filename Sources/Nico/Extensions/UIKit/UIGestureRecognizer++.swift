import UIKit

// MARK: - 事件回调处理
extension UIGestureRecognizer {
    /// 关联属性键
    private enum NCKeys {
        static var recognized: UInt8 = 0
        static var stateChanged: UInt8 = 0
    }

    /// 手势识别成功时触发的闭包
    var nc_recognizedBlock: NCAction1<UIGestureRecognizer>? {
        get { return self.nc_GetAO(forKey: &NCKeys.recognized) }
        set { self.nc_SetAO(newValue, forKey: &NCKeys.recognized) }
    }

    /// 手势状态变化时触发的闭包
    var nc_stateChangedBlock: NCAction1<UIGestureRecognizer.State>? {
        get { return self.nc_GetAO(forKey: &NCKeys.stateChanged) }
        set { self.nc_SetAO(newValue, forKey: &NCKeys.stateChanged) }
    }

    /// 处理手势状态变化
    @objc func stateChangeHandler() {
        // 状态回调
        self.nc_stateChangedBlock?(state)

        if state == .recognized {
            // 手势识别回调
            self.nc_recognizedBlock?(self)
        }
    }
}

// MARK: - 属性
public extension UIGestureRecognizer {
    /// 视图是否启用了用户交互
    /// - Returns: 是否满足条件
    var nc_canRecognizeGesture: Bool {
        self.view?.isUserInteractionEnabled == true
    }

    /// 获取手势在所属视图中的触摸位置
    /// - Returns: 坐标点
    var nc_locationInView: CGPoint {
        guard let view = self.view else { return .zero }
        return self.location(in: view)
    }
}
