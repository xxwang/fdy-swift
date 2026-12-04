import StoreKit
import UIKit

// MARK: - 常用方法
public extension UIApplication {
    /// 清除应用图标角标数字
    func nc_clearBadgeNumber() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
}

// MARK: - 应用详情
public extension UIApplication {
    /// 使用内嵌 `StoreKit` 视图显示应用详情
    /// - Parameters:
    ///   - appId: 应用的`ID`
    ///   - viewController: 来源控制器;不传时降级取 `keyWindow` 的根控制器,仍取不到则静默返回
    func nc_showStoreProduct(
        for appId: String,
        from viewController: UIViewController? = nil
    ) {
        guard !appId.isEmpty else { return }
        let target = viewController ?? UIWindow.nc_keyWindow?.rootViewController
        guard let vc = target else { return }

        // 使用内嵌 StoreKit视图(适合审核规避)
        let storeVC = SKStoreProductViewController()
        storeVC.loadProduct(withParameters: [SKStoreProductParameterITunesItemIdentifier: appId]) { success, _ in
            if !success {
                DispatchQueue.main.async {
                    storeVC.dismiss(animated: true)
                }
            }
        }
        vc.present(storeVC, animated: true)
    }

    /// 在应用商店(`App Store`)中打开应用的(`App详情页`)
    /// - Parameter appId: 应用标识
    /// - appId: 应用的`ID`
    func nc_openInAppStore(with appId: String) {
        if let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appId)?mt=8") {
            self.open(url)
        }
    }

    /// 如果有`AppStore`应用, 会在`AppStore`应用中打开, 如果没有会在`浏览器`中打开应用的(`App详情页`)
    /// - Parameter appId: 应用标识
    /// - appId: 应用的`ID`
    func nc_openInBrowser(with appId: String) {
        let urlString = "https://itunes.apple.com/cn/app/id\(appId)?mt=8"
        guard let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) else { return }
        self.open(url)
    }
}

// MARK: - 应用评价
public extension UIApplication {
    /// 在应用内打开应用的`App Store评价`弹窗(一年最多3次)
    @MainActor func nc_requestAppReview() {
        if let windowScene = UIWindow.nc_keyWindow?.windowScene {
            AppStore.requestReview(in: windowScene)
        }
    }

    /// 在网页(`浏览器`)中打开应用的`App Store评价`页面
    /// - Parameter appId: 应用在商店中的ID
    func nc_openReviewPage(with appId: String) {
        let urlString = "https://itunes.apple.com/cn/app/id\(appId)?action=write-review"
        guard let url = URL(string: urlString),
              UIApplication.shared.canOpenURL(url)
        else {
            return
        }
        self.open(url)
    }
}

// MARK: - URL 与系统跳转
public extension UIApplication {
    /// 打开`URL`
    /// - Parameters:
    ///   - url: 要打开的 URL
    ///   - completion: 打开结果回调
    func nc_open(_ url: URL, completion: NCAction1<Bool>? = nil) {
        guard self.canOpenURL(url) else {
            completion?(false)
            return
        }
        self.open(url, options: [:]) { success in
            DispatchQueue.main.async {
                completion?(success)
            }
        }
    }

    /// 拨打指定电话号码
    /// - Parameters:
    ///   - phoneNumber: 电话号码(纯数字,不含空格或符号)
    ///   - completion: 拨号结果回调
    func nc_call(to phoneNumber: String, completion: NCAction1<Bool>? = nil) {
        let cleanNumber = phoneNumber.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
        guard !cleanNumber.isEmpty else {
            completion?(false)
            return
        }

        guard let telURL = URL(string: "tel://\(cleanNumber)") else {
            // `cleanNumber` 上游已过滤为纯数字,`tel://<digits>` 恒可构造;此处仅为理论兜底
            preconditionFailure("无法构造电话 URL: tel://\(cleanNumber)")
        }
        self.nc_open(telURL, completion: completion)
    }

    /// 打开系统设置中的本 `App` 页面
    func nc_openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        self.open(url)
    }

    /// 打开通知设置页面
    func nc_openNotificationSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            self.open(url)
            return
        }
        self.nc_openSettings()
    }
}

// MARK: - 应用版本管理
public extension UIApplication {
    /// 解析版本字符串为结构化数据
    struct NCAppVersion: Equatable {
        let versionString: String
        let major: Int
        let minor: Int
        let patch: Int

        let isValid: Bool

        init(_ versionString: String) {
            self.versionString = versionString
            // 按 1…3 段解析,不足补 0:"1.0" → 1.0.0,"1" → 1.0.0
            let comps = versionString.nc_split(bySeparator: ".")
            let numbers = (0 ..< 3).map { index in
                index < comps.count ? comps[index].nc_toInt() : 0
            }
            self.major = numbers[0]
            self.minor = numbers[1]
            self.patch = numbers[2]
            // 主版本号非空即视为可解析
            self.isValid = !comps.isEmpty && !comps[0].isEmpty
        }

        /// 比较是否比另一个版本更新
        func isGreaterThan(_ other: NCAppVersion) -> Bool {
            if major != other.major {
                return major > other.major
            }
            if minor != other.minor {
                return minor > other.minor
            }
            return patch > other.patch
        }
    }

    /// 当前 App 的结构化版本信息
    /// - Returns: 版本信息
    var nc_currentAppVersion: NCAppVersion {
        return NCAppVersion(Bundle.nc_appVersion)
    }

    /// 是否为首次安装或升级到新版本(只读,不会写回 UserDefaults)
    /// - Returns: 是否满足条件
    /// - Note: 本属性只做判断,不产生任何副作用。处理完新版本引导逻辑后,请调用 `recordCurrentVersion()` 记录当前版本。
    var nc_isNewVersion: Bool {
        let current = Bundle.nc_appVersion
        let saved = UserDefaults.standard.string(forKey: "Nico.AppVersion") ?? ""
        return NCAppVersion(current).isGreaterThan(NCAppVersion(saved))
    }

    /// 将当前 App 版本记录到 UserDefaults(通常在处理完新版本引导后调用)
    func nc_recordCurrentVersion() {
        UserDefaults.standard.set(Bundle.nc_appVersion, forKey: "Nico.AppVersion")
    }

    /// 比较当前版本是否低于指定版本
    /// - Parameter targetVersion: 目标版本
    /// - Returns: `true` 表示当前版本 < 参数版本(即有更新)
    func nc_isVersionBelow(_ targetVersion: String) -> Bool {
        let current = self.nc_currentAppVersion
        let target = NCAppVersion(targetVersion)
        return current.isGreaterThan(target) == false && current != target
    }
}
