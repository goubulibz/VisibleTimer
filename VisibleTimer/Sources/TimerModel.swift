import SwiftUI
import Combine
#if os(macOS)
import AppKit
import UniformTypeIdentifiers
#elseif os(iOS)
import AudioToolbox
#elseif os(watchOS)
import WatchKit
#endif

enum DiscMode: String, CaseIterable, Identifiable {
    case proportional   // B: 满盘 = 本次时长
    case absolute60     // A: 满盘 = 60 分钟绝对刻度
    var id: String { rawValue }
    var label: String { self == .proportional ? "A · 默认全占满圆环" : "B · 60 分钟刻度" }
    var helper: String {
        switch self {
        case .proportional:
            return "任何时长都占满整盘，体感最强"
        case .absolute60:
            return "像真实表盘一样按 60 分钟比例显示"
        }
    }
}

@MainActor
final class TimerModel: ObservableObject {
    /// 全局共享实例：UI 与 Siri App Intents 必须引用同一个计时器，
    /// 否则语音启动后界面上的表盘不会跟着动。
    static let shared = TimerModel()

    private let autoHideDelay: TimeInterval = 1.45

    @Published var total: TimeInterval = 25 * 60
    @Published var remaining: TimeInterval = 25 * 60
    @Published var running = false
    @Published var mode: DiscMode = .proportional
    @Published var showDigits = true

    /// UI language. Cross-platform so shared views can localize; persisted, and
    /// defaults to the system language on first launch.
    @Published var language: AppLanguage = .systemDefault {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "language") }
    }
    var strings: L10n { L10n(language) }

    /// 数字显示模式：true = 永远显示；false（默认）= 点按临时显示、运行时自动隐藏。
    @Published var alwaysShowDigits = false {
        didSet {
            #if os(macOS)
            UserDefaults.standard.set(alwaysShowDigits, forKey: "alwaysShowDigits")
            #endif
            if alwaysShowDigits {
                revealDigits()
            } else if running {
                scheduleHideDigits(after: autoHideDelay)
            }
        }
    }

    #if os(macOS)
    /// macOS system sounds shipped in /System/Library/Sounds — no download needed.
    static let systemSoundNames = ["Basso", "Blow", "Bottle", "Frog", "Funk", "Glass",
                                   "Hero", "Morse", "Ping", "Pop", "Purr", "Sosumi",
                                   "Submarine", "Tink"]

    /// Floating-panel background: false = black (OLED), true = white.
    @Published var panelLight = false {
        didSet { UserDefaults.standard.set(panelLight, forKey: "panelLight") }
    }

    /// Completion sound. Empty string = the system alert beep.
    @Published var alertSoundName = "Glass" {
        didSet { UserDefaults.standard.set(alertSoundName, forKey: "alertSoundName") }
    }

    init() {
        let defaults = UserDefaults.standard
        panelLight = defaults.bool(forKey: "panelLight")
        alertSoundName = defaults.object(forKey: "alertSoundName") as? String ?? "Glass"
        alwaysShowDigits = defaults.bool(forKey: "alwaysShowDigits")
        if let raw = defaults.string(forKey: "language"), let lang = AppLanguage(rawValue: raw) {
            language = lang
        }
    }

    /// Play the currently selected sound once (used for previewing in the menu).
    func previewAlertSound() { playAlertPulse() }

    /// Let the user pick any audio file (aiff / wav / caf / mp3 / m4a …) as the alert.
    func chooseCustomSound() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.audio]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            alertSoundName = url.path
            previewAlertSound()
        }
    }
    #endif

    private var endDate: Date?
    private var ticker: AnyCancellable?
    private var alertTask: Task<Void, Never>?
    private var hideDigitsTask: Task<Void, Never>?

    var finished: Bool { remaining <= 0 }
    var clock: String { Self.formatClock(remaining) }

    func set(minutes: Double) {
        stop()
        total = minutes * 60
        remaining = total
        revealDigits()
    }

    func toggle() { running ? pause() : start() }

    func start() {
        guard !running, remaining > 0 else { return }
        cancelAlert()
        running = true
        revealDigits()
        endDate = Date().addingTimeInterval(remaining)
        scheduleHideDigits(after: autoHideDelay)
        ticker = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }
    func pause() {
        remaining = remaining(at: Date())
        stop()
        revealDigits()
    }
    func reset() {
        stop()
        remaining = total
        revealDigits()
    }

    func toggleDigits() {
        guard !finished else {
            revealDigits()
            return
        }
        guard !alwaysShowDigits else {
            revealDigits()
            return
        }

        if running {
            if showDigits {
                hideDigitsNow()
            } else {
                revealDigits()
                scheduleHideDigits(after: autoHideDelay)
            }
        } else {
            showDigits.toggle()
        }
    }

    func remaining(at date: Date) -> TimeInterval {
        guard running, let endDate else { return remaining }
        return max(0, endDate.timeIntervalSince(date))
    }

    func fraction(at date: Date) -> CGFloat {
        let currentRemaining = remaining(at: date)
        switch mode {
        case .proportional:
            return total > 0 ? CGFloat(currentRemaining / total) : 0
        case .absolute60:
            guard currentRemaining > 0 else { return 0 }
            // Each whole hour becomes an outer ring; the disc shows the "current"
            // hour. Exact multiples of 60 min resolve to a full disc (fraction 1).
            let hours = currentRemaining / 3600
            let frac = hours - ceil(hours) + 1
            return CGFloat(min(1, max(0, frac)))
        }
    }

    /// Clock mode only: number of whole-hour rings for the *total* duration.
    /// Fixed for the session so the disc layout doesn't jump as time passes.
    var maxOuterRings: Int {
        guard mode == .absolute60 else { return 0 }
        return max(0, Int(ceil(total / 3600)) - 1)
    }

    /// Clock mode only: whole-hour rings still remaining at `date`.
    /// e.g. 70 min → 1 ring; when the inner 10-min disc empties it wraps to a full
    /// 60-min disc and the ring is consumed.
    func outerRings(at date: Date) -> Int {
        guard mode == .absolute60 else { return 0 }
        let rem = remaining(at: date)
        guard rem > 0 else { return 0 }
        return max(0, Int(ceil(rem / 3600)) - 1)
    }

    func isUrgent(at date: Date) -> Bool {
        total > 0 && remaining(at: date) / total < 0.15
    }

    func displayClock(at date: Date) -> String {
        Self.formatClock(remaining(at: date))
    }

    private func stop() {
        running = false
        endDate = nil
        ticker?.cancel()
        ticker = nil
        cancelHideDigits()
        cancelAlert()
    }

    private func tick() {
        let currentRemaining = remaining(at: Date())
        remaining = currentRemaining
        if currentRemaining <= 0 {
            remaining = 0
            stop()
            revealDigits()
            playCompletionAlert()
        }
    }

    private func playCompletionAlert() {
        cancelAlert()
        let pulses = alertPulseCount
        alertTask = Task { @MainActor in
            for index in 0..<pulses {
                guard !Task.isCancelled else { return }
                playAlertPulse()
                if index < pulses - 1 {
                    try? await Task.sleep(for: .milliseconds(220))
                }
            }
        }
    }

    /// System beeps/sounds pulse 3× for emphasis; a user-picked audio file plays
    /// once so longer clips don't overlap into an echo.
    private var alertPulseCount: Int {
        #if os(macOS)
        return alertSoundName.hasPrefix("/") ? 1 : 3
        #else
        return 3
        #endif
    }

    private func cancelAlert() {
        alertTask?.cancel()
        alertTask = nil
    }

    private func playAlertPulse() {
        #if os(macOS)
        if alertSoundName.isEmpty {
            NSSound.beep()
        } else if alertSoundName.hasPrefix("/") {
            if let sound = NSSound(contentsOfFile: alertSoundName, byReference: true) {
                sound.stop()
                sound.play()
            } else {
                NSSound.beep()
            }
        } else if let sound = NSSound(named: NSSound.Name(alertSoundName)) {
            sound.stop()
            sound.play()
        } else {
            NSSound.beep()
        }
        #elseif os(iOS)
        AudioServicesPlaySystemSound(1005)
        #elseif os(watchOS)
        WKInterfaceDevice.current().play(.notification)
        #endif
    }

    private func revealDigits() {
        cancelHideDigits()
        showDigits = true
    }

    private func hideDigitsNow() {
        cancelHideDigits()
        showDigits = false
    }

    private func scheduleHideDigits(after delay: TimeInterval) {
        cancelHideDigits()
        guard !alwaysShowDigits else { return }
        hideDigitsTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled, running else { return }
            showDigits = false
            hideDigitsTask = nil
        }
    }

    private func cancelHideDigits() {
        hideDigitsTask?.cancel()
        hideDigitsTask = nil
    }

    private static func formatClock(_ seconds: TimeInterval) -> String {
        let total = Int(ceil(max(0, seconds)))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}
