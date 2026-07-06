import SwiftUI
#if os(macOS)
import AppKit
#endif

struct ContentView: View {
    @ObservedObject var model: TimerModel
    var onTogglePanel: (() -> Void)? = nil

    @State private var customMinutes = "25"
    @State private var discScale: CGFloat = 1
    @State private var confirmTask: Task<Void, Never>?

    private let red = Color(red: 1.0, green: 0.27, blue: 0.23)

    var body: some View {
        VStack(spacing: 16) {
            DiscView(model: model)
                .frame(width: 236, height: 236)
                .scaleEffect(discScale)

            presetRow
            customRow
            modePicker
            controlRow

            #if os(macOS)
            Divider().overlay(Color.white.opacity(0.08))
            footer
            #endif
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 14)
        .frame(width: 300)
        .background(Color.black)
        .preferredColorScheme(.dark)
        .onAppear { customMinutes = minutesString(from: model.total) }
        .onChange(of: model.total) { _, newValue in
            customMinutes = minutesString(from: newValue)
        }
    }

    // MARK: - Sections

    private var presetRow: some View {
        HStack(spacing: 8) {
            ForEach([5, 15, 25, 45], id: \.self) { minute in
                let selected = abs(model.total - Double(minute) * 60) < 0.5
                Button("\(minute)") {
                    model.set(minutes: Double(minute))
                    triggerSettingFeedback()
                }
                .buttonStyle(PillButtonStyle(
                    background: selected ? red : Color.white.opacity(0.08),
                    foreground: .white.opacity(selected ? 1 : 0.9)
                ))
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var customRow: some View {
        HStack(spacing: 8) {
            TextField(model.strings.minutesPlaceholder, text: $customMinutes)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(Color.white.opacity(0.07))
                .clipShape(Capsule())
                .foregroundStyle(.white.opacity(0.92))
                .onSubmit(applyCustomMinutes)

            Button(model.strings.set) { applyCustomMinutes() }
                .buttonStyle(PillButtonStyle(
                    background: Color.white.opacity(0.10),
                    foreground: .white.opacity(0.95)
                ))
        }
    }

    private var modePicker: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                modeSegment(model.strings.modeWhole, mode: .proportional)
                modeSegment(model.strings.modeClock, mode: .absolute60)
            }
            .padding(4)
            .background(Color.white.opacity(0.06))
            .clipShape(Capsule())

            Text(model.strings.helper(model.mode))
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }

    private func modeSegment(_ title: String, mode: DiscMode) -> some View {
        let selected = model.mode == mode
        return Button { model.mode = mode } label: {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(selected ? .white : .white.opacity(0.62))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(selected ? red : Color.clear)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.15), value: selected)
    }

    private var controlRow: some View {
        HStack(spacing: 10) {
            Button { model.reset() } label: {
                Image(systemName: "arrow.counterclockwise")
            }
            .buttonStyle(PillButtonStyle(
                background: Color.white.opacity(0.10),
                foreground: .white.opacity(0.92)
            ))

            Button { model.toggle() } label: {
                Label(model.running ? model.strings.pause : model.strings.start,
                      systemImage: model.running ? "pause.fill" : "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PillButtonStyle(background: red, foreground: .white))
        }
    }

    #if os(macOS)
    private var footer: some View {
        HStack(spacing: 10) {
            footerIcon("macwindow.on.rectangle", help: model.strings.tipPanel) { onTogglePanel?() }
            footerIcon("circle.lefthalf.filled", help: model.strings.tipBackground) { model.panelLight.toggle() }
            footerIcon(model.alwaysShowDigits ? "eye.fill" : "eye",
                       help: model.strings.tipDigits(always: model.alwaysShowDigits)) {
                model.alwaysShowDigits.toggle()
            }
            footerIcon("globe", help: model.strings.tipLanguage) {
                model.language = (model.language == .zh) ? .en : .zh
            }
            soundMenu
            Spacer()
            footerIcon("power", help: model.strings.tipQuit) { NSApp.terminate(nil) }
        }
        .font(.system(size: 14))
    }

    private func footerIcon(_ system: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white.opacity(0.6))
        .help(help)
    }

    private var soundMenu: some View {
        Menu {
            soundOption(model.strings.soundDefault, value: "")
            Divider()
            ForEach(TimerModel.systemSoundNames, id: \.self) { name in
                soundOption(name, value: name)
            }
            Divider()
            Button { model.chooseCustomSound() } label: {
                if model.alertSoundName.hasPrefix("/") {
                    Label((model.alertSoundName as NSString).lastPathComponent, systemImage: "checkmark")
                } else {
                    Text(model.strings.soundCustom)
                }
            }
        } label: {
            Image(systemName: "speaker.wave.2.fill")
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 26, height: 26)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(model.strings.tipSound)
    }

    private func soundOption(_ title: String, value: String) -> some View {
        Button {
            model.alertSoundName = value
            model.previewAlertSound()
        } label: {
            if model.alertSoundName == value {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
    #endif

    // MARK: - Helpers

    private func applyCustomMinutes() {
        guard let value = Double(customMinutes), value > 0 else { return }
        confirmTask?.cancel()
        model.set(minutes: value)
        triggerSettingFeedback()
    }

    private func minutesString(from total: TimeInterval) -> String {
        let minutes = total / 60
        return minutes.rounded(.towardZero) == minutes ? String(Int(minutes)) : String(minutes)
    }

    private func triggerSettingFeedback() {
        withAnimation(.spring(response: 0.22, dampingFraction: 0.62)) { discScale = 1.035 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) { discScale = 1 }
        }
    }
}

private struct PillButtonStyle: ButtonStyle {
    let background: Color
    let foreground: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(foreground)
            .padding(.vertical, 10)
            .padding(.horizontal, 16)
            .background(background.opacity(configuration.isPressed ? 0.75 : 1))
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
