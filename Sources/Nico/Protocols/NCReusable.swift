import UIKit

public protocol NCReusable: AnyObject {}
public extension NCReusable {
    /// 复用标识
    /// - Returns: 处理后的字符串
    static var nc_identifier: String {
        let clsName = NCHelper.shared.className(Self.self)
        return "\(clsName)_identifier"
    }
}

extension UICollectionReusableView: NCReusable {}
extension UITableViewCell: NCReusable {}
extension UITableViewHeaderFooterView: NCReusable {}
