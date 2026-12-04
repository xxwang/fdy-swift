import UIKit
import os.log

// MARK: - 屏幕捕获监控器
@MainActor
public final class NCScreenCaptureMonitor {
    public static let shared = NCScreenCaptureMonitor()

    private var isMonitoring = false
    private var onScreenshot: NCAction?
    private var onRecordingStart: NCAction?
    private var onRecordingStop: NCAction?

    /// 通知观察者 token。用 `nonisolated(unsafe)` 保存，使 `deinit`(nonisolated) 也能注销观察者，
    /// 避免 `start()` 后未调用 `stop()` 时观察者与闭包随单例永不释放
    private nonisolated(unsafe) var observerTokens: [NSObjectProtocol] = []

    private init() {}

    deinit {
        // deinit 不能访问 MainActor 隔离成员，只能清理上面的 nonisolated(unsafe) token
        observerTokens.forEach { NotificationCenter.default.removeObserver($0) }
    }
}

public extension NCScreenCaptureMonitor {
    /// 开始监听截屏
    func start(
        onScreenshot: NCAction?,
        onRecordingStart: NCAction?,
        onRecordingStop: NCAction?
    ) {
        guard !isMonitoring else {
            os_log("⚠️ UIScreen.startMonitoring 已在监听中,忽略重复调用")
            return
        }

        self.onScreenshot = onScreenshot
        self.onRecordingStart = onRecordingStart
        self.onRecordingStop = onRecordingStop

        // 监听截屏（回调经 queue: .main 投递，故用 assumeIsolated 进入 MainActor）
        let screenshotToken = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.onScreenshot?()
            }
        }
        observerTokens.append(screenshotToken)

        // 监听录屏
        if NCScreen.isCaptured {
            self.onRecordingStart?()
        }

        let captureToken = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                if NCScreen.isCaptured {
                    self?.onRecordingStart?()
                } else {
                    self?.onRecordingStop?()
                }
            }
        }
        observerTokens.append(captureToken)

        isMonitoring = true
    }

    func stop() {
        observerTokens.forEach { NotificationCenter.default.removeObserver($0) }
        observerTokens.removeAll()

        onScreenshot = nil
        onRecordingStart = nil
        onRecordingStop = nil
        isMonitoring = false
    }
}
