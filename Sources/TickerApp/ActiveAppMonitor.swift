import AppKit
import Foundation

final class ActiveAppMonitor {
    var onActiveAppChanged: ((String?, String?) -> Void)?

    private var observer: NSObjectProtocol?

    deinit {
        stop()
    }

    func start() {
        stop()

        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else {
                return
            }

            self?.onActiveAppChanged?(app.bundleIdentifier, app.localizedName)
        }

        let front = NSWorkspace.shared.frontmostApplication
        onActiveAppChanged?(front?.bundleIdentifier, front?.localizedName)
    }

    func stop() {
        if let observer {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }
        observer = nil
    }
}
