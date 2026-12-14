import Foundation

public enum LogoLightServiceConfiguration {
    public static let machServiceName = "local.codex.LogoLight.Helper"
    public static let launchDaemonPlistName = "local.codex.LogoLight.Helper.plist"
    public static let preferenceDomain = "com.apple.CoreBrightness"
    public static let preferenceKey = "LEBacklightMode"
}

@objc public protocol LogoLightPrivilegedProtocol: NSObjectProtocol {
    func setLogoLightEnabled(_ enabled: Bool, withReply reply: @escaping (NSError?) -> Void)
    func readLogoLightEnabled(withReply reply: @escaping (NSNumber?, NSError?) -> Void)
}
