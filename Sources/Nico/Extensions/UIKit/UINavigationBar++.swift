import UIKit

// MARK: - 常用方法
public extension UINavigationBar {
    /// 导航条为透明
    /// - Parameter tintColor: 导航条上的按钮和文字颜色,默认为白色
    func nc_transparent(with tintColor: UIColor = .white) {
        self
            .nc
            .isTranslucent(true)
            .backgroundColor(.clear)
            .backgroundImage(UIImage())
            .barTintColor(.clear)
            .tintColor(tintColor)
            .shadowImage(UIImage())
            .titleTextAttributes([.foregroundColor: tintColor])
    }

    /// 导航条背景和文字颜色
    /// - Parameters:
    ///   - background: 背景颜色
    ///   - text: 文字颜色
    func nc_colors(background: UIColor, text: UIColor) {
        self
            .nc
            .isTranslucent(false)
            .backgroundColor(background)
            .barTintColor(background)
            .backgroundImage(UIImage())
            .tintColor(text)
            .titleTextAttributes([.foregroundColor: text])
    }
}
