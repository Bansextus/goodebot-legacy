import AppKit
import GoodebotCore
import SwiftUI

struct RootView: View {
    @EnvironmentObject var model: GoodebotModel

    // Launch/session state decides whether the user sees setup, splash, or the workspace shell.
    @AppStorage("goodebot.hasSeenUnifiedSetup") private var hasSeenLaunchPad = false
    @AppStorage("goodebot.lastSeenBuildStamp") private var lastSeenBuildStamp = ""
    @AppStorage("Goodebot.Settings.ShowSplash") private var showSplashSetting = true
    @AppStorage(Theme.storageKey) private var themePalette: String = ThemePalette.ocean.rawValue
    @State private var showCreateWizard = false
    @State private var showImportChoiceDialog = false
    @State private var prosImportPlan: GoodebotModel.ProsImportPlan?
    @State private var vexcodeImportPlan: GoodebotModel.VEXcodeImportPlan?
    @State private var scannedImportCandidates: [GoodebotImportScanCandidate] = []
    @State private var showComputerImportScanSheet = false
    @State private var showImportPreparationOverlay = false
    @State private var importPreparationTitle = ""
    @State private var importPreparationDetail = ""
    @State private var setupErrorMessage = ""
    @State private var showSetupError = false
    @State private var initializedLaunchStateForSession = false
    @State private var bypassLaunchPadForSession = false
    @State private var pendingWorkspaceShellReveal = false
    @State private var animateLaunchHero = false
    @State private var showStartupSplash = true
    @State private var splashPulse = false
    @State private var splashSpin = false
    @State private var splashScan = false
    @State private var splashOpacity = 0.0
    @State private var splashScale: CGFloat = 0.94
    @State private var splashStage: SplashStage = .bansextus
    @State private var splashContentOpacity = 0.0
    @State private var typingIndex = 0
    @State private var typingCursorVisible = true
    @State private var typingWorkItems: [DispatchWorkItem] = []
    @State private var cursorTask: Task<Void, Never>?
    @State private var bansextusAdvanceTask: Task<Void, Never>?
    @State private var splashLaunchTask: Task<Void, Never>?
    @State private var bansextusEnterPressed = false
    @State private var bansextusActivationGlow = false
    @State private var splashTransitionFlash = 0.0
    @State private var splashGoodebotTitle = "GOODEBOT"
    @State private var splashDeveloperName = ""
    @State private var introSoundID = GoodebotIntroSoundCatalog.defaultSoundID
    private let splashAudio = GoodebotSplashAudioPlayer.shared
    private let bansextusText = "BanSextus(343B);"
    private let bansextusTypingInterval: TimeInterval = 0.098
    private let bansextusHoldAfterTyping: TimeInterval = 0.28
    private let splashWindowReadyPollInterval: UInt64 = 120_000_000
    private let splashWindowReadyTimeout: TimeInterval = 4.0
    private let splashLaunchGracePeriod: TimeInterval = 0.95
    private let bansextusActivationDuration: TimeInterval = 0.92

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            // The same root switches between first-run setup and the main workflow without a second window.
            if shouldShowLaunchPad {
                launchPad
                    .transition(.opacity)
                    .opacity(showStartupSplash ? 0 : 1)
                    .allowsHitTesting(!showStartupSplash)
                    .onAppear {
                        animateLaunchHero = false
                        withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                            animateLaunchHero = true
                        }
                    }
            } else {
                workspaceShell
                    .transition(.opacity)
                    .opacity(showStartupSplash ? 0 : 1)
                    .allowsHitTesting(!showStartupSplash)
            }

            if showStartupSplash {
                startupSplash
                    .transition(.opacity)
                    .zIndex(10)
            }

            if showImportPreparationOverlay {
                importPreparationOverlay
                    .transition(.opacity)
                    .zIndex(20)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: shouldShowLaunchPad)
        .onAppear {
            guard !initializedLaunchStateForSession else { return }
            initializedLaunchStateForSession = true
            bypassLaunchPadForSession = false

            // Startup branding is loaded before deciding whether this launch should replay the intro.
            loadSplashBranding()
            splashAudio.prepareIntro(soundID: introSoundID)

            let currentStamp = model.buildStamp.trimmingCharacters(in: .whitespacesAndNewlines)
            if !currentStamp.isEmpty && currentStamp != lastSeenBuildStamp {
                showSplashSetting = true
                _ = model.primeDocumentsWorkspaceAccess()
                lastSeenBuildStamp = currentStamp
            }

            if shouldForceSplash {
                showSplashSetting = true
            }

            if shouldShowSplashOnLaunch {
                scheduleSplashLaunchWhenWindowReady()
            } else {
                showStartupSplash = false
            }

            DispatchQueue.main.async {
                if model.forcesCreateImportLaunch {
                    hasSeenLaunchPad = false
                    model.workspaceReady = false
                    model.currentSection = .home
                } else if model.hasRetiredCreateImportInstaller {
                    hasSeenLaunchPad = true
                    model.workspaceReady = true
                    model.currentSection = defaultWorkspaceLandingSection
                } else if !model.repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    hasSeenLaunchPad = true
                    model.workspaceReady = true
                    model.currentSection = defaultWorkspaceLandingSection
                } else {
                    hasSeenLaunchPad = false
                    model.workspaceReady = false
                    model.currentSection = .home
                }

                switch model.applySeedWorkspaceIfNeeded() {
                case .success(let applied):
                    if applied {
                        hasSeenLaunchPad = true
                    }
                case .failure(let error):
                    setupErrorMessage = error.localizedDescription
                    showSetupError = true
                }
            }
        }
        .onChange(of: showStartupSplash) { _, isVisible in
            if !isVisible {
                splashLaunchTask?.cancel()
                splashLaunchTask = nil
                stopBansextusTyping()
                splashAudio.stop()
            }
        }
        .sheet(isPresented: $showCreateWizard) {
            GoodebotCreateWizardView { blueprint, completion in
                if let error = model.createWizardWorkspace(from: blueprint) {
                    return .failure(GoodebotAppExportError(error))
                }
                pendingWorkspaceShellReveal = true
                switch completion {
                case .workspaceOnly:
                    return .success(
                        GoodebotCreateWizardResult(
                            workspacePath: model.repoPath,
                            appURL: nil,
                            warning: nil
                        )
                    )
                case .workspaceAndApp(let exportOptions):
                    switch model.exportStandaloneApp(blueprint: blueprint, options: exportOptions) {
                    case .success(let result):
                        return .success(
                            GoodebotCreateWizardResult(
                                workspacePath: model.repoPath,
                                appURL: result.appURL,
                                warning: result.warning
                            )
                        )
                    case .failure(let error):
                        return .failure(error)
                    }
                }
            }
        }
        .alert("Setup Error", isPresented: $showSetupError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(setupErrorMessage)
        }
        .sheet(isPresented: $showImportChoiceDialog) {
            GoodebotProgramSourceChooserSheet(
                title: "Import Workspace",
                subtitle: "Choose what to bring in.",
                options: [
                    GoodebotProgramSourceChooserOption(
                        title: "Scan This Mac",
                        subtitle: "Find Goodecode, robot projects, and source files",
                        icon: "magnifyingglass.circle.fill",
                        accent: Color(hex: 0xF4B860),
                        action: { scanMacForImportableProjects() }
                    ),
                    GoodebotProgramSourceChooserOption(
                        title: "Goodecode",
                        subtitle: "Goodecode or Python workspace",
                        icon: "terminal.fill",
                        accent: Theme.accent,
                        action: { importGoodecodeWorkspace() }
                    ),
                    GoodebotProgramSourceChooserOption(
                        title: "Source Workspace",
                        subtitle: "Existing robot workspace",
                        icon: "shippingbox.fill",
                        accent: Theme.accentMuted,
                        action: { importProsWorkspace() }
                    ),
                    GoodebotProgramSourceChooserOption(
                        title: "Source Files",
                        subtitle: "Convert to Goodecode",
                        icon: "arrow.trianglehead.branch",
                        accent: Color(hex: 0x56CCF2),
                        action: { importVEXcodeWorkspace() }
                    )
                ]
            )
        }
        .sheet(item: $prosImportPlan) { plan in
            GoodebotProsImportReviewSheet(plan: plan) { importPlan in
                let error = model.importProsImportPlan(importPlan)
                if error == nil {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        transitionToWorkspaceShell(after: 0.0)
                    }
                }
                return error
            }
        }
        .sheet(item: $vexcodeImportPlan) { plan in
            GoodebotVEXcodeImportReviewSheet(plan: plan) { selectedCandidates, workspaceName, destinationURL in
                let error = model.importVEXcodeCandidates(
                    selectedCandidates,
                    workspaceName: workspaceName,
                    workspaceParentPath: destinationURL?.path
                )
                if error == nil {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        transitionToWorkspaceShell(after: 0.0)
                    }
                }
                return error
            }
        }
        .sheet(isPresented: $showComputerImportScanSheet) {
            GoodebotComputerImportScanSheet(candidates: scannedImportCandidates) { selected in
                let error = model.importScannedRobotProjects(selected)
                if error == nil {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        transitionToWorkspaceShell(after: 0.0)
                    }
                }
                return error
            }
        }
        .onChange(of: showCreateWizard) { _, isPresented in
            guard !isPresented else { return }
            guard pendingWorkspaceShellReveal, model.workspaceReady else { return }
            pendingWorkspaceShellReveal = false
            transitionToWorkspaceShell(after: 0.08)
        }
        .onExitCommand {
            if showCreateWizard {
                showCreateWizard = false
                return
            }
            if shouldShowLaunchPad {
                bypassLaunchPadForSession = true
                model.currentSection = .home
            }
        }
    }

    private var shouldShowLaunchPad: Bool {
        if showCreateWizard {
            return true
        }
        if !initializedLaunchStateForSession {
            return true
        }
        if model.forcesCreateImportLaunch {
            return true
        }
        if model.hasRetiredCreateImportInstaller {
            return false
        }
        if model.repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return true
        }
        if bypassLaunchPadForSession {
            return false
        }
        return !hasSeenLaunchPad && !model.workspaceReady
    }

    private var defaultWorkspaceLandingSection: AppSection {
        model.defaultWorkspaceSection()
    }

    private var shouldForceSplash: Bool {
        model.buildChannel == .commercial
    }

    private var importPreparationOverlay: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .scaleEffect(1.2)
                    .tint(Theme.accent)

                Text(importPreparationTitle.isEmpty ? "Preparing Import" : importPreparationTitle)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(Theme.text)

                Text(importPreparationDetail.isEmpty ? "Goodebot is scanning the selected workspace in the background so the app stays responsive." : importPreparationDetail)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.subtext)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 460, alignment: .leading)
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Theme.panel.opacity(0.98))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.35), radius: 28, x: 0, y: 18)
        }
    }

    private var shouldShowSplashOnLaunch: Bool {
        shouldForceSplash || showSplashSetting
    }

    private var startupSplash: some View {
        GeometryReader { proxy in
            let backgroundEdge = max(proxy.size.width, proxy.size.height)
            let contentEdge = min(proxy.size.width, proxy.size.height)

            ZStack {
                splashBackground

                if splashStage == .bansextus {
                    MatrixRainBackdrop(accent: splashAccent, scan: splashScan)
                        .opacity(0.82)
                        .blendMode(.screen)
                }

                if splashStage == .goodebot {
                    RadialGradient(
                        colors: [
                            Theme.accent.opacity(0.28),
                            Theme.accentMuted.opacity(0.12),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: backgroundEdge * 0.08,
                        endRadius: backgroundEdge * 0.55
                    )
                    .scaleEffect(splashPulse ? 1.05 : 0.92)
                    .blur(radius: 18)

                    Circle()
                        .stroke(Theme.accent.opacity(0.35), lineWidth: 2)
                        .frame(width: backgroundEdge * 0.52, height: backgroundEdge * 0.52)
                        .scaleEffect(splashPulse ? 1.04 : 0.92)
                        .blur(radius: 0.5)

                    Circle()
                        .stroke(Theme.accentMuted.opacity(0.28), lineWidth: 1.4)
                        .frame(width: backgroundEdge * 0.72, height: backgroundEdge * 0.72)
                        .rotationEffect(.degrees(splashSpin ? 360 : 0))

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Theme.accent.opacity(0.12),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: backgroundEdge * 0.88, height: backgroundEdge * 0.22)
                        .offset(y: splashScan ? proxy.size.height * 0.75 : -proxy.size.height * 0.75)
                        .blendMode(.screen)
                        .opacity(0.85)
                }

                Color.white
                    .opacity(splashStage == .goodebot ? splashTransitionFlash * 0.22 : 0)
                    .blendMode(.screen)

                Group {
                    if splashStage == .bansextus {
                        VStack(spacing: 0) {
                            ZStack {
                                splashTitleView(contentEdge: contentEdge)
                                    .font(splashTitleFont(contentEdge: contentEdge))
                                    .tracking(splashTitleTracking)
                                    .shadow(color: Color(hex: 0x39FF8F).opacity(bansextusActivationGlow ? 0.48 : 0.18), radius: bansextusActivationGlow ? 11 : 8, x: 0, y: 0)
                                    .shadow(color: Color(hex: 0xF6E05E).opacity(bansextusActivationGlow ? 0.17 : 0.0), radius: bansextusActivationGlow ? 5 : 0, x: 0, y: 0)
                                    .scaleEffect(bansextusActivationGlow ? 1.005 : 1.0)
                                    .saturation(bansextusActivationGlow ? 1.05 : 1.0)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        VStack(spacing: 18) {
                            splashMark(contentEdge: contentEdge)
                                .shadow(color: splashAccent.opacity(0.55), radius: 24, x: 0, y: 0)

                            splashTitleView(contentEdge: contentEdge)
                                .font(splashTitleFont(contentEdge: contentEdge))
                                .tracking(splashTitleTracking)
                                .shadow(color: splashAccent.opacity(0.6), radius: 18, x: 0, y: 0)

                            Text(splashSubtitle)
                                .font(.system(size: splashSupportingFontSize(contentEdge: contentEdge, role: .subtitle), weight: .semibold, design: .rounded))
                                .foregroundColor(splashAccent.opacity(0.9))
                                .tracking(1.1)

                            if !splashDeveloperName.isEmpty {
                                Text("Developer: \(splashDeveloperName)")
                                    .font(.system(size: splashSupportingFontSize(contentEdge: contentEdge, role: .developer), weight: .semibold, design: .rounded))
                                    .foregroundColor(Theme.subtext.opacity(0.9))
                                    .tracking(0.6)
                            }

                            Text(splashStatus)
                                .font(.system(size: splashSupportingFontSize(contentEdge: contentEdge, role: .status), weight: .semibold, design: .rounded))
                                .foregroundColor(Theme.subtext)
                                .tracking(0.6)
                        }
                    }
                }
                .opacity(splashContentOpacity)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .ignoresSafeArea()
            .opacity(splashOpacity)
            .scaleEffect(splashScale)
        }
    }

    private func startSplashSequence() {
        guard shouldShowSplashOnLaunch else {
            showStartupSplash = false
            return
        }
        splashLaunchTask?.cancel()
        splashLaunchTask = nil
        showStartupSplash = true
        resetSplashAnimationState()
        splashStage = .bansextus
        let resolvedIntroSoundID = GoodebotIntroSoundCatalog.resolvedID(introSoundID)
        introSoundID = resolvedIntroSoundID
        splashAudio.prepareIntro(soundID: resolvedIntroSoundID)
        let initialDelay: TimeInterval = 0.08
        DispatchQueue.main.asyncAfter(deadline: .now() + initialDelay) {
            guard showStartupSplash else { return }
            splashAudio.playIntro(soundID: resolvedIntroSoundID)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + initialDelay) {
            startBansextusTyping()

            withAnimation(.easeOut(duration: 0.35)) {
                splashOpacity = 1
                splashScale = 1.0
            }

            withAnimation(.easeOut(duration: 0.35)) {
                splashContentOpacity = 1
            }

            withAnimation(.easeInOut(duration: 1.9).repeatForever(autoreverses: true)) {
                splashPulse = true
            }

            withAnimation(.linear(duration: 9.4).repeatForever(autoreverses: false)) {
                splashSpin = true
            }

            withAnimation(.linear(duration: 2.9).repeatForever(autoreverses: false)) {
                splashScan = true
            }

            let goodebotDuration: TimeInterval = 1.15

            scheduleBansextusAdvance(goodebotDuration: goodebotDuration)
        }
    }

    private func resetSplashAnimationState() {
        splashOpacity = 0
        splashScale = 0.94
        splashPulse = false
        splashSpin = false
        splashScan = false
        splashContentOpacity = 0
        splashTransitionFlash = 0
        bansextusEnterPressed = false
        bansextusActivationGlow = false
        splashAudio.stop()
        stopBansextusTyping()
        bansextusAdvanceTask?.cancel()
        bansextusAdvanceTask = nil
        typingIndex = 0
        typingCursorVisible = true
    }

    private func loadSplashBranding() {
        guard let branding = GoodebotBrandingSeed.loadFromBundle() else {
            return
        }
        let title = branding.splashTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let developer = branding.developerName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !title.isEmpty {
            splashGoodebotTitle = title
        }
        splashDeveloperName = developer
        introSoundID = GoodebotIntroSoundCatalog.resolvedID(branding.introSoundID)
    }

    private func splashTitleFont(contentEdge: CGFloat) -> Font {
        switch splashStage {
        case .bansextus:
            return .custom("Menlo", size: splashTitlePointSize(contentEdge: contentEdge, stage: .bansextus)).weight(.bold)
        case .goodebot:
            return .system(size: splashTitlePointSize(contentEdge: contentEdge, stage: .goodebot), weight: .black, design: .rounded)
        }
    }

    private enum SplashSupportRole {
        case subtitle
        case developer
        case status
    }

    private func splashTitlePointSize(contentEdge: CGFloat, stage: SplashStage) -> CGFloat {
        switch stage {
        case .bansextus:
            return max(66, min(112, contentEdge * 0.094))
        case .goodebot:
            return max(74, min(126, contentEdge * 0.104))
        }
    }

    private func splashSupportingFontSize(contentEdge: CGFloat, role: SplashSupportRole) -> CGFloat {
        switch role {
        case .subtitle:
            return max(24, min(34, contentEdge * 0.036))
        case .developer:
            return max(20, min(28, contentEdge * 0.03))
        case .status:
            return max(20, min(30, contentEdge * 0.032))
        }
    }

    private var splashTitleTracking: CGFloat {
        switch splashStage {
        case .bansextus:
            return 0.35
        case .goodebot:
            return 2.4
        }
    }

    private var splashSubtitle: String {
        switch splashStage {
        case .bansextus:
            return ""
        case .goodebot:
            return "by BanSextus"
        }
    }

    @ViewBuilder
    private func splashTitleView(contentEdge: CGFloat) -> some View {
        switch splashStage {
        case .bansextus:
            bansextusTypedTitle(contentEdge: contentEdge)
        case .goodebot:
            Text(splashGoodebotTitle)
                .foregroundColor(Color.white.opacity(0.96))
        }
    }

    private func bansextusTypedTitle(contentEdge: CGFloat) -> some View {
        let cursorHeight = splashTitlePointSize(contentEdge: contentEdge, stage: .bansextus) * 0.92
        let cursorWidth = max(2, contentEdge * 0.004)
        let cursorColor = Color(hex: 0x39FF8F).opacity(0.96)

        return HStack(spacing: 4) {
            typedBansextusText()
            if !bansextusEnterPressed {
                Rectangle()
                    .fill(cursorColor)
                    .frame(width: cursorWidth, height: cursorHeight)
                    .opacity(typingCursorVisible ? 0.95 : 0.2)
            }
        }
    }

    private func typedBansextusText() -> Text {
        let baseColor = Color(hex: 0x39FF8F).opacity(bansextusActivationGlow ? 1.0 : 0.96)
        let highlightColor = Color(hex: 0xF6E05E).opacity(bansextusActivationGlow ? 1.0 : 0.94)
        let whiteColor = Color.white.opacity(bansextusActivationGlow ? 1.0 : 0.96)
        let segments: [(String, Color)] = [
            ("BanSextus", baseColor),
            ("(", whiteColor),
            ("343B", highlightColor),
            (")", whiteColor),
            (";", whiteColor)
        ]

        var remaining = typingIndex
        var output = Text("")
        for (text, color) in segments {
            let count = max(0, min(remaining, text.count))
            if count > 0 {
                let part = String(text.prefix(count))
                let piece = Text(part).foregroundColor(color)
                output = output + piece
            }
            remaining -= count
        }
        return output
    }

    private func startBansextusTyping() {
        stopBansextusTyping()
        typingIndex = 0
        typingCursorVisible = true
        bansextusEnterPressed = false
        bansextusActivationGlow = false
        let fullCount = bansextusText.count
        typingWorkItems = (1...fullCount).map { idx in
            let workItem = DispatchWorkItem { [idx] in
                typingIndex = idx
            }
            let delay = bansextusTypingInterval * Double(idx)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
            return workItem
        }

        cursorTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 460_000_000)
                await MainActor.run {
                    withAnimation(.easeInOut(duration: 0.32)) {
                        typingCursorVisible.toggle()
                    }
                }
            }
        }
    }

    private func stopBansextusTyping() {
        cursorTask?.cancel()
        cursorTask = nil
        typingWorkItems.forEach { $0.cancel() }
        typingWorkItems.removeAll()
    }

    private func scheduleBansextusAdvance(goodebotDuration: TimeInterval) {
        bansextusAdvanceTask?.cancel()
        let fullCount = bansextusText.count
        let typingDuration = bansextusTypingInterval * Double(fullCount)
        let holdNs: UInt64 = UInt64(bansextusHoldAfterTyping * 1_000_000_000)
        let typingNs: UInt64 = UInt64(typingDuration * 1_000_000_000)
        let activationNs: UInt64 = UInt64(bansextusActivationDuration * 1_000_000_000)

        bansextusAdvanceTask = Task {
            try? await Task.sleep(nanoseconds: typingNs)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                typingIndex = max(typingIndex, fullCount)
            }
            try? await Task.sleep(nanoseconds: holdNs)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                triggerBansextusActivation()
            }
            try? await Task.sleep(nanoseconds: activationNs)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                advanceToGoodebot(goodebotDuration: goodebotDuration)
            }
        }
    }

    private func triggerBansextusActivation() {
        guard splashStage == .bansextus else { return }
        cursorTask?.cancel()
        cursorTask = nil
        withAnimation(.easeInOut(duration: 0.16)) {
            typingCursorVisible = false
            bansextusEnterPressed = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            guard splashStage == .bansextus else { return }
            withAnimation(.easeOut(duration: 0.44)) {
                bansextusActivationGlow = true
                splashTransitionFlash = 0
            }
        }
    }

    private func advanceToGoodebot(goodebotDuration: TimeInterval) {
        guard splashStage == .bansextus else { return }
        withAnimation(.easeInOut(duration: 0.24)) {
            splashTransitionFlash = 0
            splashContentOpacity = 0.18
            splashScale = 1.02
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            stopBansextusTyping()
            splashStage = .goodebot
            splashContentOpacity = 0
            bansextusEnterPressed = false
            bansextusActivationGlow = false
            withAnimation(.easeOut(duration: 0.24)) {
                splashContentOpacity = 1
                splashOpacity = 1
                splashScale = 1
                splashTransitionFlash = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + goodebotDuration) {
                withAnimation(.easeInOut(duration: 0.28)) {
                    splashOpacity = 0
                    splashScale = 0.98
                    splashContentOpacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    showStartupSplash = false
                }
            }
        }
    }

    private var splashStatus: String {
        switch splashStage {
        case .bansextus:
            return ""
        case .goodebot:
            return "Booting systems…"
        }
    }

    private var splashAccent: Color {
        switch splashStage {
        case .bansextus:
            return Color(hex: 0x39FF8F)
        case .goodebot:
            return Theme.accent
        }
    }

    private var splashBackground: some View {
        Group {
            if splashStage == .bansextus {
                LinearGradient(
                    colors: [
                        Color.black,
                        Color(hex: 0x02060A),
                        Color(hex: 0x061118)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                LinearGradient(
                    colors: [
                        Color(hex: 0x060B12),
                        Color(hex: 0x0D1B28),
                        Color(hex: 0x0B2430)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
    }

    @ViewBuilder
    private func splashMark(contentEdge: CGFloat) -> some View {
        GoodebotPulseMark(
            size: contentEdge * 0.22,
            pulse: splashPulse,
            spin: splashSpin,
            accent: splashAccent
        )
    }

    private struct GoodebotPulseMark: View {
        let size: CGFloat
        let pulse: Bool
        let spin: Bool
        let accent: Color

        var body: some View {
            ZStack {
                GoodebotLogoMark(width: size, height: size, cornerRadius: size * 0.22)
                    .shadow(color: accent.opacity(0.45), radius: size * 0.25)
            }
            .frame(width: size, height: size)
            .scaleEffect(pulse ? 1.03 : 0.96)
        }
    }

    private struct MatrixRainBackdrop: View {
        let accent: Color
        let scan: Bool

        var body: some View {
            GeometryReader { proxy in
                let columnCount = max(1, Int(proxy.size.width / 72))
                let rowCount = max(1, Int(proxy.size.height / 40))
                let columnWidth = proxy.size.width / CGFloat(columnCount)
                let travel = proxy.size.height * 0.72
                let glyphs = Array("01BANSEXTUS{}[]();#$%".map { String($0) })
                let glyphSize = max(20.0, min(30.0, min(proxy.size.width, proxy.size.height) * 0.02))

                ZStack(alignment: .topLeading) {
                    ForEach(0..<columnCount, id: \.self) { column in
                        VStack(spacing: 2) {
                            ForEach(0..<rowCount, id: \.self) { row in
                                let glyphIndex = (column * 7 + row * 11) % glyphs.count
                                let fade = max(0.08, 1 - CGFloat(row) / CGFloat(max(rowCount, 1)))
                                Text(glyphs[glyphIndex])
                                    .font(.custom("Menlo", size: glyphSize))
                                    .foregroundColor(accent.opacity(0.24 + fade * 0.5))
                            }
                        }
                        .frame(width: columnWidth, alignment: .top)
                        .offset(
                            x: columnWidth * CGFloat(column),
                            y: (scan ? travel : -travel) + CGFloat(column % 5) * (glyphSize * 1.55)
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }

    private enum SplashStage {
        case bansextus
        case goodebot
    }

    private var launchPad: some View {
        GeometryReader { proxy in
            let contentWidth = max(520.0, min(1480.0, proxy.size.width - 44.0))
            let verticalPadding = max(18.0, min(28.0, proxy.size.height * 0.035))
            let contentHeight = max(620.0, proxy.size.height - (verticalPadding * 2))

            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: 0x0E1720),
                                Color(hex: 0x111E2C),
                                Color(hex: 0x172838)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )

                Circle()
                    .fill(Color(hex: 0x2EC8E8).opacity(0.16))
                    .frame(width: 340, height: 340)
                    .blur(radius: 18)
                    .scaleEffect(animateLaunchHero ? 1.08 : 0.94)
                    .offset(x: animateLaunchHero ? 386 : 360, y: animateLaunchHero ? -206 : -180)

                Circle()
                    .fill(Color(hex: 0x58F0B1).opacity(0.12))
                    .frame(width: 280, height: 280)
                    .blur(radius: 22)
                    .scaleEffect(animateLaunchHero ? 0.94 : 1.06)
                    .offset(x: animateLaunchHero ? -408 : -380, y: animateLaunchHero ? 188 : 170)

                ScrollView(.vertical, showsIndicators: false) {
                    launchPadContent(availableHeight: contentHeight - 68)
                        .padding(34)
                        .frame(maxWidth: contentWidth, minHeight: contentHeight - 18, alignment: .top)
                }
            }
            .frame(maxWidth: contentWidth)
            .padding(.horizontal, 22)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    @ViewBuilder
    private func launchPadContent(availableHeight: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            launchHeroSection
            launchActionSection
            launchWorkflowSection
            Spacer(minLength: 0)
            launchFooterRow
        }
        .frame(maxWidth: .infinity, minHeight: availableHeight, alignment: .topLeading)
    }

    private var launchHeroSection: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 24) {
                HStack(spacing: 16) {
                    launchHeroMark
                    launchHeroText
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                launchHeroSupport
                    .frame(width: 360)
            }

            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 16) {
                    launchHeroMark
                    launchHeroText
                }
                launchHeroSupport
            }
        }
    }

    private var launchActionSection: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 20) {
                launchCreateButton
                launchImportButton
            }

            VStack(alignment: .leading, spacing: 16) {
                launchCreateButton
                launchImportButton
            }
        }
    }

    private var launchWorkflowSection: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 18) {
                launchSpotlightCard(
                    step: "01",
                    title: "Map",
                    body: "Pick ports and roles."
                )
                launchSpotlightCard(
                    step: "02",
                    title: "Simulate",
                    body: "Run the Digital Twin."
                )
                launchSpotlightCard(
                    step: "03",
                    title: "Build",
                    body: "Export clean releases."
                )
            }

            VStack(alignment: .leading, spacing: 14) {
                launchSpotlightCard(
                    step: "01",
                    title: "Map",
                    body: "Pick ports and roles."
                )
                launchSpotlightCard(
                    step: "02",
                    title: "Simulate",
                    body: "Run the Digital Twin."
                )
                launchSpotlightCard(
                    step: "03",
                    title: "Build",
                    body: "Export clean releases."
                )
            }
        }
    }

    private var launchFooterRow: some View {
        HStack(alignment: .center, spacing: 16) {
            Button {
                bypassLaunchPadForSession = true
                model.currentSection = .home
            } label: {
                Label("Skip for now", systemImage: "xmark.circle")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .buttonStyle(.bordered)

            Spacer(minLength: 0)

            HStack(spacing: 12) {
                launchMetricTile(title: "Mode", value: "Create or Import")
                launchMetricTile(title: "UI", value: "Full Workspace")
                launchMetricTile(title: "Flow", value: "Native")
            }
        }
    }

    private var launchHeroSupport: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("START")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(Theme.accentMuted)
                .tracking(1.2)

            HStack(spacing: 10) {
                launchFeatureChip(icon: "sparkles", title: "Wizard")
                launchFeatureChip(icon: "arrow.down.doc", title: "Import")
                launchFeatureChip(icon: "bolt.fill", title: "Digital Twin")
            }

            Text("Open a clean workspace shell, then keep everything in one place.")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.subtext)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var launchHeroMark: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .frame(width: 128, height: 128)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Theme.accent.opacity(0.34), lineWidth: 1.2)
                )
                .shadow(color: Theme.accent.opacity(animateLaunchHero ? 0.34 : 0.16), radius: animateLaunchHero ? 22 : 12, x: 0, y: 0)

            GoodebotLogoMark(width: 112, height: 112, cornerRadius: 24)
                .scaleEffect(animateLaunchHero ? 1.045 : 0.965)
                .rotationEffect(.degrees(animateLaunchHero ? 1.6 : -1.6))
        }
        .offset(y: animateLaunchHero ? -6 : 4)
    }

    private var launchHeroText: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("GOODEBOT TOOLCHAIN")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(Theme.accent)
                .tracking(1.4)
            Text("Goodebot")
                .font(.system(size: 58, weight: .black, design: .rounded))
                .foregroundColor(Theme.text)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
            Text("Create or import a workspace.")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Theme.subtext)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var launchCreateButton: some View {
        Button {
            presentCreateWizard()
        } label: {
            launchButtonCard(
                title: "Create",
                subtitle: "New workspace from the wizard.",
                icon: "sparkles.rectangle.stack.fill",
                accent: Theme.accent
            )
        }
        .buttonStyle(.plain)
    }

    private var launchImportButton: some View {
        Button {
            showImportChoiceDialog = true
        } label: {
            launchButtonCard(
                title: "Import",
                subtitle: "Import Goodecode or robot source.",
                icon: "square.and.arrow.down.on.square.fill",
                accent: Theme.accentMuted
            )
        }
        .buttonStyle(.plain)
    }

    private func launchButtonCard(title: String, subtitle: String, icon: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 38, weight: .black))
                    .foregroundStyle(accent, accent.opacity(0.5))
                    .symbolRenderingMode(.palette)
                Text(title)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(Theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Text(subtitle)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.subtext)
                .lineLimit(3)
            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Circle()
                    .fill(accent.opacity(0.9))
                    .frame(width: 8, height: 8)
                Text(title == "Create" ? "Start from scratch" : "Bring code in")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.subtext)
                Spacer(minLength: 0)
                Image(systemName: "arrow.right")
                    .font(.system(size: 13, weight: .black))
                    .foregroundColor(accent)
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            accent.opacity(0.24),
                            Theme.panel.opacity(0.96)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(accent.opacity(0.40), lineWidth: 1.2)
                )
        )
    }

    private func launchFeatureChip(icon: String, title: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .black))
                .foregroundColor(Theme.accent)
            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundColor(Theme.text)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.18))
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }

    private func launchMetricTile(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .black, design: .monospaced))
                .foregroundColor(Theme.subtext)
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundColor(Theme.text)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private func launchSpotlightCard(step: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(step)
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(Theme.accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Theme.accent.opacity(0.18))
                    )
                Text(title)
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundColor(Theme.text)
            }

            Text(body)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(Theme.subtext)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private var workspaceShell: some View {
        VStack(spacing: 16) {
            commandDeck
            workflowProgressionBar
            detailPane
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            workflowStatusRow
        }
        .padding(18)
        .frame(minWidth: 820, minHeight: 560)
    }

    private func presentCreateWizard() {
        if let error = model.primeDocumentsWorkspaceAccess() {
            setupErrorMessage = error
            showSetupError = true
            return
        }
        showCreateWizard = true
    }

    private func scheduleSplashLaunchWhenWindowReady() {
        splashLaunchTask?.cancel()
        splashLaunchTask = Task {
            let startTime = Date()
            while !Task.isCancelled {
                if await MainActor.run(body: { windowReadyForSplash() }) {
                    break
                }
                if Date().timeIntervalSince(startTime) >= splashWindowReadyTimeout {
                    break
                }
                try? await Task.sleep(nanoseconds: splashWindowReadyPollInterval)
            }
            guard !Task.isCancelled else { return }
            try? await Task.sleep(nanoseconds: UInt64(splashLaunchGracePeriod * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                guard initializedLaunchStateForSession else { return }
                startSplashSequence()
            }
        }
    }

    private func windowReadyForSplash() -> Bool {
        let candidateWindows = NSApp.windows.filter { $0.isVisible && !$0.isMiniaturized && $0.alphaValue > 0.98 }
        guard let window = candidateWindows.first(where: { $0.isKeyWindow || $0.isMainWindow }) ?? candidateWindows.first else {
            return false
        }

        guard window.frame.width > 200, window.frame.height > 200 else {
            return false
        }

        if shouldForceSplash {
            return window.styleMask.contains(.fullScreen)
        }

        return true
    }

    private var commandDeck: some View {
        HStack(spacing: 16) {
            GoodebotLogoMark(width: 56, height: 56, cornerRadius: 16)

            VStack(alignment: .leading, spacing: 4) {
                Text(model.workspaceName)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundColor(Theme.text)
                Text(workspaceSubtitle)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.subtext)
            }

            Spacer(minLength: 10)

            HStack(spacing: 10) {
                statusChip(title: "Projects", value: "\(model.projects.count)", tint: Theme.accentMuted)
                statusChip(title: "Mode", value: model.workspaceMode.displayName, tint: Theme.accent)
                statusChip(
                    title: "Save",
                    value: model.workspaceReady ? (model.workspaceHasUnsavedChanges ? "Unsaved" : "Saved") : "No Workspace",
                    tint: model.workspaceHasUnsavedChanges ? Theme.danger : Theme.accent
                )
                Button {
                    saveWorkspaceNow()
                } label: {
                    Label("Save", systemImage: "square.and.arrow.down.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                }
                .buttonStyle(GoodebotActionButtonStyle())
                .disabled(!model.workspaceReady)
                .keyboardShortcut("s", modifiers: [.command])
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Theme.panel.opacity(0.94),
                            Theme.panel.opacity(0.82)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
    }

    private var workspaceSubtitle: String {
        switch model.workspaceMode {
        case .none:
            return "Universal code writer + digital twin workspace"
        case .importedEZTemplate:
            return "Imported Goodecode workspace"
        case .importedGoodecode:
            return "Imported Goodecode workspace"
        case .createdInWizard:
            return "Created in Goodecode-first wizard"
        }
    }

    private var workflowRail: some View {
        let visibleSections = model.workspaceVisibleSections
        let currentStepIndex = visibleSections.firstIndex(of: model.currentSection) ?? 0
        let currentStep = visibleSections.isEmpty ? 1 : currentStepIndex + 1
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Workflow")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(Theme.text)
                    Text("Clean build path")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(Theme.subtext)
                }
                Spacer()
                Text("\(currentStep)/\(max(visibleSections.count, 1))")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.subtext)
            }

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(Array(visibleSections.enumerated()), id: \.element) { index, section in
                        WorkflowRailButton(
                            section: section,
                            displayStepNumber: index + 1,
                            isActive: model.currentSection == section
                        ) {
                            model.currentSection = section
                        }
                    }
                }
            }
            .frame(maxHeight: .infinity)
        }
        .padding(12)
        .frame(width: 282)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.sidebar.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
        )
    }

    private var workflowStatusRow: some View {
        HStack(spacing: 12) {
            statusChip(title: "Drive", value: model.driveControlMode.displayName, tint: Theme.accentMuted)
            statusChip(title: "Brain", value: model.brainDetected ? "Connected" : "Disconnected", tint: model.brainDetected ? Theme.accent : Theme.danger)
            if model.workspaceReady {
                Text(model.workspaceSaveStatus)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(Theme.subtext)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(.horizontal, 8)
    }

    private var workflowProgressionBar: some View {
        let visibleSections = model.workspaceVisibleSections
        let currentStepIndex = visibleSections.firstIndex(of: model.currentSection) ?? 0

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(Array(visibleSections.enumerated()), id: \.element) { index, section in
                    HStack(spacing: 0) {
                        WorkflowProgressionButton(
                            section: section,
                            displayStepNumber: index + 1,
                            isActive: model.currentSection == section,
                            isComplete: index < currentStepIndex
                        ) {
                            model.currentSection = section
                        }

                        if index < visibleSections.count - 1 {
                            Rectangle()
                                .fill(index < currentStepIndex ? Theme.accent : Color.white.opacity(0.16))
                                .frame(width: 34, height: 3)
                                .padding(.horizontal, 8)
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
        }
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.panel.opacity(0.88))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }

    private struct WorkflowProgressionButton: View {
        let section: AppSection
        let displayStepNumber: Int
        let isActive: Bool
        let isComplete: Bool
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(spacing: 9) {
                    ZStack {
                        Circle()
                            .fill(stepFill)
                            .frame(width: 34, height: 34)
                        Image(systemName: section.symbolName)
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(isActive || isComplete ? Theme.text : Theme.subtext)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text("Step \(displayStepNumber)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(Theme.subtext)
                        Text(section.shortTitle)
                            .font(.system(size: 13, weight: .black, design: .rounded))
                            .foregroundColor(isActive ? Theme.text : Theme.subtext)
                            .lineLimit(1)
                            .minimumScaleFactor(0.68)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    Capsule(style: .continuous)
                        .fill(isActive ? Theme.accent.opacity(0.20) : Color.white.opacity(0.05))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(isActive ? Theme.accent.opacity(0.9) : Color.white.opacity(0.10), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }

        private var stepFill: Color {
            if isComplete {
                return Theme.accent.opacity(0.85)
            }
            if isActive {
                return Theme.accentMuted.opacity(0.65)
            }
            return Color.white.opacity(0.08)
        }
    }

    private struct WorkflowRailButton: View {
        let section: AppSection
        let displayStepNumber: Int
        let isActive: Bool
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(spacing: 10) {
                    Text("\(displayStepNumber)")
                        .font(.system(size: 15, weight: .black, design: .monospaced))
                        .foregroundColor(isActive ? Theme.text : Theme.subtext)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(isActive ? Theme.accent.opacity(0.35) : Color.white.opacity(0.08))
                        )

                    Image(systemName: section.symbolName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(isActive ? Theme.text : Theme.subtext)

                    Text(section.shortTitle)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(isActive ? Theme.text : Theme.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isActive ? Theme.accent.opacity(0.18) : Color.white.opacity(0.04))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isActive ? Theme.accent.opacity(0.9) : Color.white.opacity(0.1), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var detailPane: some View {
        sectionView
            .id(model.currentSection)
            .font(.system(size: 16, weight: .medium, design: .rounded))
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Theme.panel.opacity(0.94))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .overlay(alignment: .topLeading) {
                        Capsule(style: .continuous)
                            .fill(LinearGradient(colors: [Theme.accent, Theme.accentMuted], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 180, height: 4)
                            .padding(.leading, 16)
                            .padding(.top, 10)
                    }
                    .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
            )
    }

    @ViewBuilder
    private var sectionView: some View {
        switch model.currentSection {
        case .home:
            HomeView()
        case .personalization:
            GoodebotPersonalizationView()
        case .repository:
            GitHubView()
        case .portMap:
            PortMapView()
        case .controllerMapping:
            ControllerMappingView()
        case .goodecode:
            GoodecodeView()
        case .digitalTwin:
            DigitalFieldView()
        case .buildUpload:
            BuildUploadView()
        case .settings:
            SettingsView()
        }
    }

    private func statusChip(title: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.subtext)
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(Theme.text)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(tint.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(tint.opacity(0.68), lineWidth: 1)
                )
        )
    }

    private func saveWorkspaceNow() {
        if let error = model.saveCurrentWorkspaceState() {
            setupErrorMessage = error
            showSetupError = true
        }
    }

    private func chooseImportItems(
        prompt: String,
        message: String,
        canChooseFiles: Bool,
        canChooseDirectories: Bool,
        allowsMultipleSelection: Bool
    ) -> [URL] {
        let panel = NSOpenPanel()
        panel.canChooseFiles = canChooseFiles
        panel.canChooseDirectories = canChooseDirectories
        panel.allowsMultipleSelection = allowsMultipleSelection
        panel.prompt = prompt
        panel.message = message

        guard panel.runModal() == .OK else {
            return []
        }

        return panel.urls
    }

    private func importProsWorkspace() {
        let picked = chooseImportItems(
            prompt: "Import Robot Workspace",
            message: "Select a robot project folder, project file, folder containing robot projects, or zip archive.",
            canChooseFiles: true,
            canChooseDirectories: true,
            allowsMultipleSelection: false
        )
        guard let selection = picked.first else {
            return
        }

        importPreparationTitle = "Preparing Goodecode Import"
        importPreparationDetail = "Scanning workspace."
        showImportPreparationOverlay = true

        model.prepareProsImportPlan(from: selection.path) { result in
            showImportPreparationOverlay = false
            switch result {
            case .failure(let error):
                setupErrorMessage = error.message
                showSetupError = true
            case .success(let plan):
                prosImportPlan = plan
            }
        }
    }

    private func importGoodecodeWorkspace() {
        let picked = chooseImportItems(
            prompt: "Import Goodecode",
            message: "Select a Goodecode folder, Python project, `.goode.py` file, or `goodecode.toml` file.",
            canChooseFiles: true,
            canChooseDirectories: true,
            allowsMultipleSelection: false
        )
        guard let selection = picked.first else {
            return
        }

        importPreparationTitle = "Preparing Goodecode Import"
        importPreparationDetail = "Scanning workspace."
        showImportPreparationOverlay = true

        model.prepareGoodecodeImportPlan(from: selection.path) { result in
            showImportPreparationOverlay = false
            switch result {
            case .failure(let error):
                setupErrorMessage = error.message
                showSetupError = true
            case .success(let plan):
                let error = model.importGoodecodeImportPlan(plan)
                if error != nil {
                    setupErrorMessage = error ?? "Could not import workspace."
                    showSetupError = true
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    transitionToWorkspaceShell(after: 0.0)
                }
            }
        }
    }

    private func importVEXcodeWorkspace() {
        let picked = chooseImportItems(
            prompt: "Convert Robot Source",
            message: "Select one or more robot source files, or choose folders to scan for robot sources.",
            canChooseFiles: true,
            canChooseDirectories: true,
            allowsMultipleSelection: true
        )
        guard !picked.isEmpty else {
            return
        }

        importPreparationTitle = "Preparing Goodecode Source"
        importPreparationDetail = "Scanning files."
        showImportPreparationOverlay = true

        model.prepareVEXcodeImportPlan(from: picked.map(\.path)) { result in
            showImportPreparationOverlay = false
            switch result {
            case .failure(let error):
                setupErrorMessage = error.message
                showSetupError = true
            case .success(let plan):
                vexcodeImportPlan = plan
            }
        }
    }

    private func scanMacForImportableProjects() {
        importPreparationTitle = "Scanning This Mac"
        importPreparationDetail = "Finding Goodecode folders, robot project folders, and VEX-style source files."
        showImportPreparationOverlay = true

        model.prepareComputerImportScan { candidates in
            showImportPreparationOverlay = false
            scannedImportCandidates = candidates
            showComputerImportScanSheet = true
        }
    }

    private func transitionToWorkspaceShell(
        after delay: TimeInterval = 0,
        initialSection: AppSection? = nil
    ) {
        let reveal = {
            model.currentSection = initialSection ?? defaultWorkspaceLandingSection
            hasSeenLaunchPad = true
            bypassLaunchPadForSession = false
        }

        if delay > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: reveal)
        } else {
            DispatchQueue.main.async(execute: reveal)
        }
    }
}
