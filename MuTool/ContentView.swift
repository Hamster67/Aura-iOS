import SwiftUI
import UIKit
import Darwin

struct ContentView: View {
    private enum Phase: Int {
        case idle = 0
        case kaslr = 1
        case exploit = 2
        case find = 3
        case remote = 4
        case done = 5
        case failed = 6
        case remote2 = 7
        case remote3 = 8

        var isBusy: Bool {
            switch self {
            case .kaslr, .exploit, .find, .remote, .remote2, .remote3:
                return true
            default:
                return false
            }
        }
    }

    @AppStorage("animEnabled") private var enabled = true
    @AppStorage("animOpenSpeed") private var openSpeed = 0.70
    @AppStorage("animCloseSpeed") private var closeSpeed = 0.70
    @AppStorage("animSyncHome") private var syncHome = true
    @AppStorage("doubleTapLock") private var doubleTapLock = false
    @AppStorage("statusBarSeconds") private var statusBarSeconds = false
    @State private var phase: Phase = .idle
    @State private var autoRunsRemaining = 0
    @State private var supported = MuToolIsSupportedDevice()
    @State private var showLog = false

    private let ember = Color(red: 0.95, green: 0.35, blue: 0.34)
    private let sand = Color(red: 0.96, green: 0.72, blue: 0.47)
    private let jade = Color(red: 0.36, green: 0.86, blue: 0.65)
    private let ink = Color(red: 0.055, green: 0.055, blue: 0.075)

    private var heroImage: UIImage? {
        UIImage(named: "RevealerPhoto")
    }

    private var machineIdentifier: String {
        SysctlText.string("hw.machine")
    }

    private var osVersion: String {
        SysctlText.string("kern.osproductversion", fallback: UIDevice.current.systemVersion)
    }

    private var osBuild: String {
        SysctlText.string("kern.osversion")
    }

    private var deviceDisplayName: String {
        let name = UIDevice.current.name
        if name.isEmpty || name == "iPhone" || name == "iPad" {
            let host = SysctlText.string("kern.hostname")
            if !host.isEmpty && host != "localhost" { return host }
        }
        return name
    }

    private var marketingName: String {
        switch machineIdentifier {
        case "iPhone18,2": return "iPhone 17 Pro Max"
        case "iPhone18,1": return "iPhone 17 Pro"
        case "iPhone19,2": return "iPhone 18 Pro"
        case "iPhone19,4": return "iPhone Duo"
        case "iPhone12,1": return "iPhone 11"
        case "iPhone12,3": return "iPhone 11 Pro"
        case "iPhone12,8": return "iPhone SE (2nd generation)"
        case "iPad16,1": return "iPad mini (A17 Pro)"
        default: return machineIdentifier
        }
    }

    private var hwxSubtype: UInt32 {
        MuToolCurrentHWXSubtype()
    }

    private var hardwarePlatform: String {
        switch machineIdentifier {
        case "iPhone18,1", "iPhone18,2": return "Apple A19 Pro"
        case "iPhone19,2", "iPhone19,4": return "Apple A20 Pro"
        case "iPhone12,1", "iPhone12,3", "iPhone12,8": return "Apple A13 Bionic"
        case "iPad16,1": return "Apple A17 Pro"
        default: return "Apple Silicon"
        }
    }

    private var aneFamily: String {
        switch hwxSubtype {
        case 10, 11: return "H18 ANE"
        case 7: return "H16 ANE"
        case 3: return "H12 ANE"
        default: return "ANE"
        }
    }

    private var hasWork: Bool {
        enabled || doubleTapLock || statusBarSeconds
    }

    private var isRunning: Bool {
        phase.isBusy
    }

    private var statusTitle: String {
        if !supported { return "不支援此裝置或版本" }
        switch phase {
        case .idle: return "待命 · 尚未開始"
        case .kaslr: return "洩漏核心堆疊，還原 KASLR…"
        case .exploit: return "準備 ANE 核心讀寫原語…"
        case .find: return "RemoteCall · 尋找 SpringBoard…"
        case .remote: return "RemoteCall · 套用設定 (1/3)"
        case .remote2: return "RemoteCall · 套用設定 (2/3)"
        case .remote3: return "RemoteCall · 完成設定 (3/3)"
        case .done: return "設定已套用"
        case .failed: return "操作失敗 · 請重試"
        }
    }

    private var statusColor: Color {
        if !supported { return ember }
        switch phase {
        case .idle: return sand
        case .done: return jade
        case .failed: return ember
        default: return ember
        }
    }

    private var statusSymbol: String {
        if phase == .done { return "checkmark" }
        if phase == .failed || !supported { return "exclamationmark" }
        return "circle.fill"
    }

    private var primaryTitle: String {
        if !supported { return "不支援此裝置" }
        if phase.isBusy { return statusTitle }
        switch phase {
        case .done: return "再次套用設定"
        case .failed: return "再試一次"
        default: return hasWork ? "套用設定" : "請開啟至少一個功能"
        }
    }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        header
                        statusBanner
                        deviceSection
                        animationSection
                        lockSection
                        secondsSection
                        featureSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 14)
                }
                actionSection
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                    .background(bottomBarBackground)
            }
        }
        .preferredColorScheme(.dark)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear(perform: handleLaunchArguments)
        .sheet(isPresented: $showLog) {
            LogView()
        }
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.045, green: 0.043, blue: 0.06),
                    Color(red: 0.10, green: 0.055, blue: 0.065),
                    Color(red: 0.055, green: 0.05, blue: 0.075)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle()
                .fill(ember.opacity(0.22))
                .frame(width: 340, height: 340)
                .blur(radius: 100)
                .offset(x: 170, y: -300)
            Circle()
                .fill(sand.opacity(0.14))
                .frame(width: 300, height: 300)
                .blur(radius: 110)
                .offset(x: -170, y: 330)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var header: some View {
        HStack(spacing: 16) {
            Group {
                if let image = heroImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    ZStack {
                        ink
                        Image(systemName: "drop.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(sand)
                    }
                }
            }
            .frame(width: 76, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 23, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 23, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.38), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.55), radius: 18, x: 0, y: 10)

            VStack(alignment: .leading, spacing: 5) {
                Text("MuTool")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("SpringBoard · 動畫速度與雙擊鎖屏")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.56))
            }
            Spacer(minLength: 0)
        }
    }

    private var statusBanner: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.20))
                    .frame(width: 26, height: 26)
                if phase.isBusy {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(statusColor)
                } else {
                    Image(systemName: statusSymbol)
                        .font(.system(size: phase == .idle && supported ? 7 : 11, weight: .bold))
                        .foregroundStyle(statusColor)
                }
            }
            Text(statusTitle)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Spacer(minLength: 4)
            if phase.isBusy {
                ProgressView()
                    .progressViewStyle(.linear)
                    .tint(ember)
                    .frame(width: 34)
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .fill(statusColor.opacity(0.105))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(statusColor.opacity(0.30), lineWidth: 1)
        )
    }

    private var deviceSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionLabel("目前裝置")
            VStack(spacing: 0) {
                infoRow(
                    icon: "iphone",
                    tint: sand,
                    title: "裝置型號",
                    value: marketingName,
                    detail: "\(machineIdentifier) · 本機名稱 \(deviceDisplayName)"
                )
                cardDivider
                infoRow(
                    icon: "number",
                    tint: ember,
                    title: "系統版本",
                    value: "iOS \(osVersion)",
                    detail: "Build \(osBuild) · \(supported ? "受影響版本" : "尚未支援")"
                )
                cardDivider
                infoRow(
                    icon: "cpu",
                    tint: jade,
                    title: "硬體平台",
                    value: hardwarePlatform,
                    detail: "\(aneFamily) · HWX subtype \(hwxSubtype)"
                )
            }
            .padding(.vertical, 4)
            .background(cardBackground)
        }
    }

    private var animationSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionLabel("APP 動畫速度")
            VStack(spacing: 0) {
                Toggle(isOn: $enabled) {
                    settingLabel(
                        icon: "speedometer",
                        tint: ember,
                        title: "啟用動畫速度調整",
                        detail: "調整 SpringBoard 的 31 個動畫 response key path"
                    )
                }
                .tint(jade)
                .disabled(phase.isBusy)
                .padding(.vertical, 11)

                settingsDivider
                speedSlider(title: "開啟動畫速度", value: $openSpeed)
                settingsDivider
                speedSlider(title: "關閉動畫速度", value: $closeSpeed)
                settingsDivider

                Toggle(isOn: $syncHome) {
                    settingLabel(
                        icon: "rectangle.on.rectangle",
                        tint: sand,
                        title: "同步主畫面與桌布",
                        detail: "一起調整主畫面縮放、透明度與桌布縮放"
                    )
                }
                .tint(jade)
                .disabled(phase.isBusy || !enabled)
                .opacity(enabled ? 1 : 0.55)
                .padding(.vertical, 11)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 3)
            .background(cardBackground)

            Text("1.00x 為原廠速度；較小較慢、較大較快。關閉「啟用動畫速度調整」時只會套用桌面雙擊鎖屏。")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.44))
                .lineSpacing(2)
                .padding(.horizontal, 4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var lockSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionLabel("桌面雙擊鎖屏")
            Toggle(isOn: $doubleTapLock) {
                settingLabel(
                    icon: "hand.tap.fill",
                    tint: jade,
                    title: "啟用桌面空白區雙擊鎖屏",
                    detail: "在空白桌布或圖示之間快速點兩下即可鎖屏"
                )
            }
            .tint(jade)
            .disabled(phase.isBusy)
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .background(cardBackground)

            Text("只會在桌面空白區生效；圖示與 Widget 保留原本點擊。此 tweak 會維持到 SpringBoard respring 或重新開機。")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.44))
                .lineSpacing(2)
                .padding(.horizontal, 4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var secondsSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionLabel("狀態欄秒數")
            Toggle(isOn: $statusBarSeconds) {
                settingLabel(
                    icon: "clock.fill",
                    tint: sand,
                    title: "在狀態欄顯示秒數",
                    detail: "使用 SpringBoard 原生時間格式，每秒更新一次"
                )
            }
            .tint(jade)
            .disabled(phase.isBusy)
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .background(cardBackground)

            Text("會把狀態欄時鐘改成「時:分:秒」，套用後在所有 App 上方全局生效，直到 SpringBoard respring 或重新開機。")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.44))
                .lineSpacing(2)
                .padding(.horizontal, 4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var featureSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            sectionLabel("套用內容")
            featureCard(
                index: "01",
                color: ember,
                title: "App 開啟／關閉動畫速度",
                subtitle: "SBFluidSwitcherAnimationSettings · 31 response keys",
                tag: "動畫",
                description: "調整 SpringBoard 的開啟與關閉動畫 response 值，讓縮放與淡入淡出更慢或更快。可選擇是否同步主畫面螢幕與桌布；套用後不需 respring。"
            )
            featureCard(
                index: "02",
                color: sand,
                title: "桌面空白區雙擊鎖屏",
                subtitle: "IconListView catcher · _simulateLockButtonPress",
                tag: "鎖屏",
                description: "在每個桌面圖示列表底層安裝透明 catcher 與雙擊 recognizer，呼叫 SpringBoard 的 _simulateLockButtonPress。圖示與 Widget 不受影響。"
            )
            featureCard(
                index: "03",
                color: jade,
                title: "狀態欄顯示秒數",
                subtitle: "SBStatusBarStateAggregator · _timeItemDateFormatter",
                tag: "全域",
                description: "把 SpringBoard 原生狀態欄時間格式改成含秒數，並安裝每秒呼叫 _updateTimeItems 的計時器；所有 App 上方都會看到秒數。"
            )
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.38))
                Text("三個功能可以獨立開關；同時開啟時會共用同一次 RemoteCall session，不會重複建立 kernel 通道。")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.44))
                    .lineSpacing(2)
            }
            .padding(.horizontal, 4)
            .padding(.top, 1)
        }
    }

    private var actionSection: some View {
        VStack(spacing: 12) {
            Button(action: runAnimationSpeed) {
                HStack(spacing: 9) {
                    if phase.isBusy {
                        ProgressView()
                            .tint(.black.opacity(0.75))
                    }
                    Text(primaryTitle)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .foregroundStyle(phase == .done ? Color.white : Color.black.opacity(0.88))
                .background(primaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))
                .shadow(
                    color: (phase == .done ? jade : ember).opacity(phase.isBusy ? 0.12 : 0.30),
                    radius: 16,
                    x: 0,
                    y: 8
                )
            }
            .buttonStyle(.plain)
            .disabled(phase.isBusy || !supported || !hasWork)
            .opacity((supported && hasWork) || phase.isBusy ? 1 : 0.55)

            Button {
                showLog = true
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 16, weight: .bold))
                    Text("查看 MuTool Log")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .foregroundStyle(jade)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(jade.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(jade.opacity(0.38), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            Text("所有已開啟的設定會在同一個 RemoteCall session 內套用，套用後不需 respring。完成後可再次套用；若操作失敗，請重新開機後再試。")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.36))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, 10)
                .padding(.top, 2)
        }
        .padding(.top, 2)
    }

    private var primaryBackground: some View {
        Group {
            if phase == .done {
                LinearGradient(
                    colors: [jade.opacity(0.9), Color(red: 0.25, green: 0.72, blue: 0.62)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                LinearGradient(
                    colors: [sand, ember],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 23, style: .continuous)
            .fill(Color.white.opacity(0.052))
            .overlay(
                RoundedRectangle(cornerRadius: 23, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.16), .white.opacity(0.035)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }

    private var bottomBarBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.065, green: 0.052, blue: 0.07).opacity(0.0),
                Color(red: 0.065, green: 0.052, blue: 0.07).opacity(0.97),
                Color(red: 0.060, green: 0.050, blue: 0.070)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private var cardDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.075))
            .frame(height: 1)
            .padding(.leading, 64)
    }

    private var settingsDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.075))
            .frame(height: 1)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .tracking(1.6)
            .foregroundStyle(.white.opacity(0.46))
            .padding(.leading, 4)
    }

    private func infoRow(icon: String, tint: Color, title: String, value: String, detail: String) -> some View {
        HStack(alignment: .center, spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(tint.opacity(0.14))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .tracking(0.4)
                    .foregroundStyle(.white.opacity(0.45))
                Text(value)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.94))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .truncationMode(.middle)
                Text(detail)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.46))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 11)
    }

    private func settingLabel(icon: String, tint: Color, title: String, detail: String) -> some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(tint.opacity(0.14))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(tint)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.94))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(detail)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.white.opacity(0.46))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func speedSlider(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.90))
                Spacer()
                Text(String(format: "%.2fx", value.wrappedValue))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(sand)
            }
            Slider(value: value, in: 0.25...2.0, step: 0.05)
                .tint(sand)
                .disabled(phase.isBusy || !enabled)
        }
        .padding(.vertical, 11)
        .opacity(enabled ? 1 : 0.55)
    }

    private func featureCard(index: String, color: Color, title: String, subtitle: String, tag: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 13) {
            Text(index)
                .font(.system(size: 13, weight: .heavy, design: .monospaced))
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(color.opacity(0.14))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(color.opacity(0.30), lineWidth: 1)
                )
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 2)
                    Text(tag)
                        .font(.system(size: 10, weight: .heavy, design: .rounded))
                        .tracking(0.5)
                        .foregroundStyle(color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(color.opacity(0.14)))
                }
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.50))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(description)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(.white.opacity(0.70))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(15)
        .background(cardBackground)
    }

    private func handleLaunchArguments() {
        supported = MuToolIsSupportedDevice()
        applyArgumentOverrides()
        if CommandLine.arguments.contains("--auto-run") {
            // Give the first frame a moment to render before starting.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                runAnimationSpeed()
            }
        }
    }

    private func applyArgumentOverrides() {
        let arguments = CommandLine.arguments
        func value(after prefix: String) -> String? {
            for argument in arguments where argument.hasPrefix(prefix) {
                return String(argument.dropFirst(prefix.count))
            }
            return nil
        }
        if let text = value(after: "--anim-enabled=") {
            enabled = (text as NSString).boolValue
        }
        if let text = value(after: "--anim-open="), let parsed = Double(text) {
            openSpeed = min(max(parsed, 0.15), 3.0)
        }
        if let text = value(after: "--anim-close="), let parsed = Double(text) {
            closeSpeed = min(max(parsed, 0.15), 3.0)
        }
        if let text = value(after: "--anim-sync=") {
            syncHome = (text as NSString).boolValue
        }
        if let text = value(after: "--double-tap-lock=") {
            doubleTapLock = (text as NSString).boolValue
        }
        if let text = value(after: "--status-bar-seconds=") {
            statusBarSeconds = (text as NSString).boolValue
        }
        if let text = value(after: "--anim-runs="), let parsed = Int(text), parsed > 0 {
            autoRunsRemaining = parsed - 1
        }
    }

    private func finishPhase(_ newPhase: MuToolPhase) {
        guard let mapped = Phase(rawValue: Int(newPhase.rawValue)) else { return }
        phase = mapped
        if mapped == .failed {
            UIApplication.shared.isIdleTimerDisabled = false
        } else if mapped == .done {
            UIApplication.shared.isIdleTimerDisabled = false
            if autoRunsRemaining > 0 {
                autoRunsRemaining -= 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    runAnimationSpeed()
                }
            }
        }
    }

    private func runAnimationSpeed() {
        guard !isRunning, supported, hasWork else { return }
        phase = .kaslr
        showLog = false
        UIApplication.shared.isIdleTimerDisabled = true
        MuToolApplySettings(enabled, openSpeed, closeSpeed, syncHome,
                              doubleTapLock, statusBarSeconds) { newPhase in
            DispatchQueue.main.async {
                finishPhase(newPhase)
            }
        }
    }
}

private struct LogView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var logText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.045, green: 0.043, blue: 0.06),
                        Color(red: 0.10, green: 0.055, blue: 0.065),
                        Color(red: 0.055, green: 0.05, blue: 0.075)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                Group {
                    if logText.isEmpty {
                        ContentUnavailableView(
                            "尚無 Log",
                            systemImage: "doc.text",
                            description: Text("套用設定後會在此產生 MuTool.log。")
                        )
                        .foregroundStyle(.white.opacity(0.72))
                    } else {
                        ScrollView {
                            Text(logText)
                                .font(.system(.caption, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .background(Color.white.opacity(0.052))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .padding(20)
                        }
                    }
                }
            }
            .navigationTitle("MuTool Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
            .preferredColorScheme(.dark)
        }
        .onAppear(perform: loadLog)
    }

    private func loadLog() {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("MuTool.log")
        logText = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }
}

private enum SysctlText {
    static func string(_ name: String, fallback: String = "—") -> String {
        var size: size_t = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else {
            return fallback
        }
        var buffer = [CChar](repeating: 0, count: size + 1)
        guard buffer.withUnsafeMutableBytes({ raw -> Bool in
            guard let base = raw.baseAddress else { return false }
            var length = size
            return sysctlbyname(name, base, &length, nil, 0) == 0
        }) else {
            return fallback
        }
        let value = String(cString: buffer)
        return value.isEmpty ? fallback : value
    }
}
