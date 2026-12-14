import Foundation
import LogoLightShared

struct LogoLightXPCClient {
    func setLogoLightEnabled(_ enabled: Bool) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let connection = makeConnection()
            connection.resume()
            let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                connection.invalidate()
                continuation.resume(throwing: error)
            } as? LogoLightPrivilegedProtocol

            guard let proxy else {
                connection.invalidate()
                continuation.resume(throwing: xpcError("后台助手接口不可用。"))
                return
            }

            proxy.setLogoLightEnabled(enabled) { error in
                connection.invalidate()
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }

    func readLogoLightEnabled() async throws -> Bool {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Bool, Error>) in
            let connection = makeConnection()
            connection.resume()
            let proxy = connection.remoteObjectProxyWithErrorHandler { error in
                connection.invalidate()
                continuation.resume(throwing: error)
            } as? LogoLightPrivilegedProtocol

            guard let proxy else {
                connection.invalidate()
                continuation.resume(throwing: xpcError("后台助手接口不可用。"))
                return
            }

            proxy.readLogoLightEnabled { enabled, error in
                connection.invalidate()
                if let error {
                    continuation.resume(throwing: error)
                } else if let enabled {
                    continuation.resume(returning: enabled.boolValue)
                } else {
                    continuation.resume(throwing: xpcError("后台助手没有返回灯光状态。"))
                }
            }
        }
    }

    private func makeConnection() -> NSXPCConnection {
        let connection = NSXPCConnection(
            machServiceName: LogoLightServiceConfiguration.machServiceName,
            options: []
        )
        connection.remoteObjectInterface = NSXPCInterface(with: LogoLightPrivilegedProtocol.self)
        return connection
    }

    private func xpcError(_ message: String) -> NSError {
        NSError(
            domain: "local.codex.LogoLight.XPC",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }
}
