import AppKit
import SwiftUI

@main
struct LogoLightApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 520, height: 500)
        }
        .windowResizability(.contentSize)
    }
}

private struct ContentView: View {
    @State private var modelIdentifier = MacModel.identifier
    @State private var isWorking = false
    @State private var notice: Notice?

    private var isSupported: Bool {
        MacModel.logoLightModels.contains(modelIdentifier)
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
                    .fill(isSupported ? Color.orange.opacity(0.14) : Color.secondary.opacity(0.12))
                    .frame(width: 58, height: 58)
                Image(systemName: isSupported ? "lightbulb.max.fill" : "lightbulb.slash")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(isSupported ? .orange : .secondary)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(isSupported ? "已识别支持机型" : "此 Mac 不支持 logo 灯")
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

    private var controls: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("灯光控制")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button {
                    setLogoLight(enabled: true)
                } label: {
                    Label("开灯", systemImage: "sun.max.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(!isSupported || isWorking)

                Button {
                    setLogoLight(enabled: false)
                } label: {
                    Label("关灯", systemImage: "moon.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                }
                .buttonStyle(.bordered)
                .disabled(!isSupported || isWorking)
            }

            HStack(alignment: .top, spacing: 8) {
                if isWorking {
                    ProgressView().controlSize(.small)
                } else {
                    Image(systemName: notice?.isError == true ? "exclamationmark.circle.fill" : "info.circle.fill")
                        .foregroundStyle(notice?.isError == true ? .red : .secondary)
                }
                Text(notice?.message ?? "点击按钮后，macOS 会请求管理员授权并立即应用设置。")
                    .font(.system(size: 12))
                    .foregroundStyle(notice?.isError == true ? .red : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: 30, alignment: .topLeading)
            .padding(.top, 2)
        }
    }

    private var authorizationNote: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "person.2.fill")
                .foregroundStyle(.secondary)
                .frame(width: 18)
            Text("这是系统级设置，会影响这台 Mac 上的所有用户。开灯会恢复 macOS 默认行为，关灯会保持熄灭。")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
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
        isWorking = true
        notice = nil

        let script = enabled ? ShellCommand.enable : ShellCommand.disable
        DispatchQueue.global(qos: .userInitiated).async {
            let result = runPrivileged(script: script)
            DispatchQueue.main.async {
                isWorking = false
                notice = result.isSuccess
                    ? Notice(message: enabled ? "已开启 logo 灯；Mac 唤醒时会按系统策略点亮。" : "已关闭 logo 灯。", isError: false)
                    : Notice(message: result.message, isError: true)
            }
        }
    }

    private func runPrivileged(script: String) -> CommandResult {
        let process = Process()
        let errors = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        process.arguments = ["-e", script]
        process.standardError = errors

        do {
            try process.run()
            process.waitUntilExit()
            let errorText = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            guard process.terminationStatus == 0 else {
                let wasCancelled = errorText.localizedCaseInsensitiveContains("cancel")
                return CommandResult(
                    isSuccess: false,
                    message: wasCancelled ? "已取消管理员授权，没有修改设置。" : "操作失败：\(errorText.isEmpty ? "请稍后重试。" : errorText)"
                )
            }
            return CommandResult(isSuccess: true, message: "")
        } catch {
            return CommandResult(isSuccess: false, message: "无法启动系统授权：\(error.localizedDescription)")
        }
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

private enum ShellCommand {
    // Apple documents these defaults commands for MacBook Pro with PROLED XDR Display.
    // The AppleScript privilege prompt runs the fixed command as an administrator.
    static let disable = #"do shell script "/usr/bin/defaults write com.apple.CoreBrightness LEBacklightMode -int 0" with administrator privileges"#
    static let enable = #"do shell script "if /usr/bin/defaults read com.apple.CoreBrightness LEBacklightMode >/dev/null 2>&1; then /usr/bin/defaults delete com.apple.CoreBrightness LEBacklightMode; fi" with administrator privileges"#
}

private struct Notice {
    let message: String
    let isError: Bool
}

private struct CommandResult {
    let isSuccess: Bool
    let message: String
}
