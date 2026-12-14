import CoreFoundation
import Foundation
import LogoLightShared
import SystemConfiguration

private final class LogoLightPrivilegedService: NSObject, LogoLightPrivilegedProtocol {
    func setLogoLightEnabled(_ enabled: Bool, withReply reply: @escaping (NSError?) -> Void) {
        let domain = LogoLightServiceConfiguration.preferenceDomain as CFString
        let key = LogoLightServiceConfiguration.preferenceKey as CFString

        if enabled {
            CFPreferencesSetAppValue(key, nil, domain)
        } else {
            CFPreferencesSetAppValue(key, NSNumber(value: 0), domain)
        }

        guard CFPreferencesAppSynchronize(domain) else {
            reply(error("macOS 未能保存 logo 灯设置。"))
            return
        }
        reply(nil)
    }

    func readLogoLightEnabled(withReply reply: @escaping (NSNumber?, NSError?) -> Void) {
        let value = CFPreferencesCopyAppValue(
            LogoLightServiceConfiguration.preferenceKey as CFString,
            LogoLightServiceConfiguration.preferenceDomain as CFString
        ) as? NSNumber
        reply(NSNumber(value: value?.intValue != 0), nil)
    }

    private func error(_ message: String) -> NSError {
        NSError(
            domain: "local.codex.LogoLight.Helper",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }
}

private final class ListenerDelegate: NSObject, NSXPCListenerDelegate {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection connection: NSXPCConnection) -> Bool {
        var consoleUserID: uid_t = 0
        guard SCDynamicStoreCopyConsoleUser(nil, &consoleUserID, nil) != nil,
              connection.effectiveUserIdentifier == consoleUserID else {
            return false
        }

        connection.exportedInterface = NSXPCInterface(with: LogoLightPrivilegedProtocol.self)
        connection.exportedObject = LogoLightPrivilegedService()
        connection.resume()
        return true
    }
}

private let delegate = ListenerDelegate()
let listener = NSXPCListener(machServiceName: LogoLightServiceConfiguration.machServiceName)
listener.delegate = delegate
listener.resume()
RunLoop.current.run()
