import Foundation

/// UI language. Kept deliberately tiny — the app ships its own strings instead
/// of relying on .lproj bundles, so it works with the plain `swiftc` build.
enum AppLanguage: String, CaseIterable, Identifiable {
    case zh
    case en
    var id: String { rawValue }

    /// Follow the system language on first launch, defaulting to English.
    static var systemDefault: AppLanguage {
        (Locale.current.language.languageCode?.identifier == "zh") ? .zh : .en
    }
}

/// All user-facing strings, resolved for the current language.
struct L10n {
    let lang: AppLanguage
    init(_ lang: AppLanguage) { self.lang = lang }

    private func t(_ zh: String, _ en: String) -> String { lang == .zh ? zh : en }

    var minutesPlaceholder: String { t("分钟", "minutes") }
    var set: String { t("设定", "Set") }
    var start: String { t("开始", "Start") }
    var pause: String { t("暂停", "Pause") }
    var timeUp: String { t("时间到", "Time's up") }

    var modeWhole: String { t("整盘", "Full") }
    var modeClock: String { t("时钟", "Clock") }

    func helper(_ mode: DiscMode) -> String {
        switch mode {
        case .proportional: return t("任何时长都占满整盘，体感最强", "Any duration fills the whole disc")
        case .absolute60:   return t("像真实表盘一样按 60 分钟比例显示", "Shows time on a real 60-minute scale")
        }
    }

    var soundDefault: String { t("系统默认", "System default") }
    var soundCustom: String { t("自定义铃声…", "Custom sound…") }

    // Footer tooltips
    var tipPanel: String { t("显示 / 隐藏悬浮窗", "Show / hide floating panel") }
    var tipBackground: String { t("悬浮窗黑 / 白背景", "Panel black / white background") }
    func tipDigits(always: Bool) -> String {
        always ? t("数字：常显（点按改为临时显示）", "Digits: always on (tap for peek mode)")
               : t("数字：点按临时显示（点按改为常显）", "Digits: tap to peek (tap for always-on)")
    }
    var tipSound: String { t("提醒铃声", "Alert sound") }
    var tipLanguage: String { t("切换界面语言", "Switch language") }
    var tipQuit: String { t("退出", "Quit") }
}
