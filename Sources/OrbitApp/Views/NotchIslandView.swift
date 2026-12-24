import SwiftUI
import OrbitCore

struct NotchIslandShape: Shape {
    var shoulderRadius: CGFloat
    var bottomRadius: CGFloat
    var isPhysicalNotch: Bool

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(shoulderRadius, bottomRadius) }
        set {
            shoulderRadius = newValue.first
            bottomRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        if !isPhysicalNotch {
            return RoundedRectangle(cornerRadius: bottomRadius, style: .continuous).path(in: rect)
        }

        let s = min(shoulderRadius, rect.width / 6, rect.height / 2)
        let b = min(bottomRadius, (rect.width - s * 2) / 2, rect.height - s)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + s, y: rect.minY + s),
            control: CGPoint(x: rect.minX + s, y: rect.minY)
        )
        path.addLine(to: CGPoint(x: rect.minX + s, y: rect.maxY - b))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + s + b, y: rect.maxY),
            control: CGPoint(x: rect.minX + s, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.maxX - s - b, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - s, y: rect.maxY - b),
            control: CGPoint(x: rect.maxX - s, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.maxX - s, y: rect.minY + s))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - s, y: rect.minY)
        )
        path.closeSubpath()
        return path
    }
}

struct NotchIslandView: View {
    @Bindable var vm: OrbitViewModel
    @Bindable var state: NotchInteractionState

    let onRequestExpand: () -> Void
    let onRequestCollapse: () -> Void
    let onRequestFocusInput: () -> Void
    let onOpenMainHUD: () -> Void
    let onOpenScratchpad: () -> Void
    let onQuickCaptureClipboard: () -> Void

    @FocusState private var isInputFocused: Bool

    private let darkPalette = OrbitPalette(isDark: true)

    private var geometry: NotchGeometry? { state.geometry }
    private var isPhysical: Bool { geometry?.isPhysicalNotch ?? true }
    private var notchWidth: CGFloat { geometry?.notchWidth ?? 180 }
    private var notchHeight: CGFloat { geometry?.notchHeight ?? 32 }

    private var isDormant: Bool { state.visualState == .dormant }
    private var isPeek: Bool { state.visualState == .peek }
    private var isEars: Bool { state.visualState == .ears }
    private var isPulse: Bool { state.visualState == .pulse }
    private var isExpanded: Bool { state.visualState == .expanded }
    private var isDrop: Bool { state.visualState == .dropTarget }

    private var shellAnimation: Animation {
        switch state.visualState {
        case .expanded, .dropTarget, .pulse:
            return .spring(response: 0.40, dampingFraction: 0.77)
        case .peek, .ears:
            return .spring(response: 0.28, dampingFraction: 0.82)
        case .dormant:
            return .spring(response: 0.28, dampingFraction: 0.92)
        }
    }

    private var rimOpacity: Double {
        switch state.visualState {
        case .dormant: return isPhysical ? 0.0 : 0.22
        case .peek: return 0.48
        case .ears: return 0.36
        case .pulse: return 0.68
        case .expanded: return 0.40
        case .dropTarget: return state.isDropHovered ? 0.96 : 0.68
        }
    }

    private var shadowOpacity: Double {
        switch state.visualState {
        case .dormant: return isPhysical ? 0.0 : 0.25
        case .peek: return 0.24
        case .ears: return 0.30
        case .pulse: return 0.40
        case .expanded: return 0.52
        case .dropTarget: return 0.48
        }
    }

    var body: some View {
        let targetSize = state.currentSize
        let shape = NotchIslandShape(
            shoulderRadius: state.currentShoulderRadius,
            bottomRadius: state.currentBottomRadius,
            isPhysicalNotch: isPhysical
        )

        VStack(spacing: 0) {
            ZStack(alignment: .top) {
                shape
                    .fill(Color.black)

                // Virtual non-notched dormant mark
                if !isPhysical {
                    dormantVirtualLayer
                        .opacity(isDormant || isPeek ? 1 : 0)
                        .blur(radius: isDormant || isPeek ? 0 : 4)
                        .scaleEffect(isDormant || isPeek ? 1 : 0.9)
                        .animation(.easeOut(duration: 0.16), value: state.visualState)
                }

                // Ears layer (active focus progress ring + tabular clock)
                earsLayer
                    .opacity(isEars || (isPulse && vm.snapshot.focusSession.isRunning) ? 1 : 0)
                    .blur(radius: isEars || (isPulse && vm.snapshot.focusSession.isRunning) ? 0 : 4)
                    .scaleEffect(isEars || (isPulse && vm.snapshot.focusSession.isRunning) ? 1 : 0.88)
                    .allowsHitTesting(isEars)
                    .animation(.easeOut(duration: isEars ? 0.22 : 0.12), value: state.visualState)

                // Pulse chin banner
                pulseLayer
                    .opacity(isPulse ? 1 : 0)
                    .blur(radius: isPulse ? 0 : 5)
                    .offset(y: isPulse ? 0 : -8)
                    .allowsHitTesting(false)
                    .animation(.easeOut(duration: isPulse ? 0.22 : 0.12), value: state.visualState)

                // Expanded control shelf — rendered at stable target width to eliminate reflow jitter
                expandedLayer
                    .frame(width: NotchInteractionState.expandedBodyWidth, alignment: .top)
                    .opacity(isExpanded ? 1 : 0)
                    .blur(radius: isExpanded ? 0 : 7)
                    .scaleEffect(isExpanded ? 1.0 : 0.92, anchor: .top)
                    .offset(y: isExpanded ? 0 : -10)
                    .allowsHitTesting(isExpanded)
                    .animation(.easeOut(duration: isExpanded ? 0.24 : 0.11), value: state.visualState)

                // Drop portal layer — stable target width
                dropLayer
                    .frame(width: NotchInteractionState.dropBodyWidth, alignment: .top)
                    .opacity(isDrop ? 1 : 0)
                    .blur(radius: isDrop ? 0 : 6)
                    .scaleEffect(isDrop ? 1.0 : 0.93, anchor: .top)
                    .allowsHitTesting(isDrop)
                    .animation(.easeOut(duration: isDrop ? 0.22 : 0.11), value: state.visualState)
            }
            .frame(width: targetSize.width, height: targetSize.height, alignment: .top)
            .clipShape(shape)
            .overlay(
                shape.stroke(
                    LinearGradient(
                        colors: [
                            darkPalette.orbitIndigo.opacity(rimOpacity),
                            darkPalette.orbitViolet.opacity(rimOpacity * 0.92),
                            darkPalette.orbitCyan.opacity(rimOpacity)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: isDrop ? 1.25 : 0.85
                )
            )
            .shadow(
                color: (isDrop ? darkPalette.orbitIndigo : Color.black).opacity(shadowOpacity),
                radius: isExpanded ? 20 : 12,
                x: 0,
                y: isDormant ? 0 : 8
            )
            .padding(.top, isPhysical ? 0 : 4)
            .contentShape(Rectangle())
            .onTapGesture {
                if !isExpanded && !isDrop {
                    onRequestExpand()
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .animation(shellAnimation, value: state.visualState)
        .animation(.easeOut(duration: 0.16), value: state.isDropHovered)
        .onChange(of: isInputFocused) { _, focused in
            state.isQuickInputFocused = focused
        }
        .onChange(of: state.visualState) { _, next in
            if next != .expanded && isInputFocused {
                isInputFocused = false
            }
        }
    }

    // MARK: - Sublayers

    private var dormantVirtualLayer: some View {
        HStack(spacing: 6) {
            OrbitBrandMark(size: 11, isPulsing: vm.snapshot.focusSession.isRunning, palette: darkPalette)
            Text("Orbit")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.84))
        }
        .frame(height: isPeek ? 26 : 22)
    }

    private var earsLayer: some View {
        let earWidth: CGFloat = 62
        let earHeight = max(notchHeight, 32)
        return HStack(spacing: 0) {
            Button {
                vm.toggleFocusRunning()
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.20), lineWidth: 2)
                        .frame(width: 17, height: 17)
                    Circle()
                        .trim(from: 0, to: max(0.05, vm.snapshot.focusSession.progress))
                        .stroke(darkPalette.orbitGradient, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 17, height: 17)
                        .animation(.linear(duration: 0.95), value: vm.snapshot.focusSession.progress)
                    Circle()
                        .fill(darkPalette.orbitCyan)
                        .frame(width: 4.5, height: 4.5)
                }
                .frame(width: earWidth, height: earHeight)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(vm.s.tipPauseTimer)

            Spacer().frame(width: notchWidth)

            Button(action: onRequestExpand) {
                Text(vm.snapshot.focusSession.compactClock)
                    .font(OrbitTypography.mono(11, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(darkPalette.orbitCyan)
                    .frame(width: earWidth, height: earHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var pulseLayer: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: notchHeight)

            HStack(spacing: 7) {
                Image(systemName: vm.notchPulseIcon)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(darkPalette.orbitCyan)
                Text(vm.notchPulseMessage ?? "")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.95))
                    .lineLimit(1)
            }
            .padding(.horizontal, 18)
            .frame(height: 40)
        }
    }

    private var dropLayer: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: notchHeight)

            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(darkPalette.orbitIndigo.opacity(state.isDropHovered ? 0.36 : 0.22))
                        .frame(width: 34, height: 34)
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(darkPalette.orbitGradient)
                        .scaleEffect(state.isDropHovered ? 1.12 : 1.0)
                }

                Text(vm.s.notchDropTitle)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.96))

                Text(vm.s.notchDropSubtitle)
                    .font(.system(size: 10.5))
                    .foregroundStyle(Color.white.opacity(0.56))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 92)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(darkPalette.orbitIndigo.opacity(state.isDropHovered ? 0.16 : 0.07))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                darkPalette.orbitIndigo.opacity(state.isDropHovered ? 0.96 : 0.55),
                                darkPalette.orbitViolet.opacity(state.isDropHovered ? 0.96 : 0.55),
                                darkPalette.orbitCyan.opacity(state.isDropHovered ? 0.96 : 0.55)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 1.2, dash: [5, 4])
                    )
            )
            .padding(.horizontal, 14)
            .padding(.top, 4)
            .padding(.bottom, 12)
        }
    }

    private var expandedLayer: some View {
        let wingWidth = max(48, (NotchInteractionState.expandedBodyWidth - notchWidth) / 2)

        return VStack(spacing: 8) {
            // Top wing bar flanking physical hardware notch
            HStack(spacing: 0) {
                HStack(spacing: 6) {
                    OrbitBrandMark(size: 14, isPulsing: vm.snapshot.focusSession.isRunning, palette: darkPalette)
                    Text("Orbit")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.92))
                    if vm.openTodayCount > 0 {
                        Text("\(vm.openTodayCount)")
                            .font(OrbitTypography.mono(9.5, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(darkPalette.orbitCyan)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(darkPalette.orbitCyan.opacity(0.18), in: Capsule())
                    }
                    Spacer(minLength: 0)
                }
                .padding(.leading, 12)
                .frame(width: wingWidth, height: notchHeight)

                Spacer().frame(width: notchWidth)

                HStack(spacing: 3) {
                    Spacer(minLength: 0)
                    NotchWingButton(
                        icon: vm.capsuleClipboardJustCaptured ? "checkmark" : "clipboard",
                        tint: vm.capsuleClipboardJustCaptured ? darkPalette.done : nil,
                        tooltip: vm.s.capsuleTipClipboard,
                        action: onQuickCaptureClipboard
                    )
                    NotchWingButton(icon: "square.and.pencil", tooltip: vm.s.capsuleTipScratch, action: onOpenScratchpad)
                    NotchWingButton(icon: "arrow.up.left.and.arrow.down.right", tooltip: vm.s.notchOpenFullHUD, action: onOpenMainHUD)
                }
                .padding(.trailing, 10)
                .frame(width: wingWidth, height: notchHeight)
            }

            VStack(spacing: 8) {
                // Compact Focus bar
                if let focusItem = vm.activeFocusItem ?? vm.todayTasks.first {
                    HStack(spacing: 9) {
                        Button {
                            if vm.activeFocusItem != nil {
                                vm.toggleFocusRunning()
                            } else {
                                vm.activateFocus(for: focusItem.id, autoStart: true)
                            }
                        } label: {
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.20), lineWidth: 2)
                                    .frame(width: 24, height: 24)
                                Circle()
                                    .trim(from: 0, to: max(0.04, vm.snapshot.focusSession.progress))
                                    .stroke(darkPalette.orbitGradient, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                    .frame(width: 24, height: 24)
                                    .animation(.linear(duration: 0.95), value: vm.snapshot.focusSession.progress)
                                Image(systemName: vm.snapshot.focusSession.isRunning ? "pause.fill" : "play.fill")
                                    .font(.system(size: 8.5, weight: .bold))
                                    .foregroundStyle(vm.snapshot.focusSession.isRunning ? darkPalette.orbitCyan : .white)
                                    .offset(x: vm.snapshot.focusSession.isRunning ? 0 : 0.6)
                            }
                            .frame(width: 26, height: 26)
                            .contentShape(Circle())
                        }
                        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.92))

                        Text(focusItem.title)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.94))
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        Text(vm.snapshot.focusSession.compactClock)
                            .font(OrbitTypography.mono(12.5, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(vm.snapshot.focusSession.isRunning ? darkPalette.orbitCyan : Color.white.opacity(0.55))

                        Button {
                            vm.toggleComplete(focusItem)
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundStyle(darkPalette.done)
                                .frame(width: 22, height: 22)
                                .background(darkPalette.done.opacity(0.18), in: Circle())
                                .contentShape(Circle())
                        }
                        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                }

                // Inline 1-click quick-add omnibar
                HStack(spacing: 7) {
                    Image(systemName: "sparkle")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(darkPalette.orbitGradient)
                    TextField(vm.s.notchQuickAddPlaceholder, text: $vm.notchQuickInput)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white.opacity(0.95))
                        .focused($isInputFocused)
                        .onSubmit {
                            vm.captureFromNotchInput()
                        }
                    if !vm.notchQuickInput.isEmpty {
                        Button {
                            vm.captureFromNotchInput()
                        } label: {
                            Text("↵")
                                .font(OrbitTypography.mono(10.5, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(darkPalette.orbitGradient, in: Capsule())
                                .contentShape(Capsule())
                        }
                        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.92))
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6.5)
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(isInputFocused ? darkPalette.orbitCyan.opacity(0.55) : Color.white.opacity(0.10), lineWidth: 0.7)
                )
                .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onTapGesture {
                    onRequestFocusInput()
                    isInputFocused = true
                }

                // Top 3 Today tasks
                VStack(spacing: 4) {
                    let topTasks = Array(vm.todayTasks.prefix(3))
                    if topTasks.isEmpty {
                        Text(vm.s.notchEmptyToday)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.white.opacity(0.45))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 10)
                    } else {
                        ForEach(topTasks) { task in
                            HStack(spacing: 8) {
                                Button {
                                    vm.toggleComplete(task)
                                } label: {
                                    Circle()
                                        .stroke(
                                            task.priority == .none ? Color.white.opacity(0.35) : darkPalette.priorityColor(task.priority),
                                            lineWidth: 1.5
                                        )
                                        .frame(width: 14, height: 14)
                                        .frame(width: 20, height: 20)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))

                                Text(task.title)
                                    .font(.system(size: 11.5, weight: .regular))
                                    .foregroundStyle(Color.white.opacity(0.86))
                                    .lineLimit(1)

                                Spacer(minLength: 4)

                                if let due = task.dueDate {
                                    let info = vm.s.formatDueDate(due)
                                    Text(info.label)
                                        .font(.system(size: 9.5, weight: .medium))
                                        .foregroundStyle(info.isOverdue ? darkPalette.urgent : darkPalette.medium)
                                }
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
        }
    }
}

private struct NotchWingButton: View {
    let icon: String
    var tint: Color? = nil
    let tooltip: String
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(tint ?? Color.white.opacity(isHovered ? 0.96 : 0.68))
                .frame(width: 22, height: 22)
                .background(
                    isHovered ? Color.white.opacity(0.16) : Color.clear,
                    in: Circle()
                )
                .contentShape(Circle())
        }
        .buttonStyle(OrbitPressableButtonStyle(pressedScale: 0.9))
        .onHover { isHovered = $0 }
        .help(tooltip)
    }
}
