import AppKit
import LogoLightShared
import ServiceManagement
import SwiftUI

@main
struct LogoLightApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 520, height: 530)
        }
        .windowResizability(.contentSize)
    }
}

private struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var modelIdentifier = MacModel.identifier
    @State private var isLogoOn: Bool?
    @State private var isWorking = false
    @State private var authorizationNeeded = false
    @State private var pendingEnabled: Bool?
    @State private var notice: Notice?

    private var isSupported: Bool {
        MacModel.logoLightModels.contains(modelIdentifier)
    }

    private var helper: SMAppService {
        SMAppService.daemon(plistName: LogoLightServiceConfiguration.launchDaemonPlistName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            header
            deviceCard
            controls
            authorizationNote
            Spacer(minLength: 0)
            footer
        }
        .padding(28)
        .background(Color(nsColor: .windowBackgroundColor))
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: isLogoOn)
        .onAppear(perform: refreshState)
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                refreshState()
            }
        }
    }

    private var header: some View {
        HStack(spacing: 13) {
            Image(systemName: "apple.logo")
                .font(.system(size: 31, weight: .regular))
                .foregroundStyle(.primary)
                .frame(width: 48, height: 48)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 3) {
                Text("Logo Light")
                    .font(.system(size: 23, weight: .semibold, design: .rounded))
                Text("MacBook Pro 背面 logo 灯控制")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var deviceCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(isLogoOn == true ? Color.orange.opacity(0.18) : Color.secondary.opacity(0.12))
                    .frame(width: 58, height: 58)
                    .shadow(color: isLogoOn == true ? .orange.opacity(0.24) : .clear, radius: 12)
                Image(systemName: isLogoOn == true ? "lightbulb.max.fill" : "lightbulb.slash")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(isLogoOn == true ? Color.orange : Color.secondary)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(deviceStatusTitle)
                    .font(.system(size: 16, weight: .semibold))
                Text("机型标识：\(modelIdentifier)")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(.secondary)
                if !isSupported {
                    Text("仅 PROLED XDR 款支持：Mac17,11 / 13 / 10 / 12")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        }
    }

    private var deviceStatusTitle: String {
        guard isSupported else { return "此 Mac 不支持 logo 灯" }
        if let isLogoOn {
            return isLogoOn ? "logo 灯已开启" : "logo 灯已关闭"
        }
        return authorizationNeeded ? "等待后台助手授权" : "灯光状态待确认"
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("灯光控制")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                controlButton(enabled: true, isActive: isLogoOn == true)
                controlButton(enabled: false, isActive: isLogoOn == false)
            }

            HStack(alignment: .top, spacing: 8) {
                if isWorking {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: notice?.isError == true ? "exclamationmark.circle.fill" : "info.circle.fill")
                        .foregroundStyle(notice?.isError == true ? Color.red : Color.secondary)
                }
                Text(notice?.message ?? "首次操作时需要允许后台助手；完成后切换灯光不再重复验证。")
                    .font(.system(size: 12))
                    .foregroundStyle(notice?.isError == true ? Color.red : Color.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 30, alignment: .topLeading)
            .padding(.top, 2)
        }
    }

    private func controlButton(enabled: Bool, isActive: Bool) -> some View {
        Button {
            setLogoLight(enabled: enabled)
        } label: {
            Label(enabled ? "开灯" : "关灯", systemImage: enabled ? "sun.max.fill" : "moon.fill")
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(LogoControlButtonStyle(isActive: isActive))
        .disabled(!isSupported || isWorking)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private var authorizationNote: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "lock.shield.fill")
                .foregroundStyle(.secondary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 8) {
                Text("后台助手只负责读写 Apple 官方的 logo 灯设置，不会执行任意命令。授权后，这项系统级设置仍会影响这台 Mac 的所有用户。")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if authorizationNeeded {
                    Button("打开系统设置以允许助手") {
                        SMAppService.openSystemSettingsLoginItems()
                    }
                    .buttonStyle(.link)
                    .font(.system(size: 12, weight: .medium))
                }
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
    }

    private var footer: some View {
        HStack {
            Text("Logo 灯亮度仍由 macOS 根据屏幕亮度和环境光自动调节。")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
            Spacer()
        }
    }

    private func setLogoLight(enabled: Bool) {
        guard isSupported, !isWorking else { return }

        let service = helper
        if service.status == .requiresApproval {
            pendingEnabled = enabled
            authorizationNeeded = true
            notice = Notice(message: "请在系统设置允许 Logo Light 后台助手；回到 app 后会继续此次操作。", isError: false)
            SMAppService.openSystemSettingsLoginItems()
            return
        }

        if service.status != .enabled {
            do {
                try service.register()
            } catch {
                notice = Notice(message: "无法启用后台助手：\(error.localizedDescription)", isError: true)
                return
            }

            if service.status != .enabled {
                pendingEnabled = enabled
                authorizationNeeded = true
                notice = Notice(message: "请在系统设置允许 Logo Light 后台助手；回到 app 后会继续此次操作。", isError: false)
                SMAppService.openSystemSettingsLoginItems()
                return
            }
        }

        Task {
            await applyLogoLight(enabled: enabled)
        }
    }

    private func refreshState() {
        guard isSupported else { return }
        let service = helper
        authorizationNeeded = service.status == .requiresApproval
        guard service.status == .enabled else { return }

        Task {
            do {
                let actualState = try await LogoLightXPCClient().readLogoLightEnabled()
                isLogoOn = actualState
                authorizationNeeded = false
                if let pendingEnabled {
                    self.pendingEnabled = nil
                    await applyLogoLight(enabled: pendingEnabled)
                }
            } catch {
                notice = Notice(message: "无法读取当前灯光状态：\(error.localizedDescription)", isError: true)
            }
        }
    }

    private func applyLogoLight(enabled: Bool) async {
        isWorking = true
        notice = nil
        do {
            let client = LogoLightXPCClient()
            try await client.setLogoLightEnabled(enabled)
            isLogoOn = try await client.readLogoLightEnabled()
            notice = Notice(message: enabled ? "logo 灯已开启。" : "logo 灯已关闭。", isError: false)
        } catch {
            notice = Notice(message: "操作失败：\(error.localizedDescription)", isError: true)
        }
        isWorking = false
    }
}

private struct LogoControlButtonStyle: ButtonStyle {
    let isActive: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(isActive ? Color.white : Color.primary)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(isActive ? Color.orange.gradient : Color.primary.opacity(0.055).gradient)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(isActive ? Color.orange.opacity(0.7) : Color.primary.opacity(0.07), lineWidth: 1)
            }
            .shadow(color: isActive ? Color.orange.opacity(0.26) : .clear, radius: 12, y: 5)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.24, dampingFraction: 0.72), value: isActive)
    }
}

private enum MacModel {
    // Apple lists these identifiers for the 14-inch and 16-inch PROLED XDR models.
    static let logoLightModels: Set<String> = ["Mac17,10", "Mac17,11", "Mac17,12", "Mac17,13"]

    static let identifier: String = {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/sysctl")
        process.arguments = ["-n", "hw.model"]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            process.waitUntilExit()
            let value = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return value.isEmpty ? "未知" : value
        } catch {
            return "未知"
        }
    }()
}

private struct Notice {
    let message: String
    let isError: Bool
}
