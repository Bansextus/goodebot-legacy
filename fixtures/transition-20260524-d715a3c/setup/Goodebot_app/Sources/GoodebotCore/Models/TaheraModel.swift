import Foundation

open class TaheraModel {
    // Build channels let the same model run packaged releases, dev builds, and unknown local builds.
    public enum BuildChannel: String {
        case commercial
        case dev
        case unknown
    }

    public enum ProjectOperation: String {
        case build = "Build"
        case upload = "Upload"
        case buildUpload = "Build + Upload"
    }

    public enum ProjectOperationState {
        case idle
        case running(ProjectOperation)
        case success(ProjectOperation)
        case failed(ProjectOperation, Int32)
    }

    public struct OperationErrorInfo: Identifiable {
        public let id = UUID()
        public let title: String
        public let message: String

        public init(title: String, message: String) {
            self.title = title
            self.message = message
        }
    }

    public enum RepoOperationState: Equatable {
        case idle
        case running
        case success
        case failed
    }

    public struct SourceSyntaxCheckResult {
        public let success: Bool
        public let exitCode: Int32
        public let summary: String
        public let details: String

        public init(success: Bool, exitCode: Int32, summary: String, details: String) {
            self.success = success
            self.exitCode = exitCode
            self.summary = summary
            self.details = details
        }
    }

    public struct UserFacingError: Error {
        public let message: String

        public init(_ message: String) {
            self.message = message
        }
    }

    private struct GitHubAuthStatusResponse: Decodable {
        let hosts: [String: [GitHubAuthHost]]
    }

    private struct GitHubAuthHost: Decodable {
        let state: String
        let active: Bool?
        let host: String?
        let login: String?
        let tokenSource: String?
        let scopes: String?
        let gitProtocol: String?
    }

    public struct VEXcodeImportCandidate: Identifiable {
        // Import candidates keep source paths and scanned hardware together until the review UI accepts them.
        public var id: String
        public var displayName: String
        public var primarySourcePath: String
        public var sourceRootPath: String
        public var sourceFilePaths: [String]
        public var sourceKind: String
        public var detectedMotors: [ProsDetectedMotor]
        public var detectedPneumatics: [ProsDetectedPneumatic]

        public init(
            id: String,
            displayName: String,
            primarySourcePath: String,
            sourceRootPath: String,
            sourceFilePaths: [String],
            sourceKind: String,
            detectedMotors: [ProsDetectedMotor],
            detectedPneumatics: [ProsDetectedPneumatic] = []
        ) {
            self.id = id
            self.displayName = displayName
            self.primarySourcePath = primarySourcePath
            self.sourceRootPath = sourceRootPath
            self.sourceFilePaths = sourceFilePaths
            self.sourceKind = sourceKind
            self.detectedMotors = detectedMotors
            self.detectedPneumatics = detectedPneumatics
        }
    }

    public struct VEXcodeImportPlan: Identifiable {
        public let id: String
        public let suggestedWorkspaceName: String
        public let selectionRootPath: String
        public let candidates: [VEXcodeImportCandidate]

        public init(
            id: String,
            suggestedWorkspaceName: String,
            selectionRootPath: String,
            candidates: [VEXcodeImportCandidate]
        ) {
            self.id = id
            self.suggestedWorkspaceName = suggestedWorkspaceName
            self.selectionRootPath = selectionRootPath
            self.candidates = candidates
        }
    }

    public struct ProsImportCandidate: Identifiable {
        public var id: String { relativePath }
        public var displayName: String
        public var relativePath: String
        public var projectRootPath: String
        public var sourceFileCount: Int
        public var detectedMotors: [ProsDetectedMotor]
        public var detectedPneumatics: [ProsDetectedPneumatic]
        public var detectedInterBrainLinks: [ProsInterBrainLink]
        public var inferredADILinks: [GoodebotADILink]
        public var isHydrated: Bool

        public init(
            displayName: String,
            relativePath: String,
            projectRootPath: String,
            sourceFileCount: Int,
            detectedMotors: [ProsDetectedMotor],
            detectedPneumatics: [ProsDetectedPneumatic],
            detectedInterBrainLinks: [ProsInterBrainLink] = [],
            inferredADILinks: [GoodebotADILink] = [],
            isHydrated: Bool = true
        ) {
            self.displayName = displayName
            self.relativePath = relativePath
            self.projectRootPath = projectRootPath
            self.sourceFileCount = sourceFileCount
            self.detectedMotors = detectedMotors
            self.detectedPneumatics = detectedPneumatics
            self.detectedInterBrainLinks = detectedInterBrainLinks
            self.inferredADILinks = inferredADILinks
            self.isHydrated = isHydrated
        }
    }

    public struct ProsImportPlan: Identifiable {
        public let id: String
        public let selectionRootPath: String
        public let importRootPath: String
        public let suggestedWorkspaceName: String
        public let candidates: [ProsImportCandidate]

        public init(
            id: String,
            selectionRootPath: String,
            importRootPath: String,
            suggestedWorkspaceName: String,
            candidates: [ProsImportCandidate]
        ) {
            self.id = id
            self.selectionRootPath = selectionRootPath
            self.importRootPath = importRootPath
            self.suggestedWorkspaceName = suggestedWorkspaceName
            self.candidates = candidates
        }
    }

    public struct GoodecodeImportPlan: Identifiable {
        public let id: String
        public let selectionRootPath: String
        public let workspaceRootPath: String
        public let goodecodeRootPath: String
        public let workspaceName: String
        public let manifestPath: String
        public let pythonFiles: [GoodebotSourceFileEntry]
        public let detectedMotors: [ProsDetectedMotor]
        public let detectedMotorStatus: String
        public let runtimeArtifactPath: String
        public let runtimeStatus: String
        public let runtimePreview: String

        public init(
            id: String,
            selectionRootPath: String,
            workspaceRootPath: String,
            goodecodeRootPath: String,
            workspaceName: String,
            manifestPath: String,
            pythonFiles: [GoodebotSourceFileEntry],
            detectedMotors: [ProsDetectedMotor],
            detectedMotorStatus: String,
            runtimeArtifactPath: String,
            runtimeStatus: String,
            runtimePreview: String
        ) {
            self.id = id
            self.selectionRootPath = selectionRootPath
            self.workspaceRootPath = workspaceRootPath
            self.goodecodeRootPath = goodecodeRootPath
            self.workspaceName = workspaceName
            self.manifestPath = manifestPath
            self.pythonFiles = pythonFiles
            self.detectedMotors = detectedMotors
            self.detectedMotorStatus = detectedMotorStatus
            self.runtimeArtifactPath = runtimeArtifactPath
            self.runtimeStatus = runtimeStatus
            self.runtimePreview = runtimePreview
        }
    }

    public struct ProsInterBrainLink: Identifiable, Hashable {
        public enum Direction: String, Hashable {
            case tx = "TX"
            case rx = "RX"
        }

        public var id: String {
            "\(direction.rawValue)-\(port)-\(label)-\(sourcePath)"
        }

        public let port: Int
        public let label: String
        public let direction: Direction
        public let sourcePath: String

        public init(port: Int, label: String, direction: Direction, sourcePath: String) {
            self.port = port
            self.label = label
            self.direction = direction
            self.sourcePath = sourcePath
        }
    }

    private enum DetectedADIEndpointMode {
        case input
        case output
        case unknown
    }

    private struct DetectedADIEndpoint {
        let name: String
        let port: GoodebotADIPort
        let mode: DetectedADIEndpointMode
        let sourcePath: String
        let line: Int

        var id: String {
            "\(sourcePath):\(line):\(name):\(port.rawValue)"
        }
    }

    private enum PerformanceCacheScope: CaseIterable {
        case workspaceDiscovery
        case selectedProject
        case portMap
        case controllerMapping
        case plannerMapping
        case hardwareScan
        case goodecodeIndex
        case autonIndex
        case brainPreview
        case blueprint
        case personilization
    }

    private struct CachedSourceIndex {
        let signature: String
        let files: [GoodebotSourceFileEntry]
    }

    private struct CachedSourcePreview {
        let signature: String
        let preview: GoodebotSourceFilePreview
    }

    private struct CachedBrainScreenPreview {
        let signature: String
        let preview: GoodebotBrainScreenPreview
    }

    private struct CachedAutonMenuPayload {
        let signature: String
        let entries: [GoodebotAutonMenuEntry]
        let virtualDefaultSlot: Int
        let sdDefaultSlot: Int
        let status: String
    }

    private struct CachedAutonPreviewPayload {
        let signature: String
        let preview: GoodebotAutonPreviewSnapshot
    }

    private struct ResolvedProsImportSelection {
        let displaySelectionPath: String
        let importRootPath: String
        let suggestedWorkspaceName: String
    }

    private struct GoodecodeRuntimeArtifact {
        let workspaceName: String
        let workspaceMode: String
        let generatedAtISO8601: String
        let primaryScriptRelativePath: String
        let brainIcon: String
        let slotName: String
        let pythonFiles: [String]
        let screenLines: [String]
        let summaryLines: [String]
        let basicSteps: [String]
    }

    private struct ProsImportPreviewScanResult {
        let sourceFileCount: Int
        let motors: [ProsDetectedMotor]
        let motorStatus: String
        let pneumatics: [ProsDetectedPneumatic]
        let smartLinks: [ProsInterBrainLink]
        let adiEndpoints: [DetectedADIEndpoint]
    }

    private struct CachedHardwareScan {
        let signature: String
        let result: ProsImportPreviewScanResult
    }

    @CorePublished public var currentSection: AppSection = .home
    @CorePublished public var repoPath: String = ""
    @CorePublished public var outputLog: String = ""
    @CorePublished public var isBusy: Bool = false
    @CorePublished public var readmeContent: String = ""
    @CorePublished public var manualContent: String = ""
    @CorePublished public var workspaceReady: Bool = false
    @CorePublished public var workspaceMode: GoodebotWorkspaceMode = .none
    @CorePublished public var workspaceName: String = "Goodebot"
    @CorePublished public var repositorySelectionStatus: String = ""
    @CorePublished public var workspaceHasUnsavedChanges: Bool = false
    @CorePublished public var workspaceSaveStatus: String = "All changes saved."
    @CorePublished public var workspacePerformanceStatus: String = "Responsive"
    @CorePublished public var workspaceAnalysisStatus: String = "Idle"
    @CorePublished public var workspaceLoadPhase: GoodebotWorkspaceLoadPhase = .idle
    @CorePublished public var workspacePerformanceSnapshot = GoodebotWorkspacePerformanceSnapshot()
    @CorePublished public var workspaceVisibleSections: [AppSection] = AppSection.flowOrder
    @CorePublished public var workspaceBlueprintSnapshot: GoodebotWorkspaceBlueprint?
    @CorePublished public var workspacePersonilizationSnapshot = TaheraModel.emptyWorkspacePersonilization()

    @CorePublished public var projects: [ProsProject] = TaheraModel.defaultProjects()
    @CorePublished public var detectedMotorsByProject: [String: [ProsDetectedMotor]] = [:]
    @CorePublished public var detectedMotorStatusByProject: [String: String] = [:]

    @CorePublished public var sdPath: String = "/Volumes/MICROBONK"
    @CorePublished public var sdMounted: Bool = false

    @CorePublished public var brainDetected: Bool = false
    @CorePublished public var brainPort: String = ""

    @CorePublished public var portMap: PortMap = PortMap()
    @CorePublished public var portMapStatus: String = ""
    @CorePublished public var portMapProjectRelativePath: String = ""
    @CorePublished public var driveControlMode: DriveControlMode = .tank
    @CorePublished public var driveInverted: Bool = true
    @CorePublished public var driveSpeed: Int = 127
    @CorePublished public var intakeSpeed: Int = 127
    @CorePublished public var outakeSpeed: Int = 127
    @CorePublished public var controllerMapping: [ControllerAction: ControllerButton] = [:]
    @CorePublished public var controllerMappingStatus: String = ""
    @CorePublished public var controllerMappingProgram: ControllerMappingProgram = .goodebotSequence
    @CorePublished public var plannerDriveControlMode: DriveControlMode = .arcade2
    @CorePublished public var plannerDriveInverted: Bool = true
    @CorePublished public var plannerDriveSpeed: Int = 127
    @CorePublished public var plannerIntakeSpeed: Int = 127
    @CorePublished public var plannerOutakeSpeed: Int = 127
    @CorePublished public var plannerControllerMapping: [PlannerControllerAction: ControllerButton] =
        Dictionary(uniqueKeysWithValues: PlannerControllerAction.allCases.map { ($0, $0.defaultButton) })
    @CorePublished public var plannerControllerMappingStatus: String = ""
    @CorePublished public var buildAllInProgress: Bool = false
    @CorePublished public var uploadAllInProgress: Bool = false
    @CorePublished public var buildUploadAllInProgress: Bool = false
    @CorePublished public var bulkOperationStatus: String = "Idle"

    // Password wall for repository settings/GitHub tools.
    @CorePublished public var repoSettingsUnlocked: Bool = false
    @CorePublished public var repoSettingsPasswordConfigured: Bool = false
    @CorePublished public var repoSettingsPasswordInput: String = ""
    @CorePublished public var repoSettingsNewPassword: String = ""
    @CorePublished public var repoSettingsNewPasswordConfirm: String = ""
    @CorePublished public var repoSettingsAuthError: String = ""

    @CorePublished public var gitCommitMessage: String = ""
    @CorePublished public var gitTag: String = ""
    @CorePublished public var gitTagMessage: String = ""
    @CorePublished public var gitReleaseTitle: String = ""
    @CorePublished public var gitReleaseNotes: String = ""
    @CorePublished public var githubToken: String = ""
    @CorePublished public var releaseLog: String = ""
    @CorePublished public var deployLog: String = ""
    @CorePublished public var releaseStatusMessage: String = ""
    @CorePublished public var releaseStatusIsSuccess: Bool = false
    @CorePublished public var gitCommitState: RepoOperationState = .idle
    @CorePublished public var gitPushState: RepoOperationState = .idle
    @CorePublished public var gitTagState: RepoOperationState = .idle
    @CorePublished public var gitTagPushState: RepoOperationState = .idle
    @CorePublished public var gitReleaseState: RepoOperationState = .idle
    @CorePublished public var projectOperationState: [String: ProjectOperationState] = [:]

    @CorePublished public var githubDisplayName: String = ""
    @CorePublished public var githubEmail: String = ""
    @CorePublished public var githubUsername: String = ""
    @CorePublished public var githubAuthLoggedIn: Bool = false
    @CorePublished public var githubAuthStatus: String = ""
    @CorePublished public var githubAuthDeviceCode: String = ""
    @CorePublished public var githubAuthVerificationURL: String = ""
    @CorePublished public var githubAuthScopes: String = ""
    @CorePublished public var githubAuthTokenSource: String = ""
    @CorePublished public var githubAuthLoginInProgress: Bool = false
    @CorePublished public var githubCreateRepoName: String = ""
    @CorePublished public var githubCreateRepoPrivate: Bool = false
    @CorePublished public var githubCreateRepoStatus: String = ""
    @CorePublished public var githubCreateRepoInProgress: Bool = false
    public var fileSystem: FileSystemProvider
    public var fileDialogProvider: FileDialogProvider?
    public var controllerInputProvider: ControllerInputProvider?

    private let repoSettingsPasswordDefaultsKey = "goodebot.repoSettingsPassword"
    private let githubDisplayNameDefaultsKey = "goodebot.githubDisplayName"
    private let githubEmailDefaultsKey = "goodebot.githubEmail"
    private let generatedProjectFooterText = "Bansextus(343B); : Goodebot"
    private let controllerMappingFileName = "controller_mapping.txt"
    private let portMapFileName = "port_map.txt"
    private let personilizationFileName = "personilization.txt"
    private let workspaceBlueprintFileName = "goodebot_workspace_blueprint.json"
    private let setupSeenDefaultsKey = "goodebot.hasSeenUnifiedSetup"
    private let lastRepoPathDefaultsKey = "goodebot.lastRepoPath"
    private let autoSaveDefaultsKey = "goodebot.autoSaveEnabled"
    private let readmeFeatureEnabled = false
    private let busyQueue = DispatchQueue(label: "TaheraModel.BusyQueue")
    private let workspaceWarmupQueue = DispatchQueue(label: "TaheraModel.WorkspaceWarmup", qos: .userInitiated)
    private let contentLoadQueue = DispatchQueue(label: "TaheraModel.ContentLoad", qos: .utility)
    private let hardwareScanCacheLock = NSLock()
    private let maxOutputLogCharacters = 120_000
    private let maxDeployLogCharacters = 120_000
    private let buildTimeoutSeconds: TimeInterval = 900
    private let uploadTimeoutSeconds: TimeInterval = 300
    private let prosProjectFileName = "project.pros"
    private let motorScanFileExtensions: Set<String> = ["c", "cc", "cpp", "cxx", "h", "hh", "hpp", "hxx", "py", "v5cpp", "v5python"]
    private let motorScanSkippedDirectoryNames: Set<String> = [
        ".git",
        ".build",
        ".swiftpm",
        ".vscode",
        "vscode",
        ".idea",
        ".venv",
        "build",
        "bin",
        "dist",
        "deploy_bridge",
        "out",
        "target",
        "node_modules",
        "original",
        "pros",
        "lemlib",
        "fmt",
        "units",
        "include",
        "lemlog",
        "hot-cold-asset",
        "disabled_src",
        "lemlib_disabled",
        "venv",
        "__pycache__",
        "cmake-build-debug",
        "cmake-build-release"
    ]
    private let motorScanIgnoredFileSuffixes = [".bak", ".disabled", "_bmp.cpp"]
    private let goodecodeReadableExtensions: Set<String> = [
        "c", "cc", "cpp", "cxx",
        "h", "hh", "hpp", "hxx",
        "py", "lua",
        "v5cpp", "v5python",
        "json", "txt", "md", "yaml", "yml", "ini", "cfg", "cmake", "mk", "toml"
    ]
    private let goodecodeReadableFileNames: Set<String> = [
        "makefile",
        "project.pros",
        "controller_mapping.txt",
        "port_map.txt"
    ]
    private let goodecodeSkippedDirectoryNames: Set<String> = [
        ".git",
        ".vscode",
        ".idea",
        ".cache",
        ".build",
        ".swiftpm",
        ".venv",
        "bin",
        "build",
        "dist",
        "deploy_bridge",
        "out",
        "target",
        "node_modules",
        "venv",
        "__pycache__",
        "static",
        "cmake-build-debug",
        "cmake-build-release",
        "DerivedData"
    ]
    private let goodecodeMaxPreviewBytes = 1_600_000
    private let goodecodeSyntaxHighlightingByteThreshold = 250_000
    private let goodecodeSyntaxHighlightingLineThreshold = 4_000
    private var workspaceDirtyReasons: Set<String> = []
    private var pendingWorkspaceBlueprintDraft: GoodebotWorkspaceBlueprint?
    private var cachedCurrentWorkspaceBlueprint: GoodebotWorkspaceBlueprint?
    private var cachedCurrentWorkspaceBlueprintSignature: String = ""
    private var cachedCurrentWorkspacePersonalization: GoodebotWorkspacePersonalization?
    private var cachedCurrentWorkspacePersonalizationSignature: String = ""
    private var pendingDerivedWorkspaceRefreshSources: [String] = []
    private var bulkWorkspaceRefreshDepth = 0
    private var workspaceWarmupGeneration = 0
    private var deferLiveWorkspaceDerivation = false
    private var mainThreadStallMonitorTimer: DispatchSourceTimer?
    private var lastRecordedMainThreadStallBucket = -1
    private var prosProjectDirectoryCache: [String: Bool] = [:]
    private var resolvedProjectPathCache: [String: String] = [:]
    private var missingResolvedProjectPathKeys: Set<String> = []
    private var cachedWorkspaceCapabilitiesByProject: [String: GoodebotWorkspaceCapabilities] = [:]
    private var cachedWorkspaceCapabilitiesSignatures: [String: String] = [:]
    private var cachedProjectRoles: [String: GoodebotProjectRole] = [:]
    private var cachedProjectRoleSignatures: [String: String] = [:]
    private var cachedInterBrainLinksByProject: [String: [ProsInterBrainLink]] = [:]
    private var cachedInterBrainLinkSignatures: [String: String] = [:]
    private var cachedProsImportPreviewCandidates: [String: ProsImportCandidate] = [:]
    private var cachedProsImportPreviewSignatures: [String: String] = [:]
    private var cachedHardwareScansByProjectRoot: [String: CachedHardwareScan] = [:]
    private var cachedEffectivePortMapsByProject: [String: PortMap] = [:]
    private var cachedEffectivePortMapSignatures: [String: String] = [:]
    private var cachedProjectPersonalizations: [String: GoodebotProjectPersonalization] = [:]
    private var cachedProjectPersonalizationSignatures: [String: String] = [:]
    private var cachedSourceIndicesByProject: [String: CachedSourceIndex] = [:]
    private var cachedSourcePreviewsByPath: [String: CachedSourcePreview] = [:]
    private var cachedBrainScreenPreviewsByProject: [String: CachedBrainScreenPreview] = [:]
    private var cachedAutonMenuPayloadsByWorkspace: [String: CachedAutonMenuPayload] = [:]
    private var cachedAutonPreviewsByPath: [String: CachedAutonPreviewPayload] = [:]
    private let prosImportArchiveExtension = "zip"
    private let prosMotorDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?:pros::)?Motor\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?:=\s*(?:pros::)?Motor)?\s*\(\s*([^,\)\n]+)"#
    )
    private let prosMotorGroupDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?:pros::)?MotorGroup\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?:=\s*(?:pros::)?MotorGroup)?\s*\(\s*\{([^}]*)\}"#
    )
    private let ezDriveDeclarationRegex = try! NSRegularExpression(
        pattern: #"ez::Drive\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(\s*\{([^}]*)\}\s*,\s*\{([^}]*)\}"#
    )
    private let vexcodeMotorDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*(?:vex::)?motor\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?:vex::)?motor\s*\(([^)\n]+)\)"#
    )
    private let vexcodePythonMotorDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*Motor\s*\(([^)\n]+)\)"#
    )
    private let goodecodeMotorStartRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*ctx\.motor\s*\("#
    )
    private let goodecodeMotorGroupStartRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*ctx\.motor_group\s*\("#
    )
    private let goodecodeInlineMotorStartRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*ctx\.motor\s*\("#
    )
    private let goodecodeInlineMotorGroupStartRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*ctx\.motor_group\s*\("#
    )
    private let vexcodePneumaticDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*(?:vex::)?digital_out\s+([A-Za-z_][A-Za-z0-9_]*)\s*(?:=\s*(?:vex::)?digital_out)?\s*\(([^)\n]+)\)"#
    )
    private let vexcodePythonPneumaticDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*DigitalOut\s*\(([^)\n]+)\)"#
    )
    private let vexcodeMotorGroupStartRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*(?:(?:vex::)?motor_group\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(?:(?:vex::)?motor_group|MotorGroup)\s*\("#
    )
    private let prosADIDeclarationRegex = try! NSRegularExpression(
        pattern: #"(?mi)^\s*(?:pros::)?(?:(?:adi::))?(DigitalOut|DigitalIn|AnalogIn|AnalogOut|Potentiometer|Encoder|Ultrasonic|Gyro|Button|LimitSwitch|LineSensor|ADIDigitalOut|ADIDigitalIn|ADIAnalogIn|ADIAnalogOut|ADIPotentiometer|ADIEncoder|ADIUltrasonic|ADIGyro|ADIButton|ADILimitSwitch|ADILineSensor)\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)\n]+)\)"#
    )
    private var busyCount = 0
    private var detectedADIEndpointsByProject: [String: [DetectedADIEndpoint]] = [:]
    public var virtualBrain: VirtualBrainCore
    public let exactBrain = ExactV5Backend()
    public let buildChannel: BuildChannel
    public let buildStamp: String

    public init(
        virtualBrain: VirtualBrainCore = VirtualBrainCore(),
        fileSystem: FileSystemProvider = DefaultFileSystemProvider()
    ) {
        self.virtualBrain = virtualBrain
        self.fileSystem = fileSystem
        buildChannel = Self.detectBuildChannel()
        buildStamp = Self.detectBuildStamp()
        Self.migratePreferencesFromStampedBundleIDsIfNeeded()
        repoPath = resolveInitialRepoPath()
        if !repoPath.isEmpty {
            normalizeProjectPathsForCurrentRepo()
        }
        loadRepositorySettingsDefaults()
        refreshPortMapSelection()
        appendLog("Workspace: \(repoPath.isEmpty ? "<create/import launch>" : repoPath)")
        appendLog("Build channel: \(buildChannel.rawValue)")
        if !buildStamp.isEmpty {
            appendLog("Build stamp: \(buildStamp)")
        }
        if Self.forceCreateImportLaunch() {
            appendLog("Startup mode: create/import")
        }
        startMainThreadStallMonitor()
        refreshSDStatus()
        refreshBrainStatus()
        if repoPath.isEmpty {
            readmeContent = "Open or create a workspace to load README.md."
            manualContent = "Open or create a workspace to load MANUAL.md."
        } else {
            loadReadme()
            loadManual()
            loadPortMapFromRepoIfAvailable()
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "repo")
            virtualBrain.setDefaultVirtualSDPath(for: repoPath)
            workspaceReady = true
        }
        if buildChannel == .dev && !repoPath.isEmpty {
            // Dev builds can skip the installer only when a real workspace was
            // restored. An empty repoPath must still show Create/Import instead
            // of a blank workflow shell.
            workspaceReady = true
            workspaceMode = .none
        }
        publishWorkspaceSnapshots(sourceName: "startup")
    }

    public var autoSaveEnabled: Bool {
        UserDefaults.standard.bool(forKey: autoSaveDefaultsKey)
    }

    private func setAutoSaveEnabled(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: autoSaveDefaultsKey)
    }

    private func persistRepoPath(_ path: String) {
        UserDefaults.standard.set(path, forKey: lastRepoPathDefaultsKey)
    }

    private func clearPersistedRepoPath() {
        UserDefaults.standard.removeObject(forKey: lastRepoPathDefaultsKey)
    }

    private static func migratePreferencesFromStampedBundleIDsIfNeeded() {
        let stableBundleID = "com.goodebot.control.40"
        let defaults = UserDefaults.standard
        let preferencesURL = FileManager.default
            .homeDirectoryForCurrentUser
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Preferences", isDirectory: true)

        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: preferencesURL,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        let prefix = "\(stableBundleID)."
        let suffix = ".plist"
        let candidates = entries
            .filter { url in
                let name = url.lastPathComponent
                return name.hasPrefix(prefix)
                    && name.hasSuffix(suffix)
                    && name != "\(stableBundleID).plist"
            }
            .sorted { lhs, rhs in
                let lhsDate = (try? lhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let rhsDate = (try? rhs.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return lhsDate > rhsDate
            }

        guard let candidate = candidates.first,
              defaults.string(forKey: "goodebot.migratedPreferencesFrom") != candidate.lastPathComponent else {
            return
        }

        let stablePreferencesURL = preferencesURL.appendingPathComponent("\(stableBundleID).plist")
        let stableDate = (try? stablePreferencesURL.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
        let candidateDate = (try? candidate.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
        let stableRepoPath = defaults.string(forKey: "goodebot.lastRepoPath")?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let shouldOverwriteStableValues = stableRepoPath.isEmpty || candidateDate > stableDate

        let keysToMigrate = [
            "goodebot.lastRepoPath",
            "goodebot.hasSeenUnifiedSetup",
            "goodebot.autoSaveEnabled",
            "Goodebot.Settings.ShowSplash",
            "Goodebot.Settings.AutoRefreshHome",
            "Goodebot.Settings.ShowHomeOutput",
            "Goodebot.Settings.IntroSoundID",
            "Goodebot.Theme.Palette",
            "Goodebot.GoodecodeStudioPane",
            "goodecode.opensTaheraTemplateOnAppear",
            "Goodebot.Home.TeamCredits",
            "Goodebot.Home.CreditRankingOrder"
        ]

        guard let payload = NSDictionary(contentsOf: candidate) as? [String: Any],
              payload["goodebot.lastRepoPath"] != nil || payload["goodebot.hasSeenUnifiedSetup"] != nil else {
            return
        }

        for key in keysToMigrate {
            if shouldOverwriteStableValues || defaults.object(forKey: key) == nil,
               let value = payload[key] {
                defaults.set(value, forKey: key)
            }
        }
        defaults.set(candidate.lastPathComponent, forKey: "goodebot.migratedPreferencesFrom")
        defaults.synchronize()
    }

    private func retireCreateImportInstallerIfNeeded(for workspacePath: String? = nil) {
        let candidate = normalizedPath((workspacePath ?? repoPath).trimmingCharacters(in: .whitespacesAndNewlines))
        guard repoLooksLikeTahera(candidate) else {
            return
        }
        persistRepoPath(candidate)
        UserDefaults.standard.set(true, forKey: setupSeenDefaultsKey)
    }

    public var hasRetiredCreateImportInstaller: Bool {
        return resolvedInstalledWorkspacePathCandidate() != nil
    }

    public func currentWorkspaceGameProfile() -> GoodebotWorkspaceGameProfile {
        if workspaceMode == .importedEZTemplate, workspaceBlueprintSnapshot == nil {
            return .genericV5
        }
        return workspaceBlueprintSnapshot?.gameProfile
            ?? currentWorkspaceBlueprint()?.gameProfile
            ?? .genericV5
    }

    private func projectNameOverridesKey(for path: String) -> String {
        let normalized = normalizedPath(path)
        return "Goodebot.ProjectNameOverrides.\(normalized)"
    }

    private func loadProjectNameOverrides() -> [String: String] {
        let key = projectNameOverridesKey(for: repoPath)
        guard let data = UserDefaults.standard.string(forKey: key)?.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func persistProjectNameOverrides(_ overrides: [String: String]) {
        let key = projectNameOverridesKey(for: repoPath)
        guard let data = try? JSONEncoder().encode(overrides),
              let encoded = String(data: data, encoding: .utf8) else {
            return
        }
        UserDefaults.standard.set(encoded, forKey: key)
    }

    private func applyProjectNameOverrides() {
        let overrides = loadProjectNameOverrides()
        guard !overrides.isEmpty else { return }
        projects = projects.map { project in
            var updated = project
            if let nameOverride = overrides[project.relativePath] {
                updated.name = nameOverride
            }
            return updated
        }
    }

    private static func detectBuildChannel() -> BuildChannel {
        if let infoValue = Bundle.main.object(forInfoDictionaryKey: "GoodebotBuildChannel") as? String {
            let lower = infoValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if lower == BuildChannel.commercial.rawValue {
                return .commercial
            }
            if lower == BuildChannel.dev.rawValue {
                return .dev
            }
        }

        let env = ProcessInfo.processInfo.environment["GOODEBOT_BUILD_CHANNEL"]?.lowercased() ?? ""
        if env == BuildChannel.commercial.rawValue {
            return .commercial
        }
        if env == BuildChannel.dev.rawValue {
            return .dev
        }
        return .unknown
    }

    private static func detectBuildStamp() -> String {
        if let infoValue = Bundle.main.object(forInfoDictionaryKey: "GoodebotBuildStamp") as? String {
            return infoValue.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return ""
    }

    private static func forceCreateImportLaunch() -> Bool {
        if let infoValue = Bundle.main.object(forInfoDictionaryKey: "GoodebotForceCreateImportLaunch") as? Bool {
            return infoValue
        }
        if let infoValue = Bundle.main.object(forInfoDictionaryKey: "GoodebotForceCreateImportLaunch") as? String {
            let normalized = infoValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return ["1", "true", "yes", "on"].contains(normalized)
        }
        let env = ProcessInfo.processInfo.environment["GOODEBOT_FORCE_CREATE_IMPORT_LAUNCH"]?.lowercased() ?? ""
        return ["1", "true", "yes", "on"].contains(env)
    }

    private static func defaultProjects() -> [ProsProject] {
        []
    }

    private static func emptyWorkspacePersonilization() -> GoodebotWorkspacePersonalization {
        GoodebotWorkspacePersonalization(
            workspaceName: "Goodebot",
            workspaceMode: .none,
            gameProfile: .genericV5,
            updatedAtISO8601: "",
            visibleSections: AppSection.flowOrder,
            availableControllerPrograms: [],
            projects: []
        )
    }

    public func unlockRepositorySettings() {
        let entered = repoSettingsPasswordInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let stored = storedRepoSettingsPassword() else {
            repoSettingsPasswordConfigured = false
            repoSettingsUnlocked = true
            repoSettingsAuthError = ""
            repoSettingsPasswordInput = ""
            return
        }

        if entered == stored {
            repoSettingsUnlocked = true
            repoSettingsAuthError = ""
            repoSettingsPasswordInput = ""
            appendLog("Repository settings unlocked")
        } else {
            repoSettingsUnlocked = false
            repoSettingsAuthError = "Incorrect password"
        }
    }

    public func lockRepositorySettings() {
        repoSettingsUnlocked = false
        repoSettingsPasswordInput = ""
        repoSettingsAuthError = ""
    }

    public func configureRepositoryAccess() {
        let newPassword = repoSettingsNewPassword.trimmingCharacters(in: .whitespacesAndNewlines)
        let confirmPassword = repoSettingsNewPasswordConfirm.trimmingCharacters(in: .whitespacesAndNewlines)

        guard newPassword.count >= 6 else {
            repoSettingsAuthError = "Password must be at least 6 characters."
            return
        }
        guard newPassword == confirmPassword else {
            repoSettingsAuthError = "Passwords do not match."
            return
        }

        UserDefaults.standard.set(newPassword, forKey: repoSettingsPasswordDefaultsKey)
        repoSettingsPasswordConfigured = true
        repoSettingsUnlocked = true
        repoSettingsNewPassword = ""
        repoSettingsNewPasswordConfirm = ""
        repoSettingsPasswordInput = ""
        repoSettingsAuthError = ""
        appendLog("Repository settings password configured.")
    }

    public func updateRepositoryPassword() {
        configureRepositoryAccess()
    }

    public func saveGitHubSignIn() {
        let name = githubDisplayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = githubEmail.trimmingCharacters(in: .whitespacesAndNewlines)

        UserDefaults.standard.set(name, forKey: githubDisplayNameDefaultsKey)
        UserDefaults.standard.set(email, forKey: githubEmailDefaultsKey)

        if !name.isEmpty {
            runCommand([gitExecutable(), "config", "user.name", name], cwd: repoPath, label: "git config user.name", timeoutSeconds: 20, nonInteractive: true)
        }
        if !email.isEmpty {
            runCommand([gitExecutable(), "config", "user.email", email], cwd: repoPath, label: "git config user.email", timeoutSeconds: 20, nonInteractive: true)
        }

        DispatchQueue.main.async {
            self.githubDisplayName = name
            self.githubEmail = email
            self.githubAuthStatus = "Git commit identity saved."
        }
        appendLog("Git commit identity saved.")
    }

    public func refreshGitHubCLIAuthStatus() {
        guard let ghPath = ghExecutablePath() else {
            DispatchQueue.main.async {
                self.githubAuthLoggedIn = false
                self.githubUsername = ""
                self.githubAuthScopes = ""
                self.githubAuthTokenSource = ""
                self.githubAuthStatus = "GitHub CLI not found."
            }
            return
        }

        DispatchQueue.main.async {
            self.githubAuthStatus = "Checking GitHub CLI session..."
        }

        runCommandCapture(
            [ghPath, "auth", "status", "--hostname", "github.com", "--json", "hosts"],
            cwd: repoPath,
            label: "gh auth status",
            timeoutSeconds: 30,
            nonInteractive: true,
            extraEnv: githubCLIEnvironment()
        ) { status, output in
            DispatchQueue.main.async {
                if status != 0 {
                    let detail = self.firstMeaningfulLine(output)
                    self.githubAuthLoggedIn = false
                    self.githubUsername = ""
                    self.githubAuthScopes = ""
                    self.githubAuthTokenSource = ""
                    self.githubAuthStatus = detail.isEmpty ? "GitHub CLI not authenticated." : detail
                    return
                }

                if let account = self.parseGitHubAuthStatus(from: output) {
                    let isLoggedIn = account.state.lowercased() == "success" && !(account.login ?? "").isEmpty
                    self.githubAuthLoggedIn = isLoggedIn
                    self.githubUsername = isLoggedIn ? (account.login ?? "") : ""
                    self.githubAuthScopes = isLoggedIn ? (account.scopes ?? "") : ""
                    self.githubAuthTokenSource = isLoggedIn ? (account.tokenSource ?? "") : ""
                    self.githubAuthDeviceCode = ""
                    self.githubAuthVerificationURL = ""
                    self.githubAuthLoginInProgress = false

                    if isLoggedIn {
                        let source = (account.tokenSource ?? "GitHub CLI")
                            .replacingOccurrences(of: "_", with: " ")
                        self.githubAuthStatus = source.isEmpty
                            ? "Connected to GitHub."
                            : "Connected to GitHub via \(source)."
                    } else {
                        self.githubAuthStatus = "GitHub CLI is not connected."
                    }
                    return
                }

                let detail = self.firstMeaningfulLine(output)
                self.githubAuthLoggedIn = false
                self.githubUsername = ""
                self.githubAuthScopes = ""
                self.githubAuthTokenSource = ""
                self.githubAuthStatus = detail.isEmpty ? "GitHub CLI status could not be parsed." : detail
            }
        }
    }

    public func startGitHubWebsiteSignIn() {
        guard let ghPath = ghExecutablePath() else {
            DispatchQueue.main.async {
                self.githubAuthStatus = "GitHub CLI not found."
            }
            return
        }

        DispatchQueue.main.async {
            self.githubAuthStatus = "Starting GitHub sign-in..."
            self.githubAuthDeviceCode = ""
            self.githubAuthVerificationURL = ""
            self.githubAuthLoginInProgress = true
        }

        beginBusy()
        appendLog("$ gh auth login --hostname github.com --web --git-protocol https --skip-ssh-key --clipboard")

        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                self.endBusy()
            }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: ghPath)
            process.arguments = [
                "auth", "login",
                "--hostname", "github.com",
                "--web",
                "--git-protocol", "https",
                "--skip-ssh-key",
                "--clipboard"
            ]
            var env = ProcessInfo.processInfo.environment
            for (key, value) in self.githubCLIEnvironment() {
                env[key] = value
            }
            process.environment = env
            if !self.repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                process.currentDirectoryURL = URL(fileURLWithPath: self.repoPath)
            }

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            let inputPipe = Pipe()
            process.standardInput = inputPipe
            inputPipe.fileHandleForWriting.closeFile()

            let outputLock = NSLock()
            var capturedOutput = ""

            do {
                try process.run()
            } catch {
                DispatchQueue.main.async {
                    self.githubAuthLoginInProgress = false
                    self.githubAuthStatus = "Failed to start GitHub sign-in: \(error.localizedDescription)"
                }
                self.appendLog("Failed: \(error.localizedDescription)")
                return
            }

            let handle = pipe.fileHandleForReading
            handle.readabilityHandler = { fh in
                let data = fh.availableData
                guard !data.isEmpty else { return }
                guard let text = String(data: data, encoding: .utf8), !text.isEmpty else { return }
                outputLock.lock()
                capturedOutput.append(text)
                let snapshot = capturedOutput
                outputLock.unlock()
                self.appendLog(text.trimmingCharacters(in: .newlines))
                self.updateGitHubDeviceFlowState(from: snapshot)
            }

            let started = Date()
            var didTimeout = false
            while process.isRunning {
                if Date().timeIntervalSince(started) > 300 {
                    didTimeout = true
                    process.terminate()
                    let killDeadline = Date().addingTimeInterval(2.0)
                    while process.isRunning && Date() < killDeadline {
                        Thread.sleep(forTimeInterval: 0.05)
                    }
                    if process.isRunning {
                        process.terminate()
                    }
                    break
                }
                Thread.sleep(forTimeInterval: 0.15)
            }

            process.waitUntilExit()
            handle.readabilityHandler = nil
            outputLock.lock()
            let output = capturedOutput
            outputLock.unlock()

            if didTimeout {
                self.appendLog("Failed: command timed out after 300s")
                DispatchQueue.main.async {
                    self.githubAuthLoginInProgress = false
                    self.githubAuthStatus = "GitHub sign-in timed out. Start again if needed."
                }
                return
            }

            guard process.terminationStatus == 0 else {
                let detail = self.firstMeaningfulLine(output)
                DispatchQueue.main.async {
                    self.githubAuthLoginInProgress = false
                    if !self.githubAuthDeviceCode.isEmpty {
                        self.githubAuthStatus = "Finish GitHub sign-in in your browser, then refresh."
                    } else {
                        self.githubAuthStatus = detail.isEmpty ? "GitHub sign-in did not complete." : detail
                    }
                }
                return
            }

            self.refreshGitHubCLIAuthStatus()
        }
    }

    public func signOutGitHubWebsiteSession() {
        guard let ghPath = ghExecutablePath() else {
            DispatchQueue.main.async {
                self.githubAuthStatus = "GitHub CLI not found."
            }
            return
        }

        DispatchQueue.main.async {
            self.githubAuthStatus = "Signing out..."
            self.githubAuthDeviceCode = ""
            self.githubAuthVerificationURL = ""
            self.githubAuthLoginInProgress = false
        }

        runCommandCapture(
            [ghPath, "auth", "logout", "--hostname", "github.com", "--yes"],
            cwd: repoPath,
            label: "gh auth logout",
            timeoutSeconds: 60,
            nonInteractive: true,
            extraEnv: githubCLIEnvironment()
        ) { _, _ in
            self.refreshGitHubCLIAuthStatus()
        }
    }

    private func sanitizedGitHubRepositoryName(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallback = workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? URL(fileURLWithPath: repoPath).lastPathComponent
            : workspaceName
        let source = trimmed.isEmpty ? fallback : trimmed
        let mapped = source.lowercased().map { character -> Character in
            if character.isLetter || character.isNumber || character == "-" || character == "_" || character == "." {
                return character
            }
            return "-"
        }
        var collapsed = String(mapped)
        while collapsed.contains("--") {
            collapsed = collapsed.replacingOccurrences(of: "--", with: "-")
        }
        collapsed = collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "-._"))
        return collapsed.isEmpty ? "goodebot-workspace" : collapsed
    }

    public func createGitHubRepositoryForCurrentWorkspace() {
        let workspacePath = repoPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !workspacePath.isEmpty else {
            DispatchQueue.main.async {
                self.githubCreateRepoStatus = "Create or import a workspace before creating a repository."
            }
            return
        }

        let repositoryName = sanitizedGitHubRepositoryName(githubCreateRepoName)
        let visibilityFlag = githubCreateRepoPrivate ? "--private" : "--public"

        DispatchQueue.main.async {
            self.githubCreateRepoName = repositoryName
            self.githubCreateRepoStatus = "Creating repository..."
            self.githubCreateRepoInProgress = true
        }

        beginBusy()
        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                self.endBusy()
                DispatchQueue.main.async {
                    self.githubCreateRepoInProgress = false
                }
            }

            let fm = FileManager.default
            guard fm.fileExists(atPath: workspacePath) else {
                DispatchQueue.main.async {
                    self.githubCreateRepoStatus = "Workspace folder does not exist."
                }
                return
            }

            let gitPath = self.gitExecutable()
            if !fm.fileExists(atPath: URL(fileURLWithPath: workspacePath).appendingPathComponent(".git").path) {
                let (status, output) = self.runCommandCaptureSync(
                    [gitPath, "init"],
                    cwd: workspacePath,
                    timeoutSeconds: 30,
                    nonInteractive: true
                )
                guard status == 0 else {
                    let detail = self.firstMeaningfulLine(output)
                    DispatchQueue.main.async {
                        self.githubCreateRepoStatus = detail.isEmpty ? "Git init failed." : detail
                    }
                    return
                }
            }

            _ = self.runCommandCaptureSync([gitPath, "add", "-A"], cwd: workspacePath, timeoutSeconds: 60, nonInteractive: true)
            let (diffStatus, _) = self.runCommandCaptureSync(
                [gitPath, "diff", "--cached", "--quiet"],
                cwd: workspacePath,
                timeoutSeconds: 30,
                nonInteractive: true
            )
            if diffStatus == 1 {
                let message = "Create Goodebot workspace"
                let (commitStatus, commitOutput) = self.runCommandCaptureSync(
                    [gitPath, "commit", "-m", message],
                    cwd: workspacePath,
                    timeoutSeconds: 90,
                    nonInteractive: true
                )
                if commitStatus != 0 {
                    let detail = self.firstMeaningfulLine(commitOutput)
                    DispatchQueue.main.async {
                        self.githubCreateRepoStatus = detail.isEmpty ? "Git commit failed. Save Git identity first." : detail
                    }
                    return
                }
            }

            guard let ghPath = self.ghExecutablePath() else {
                DispatchQueue.main.async {
                    self.githubCreateRepoStatus = "Local git repo is ready. GitHub CLI is not available to publish it."
                    self.githubAuthStatus = "GitHub CLI not found."
                }
                return
            }

            let remoteCheck = self.runCommandCaptureSync(
                [gitPath, "remote", "get-url", "origin"],
                cwd: workspacePath,
                timeoutSeconds: 20,
                nonInteractive: true
            )
            if remoteCheck.0 == 0 {
                let push = self.runCommandCaptureSync(
                    [gitPath, "push", "-u", "origin", "HEAD"],
                    cwd: workspacePath,
                    timeoutSeconds: 120,
                    nonInteractive: true,
                    extraEnv: self.githubCLIEnvironment()
                )
                DispatchQueue.main.async {
                    self.githubCreateRepoStatus = push.0 == 0
                        ? "Repository already had origin. Pushed current branch."
                        : (self.firstMeaningfulLine(push.1).isEmpty ? "Push failed." : self.firstMeaningfulLine(push.1))
                }
                return
            }

            let create = self.runCommandCaptureSync(
                [ghPath, "repo", "create", repositoryName, visibilityFlag, "--source", workspacePath, "--remote", "origin", "--push"],
                cwd: workspacePath,
                timeoutSeconds: 180,
                nonInteractive: true,
                extraEnv: self.githubCLIEnvironment()
            )

            DispatchQueue.main.async {
                if create.0 == 0 {
                    self.githubCreateRepoStatus = "Created GitHub repository \(repositoryName) and pushed the workspace."
                    self.githubAuthStatus = "Repository created on GitHub."
                } else {
                    let detail = self.firstMeaningfulLine(create.1)
                    self.githubCreateRepoStatus = detail.isEmpty ? "GitHub repository creation failed." : detail
                    self.githubAuthStatus = "Repository creation needs attention."
                }
            }
        }
    }

    public func appendLog(_ text: String) {
        DispatchQueue.main.async {
            self.outputLog.append(text + "\n")
            if self.outputLog.count > self.maxOutputLogCharacters {
                let overflow = self.outputLog.count - self.maxOutputLogCharacters
                self.outputLog.removeFirst(overflow)
            }
        }
    }

    public func clearReleaseLog() {
        DispatchQueue.main.async {
            self.releaseLog = ""
        }
    }

    public func clearOutputLog() {
        DispatchQueue.main.async {
            self.outputLog = ""
        }
    }

    public func appendDeployLog(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .newlines)
        guard !trimmed.isEmpty else {
            return
        }
        DispatchQueue.main.async {
            self.deployLog.append(trimmed + "\n")
            if self.deployLog.count > self.maxDeployLogCharacters {
                let overflow = self.deployLog.count - self.maxDeployLogCharacters
                self.deployLog.removeFirst(overflow)
            }
        }
    }

    public func clearDeployLog() {
        DispatchQueue.main.async {
            self.deployLog = ""
        }
    }

    private func beginDeployLogSession(_ title: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        DispatchQueue.main.async {
            self.deployLog = "=== \(title) @ \(timestamp) ===\n"
        }
    }

    public var forcesCreateImportLaunch: Bool {
        Self.forceCreateImportLaunch()
    }

    private func resolvedInstalledWorkspacePathCandidate() -> String? {
        let setupWasCompleted = UserDefaults.standard.bool(forKey: setupSeenDefaultsKey)
        guard !Self.forceCreateImportLaunch() else {
            return nil
        }

        let fm = FileManager.default
        let githubRoot = preferredGitHubRoot()
        let shouldScanKnownWorkspaceDirectories = setupWasCompleted
        var candidates: [String] = []

        if !repoPath.isEmpty {
            candidates.append(repoPath)
        }
        if let saved = UserDefaults.standard.string(forKey: lastRepoPathDefaultsKey) {
            candidates.append(saved)
        }
        if let envPath = ProcessInfo.processInfo.environment["GOODEBOT_REPO_PATH"] {
            candidates.append(envPath)
        }
        if let envPath = ProcessInfo.processInfo.environment["TAHERA_REPO_PATH"] {
            candidates.append(envPath)
        }

        if shouldScanKnownWorkspaceDirectories,
           isDirectory(githubRoot),
           let entries = try? fm.contentsOfDirectory(atPath: githubRoot) {
            for name in entries where !name.hasPrefix(".") {
                let candidate = URL(fileURLWithPath: githubRoot).appendingPathComponent(name).path
                if isDirectory(candidate) {
                    candidates.append(candidate)
                }
            }
        }

        return uniqueNormalizedPaths(candidates).first(where: { repoLooksLikeTahera($0) })
    }

    private func storedRepoSettingsPassword() -> String? {
        let stored = UserDefaults.standard.string(forKey: repoSettingsPasswordDefaultsKey)
        let trimmed = stored?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    private func loadRepositorySettingsDefaults() {
        let hasPassword = storedRepoSettingsPassword() != nil
        repoSettingsPasswordConfigured = hasPassword
        repoSettingsUnlocked = !hasPassword
        githubDisplayName = UserDefaults.standard.string(forKey: githubDisplayNameDefaultsKey) ?? ""
        githubEmail = UserDefaults.standard.string(forKey: githubEmailDefaultsKey) ?? ""
    }

    private func refreshPortMapSelection() {
        guard !projects.isEmpty else {
            portMapProjectRelativePath = ""
            return
        }
        if portMapProjectRelativePath.isEmpty
            || !projects.contains(where: { $0.relativePath == portMapProjectRelativePath }) {
            portMapProjectRelativePath = projects[0].relativePath
        }
    }

    private func parseGitHubUsername(from output: String) -> String? {
        for line in output.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let lower = trimmed.lowercased()
            if let range = lower.range(of: "logged in to github.com as") {
                let remainder = trimmed[range.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
                if !remainder.isEmpty {
                    return remainder
                }
            }
        }
        return nil
    }

    private func parseGitHubAuthStatus(from output: String) -> GitHubAuthHost? {
        guard let data = output.data(using: .utf8),
              let response = try? JSONDecoder().decode(GitHubAuthStatusResponse.self, from: data) else {
            return nil
        }

        let githubAccounts = response.hosts["github.com"] ?? []
        if let active = githubAccounts.first(where: { $0.active == true }) {
            return active
        }
        if let first = githubAccounts.first {
            return first
        }

        let allAccounts = response.hosts.values.flatMap { $0 }
        if let active = allAccounts.first(where: { $0.active == true }) {
            return active
        }
        return allAccounts.first
    }

    private func parseGitHubDeviceCode(from output: String) -> String? {
        let pattern = #"one-time code:\s*([A-Z0-9-]+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let nsRange = NSRange(output.startIndex..<output.endIndex, in: output)
        guard let match = regex.firstMatch(in: output, options: [], range: nsRange),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: output) else {
            return nil
        }
        let code = output[range].trimmingCharacters(in: .whitespacesAndNewlines)
        return code.isEmpty ? nil : code
    }

    private func parseGitHubVerificationURL(from output: String) -> String? {
        guard let range = output.range(of: #"https://[^\s]+"#, options: .regularExpression) else {
            return nil
        }
        let url = output[range].trimmingCharacters(in: .whitespacesAndNewlines)
        return url.isEmpty ? nil : url
    }

    private func updateGitHubDeviceFlowState(from output: String) {
        let deviceCode = parseGitHubDeviceCode(from: output)
        let verificationURL = parseGitHubVerificationURL(from: output)

        DispatchQueue.main.async {
            if let deviceCode {
                self.githubAuthDeviceCode = deviceCode
            }
            if let verificationURL {
                self.githubAuthVerificationURL = verificationURL
            }

            if self.githubAuthLoginInProgress {
                if !self.githubAuthDeviceCode.isEmpty {
                    self.githubAuthStatus = "Open GitHub, enter \(self.githubAuthDeviceCode), then return here."
                } else if !self.githubAuthVerificationURL.isEmpty {
                    self.githubAuthStatus = "Finish GitHub sign-in in your browser, then return here."
                }
            }
        }
    }

    public func selectRepository(at folderPath: String) -> String? {
        let started = Date()
        let normalized = normalizedPath(folderPath)
        guard isDirectory(normalized) else {
            return "Selected folder does not exist."
        }

        if case .success = resolvedGoodecodeImportSelection(from: normalized) {
            return importGoodecodeWorkspace(from: normalized)
        }

        setWorkspaceLoadPhase(.discovering, status: "Discovering workspace…")
        repoPath = normalized
        invalidatePerformanceCaches([.workspaceDiscovery, .selectedProject, .personilization, .autonIndex, .brainPreview, .goodecodeIndex, .blueprint])
        persistRepoPath(normalized)
        setAutoSaveEnabled(false)
        workspaceName = URL(fileURLWithPath: normalized).lastPathComponent
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)

        let discovered = discoverProsProjects(in: normalized)
        if discovered.isEmpty {
            projects = []
            detectedMotorsByProject = [:]
            detectedADIEndpointsByProject = [:]
            detectedMotorStatusByProject = [:]
            normalizeProjectPathsForCurrentRepo()
            workspaceMode = .none
            workspaceReady = true
            currentSection = .home
            portMap = PortMap()
            portMapStatus = "No robot projects discovered in this folder."
            repositorySelectionStatus = "Repository selected (no robot projects discovered)."
            appendLog("Repository selected: \(normalized) (no robot projects discovered)")
        } else {
            projects = discovered
            applyProjectNameOverrides()
            detectedMotorsByProject = [:]
            detectedADIEndpointsByProject = [:]
            detectedMotorStatusByProject = [:]
            workspaceMode = .importedEZTemplate
            workspaceReady = true
            applyRepoPersonilizationSnapshotIfCompatible(sourceName: "repository selection")
            repositorySelectionStatus = "Repository selected with \(discovered.count) robot project(s)."
            appendLog("Repository selected: \(normalized)")
            appendLog("Projects discovered: \(discovered.count)")
        }

        loadReadme()
        loadManual()
        deferLiveWorkspaceDerivation = workspaceMode == .importedEZTemplate
        withDeferredWorkspaceRefresh {
            refreshPortMapSelection()
            loadPortMapFromRepoIfAvailable()
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "selected repository")
            syncPlannerConfigurationToPrimaryControls()
            ensureValidControllerMappingProgram()
        }
        publishFastWorkspacePlaceholderSnapshots(sourceName: "repository selection")
        let blockingElapsedMs = Int(Date().timeIntervalSince(started) * 1000)
        recordBlockingWorkspaceOpenLatency(blockingElapsedMs)
        setWorkspaceLoadPhase(.interactive, status: "Workspace interactive. Background warmup continuing…")
        scheduleWorkspaceWarmup(sourceName: "repository selection")
        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    public func renameProject(relativePath: String, newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard let index = projects.firstIndex(where: { $0.relativePath == relativePath }) else { return }
        projects[index].name = trimmed
        invalidatePerformanceCaches()
        var overrides = loadProjectNameOverrides()
        overrides[relativePath] = trimmed
        persistProjectNameOverrides(overrides)
        appendLog("Project renamed: \(relativePath) -> \(trimmed)")
        ensureValidControllerMappingProgram()
        refreshPersonilizationFromLiveOrSD(sourceName: "project rename")
    }

    public func removeProgramFromWorkspace(_ project: ProsProject) -> String? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Open a workspace before removing programs."
        }

        if project.relativePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return "This workspace is itself a single root robot project, so Goodebot cannot remove it without deleting the workspace folder."
        }

        let projectRoot = existingProjectPath(for: project) ?? projectPath(project)
        guard FileManager.default.fileExists(atPath: projectRoot) else {
            return "Could not find \(project.name) on disk."
        }

        do {
            var trashedURL: NSURL?
            try FileManager.default.trashItem(at: URL(fileURLWithPath: projectRoot), resultingItemURL: &trashedURL)
        } catch {
            return "Failed removing \(project.name): \(error.localizedDescription)"
        }

        var overrides = loadProjectNameOverrides()
        overrides.removeValue(forKey: project.relativePath)
        persistProjectNameOverrides(overrides)

        invalidatePerformanceCaches()

        let discovered = discoverProsProjects(in: repoPath)
        let validPaths = Set(discovered.map(\.relativePath))
        projects = discovered
        applyProjectNameOverrides()
        detectedMotorsByProject = detectedMotorsByProject.filter { validPaths.contains($0.key) }
        detectedMotorStatusByProject = detectedMotorStatusByProject.filter { validPaths.contains($0.key) }
        detectedADIEndpointsByProject = detectedADIEndpointsByProject.filter { validPaths.contains($0.key) }
        workspaceReady = true
        workspaceMode = discovered.isEmpty ? .none : workspaceMode
        currentSection = .home

        if discovered.isEmpty {
            portMap = PortMap()
            portMapStatus = "No robot projects remain in this workspace."
            readmeContent = "Open or create a workspace to load README.md."
            manualContent = "Open or create a workspace to load MANUAL.md."
        } else {
            loadReadme()
            loadManual()
            refreshPortMapSelection()
            deferLiveWorkspaceDerivation = workspaceMode == .importedEZTemplate
            withDeferredWorkspaceRefresh {
                loadPortMapFromRepoIfAvailable()
                loadControllerMappingFromRepo()
                loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "program remove")
                syncPlannerConfigurationToPrimaryControls()
                ensureValidControllerMappingProgram()
            }
            publishFastWorkspacePlaceholderSnapshots(sourceName: "program remove")
            scheduleWorkspaceWarmup(sourceName: "program remove", seedGoodecode: true)
        }

        if !deferLiveWorkspaceDerivation {
            requestWorkspaceRefresh(sourceName: "program remove")
        }
        let status = "Removed \(project.name) from the workspace."
        repositorySelectionStatus = status
        appendLog(status)
        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    public func selectAutoDetectedRepository() -> String? {
        let resolved = resolveInitialRepoPath()
        guard !resolved.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "No recent or auto-detected Goodebot workspace was found."
        }
        return selectRepository(at: resolved)
    }

    public func importEZTemplateWorkspace(
        from folderPath: String,
        discoveredProjects: [ProsProject]? = nil,
        previewCandidates: [ProsImportCandidate]? = nil,
        workspaceNameOverride: String? = nil
    ) -> String? {
        let normalized = normalizedPath(folderPath)
        guard isDirectory(normalized) else {
            return "Selected folder does not exist."
        }

        let discovered = discoveredProjects ?? discoverProsProjects(in: normalized)
        guard !discovered.isEmpty else {
            return "No robot projects were found. Select a folder that contains a robot project file and source code."
        }

        repoPath = normalized
        invalidatePerformanceCaches()
        persistRepoPath(normalized)
        setAutoSaveEnabled(false)
        invalidatePerformanceCaches()
        projects = discovered
        applyProjectNameOverrides()
        detectedMotorsByProject = [:]
        detectedADIEndpointsByProject = [:]
        detectedMotorStatusByProject = [:]
        workspaceName = workspaceNameOverride?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            ? workspaceNameOverride!.trimmingCharacters(in: .whitespacesAndNewlines)
            : URL(fileURLWithPath: normalized).lastPathComponent
        workspaceMode = .importedEZTemplate
        workspaceReady = true
        currentSection = .home
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)
        applyRepoPersonilizationSnapshotIfCompatible(sourceName: "Goodecode import")

        if let previewCandidates {
            for candidate in previewCandidates {
                let signature = prosImportPreviewSignature(for: candidate.projectRootPath)
                cachedProsImportPreviewCandidates[candidate.projectRootPath] = candidate
                cachedProsImportPreviewSignatures[candidate.projectRootPath] = signature
                if candidate.isHydrated {
                    detectedMotorsByProject[candidate.relativePath] = candidate.detectedMotors
                    detectedMotorStatusByProject[candidate.relativePath] = candidate.detectedMotors.isEmpty
                        ? "No motors detected in import preview."
                        : "Restored \(candidate.detectedMotors.count) motor(s) from import preview."
                    if !candidate.detectedInterBrainLinks.isEmpty,
                       let project = projects.first(where: { $0.relativePath == candidate.relativePath }) {
                        let cacheKey = projectBehaviorCacheKey(for: project)
                        cachedInterBrainLinksByProject[cacheKey] = candidate.detectedInterBrainLinks
                        cachedInterBrainLinkSignatures[cacheKey] = interBrainLinkCacheSignature(for: candidate.projectRootPath)
                    }
                }
            }
        }

        appendLog("Imported robot workspace from: \(normalized)")
        appendLog("Projects discovered: \(discovered.count)")
        deferLiveWorkspaceDerivation = true
        withDeferredWorkspaceRefresh {
            refreshPortMapSelection()
            loadPortMapFromRepoIfAvailable()
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "imported workspace")
            syncPlannerConfigurationToPrimaryControls()
            ensureValidControllerMappingProgram()
        }
        publishFastWorkspacePlaceholderSnapshots(sourceName: "Goodecode import")
        scheduleWorkspaceWarmup(
            sourceName: "Goodecode import",
            ensureFooter: true,
            seedGoodecode: true,
            configureAutonPlanner: true
        )
        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    private struct ResolvedGoodecodeImportSelection {
        let workspaceRootPath: String
        let goodecodeRootPath: String
        let goodecodeRelativePath: String
        let workspaceName: String
        let manifestPath: String
    }

    private func resolvedGoodecodeImportSelection(from selectionPath: String) -> Result<ResolvedGoodecodeImportSelection, UserFacingError> {
        let normalized = normalizedPath(selectionPath)
        let fm = FileManager.default
        let selectionURL = URL(fileURLWithPath: normalized)
        let selectionIsDirectory = isDirectory(normalized)
        let selectionExists = selectionIsDirectory || fm.fileExists(atPath: normalized)

        guard selectionExists else {
            return .failure(UserFacingError("Selected Goodecode path does not exist."))
        }

        var workspaceRootURL: URL?
        var manifestURL: URL?
        var relativePath = ""

        if selectionIsDirectory {
            let directManifest = selectionURL.appendingPathComponent("goodecode.toml")
            let directPythonFiles = discoverReadableGoodecodeFiles(in: selectionURL.path, preferredRootNames: ["src", "runtime"])
                .filter(isGoodecodePythonSource)
            let packagedGoodecodeURL = packagedGoodecodeRootURLs(in: selectionURL).first
            let packagedManifest = packagedGoodecodeURL?.appendingPathComponent("goodecode.toml")
            let packagedPythonFiles = packagedGoodecodeURL.map {
                discoverReadableGoodecodeFiles(in: $0.path, preferredRootNames: ["src", "runtime"])
                    .filter(isGoodecodePythonSource)
            } ?? []
            let nestedGoodecodeURL = selectionURL.appendingPathComponent("Goodecode", isDirectory: true)
            let nestedManifest = nestedGoodecodeURL.appendingPathComponent("goodecode.toml")
            let nestedPythonFiles = discoverReadableGoodecodeFiles(in: nestedGoodecodeURL.path, preferredRootNames: ["src", "runtime"])
                .filter(isGoodecodePythonSource)

            if selectionURL.pathExtension.caseInsensitiveCompare("goodecode") == .orderedSame,
               fm.fileExists(atPath: directManifest.path) || !directPythonFiles.isEmpty {
                workspaceRootURL = selectionURL.deletingLastPathComponent()
                manifestURL = directManifest
                relativePath = selectionURL.lastPathComponent
            } else if let packagedGoodecodeURL,
                      let packagedManifest,
                      fm.fileExists(atPath: packagedManifest.path) {
                workspaceRootURL = selectionURL
                manifestURL = packagedManifest
                relativePath = packagedGoodecodeURL.lastPathComponent
            } else if let packagedGoodecodeURL, !packagedPythonFiles.isEmpty {
                workspaceRootURL = selectionURL
                manifestURL = packagedGoodecodeURL.appendingPathComponent("goodecode.toml")
                relativePath = packagedGoodecodeURL.lastPathComponent
            } else if fm.fileExists(atPath: nestedManifest.path) {
                workspaceRootURL = selectionURL
                manifestURL = nestedManifest
                relativePath = "Goodecode"
            } else if !nestedPythonFiles.isEmpty {
                workspaceRootURL = selectionURL
                manifestURL = nestedManifest
                relativePath = "Goodecode"
            } else if fm.fileExists(atPath: directManifest.path) || !directPythonFiles.isEmpty {
                workspaceRootURL = selectionURL
                manifestURL = directManifest
                relativePath = ""
            }
        } else if selectionURL.lastPathComponent.caseInsensitiveCompare("goodecode.toml") == .orderedSame {
            let goodecodeRootURL = selectionURL.deletingLastPathComponent()
            if goodecodeRootURL.pathExtension.caseInsensitiveCompare("goodecode") == .orderedSame {
                workspaceRootURL = goodecodeRootURL.deletingLastPathComponent()
                relativePath = goodecodeRootURL.lastPathComponent
            } else if goodecodeRootURL.lastPathComponent.caseInsensitiveCompare("Goodecode") == .orderedSame {
                workspaceRootURL = goodecodeRootURL.deletingLastPathComponent()
                relativePath = "Goodecode"
            } else {
                workspaceRootURL = goodecodeRootURL
                relativePath = ""
            }
            manifestURL = selectionURL
        } else if selectionURL.pathExtension.caseInsensitiveCompare("py") == .orderedSame {
            let fileRoot = selectionURL.deletingLastPathComponent()
            let goodecodeRootURL: URL
            if fileRoot.lastPathComponent.caseInsensitiveCompare("src") == .orderedSame {
                goodecodeRootURL = fileRoot.deletingLastPathComponent()
            } else {
                goodecodeRootURL = fileRoot
            }

            if goodecodeRootURL.pathExtension.caseInsensitiveCompare("goodecode") == .orderedSame {
                workspaceRootURL = goodecodeRootURL.deletingLastPathComponent()
                relativePath = goodecodeRootURL.lastPathComponent
            } else if goodecodeRootURL.lastPathComponent.caseInsensitiveCompare("Goodecode") == .orderedSame {
                workspaceRootURL = goodecodeRootURL.deletingLastPathComponent()
                relativePath = "Goodecode"
            } else {
                workspaceRootURL = goodecodeRootURL
                relativePath = ""
            }
            manifestURL = goodecodeRootURL.appendingPathComponent("goodecode.toml")
        }

        guard let workspaceRootURL, let manifestURL else {
            return .failure(
                UserFacingError(
                    "Select a Goodecode package, Python project, `.goode.py` file, or `goodecode.toml` file."
                )
            )
        }

        let preferredName = resolvedGoodecodeWorkspaceName(
            goodecodeRootPath: manifestURL.deletingLastPathComponent().path,
            manifestPath: manifestURL.path,
            fallbackName: workspaceRootURL.lastPathComponent
        )
        let fallbackName = workspaceRootURL.lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
        let workspaceName = preferredName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? fallbackName
            : preferredName

        return .success(
            ResolvedGoodecodeImportSelection(
                workspaceRootPath: workspaceRootURL.path,
                goodecodeRootPath: manifestURL.deletingLastPathComponent().path,
                goodecodeRelativePath: relativePath,
                workspaceName: workspaceName.isEmpty ? "Goodecode Workspace" : workspaceName,
                manifestPath: manifestURL.path
            )
        )
    }

    public func importGoodecodeWorkspace(from selectionPath: String) -> String? {
        importGoodecodeWorkspace(from: selectionPath, preparedPlan: nil)
    }

    private func importGoodecodeWorkspace(
        from selectionPath: String,
        preparedPlan: GoodecodeImportPlan?
    ) -> String? {
        let resolvedSelection: ResolvedGoodecodeImportSelection
        switch resolvedGoodecodeImportSelection(from: selectionPath) {
        case .failure(let error):
            return error.message
        case .success(let resolved):
            resolvedSelection = resolved
        }

        repoPath = resolvedSelection.workspaceRootPath
        invalidatePerformanceCaches()
        persistRepoPath(repoPath)
        setAutoSaveEnabled(false)
        let importedProject = ProsProject(
            name: resolvedSelection.workspaceName,
            relativePath: resolvedSelection.goodecodeRelativePath,
            slot: 1
        )
        projects = [importedProject]
        applyProjectNameOverrides()

        let seededMotorPreview = preparedPlan.map { ($0.detectedMotors, $0.detectedMotorStatus) }
            ?? scanDetectedMotors(projectPath: resolvedSelection.goodecodeRootPath)
        let seededPortMap = inferredPortMap(from: seededMotorPreview.0, pneumaticBanks: [])

        detectedMotorsByProject = [importedProject.relativePath: seededMotorPreview.0]
        detectedADIEndpointsByProject = [:]
        detectedMotorStatusByProject = [importedProject.relativePath: seededMotorPreview.1]
        workspaceName = resolvedSelection.workspaceName
        workspaceMode = .importedGoodecode
        workspaceReady = true
        currentSection = .goodecode
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)
        applyRepoPersonilizationSnapshotIfCompatible(sourceName: "Goodecode import")
        loadReadme()
        loadManual()
        deferLiveWorkspaceDerivation = true
        withDeferredWorkspaceRefresh {
            refreshPortMapSelection()
            loadPortMapFromRepoIfAvailable()
            if !self.portMap.hasAnyConfiguredDevice && seededPortMap.hasAnyConfiguredDevice {
                self.portMap = seededPortMap
                self.portMapStatus = "Auto-profiled from imported Goodecode."
            }
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "Goodecode import")
            syncPlannerConfigurationToPrimaryControls()
            ensureValidControllerMappingProgram()
        }
        publishFastWorkspacePlaceholderSnapshots(sourceName: "Goodecode import")
        scheduleWorkspaceWarmup(
            sourceName: "Goodecode import",
            ensureFooter: true,
            seedGoodecode: true,
            configureAutonPlanner: true
        )
        clearWorkspaceDirty(statusText: "All changes saved.")
        appendLog("Imported Goodecode workspace from: \(resolvedSelection.workspaceRootPath)")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    public func importWorkspace(from folderPath: String) -> String? {
        let normalized = normalizedPath(folderPath)
        guard isDirectory(normalized) else {
            return "Selected folder does not exist."
        }

        if case .success = resolvedGoodecodeImportSelection(from: normalized) {
            return importGoodecodeWorkspace(from: normalized)
        }

        let discovered = discoverProsProjects(in: normalized)
        if !discovered.isEmpty {
            switch previewProsImportPlan(from: normalized) {
            case .failure(let error):
                return error.message
            case .success(let plan):
                return importProsImportPlan(plan)
            }
        }

        let vexcodeSources = discoverVEXcodeSourceFiles(in: normalized)
        guard !vexcodeSources.isEmpty else {
            return "No robot source projects were found. Select a folder that contains robot project files or source files."
        }

        switch previewVEXcodeImportPlan(from: [normalized]) {
        case .failure(let error):
            return error.message
        case .success(let plan):
            return importVEXcodeCandidates(plan.candidates, workspaceName: plan.suggestedWorkspaceName, workspaceParentPath: nil)
        }
    }

    public func importVEXcodeSourceWorkspace(from folderPath: String) -> String? {
        let normalized = normalizedPath(folderPath)
        guard isDirectory(normalized) else {
            return "Selected folder does not exist."
        }

        let vexcodeSources = discoverVEXcodeSourceFiles(in: normalized)
        guard !vexcodeSources.isEmpty else {
            return "No robot sources were found. Select a folder that contains .v5cpp, .v5python, .cpp, or .py robot files."
        }

        switch previewVEXcodeImportPlan(from: [normalized]) {
        case .failure(let error):
            return error.message
        case .success(let plan):
            return importVEXcodeCandidates(plan.candidates, workspaceName: plan.suggestedWorkspaceName, workspaceParentPath: nil)
        }
    }

    public func importProsWorkspaceSelection(from selectionPath: String) -> String? {
        switch previewProsImportPlan(from: selectionPath) {
        case .failure(let error):
            return error.message
        case .success(let plan):
            return importProsImportPlan(plan)
        }
    }

    public func previewProsImportPlan(from selectionPath: String) -> Result<ProsImportPlan, UserFacingError> {
        let resolvedSelection: ResolvedProsImportSelection
        switch resolvedProsImportSelection(from: selectionPath) {
        case .failure(let error):
            return .failure(error)
        case .success(let selection):
            resolvedSelection = selection
        }

        let rootPath = resolvedSelection.importRootPath
        let discovered = discoverProsProjects(in: rootPath)
        guard !discovered.isEmpty else {
            return .failure(UserFacingError("No robot projects were found. Select a folder that contains a robot project file and source code."))
        }

        let previewCandidates: [ProsImportCandidate] = discovered.compactMap { project -> ProsImportCandidate? in
            guard let projectRoot = resolveProsImportPreviewPath(for: project, rootPath: rootPath) else {
                return nil
            }

            return ProsImportCandidate(
                displayName: project.name,
                relativePath: project.relativePath,
                projectRootPath: projectRoot,
                sourceFileCount: 0,
                detectedMotors: [],
                detectedPneumatics: [],
                detectedInterBrainLinks: [],
                inferredADILinks: [],
                isHydrated: false
            )
        }

        guard !previewCandidates.isEmpty else {
            return .failure(UserFacingError("The selected robot workspace could not be scanned for preview data."))
        }

        return .success(
            ProsImportPlan(
                id: resolvedSelection.importRootPath + ":\(previewCandidates.count)",
                selectionRootPath: resolvedSelection.displaySelectionPath,
                importRootPath: resolvedSelection.importRootPath,
                suggestedWorkspaceName: resolvedSelection.suggestedWorkspaceName,
                candidates: previewCandidates
            )
        )
    }

    public func importProsImportPlan(_ plan: ProsImportPlan) -> String? {
        convertProsImportPlanToGoodecodeWorkspace(plan, workspaceParentPath: nil)
    }

    public func prepareProsImportPlan(
        from selectionPath: String,
        completion: @escaping (Result<ProsImportPlan, UserFacingError>) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let result = self.previewProsImportPlan(from: selectionPath)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    public func prepareVEXcodeImportPlan(
        from selectionPaths: [String],
        completion: @escaping (Result<VEXcodeImportPlan, UserFacingError>) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let result = self.previewVEXcodeImportPlan(from: selectionPaths)
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    public func hydrateProsImportPlan(
        _ plan: ProsImportPlan,
        completion: @escaping (ProsImportPlan) -> Void
    ) {
        let candidatesNeedingHydration = plan.candidates.filter { !$0.isHydrated }
        guard !candidatesNeedingHydration.isEmpty else {
            DispatchQueue.main.async {
                completion(plan)
            }
            return
        }

        DispatchQueue.global(qos: .utility).async {
            var scannedByProject: [String: ProsImportPreviewScanResult] = [:]
            let lock = NSLock()

            self.performBoundedHardwareScans(plan.candidates, qos: .utility) { candidate in
                let result = self.scanProsImportPreviewDetails(projectPath: candidate.projectRootPath)
                lock.lock()
                scannedByProject[candidate.relativePath] = result
                lock.unlock()
            }

            let endpointsByProject = Dictionary(
                uniqueKeysWithValues: scannedByProject.map { ($0.key, $0.value.adiEndpoints) }
            )

            let updatedCandidates = plan.candidates.map { candidate -> ProsImportCandidate in
                guard let scanned = scannedByProject[candidate.relativePath] else {
                    return candidate
                }

                var updated = candidate
                updated.sourceFileCount = scanned.sourceFileCount
                updated.detectedMotors = scanned.motors
                updated.detectedPneumatics = scanned.pneumatics
                updated.detectedInterBrainLinks = scanned.smartLinks
                updated.inferredADILinks = self.inferredADILinks(
                    forProjectRelativePath: candidate.relativePath,
                    endpointsByProject: endpointsByProject
                )
                updated.isHydrated = true

                let signature = self.prosImportPreviewSignature(for: candidate.projectRootPath)
                self.cachedProsImportPreviewCandidates[candidate.projectRootPath] = updated
                self.cachedProsImportPreviewSignatures[candidate.projectRootPath] = signature
                return updated
            }

            DispatchQueue.main.async {
                completion(
                    ProsImportPlan(
                        id: plan.id,
                        selectionRootPath: plan.selectionRootPath,
                        importRootPath: plan.importRootPath,
                        suggestedWorkspaceName: plan.suggestedWorkspaceName,
                        candidates: updatedCandidates
                    )
                )
            }
        }
    }

    public func importVEXcodeSourceSelections(from selectionPaths: [String]) -> String? {
        switch previewVEXcodeImportPlan(from: selectionPaths) {
        case .failure(let error):
            return error.message
        case .success(let plan):
            return importVEXcodeCandidates(
                plan.candidates,
                workspaceName: plan.suggestedWorkspaceName,
                workspaceParentPath: nil
            )
        }
    }

    public func addProsProjectsToCurrentWorkspace(from selectionPaths: [String]) -> String? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before adding programs."
        }

        let projectRoots = resolvedProsProjectRoots(from: selectionPaths)
        guard !projectRoots.isEmpty else {
            return "No robot projects were found in the selected files or folders."
        }

        guard let prosRootURL = currentWorkspaceProsRootURL() else {
            return "Workspace path is missing."
        }

        let fm = FileManager.default
        var existingProjectDirectoryKeys = Set(
            projects.compactMap { existingProjectPath(for: $0) }.map {
                URL(fileURLWithPath: $0).lastPathComponent.lowercased()
            }
        )
        var existingProjectNameKeys = Set(
            projects.map { sanitizeWorkspaceName($0.name).lowercased() }
        )
        var importedSemanticKeys = Set<String>()
        do {
            try fm.createDirectory(at: prosRootURL, withIntermediateDirectories: true)
        } catch {
            return "Failed preparing the workspace project folder: \(error.localizedDescription)"
        }

        let workspaceRootURL = URL(fileURLWithPath: repoPath).standardizedFileURL
        var importedNames: [String] = []
        for projectRoot in projectRoots {
            let standardizedSource = projectRoot.standardizedFileURL
            if standardizedSource.path == workspaceRootURL.path
                || standardizedSource.path.hasPrefix(workspaceRootURL.path + "/") {
                appendLog("Skipped robot import already inside workspace: \(projectRoot.lastPathComponent)")
                continue
            }

            let prospectiveProjects = discoverProsProjects(in: standardizedSource.path)
            let semanticDisplayName = prospectiveProjects.first?.name ?? projectRoot.lastPathComponent
            let directoryKey = projectRoot.lastPathComponent.lowercased()
            let nameKey = sanitizeWorkspaceName(semanticDisplayName).lowercased()
            let semanticKey = "\(directoryKey)|\(nameKey)"
            if existingProjectDirectoryKeys.contains(directoryKey)
                || existingProjectNameKeys.contains(nameKey)
                || importedSemanticKeys.contains(semanticKey) {
                appendLog("Skipped duplicate robot import: \(semanticDisplayName)")
                continue
            }

            let destinationURL = uniqueProjectDirectoryURL(in: prosRootURL, preferredName: projectRoot.lastPathComponent)
            do {
                try fm.copyItem(at: projectRoot, to: destinationURL)
                importedNames.append(destinationURL.lastPathComponent)
                existingProjectDirectoryKeys.insert(directoryKey)
                existingProjectNameKeys.insert(nameKey)
                importedSemanticKeys.insert(semanticKey)
            } catch {
                return "Failed importing robot project \(projectRoot.lastPathComponent): \(error.localizedDescription)"
            }
        }

        guard !importedNames.isEmpty else {
            return "The selected robot project is already inside this workspace."
        }

        return refreshWorkspaceAfterProgramImport(
            sourceName: "program add",
            statusMessage: "Added \(importedNames.count) robot project(s) to the workspace."
        )
    }

    public func addVEXcodeSourcesToCurrentWorkspace(from selectionPaths: [String]) -> String? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before adding programs."
        }

        let plan: VEXcodeImportPlan
        switch previewVEXcodeImportPlan(from: selectionPaths) {
        case .failure(let error):
            return error.message
        case .success(let resolved):
            plan = resolved
        }

        let workspaceRootURL = URL(fileURLWithPath: repoPath)
        guard let materialized = materializeVEXcodeImportedProjects(
            at: workspaceRootURL,
            candidates: plan.candidates
        ) else {
            return "Failed creating Goodecode projects from the selected robot sources."
        }

        let generatedProjects = materialized.generatedProjects
        guard !generatedProjects.isEmpty else {
            return "No usable robot source entry files were found in the selection."
        }

        for project in generatedProjects {
            guard let path = portMapRepoPath(for: project) else { continue }
            do {
                let importedCandidate = materialized.candidateByProjectRelativePath[project.relativePath]
                try writePortMap(
                    inferredPortMap(
                        for: project,
                        importedCandidate: importedCandidate
                    ),
                    to: path
                )
            } catch {
                appendLog("Failed seeding added source port map for \(project.name): \(error.localizedDescription)")
            }
        }

        return refreshWorkspaceAfterProgramImport(
            sourceName: "program add",
            seededMotorMap: materialized.seededMotorMap,
            seededStatusMap: materialized.seededStatusMap,
            statusMessage: "Added \(materialized.generatedProjects.count) robot source program(s) to the workspace."
        )
    }

    public func previewVEXcodeImportPlan(from selectionPaths: [String]) -> Result<VEXcodeImportPlan, UserFacingError> {
        let normalizedSelections = selectionPaths
            .map(normalizedPath)
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !normalizedSelections.isEmpty else {
            return .failure(UserFacingError("Select one or more robot source files or folders."))
        }

        let units = resolvedVEXcodeImportUnits(from: normalizedSelections)
        guard !units.isEmpty else {
            return .failure(UserFacingError("No robot sources were found in the selected files or folders."))
        }

        let candidates = units.map(buildVEXcodeImportCandidate(from:))
        guard !candidates.isEmpty else {
            return .failure(UserFacingError("No usable robot source entry files were found in the selection."))
        }

        let selectionRootURL = commonAncestorURL(
            for: units.map { URL(fileURLWithPath: $0.sourceRootPath) }
        ) ?? URL(fileURLWithPath: units[0].sourceRootPath)

        let suggestedWorkspaceName: String
        if candidates.count == 1 {
            suggestedWorkspaceName = sanitizeWorkspaceName(candidates[0].displayName + " Goodecode")
        } else {
            suggestedWorkspaceName = sanitizeWorkspaceName(selectionRootURL.lastPathComponent + " Goodecode")
        }

        return .success(
            VEXcodeImportPlan(
                id: selectionRootURL.path + ":\(candidates.count)",
                suggestedWorkspaceName: suggestedWorkspaceName,
                selectionRootPath: selectionRootURL.path,
                candidates: candidates
            )
        )
    }

    private func archiveImportCacheRootURL() -> URL {
        defaultWorkspaceRootURL.appendingPathComponent("_ArchiveImports", isDirectory: true)
    }

    private func stableImportHash(for text: String) -> String {
        var hash: UInt64 = 1469598103934665603
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1099511628211
        }
        return String(hash, radix: 16)
    }

    private func sanitizedArchiveWorkspaceName(from fileName: String) -> String {
        let base = URL(fileURLWithPath: fileName).deletingPathExtension().lastPathComponent
        let cleaned = base
            .replacingOccurrences(of: "-Pros-projects-iMessage", with: "")
            .replacingOccurrences(of: "-PROS-projects-iMessage", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? base : cleaned
    }

    private func archiveSignature(for archivePath: String) -> String {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: archivePath) else {
            return "missing"
        }
        let size = (attributes[.size] as? NSNumber)?.int64Value ?? 0
        let mtime = (attributes[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0
        return "\(size)|\(Int64(mtime))"
    }

    private func extractProsArchiveIfNeeded(at archivePath: String) -> Result<String, UserFacingError> {
        let normalizedArchivePath = normalizedPath(archivePath)
        let fm = FileManager.default
        let archiveURL = URL(fileURLWithPath: normalizedArchivePath)
        guard fm.fileExists(atPath: normalizedArchivePath) else {
            return .failure(UserFacingError("Selected archive does not exist."))
        }

        let signature = archiveSignature(for: normalizedArchivePath)
        let workspaceName = sanitizedArchiveWorkspaceName(from: archiveURL.lastPathComponent)
        let folderName = "\(sanitizeWorkspaceName(workspaceName))_\(stableImportHash(for: normalizedArchivePath + "|" + signature).prefix(12))"
        let extractionURL = archiveImportCacheRootURL().appendingPathComponent(folderName, isDirectory: true)

        do {
            try fm.createDirectory(at: archiveImportCacheRootURL(), withIntermediateDirectories: true)
            if !fm.fileExists(atPath: extractionURL.path) {
                try fm.createDirectory(at: extractionURL, withIntermediateDirectories: true)
                let process = Process()
                let outputPipe = Pipe()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
                process.arguments = ["-x", "-k", normalizedArchivePath, extractionURL.path]
                process.standardOutput = outputPipe
                process.standardError = outputPipe
                try process.run()
                process.waitUntilExit()
                if process.terminationStatus != 0 {
                    let output = String(data: outputPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    try? fm.removeItem(at: extractionURL)
                    return .failure(UserFacingError(output?.isEmpty == false ? output! : "Goodebot could not unpack the selected zip archive."))
                }
            }

            return .success(extractionURL.path)
        } catch {
            return .failure(UserFacingError("Goodebot could not prepare the selected zip archive: \(error.localizedDescription)"))
        }
    }

    private func resolvedProsImportSelection(from selectionPath: String) -> Result<ResolvedProsImportSelection, UserFacingError> {
        let normalized = normalizedPath(selectionPath)
        guard !normalized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return .failure(UserFacingError("Select a robot project folder, project file, or zip archive containing robot projects."))
        }

        if isDirectory(normalized) {
            let suggestedWorkspaceName = URL(fileURLWithPath: normalized).lastPathComponent
            return .success(
                ResolvedProsImportSelection(
                    displaySelectionPath: normalized,
                    importRootPath: normalized,
                    suggestedWorkspaceName: suggestedWorkspaceName
                )
            )
        }

        let selectionURL = URL(fileURLWithPath: normalized)
        if selectionURL.pathExtension.lowercased() == prosImportArchiveExtension {
            switch extractProsArchiveIfNeeded(at: normalized) {
            case .failure(let error):
                return .failure(error)
            case .success(let extractedRootPath):
                return .success(
                    ResolvedProsImportSelection(
                        displaySelectionPath: normalized,
                        importRootPath: extractedRootPath,
                        suggestedWorkspaceName: sanitizedArchiveWorkspaceName(from: selectionURL.lastPathComponent)
                    )
                )
            }
        }

        guard selectionURL.lastPathComponent == prosProjectFileName else {
            return .failure(UserFacingError("Select a robot project folder, project file, or zip archive containing robot projects."))
        }

        let rootPath = selectionURL.deletingLastPathComponent().path
        return .success(
            ResolvedProsImportSelection(
                displaySelectionPath: normalized,
                importRootPath: rootPath,
                suggestedWorkspaceName: selectionURL.deletingLastPathComponent().lastPathComponent
            )
        )
    }

    public func importVEXcodeCandidates(
        _ candidates: [VEXcodeImportCandidate],
        workspaceName: String,
        workspaceParentPath: String?
    ) -> String? {
        convertVEXcodeCandidatesToGoodecodeWorkspace(
            candidates,
            workspaceName: workspaceName,
            workspaceParentPath: workspaceParentPath
        )
    }

    private func looksLikeVEXcodeSource(_ fileURL: URL) -> Bool {
        let ext = fileURL.pathExtension.lowercased()

        // VEXcode exports use their own extensions, so those can be accepted
        // without opening the file. Generic .cpp/.py files must prove they are
        // VEX robot code by containing VEX imports/includes.
        if ext == "v5cpp" || ext == "v5python" {
            return true
        }

        guard ext == "cpp" || ext == "cc" || ext == "cxx" || ext == "py" else {
            return false
        }

        guard let source = try? String(contentsOf: fileURL, encoding: .utf8).lowercased() else {
            return false
        }

        if ext == "py" {
            return source.contains("from vex import")
                || source.contains("import vex")
        }

        return source.contains("#include \"vex.h\"")
            || source.contains("#include <vex.h>")
            || source.contains("using namespace vex;")
    }

    private func isVEXcodeExportFile(_ fileURL: URL) -> Bool {
        let ext = fileURL.pathExtension.lowercased()
        return ext == "v5cpp" || ext == "v5python"
    }

    private func discoverVEXcodeSourceFiles(in rootPath: String) -> [URL] {
        let rootURL = URL(fileURLWithPath: rootPath)
        guard let enumerator = FileManager.default.enumerator(
            at: rootURL,
            includingPropertiesForKeys: [.isDirectoryKey, .isRegularFileKey],
            options: [.skipsHiddenFiles],
            errorHandler: { _, _ in true }
        ) else {
            return []
        }

        var files: [URL] = []
        for case let fileURL as URL in enumerator {
            if motorScanSkippedDirectoryNames.contains(fileURL.lastPathComponent) {
                enumerator.skipDescendants()
                continue
            }

            guard looksLikeVEXcodeSource(fileURL) else {
                continue
            }

            files.append(fileURL)
        }

        return files.sorted {
            $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
        }
    }

    private func basicImportBlueprint(workspaceName: String) -> GoodebotWorkspaceBlueprint {
        GoodebotWorkspaceBlueprint(
            workspaceName: workspaceName,
            ports: defaultBlueprintPorts(),
            pneumaticBanks: [],
            modules: GoodebotModuleSelection(),
            setupMode: .standard,
            multiBrainCount: 1,
            runtime: .goodebot,
            imuPort: 11,
            driveMode: .tank,
            driveInverted: true,
            driveLeftPorts: [],
            driveRightPorts: [],
            controllerMapping: [:],
            autonSequence: [
                GoodebotBlueprintAutonStep(action: .driveForward),
                GoodebotBlueprintAutonStep(action: .wait)
            ]
        )
    }

    private func importedGoodecodeWorkspaceRootURL(
        workspaceName: String,
        workspaceParentPath: String?
    ) -> Result<URL, UserFacingError> {
        let normalizedWorkspaceName = sanitizeWorkspaceName(workspaceName)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedWorkspaceName.isEmpty else {
            return .failure(UserFacingError("Workspace name is required."))
        }

        let normalizedParent = workspaceParentPath?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if normalizedParent.isEmpty, let accessError = primeDocumentsWorkspaceAccess() {
            return .failure(UserFacingError(accessError))
        }

        let fm = FileManager.default
        let workspaceRoot = normalizedParent.isEmpty
            ? defaultWorkspaceRootURL
            : URL(fileURLWithPath: normalizedPath(normalizedParent))

        do {
            try fm.createDirectory(at: workspaceRoot, withIntermediateDirectories: true)
        } catch {
            return .failure(UserFacingError("Failed creating workspace folder: \(error.localizedDescription)"))
        }

        var rootURL = workspaceRoot.appendingPathComponent(normalizedWorkspaceName, isDirectory: true)
        var suffix = 2
        while fm.fileExists(atPath: rootURL.path) {
            rootURL = workspaceRoot.appendingPathComponent("\(normalizedWorkspaceName)_\(suffix)", isDirectory: true)
            suffix += 1
        }

        do {
            try fm.createDirectory(at: rootURL, withIntermediateDirectories: true)
        } catch {
            return .failure(UserFacingError("Failed creating imported workspace root: \(error.localizedDescription)"))
        }

        return .success(rootURL)
    }

    private func sanitizedPythonIdentifier(_ raw: String, fallback: String) -> String {
        let sanitizedScalars = raw.unicodeScalars.map { scalar -> Character in
            if CharacterSet.alphanumerics.contains(scalar) {
                return Character(String(scalar).lowercased())
            }
            return "_"
        }
        var value = String(sanitizedScalars)
        while value.contains("__") {
            value = value.replacingOccurrences(of: "__", with: "_")
        }
        value = value.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        if value.isEmpty {
            value = fallback
        }
        if let first = value.first, first.isNumber {
            value = "\(fallback)_\(value)"
        }
        return value
    }

    private func goodecodeSignedPortLiteral(_ portValue: PortValue) -> String {
        portValue.reversed ? "-\(portValue.value)" : "\(portValue.value)"
    }

    private func generatedImportedGoodecodeMainContents(
        workspaceName: String,
        sourceLabel: String,
        motors: [ProsDetectedMotor],
        pneumaticBanks: [GoodebotPneumaticPort]
    ) -> String {
        let deduplicatedMotors = deduplicatedDetectedMotors(motors)
        let roleDisplayNames: [(role: ProsDetectedMotorRole, identifier: String, displayName: String)] = [
            (.driveLeft, "left_drive", "Left Drive"),
            (.driveRight, "right_drive", "Right Drive"),
            (.drive, "drive", "Drive"),
            (
                .intake,
                "intake",
                preferredMechanismLabel(
                    from: deduplicatedMotors.filter { $0.role == .intake },
                    defaultLabel: "Intake"
                ) ?? "Intake"
            ),
            (
                .outake,
                "outake",
                preferredMechanismLabel(
                    from: deduplicatedMotors.filter { $0.role == .outake },
                    defaultLabel: "Outtake"
                ) ?? "Outtake"
            )
        ]

        var declarationLines: [String] = []
        for roleGroup in roleDisplayNames {
            let matching = deduplicatedMotors
                .filter { $0.role == roleGroup.role }
                .sorted { $0.portValue.value < $1.portValue.value }
            guard !matching.isEmpty else { continue }

            let signedPorts = matching.map { goodecodeSignedPortLiteral($0.portValue) }
            if matching.count == 1 {
                declarationLines.append(
                    "    \(roleGroup.identifier) = ctx.motor(port=\(signedPorts[0]), name=\(pythonStringLiteral(roleGroup.displayName)))"
                )
            } else {
                declarationLines.append(
                    "    \(roleGroup.identifier) = ctx.motor_group(ports=[\(signedPorts.joined(separator: ", "))], name=\(pythonStringLiteral(roleGroup.displayName)))"
                )
            }
        }

        let otherMotors = deduplicatedMotors
            .filter { $0.role == .other }
            .sorted { lhs, rhs in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        for (index, motor) in otherMotors.enumerated() {
            let identifier = sanitizedPythonIdentifier(motor.name, fallback: "motor_\(index + 1)")
            declarationLines.append(
                "    \(identifier) = ctx.motor(port=\(goodecodeSignedPortLiteral(motor.portValue)), name=\(pythonStringLiteral(motor.name)))"
            )
        }

        if declarationLines.isEmpty {
            declarationLines = [
                "    # No motors were confidently parsed from the imported project.",
                "    # Use Goodecode Studio to assign ports and add shared motors."
            ]
        }

        let pneumaticComment: String
        if pneumaticBanks.isEmpty {
            pneumaticComment = "    # No pneumatic banks were detected during import."
        } else {
            pneumaticComment = "    # Detected pneumatic banks: \(pneumaticBanks.map(\.rawValue).joined(separator: ", "))."
        }

        let sourceSummary = deduplicatedMotors.isEmpty
            ? "Imported \(sourceLabel) workspace ready"
            : "Imported \(sourceLabel) workspace with \(deduplicatedMotors.count) detected motor(s)"

        return """
# Converted into Goodecode by Goodebot.
# Original source is preserved under imports/original and is reference-only.

from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title("\(workspaceName)")
    ctx.status("\(sourceSummary)")
    ctx.use_brain_icon("power")
    configure_robot(ctx)


def configure_robot(ctx: Any) -> None:
\(declarationLines.joined(separator: "\n"))
\(pneumaticComment)


def autonomous(ctx: Any) -> None:
    ctx.status("Autonomous placeholder")


def opcontrol(ctx: Any) -> None:
    ctx.status("Driver control ready")
    while ctx.enabled():
        ctx.sleep_ms(20)
"""
    }

    private func generatedImportedGoodecodeScreenContents(
        workspaceName: String,
        sourceLabel: String
    ) -> String {
        """
def build_info_screen(ctx):
    ctx.title("\(workspaceName)")
    ctx.info("Imported from \(sourceLabel)")
    ctx.info("Edited in Goodecode Studio")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
"""
    }

    private func importedGoodecodeBlueprint(
        workspaceName: String,
        motors: [ProsDetectedMotor],
        pneumatics: [ProsDetectedPneumatic]
    ) -> GoodebotWorkspaceBlueprint {
        let inferred = inferredPortMap(
            from: motors,
            pneumaticBanks: pneumatics.map(\.bank)
        )
        var blueprint = basicImportBlueprint(workspaceName: workspaceName)
        let deduplicatedMotors = deduplicatedDetectedMotors(motors)
        var ports = defaultBlueprintPorts()

        for motor in deduplicatedMotors where (1...21).contains(motor.portValue.value) {
            var config = ports[motor.portValue.value - 1]
            config.deviceType = .motor
            config.reversed = motor.portValue.reversed
            switch motor.role {
            case .driveLeft, .driveRight, .drive:
                config.group = .drive
            case .intake:
                config.group = .intake
            case .outake:
                config.group = .outake
            case .other:
                config.group = .other
            }
            ports[motor.portValue.value - 1] = config
        }

        blueprint.ports = ports
        let otherMechanismLabels = deduplicatedMotors
            .filter { $0.role == .other }
            .compactMap { cleanedMechanismLabel(from: $0.name) }
        blueprint.mechanismLabels = GoodebotMechanismLabels(
            intake: preferredMechanismLabel(
                from: deduplicatedMotors.filter { $0.role == .intake },
                defaultLabel: GoodebotMechanismLabels.defaults.intake
            ) ?? GoodebotMechanismLabels.defaults.intake,
            outake: preferredMechanismLabel(
                from: deduplicatedMotors.filter { $0.role == .outake },
                defaultLabel: otherMechanismLabels.first ?? GoodebotMechanismLabels.defaults.outake
            ) ?? otherMechanismLabels.first ?? GoodebotMechanismLabels.defaults.outake,
            eject: preferredMechanismLabel(
                from: deduplicatedMotors.filter { cleanedMechanismLabel(from: $0.name)?.lowercased().contains("eject") == true },
                defaultLabel: GoodebotMechanismLabels.defaults.eject
            ) ?? GoodebotMechanismLabels.defaults.eject
        )
        blueprint.pneumaticBanks = GoodebotPneumaticPort.normalized(pneumatics.map(\.bank))
        blueprint.driveLeftPorts = deduplicatedPorts([inferred.leftOuter1.value, inferred.leftOuter2.value, inferred.leftMiddle.value])
        blueprint.driveRightPorts = deduplicatedPorts([inferred.rightOuter1.value, inferred.rightOuter2.value, inferred.rightMiddle.value])
        blueprint.driveMode = .tank
        blueprint.driveInverted = true
        blueprint.runtime = .goodebot
        var robotBuilder = GoodebotRobotBuilderModel.legacy(
            workspaceName: workspaceName,
            ports: ports,
            pneumaticBanks: blueprint.pneumaticBanks,
            mechanismLabels: blueprint.mechanismLabels,
            imuPort: blueprint.imuPort,
            driveMode: blueprint.driveMode,
            autonTuning: blueprint.autonTuning
        )
        robotBuilder.importReport = [
            GoodebotImportReportItem(
                severity: .mapped,
                title: "Detected motors converted",
                mappedFeature: "Robot Builder motor groups",
                note: "\(deduplicatedMotors.count) motor declaration(s) were mapped into editable Goodebot hardware."
            ),
            GoodebotImportReportItem(
                severity: .mapped,
                title: "Detected pneumatics converted",
                mappedFeature: "Robot Builder pneumatics",
                note: "\(blueprint.pneumaticBanks.count) pneumatic bank(s) were mapped into editable Goodebot hardware."
            ),
            GoodebotImportReportItem(
                severity: .warning,
                title: "Original source preserved",
                mappedFeature: "Goodecode imports/original",
                note: "The runnable output is now Goodecode-native; review unsupported source code before match use."
            )
        ]
        blueprint.robotBuilder = robotBuilder
        return normalizedWorkspaceBlueprint(blueprint)
    }

    private func copyImportedOriginalItems(
        _ items: [(sourceURL: URL, relativeDestination: String)],
        to importsRootURL: URL
    ) throws {
        let fm = FileManager.default
        for item in items {
            let destinationURL = importsRootURL.appendingPathComponent(item.relativeDestination)
            try fm.createDirectory(at: destinationURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            if fm.fileExists(atPath: destinationURL.path) {
                try fm.removeItem(at: destinationURL)
            }
            try fm.copyItem(at: item.sourceURL, to: destinationURL)
        }
    }

    private func writeImportedGoodecodeManifest(
        at url: URL,
        importKind: String,
        sourceLabel: String,
        workspaceName: String,
        preservedItems: [(sourceURL: URL, relativeDestination: String)],
        motors: [ProsDetectedMotor],
        pneumatics: [ProsDetectedPneumatic]
    ) throws {
        let payload: [String: Any] = [
            "importKind": importKind,
            "sourceLabel": sourceLabel,
            "workspaceName": workspaceName,
            "generatedAt": ISO8601DateFormatter().string(from: Date()),
            "preservedSources": preservedItems.map { item in
                [
                    "originalPath": item.sourceURL.path,
                    "preservedPath": item.relativeDestination
                ]
            },
            "detectedMotors": deduplicatedDetectedMotors(motors).map { motor in
                [
                    "name": motor.name,
                    "port": motor.portValue.value,
                    "reversed": motor.portValue.reversed,
                    "role": motor.role.rawValue,
                    "sourcePath": motor.sourcePath,
                    "line": motor.line
                ]
            },
            "detectedPneumatics": deduplicatedDetectedPneumatics(pneumatics).map { pneumatic in
                [
                    "name": pneumatic.name,
                    "bank": pneumatic.bank.rawValue,
                    "sourcePath": pneumatic.sourcePath,
                    "line": pneumatic.line
                ]
            }
        ]

        let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: url, options: .atomic)
    }

    private func writeConvertedGoodecodeWorkspace(
        at rootURL: URL,
        workspaceName: String,
        importKind: String,
        sourceLabel: String,
        preservedItems: [(sourceURL: URL, relativeDestination: String)],
        motors: [ProsDetectedMotor],
        pneumatics: [ProsDetectedPneumatic]
    ) throws {
        let goodecodeRootURL = newGoodecodeRootURL(in: rootURL, workspaceName: workspaceName)
        let srcURL = goodecodeRootURL.appendingPathComponent("src", isDirectory: true)
        let vscodeURL = goodecodeRootURL.appendingPathComponent(".vscode", isDirectory: true)
        let importsRootURL = goodecodeRootURL.appendingPathComponent("imports", isDirectory: true)

        try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: vscodeURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: importsRootURL, withIntermediateDirectories: true)

        try writeGoodecodeFile(
            nativeGoodecodeManifestContents(workspaceName: workspaceName),
            to: goodecodeRootURL.appendingPathComponent("goodecode.toml").path,
            overwriteExisting: true
        )
        try writeGoodecodeFile(
            generatedImportedGoodecodeMainContents(
                workspaceName: workspaceName,
                sourceLabel: sourceLabel,
                motors: motors,
                pneumaticBanks: GoodebotPneumaticPort.normalized(pneumatics.map(\.bank))
            ),
            to: srcURL.appendingPathComponent("main.goode.py").path,
            overwriteExisting: true
        )
        try writeGoodecodeFile(
            generatedImportedGoodecodeScreenContents(
                workspaceName: workspaceName,
                sourceLabel: sourceLabel
            ),
            to: srcURL.appendingPathComponent("screen.goode.py").path,
            overwriteExisting: true
        )
        try writeGoodecodeFile(
            nativeGoodecodeReadmeContents(workspaceName: workspaceName),
            to: goodecodeRootURL.appendingPathComponent("README.md").path,
            overwriteExisting: true
        )
        try writeGoodecodeFile("""
{
  "recommendations": [
    "bansextus.goodecode"
  ]
}
""", to: vscodeURL.appendingPathComponent("extensions.json").path, overwriteExisting: true)
        try writeGoodecodeFile("""
{
  "files.associations": {
    "*.goode.py": "goodecode",
    "*.goodecode": "goodecode"
  }
}
""", to: vscodeURL.appendingPathComponent("settings.json").path, overwriteExisting: true)

        try copyImportedOriginalItems(
            preservedItems,
            to: importsRootURL.appendingPathComponent("original", isDirectory: true)
        )
        try writeImportedGoodecodeManifest(
            at: importsRootURL.appendingPathComponent("\(importKind)_import_manifest.json"),
            importKind: importKind,
            sourceLabel: sourceLabel,
            workspaceName: workspaceName,
            preservedItems: preservedItems,
            motors: motors,
            pneumatics: pneumatics
        )

        let blueprint = importedGoodecodeBlueprint(
            workspaceName: workspaceName,
            motors: motors,
            pneumatics: pneumatics
        )
        saveWorkspaceBlueprintDocument(blueprint, rootURL: rootURL)
        try writePortMap(
            wizardPortMap(from: blueprint),
            to: goodecodeRootURL.appendingPathComponent(portMapFileName).path
        )
    }

    private func convertProsImportPlanToGoodecodeWorkspace(
        _ plan: ProsImportPlan,
        workspaceParentPath: String?
    ) -> String? {
        let hydratedCandidates = plan.candidates.map { candidate -> ProsImportCandidate in
            guard !candidate.isHydrated else {
                return candidate
            }
            let scan = scanProsImportPreviewDetails(projectPath: candidate.projectRootPath)
            return ProsImportCandidate(
                displayName: candidate.displayName,
                relativePath: candidate.relativePath,
                projectRootPath: candidate.projectRootPath,
                sourceFileCount: scan.sourceFileCount,
                detectedMotors: scan.motors,
                detectedPneumatics: scan.pneumatics,
                detectedInterBrainLinks: scan.smartLinks,
                inferredADILinks: [],
                isHydrated: true
            )
        }

        let activeCandidates = hydratedCandidates.filter {
            FileManager.default.fileExists(atPath: $0.projectRootPath)
        }
        guard !activeCandidates.isEmpty else {
            return "No importable robot projects were found."
        }

        let rootURL: URL
        switch importedGoodecodeWorkspaceRootURL(
            workspaceName: plan.suggestedWorkspaceName,
            workspaceParentPath: workspaceParentPath
        ) {
        case .failure(let error):
            return error.message
        case .success(let resolved):
            rootURL = resolved
        }

        let motors = deduplicatedDetectedMotors(activeCandidates.flatMap { $0.detectedMotors })
        let pneumatics = deduplicatedDetectedPneumatics(activeCandidates.flatMap { $0.detectedPneumatics })
        let preservedItems = activeCandidates.map { candidate in
            (
                sourceURL: URL(fileURLWithPath: candidate.projectRootPath, isDirectory: true),
                relativeDestination: "pros/\(candidate.relativePath)"
            )
        }

        do {
            try writeConvertedGoodecodeWorkspace(
                at: rootURL,
                workspaceName: rootURL.lastPathComponent,
                importKind: "pros",
                sourceLabel: "Robot Source",
                preservedItems: preservedItems,
                motors: motors,
                pneumatics: pneumatics
            )
        } catch {
            return "Failed converting robot import into Goodecode: \(error.localizedDescription)"
        }

        return importGoodecodeWorkspace(from: rootURL.path)
    }

    private func convertVEXcodeCandidatesToGoodecodeWorkspace(
        _ candidates: [VEXcodeImportCandidate],
        workspaceName: String,
        workspaceParentPath: String?
    ) -> String? {
        let activeCandidates = candidates.filter { !$0.sourceFilePaths.isEmpty }
        guard !activeCandidates.isEmpty else {
            return "Select at least one robot source program to import."
        }

        let rootURL: URL
        switch importedGoodecodeWorkspaceRootURL(
            workspaceName: workspaceName,
            workspaceParentPath: workspaceParentPath
        ) {
        case .failure(let error):
            return error.message
        case .success(let resolved):
            rootURL = resolved
        }

        let motors = deduplicatedDetectedMotors(activeCandidates.flatMap { $0.detectedMotors })
        let pneumatics = deduplicatedDetectedPneumatics(activeCandidates.flatMap { $0.detectedPneumatics })
        let preservedItems: [(sourceURL: URL, relativeDestination: String)] = activeCandidates.flatMap { candidate in
            let sourceRootURL = URL(fileURLWithPath: candidate.sourceRootPath, isDirectory: true)
            return candidate.sourceFilePaths.map { sourcePath in
                let sourceURL = URL(fileURLWithPath: sourcePath)
                let relativePath = scaffoldRelativePath(for: sourceURL, under: sourceRootURL)
                return (
                    sourceURL: sourceURL,
                    relativeDestination: "vexcode/\(sanitizeWorkspaceName(candidate.displayName))/\(relativePath)"
                )
            }
        }

        do {
            try writeConvertedGoodecodeWorkspace(
                at: rootURL,
                workspaceName: rootURL.lastPathComponent,
                importKind: "vexcode",
                sourceLabel: "Robot Source",
                preservedItems: preservedItems,
                motors: motors,
                pneumatics: pneumatics
            )
        } catch {
            return "Failed converting robot source import into Goodecode: \(error.localizedDescription)"
        }

        return importGoodecodeWorkspace(from: rootURL.path)
    }

    private struct VEXcodeImportMaterializationResult {
        let generatedProjects: [ProsProject]
        let seededMotorMap: [String: [ProsDetectedMotor]]
        let seededStatusMap: [String: String]
        let candidateByProjectRelativePath: [String: VEXcodeImportCandidate]
    }

    private func sanitizedProjectDirectoryName(from raw: String, fallback index: Int) -> String {
        let trimmed = sanitizeWorkspaceName(raw).trimmingCharacters(in: .whitespacesAndNewlines)
        let collapsed = trimmed.isEmpty ? "Imported_Project_\(index)" : trimmed
        return collapsed.replacingOccurrences(of: " ", with: "_") + "_PROS"
    }

    private func sanitizedCppIdentifier(_ raw: String, fallback index: Int) -> String {
        let filtered = raw.map { character -> Character in
            if character.isLetter || character.isNumber || character == "_" {
                return character
            }
            return "_"
        }
        var value = String(filtered)
        while value.contains("__") {
            value = value.replacingOccurrences(of: "__", with: "_")
        }
        value = value.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        if value.isEmpty {
            return "motor_\(index + 1)"
        }
        if let first = value.first, first.isNumber {
            value = "motor_\(value)"
        }
        return value
    }

    private func vexcodeSourceKind(for sourceFile: URL) -> String {
        switch sourceFile.pathExtension.lowercased() {
        case "v5python", "py":
            return "vexcode-python"
        default:
            return "vexcode-cpp"
        }
    }

    private struct VEXcodeImportUnit {
        let id: String
        let displayName: String
        let primarySourcePath: String
        let sourceRootPath: String
        let sourceFilePaths: [String]
    }

    private func resolvedVEXcodeImportUnits(from selectionPaths: [String]) -> [VEXcodeImportUnit] {
        var groupedUnits: [String: [URL]] = [:]

        func appendUnitFiles(_ files: [URL], key: String) {
            let sortedFiles = files.sorted {
                $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
            }
            guard !sortedFiles.isEmpty else { return }
            if groupedUnits[key] == nil {
                groupedUnits[key] = sortedFiles
            }
        }

        for path in selectionPaths.map(normalizedPath) {
            let fileURL = URL(fileURLWithPath: path)
            if isDirectory(path) {
                let discovered = discoverVEXcodeSourceFiles(in: path)
                for file in discovered {
                    let key = vexcodeImportGroupingKey(for: file)
                    if groupedUnits[key] != nil { continue }
                    appendUnitFiles(vexcodeImportUnitFiles(for: file), key: key)
                }
                continue
            }

            guard looksLikeVEXcodeSource(fileURL) else { continue }
            let key = vexcodeImportGroupingKey(for: fileURL)
            if groupedUnits[key] != nil { continue }
            appendUnitFiles(vexcodeImportUnitFiles(for: fileURL), key: key)
        }

        return groupedUnits.keys.sorted().compactMap { key in
            guard let files = groupedUnits[key], !files.isEmpty else { return nil }
            let rootURL = vexcodeUnitRootURL(forKey: key, files: files)
            let primaryURL = preferredPrimaryVEXcodeSource(in: files)
            let displayName = vexcodeUnitDisplayName(for: rootURL, primarySource: primaryURL)
            return VEXcodeImportUnit(
                id: key,
                displayName: displayName,
                primarySourcePath: primaryURL.path,
                sourceRootPath: rootURL.path,
                sourceFilePaths: files.map(\.path)
            )
        }
    }

    private func buildVEXcodeImportCandidate(from unit: VEXcodeImportUnit) -> VEXcodeImportCandidate {
        let sourceRootURL = URL(fileURLWithPath: unit.sourceRootPath)
        let sourceFiles = unit.sourceFilePaths.map { URL(fileURLWithPath: $0) }
        var detected: [ProsDetectedMotor] = []
        var detectedPneumatics: [ProsDetectedPneumatic] = []

        for sourceFile in sourceFiles {
            let sourceText: String
            if let utf8 = try? String(contentsOf: sourceFile, encoding: .utf8) {
                sourceText = utf8
            } else if let data = try? Data(contentsOf: sourceFile) {
                sourceText = String(decoding: data, as: UTF8.self)
            } else {
                sourceText = ""
            }

            let relativePath = scaffoldRelativePath(for: sourceFile, under: sourceRootURL)
            detected.append(contentsOf: detectMotors(in: sourceText, relativePath: relativePath))
            detectedPneumatics.append(contentsOf: detectPneumatics(in: sourceText, relativePath: relativePath))
        }

        return VEXcodeImportCandidate(
            id: unit.id,
            displayName: unit.displayName,
            primarySourcePath: unit.primarySourcePath,
            sourceRootPath: unit.sourceRootPath,
            sourceFilePaths: unit.sourceFilePaths,
            sourceKind: vexcodeSourceKind(for: URL(fileURLWithPath: unit.primarySourcePath)),
            detectedMotors: deduplicatedDetectedMotors(detected),
            detectedPneumatics: deduplicatedDetectedPneumatics(detectedPneumatics)
        )
    }

    private func vexcodeImportGroupingKey(for fileURL: URL) -> String {
        if let projectDirectory = vexcodeProjectDirectory(for: fileURL) {
            return "dir:\(projectDirectory.standardizedFileURL.path)"
        }
        return "file:\(fileURL.standardizedFileURL.path)"
    }

    private func vexcodeProjectDirectory(for fileURL: URL) -> URL? {
        let lowerName = fileURL.lastPathComponent.lowercased()
        let ext = fileURL.pathExtension.lowercased()
        if lowerName == "main.cpp"
            || lowerName == "main.py"
            || lowerName == "robot-config.cpp"
            || lowerName == "robot-config.py" {
            return fileURL.deletingLastPathComponent()
        }

        guard ext == "cpp" || ext == "cc" || ext == "cxx" || ext == "py" else {
            return nil
        }

        let parent = fileURL.deletingLastPathComponent()
        let companionNames = ["main.cpp", "main.py", "robot-config.cpp", "robot-config.py"]
        if companionNames.contains(where: { FileManager.default.fileExists(atPath: parent.appendingPathComponent($0).path) }) {
            return parent
        }
        return nil
    }

    private func vexcodeImportUnitFiles(for fileURL: URL) -> [URL] {
        if let projectDirectory = vexcodeProjectDirectory(for: fileURL) {
            return vexcodeCompanionSourceFiles(in: projectDirectory)
        }
        return [fileURL.standardizedFileURL]
    }

    private func vexcodeCompanionSourceFiles(in directoryURL: URL) -> [URL] {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        return entries.filter { looksLikeVEXcodeSource($0) }.sorted {
            $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
        }
    }

    private func vexcodeUnitRootURL(forKey key: String, files: [URL]) -> URL {
        if key.hasPrefix("dir:") {
            return URL(fileURLWithPath: String(key.dropFirst(4)))
        }
        return files.first?.deletingLastPathComponent() ?? URL(fileURLWithPath: "/")
    }

    private func preferredPrimaryVEXcodeSource(in files: [URL]) -> URL {
        let priorityNames = ["main.cpp", "main.py", "robot-config.cpp", "robot-config.py"]
        if let prioritized = priorityNames.compactMap({ name in
            files.first { $0.lastPathComponent.lowercased() == name }
        }).first {
            return prioritized
        }
        if let standalone = files.first(where: {
            let ext = $0.pathExtension.lowercased()
            return ext == "v5cpp" || ext == "v5python"
        }) {
            return standalone
        }
        return files.sorted {
            $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
        }.first ?? files[0]
    }

    private func vexcodeUnitDisplayName(for rootURL: URL, primarySource: URL) -> String {
        let lowerName = primarySource.lastPathComponent.lowercased()
        if lowerName == "main.cpp"
            || lowerName == "main.py"
            || lowerName == "robot-config.cpp"
            || lowerName == "robot-config.py" {
            return sanitizeWorkspaceName(rootURL.lastPathComponent)
        }
        return sanitizeWorkspaceName(primarySource.deletingPathExtension().lastPathComponent)
    }

    private func resolvedVEXcodeSourceFiles(from selectionPaths: [String]) -> [URL] {
        var seen = Set<String>()
        var files: [URL] = []

        for path in selectionPaths.map(normalizedPath) {
            let fileURL = URL(fileURLWithPath: path)
            if isDirectory(path) {
                for nested in discoverVEXcodeSourceFiles(in: path) {
                    let normalized = nested.standardizedFileURL.path
                    if seen.insert(normalized).inserted {
                        files.append(nested)
                    }
                }
                continue
            }

            guard looksLikeVEXcodeSource(fileURL) else {
                continue
            }

            let normalized = fileURL.standardizedFileURL.path
            if seen.insert(normalized).inserted {
                files.append(fileURL)
            }
        }

        return files.sorted {
            $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
        }
    }

    private func resolvedProsProjectRoots(from selectionPaths: [String]) -> [URL] {
        var seen = Set<String>()
        var roots: [URL] = []

        for path in selectionPaths.map(normalizedPath) {
            let fileURL = URL(fileURLWithPath: path)
            if isDirectory(path) {
                if isProsProjectDirectory(path) {
                    let normalized = fileURL.standardizedFileURL.path
                    if seen.insert(normalized).inserted {
                        roots.append(fileURL)
                    }
                    continue
                }

                for project in discoverProsProjects(in: path) {
                    let projectURL = fileURL.appendingPathComponent(project.relativePath)
                    let normalized = projectURL.standardizedFileURL.path
                    if seen.insert(normalized).inserted {
                        roots.append(projectURL)
                    }
                }
                continue
            }

            guard fileURL.lastPathComponent == prosProjectFileName else {
                continue
            }

            let projectRoot = fileURL.deletingLastPathComponent()
            let normalized = projectRoot.standardizedFileURL.path
            if seen.insert(normalized).inserted {
                roots.append(projectRoot)
            }
        }

        return roots.sorted {
            $0.path.localizedCaseInsensitiveCompare($1.path) == .orderedAscending
        }
    }

    private func commonAncestorURL(for urls: [URL]) -> URL? {
        let standardized = urls.map(\.standardizedFileURL)
        guard let first = standardized.first else {
            return nil
        }

        var sharedComponents = first.pathComponents
        for url in standardized.dropFirst() {
            let components = url.pathComponents
            var nextShared: [String] = []
            for (lhs, rhs) in zip(sharedComponents, components) {
                guard lhs == rhs else { break }
                nextShared.append(lhs)
            }
            sharedComponents = nextShared
            if sharedComponents.isEmpty {
                return URL(fileURLWithPath: "/")
            }
        }

        return sharedComponents.dropFirst().reduce(URL(fileURLWithPath: "/")) { partial, component in
            partial.appendingPathComponent(component, isDirectory: true)
        }
    }

    private func uniqueProjectDirectoryURL(in parentURL: URL, preferredName: String) -> URL {
        let fm = FileManager.default
        let baseName = preferredName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Imported_Project"
            : preferredName

        var candidate = parentURL.appendingPathComponent(baseName, isDirectory: true)
        var suffix = 2
        while fm.fileExists(atPath: candidate.path) {
            candidate = parentURL.appendingPathComponent("\(baseName)_\(suffix)", isDirectory: true)
            suffix += 1
        }
        return candidate
    }

    private func currentWorkspaceProsRootURL() -> URL? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        return URL(fileURLWithPath: repoPath).appendingPathComponent("Pros projects", isDirectory: true)
    }

    private func refreshWorkspaceAfterProgramImport(
        sourceName: String,
        seededMotorMap: [String: [ProsDetectedMotor]] = [:],
        seededStatusMap: [String: String] = [:],
        statusMessage: String? = nil,
        preserveWorkspaceMode: Bool = true
    ) -> String? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Select or create a workspace before adding programs."
        }

        let discovered = discoverProsProjects(in: repoPath)
        guard !discovered.isEmpty else {
            return "No robot projects were found after importing programs."
        }

        let previousMotorMap = detectedMotorsByProject
        let previousStatusMap = detectedMotorStatusByProject
        let previousMode = workspaceMode

        projects = discovered
        applyProjectNameOverrides()

        let validPaths = Set(discovered.map(\.relativePath))
        var mergedMotorMap = previousMotorMap.filter { validPaths.contains($0.key) }
        var mergedStatusMap = previousStatusMap.filter { validPaths.contains($0.key) }
        for (key, value) in seededMotorMap {
            mergedMotorMap[key] = value
        }
        for (key, value) in seededStatusMap {
            mergedStatusMap[key] = value
        }
        detectedMotorsByProject = mergedMotorMap
        detectedMotorStatusByProject = mergedStatusMap

        workspaceMode = preserveWorkspaceMode
            ? (previousMode == .none ? .importedEZTemplate : previousMode)
            : .importedEZTemplate
        workspaceReady = true
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)

        loadReadme()
        loadManual()
        refreshPortMapSelection()
        deferLiveWorkspaceDerivation = true
        withDeferredWorkspaceRefresh {
            loadPortMapFromRepoIfAvailable()
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: sourceName)
            syncPlannerConfigurationToPrimaryControls()
            ensureValidControllerMappingProgram()
        }
        publishFastWorkspacePlaceholderSnapshots(sourceName: sourceName)
        scheduleWorkspaceWarmup(
            sourceName: sourceName,
            ensureFooter: true,
            seedGoodecode: true,
            configureAutonPlanner: true
        )

        if let statusMessage, !statusMessage.isEmpty {
            repositorySelectionStatus = statusMessage
            appendLog(statusMessage)
        }

        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    private func materializeVEXcodeImportedProjects(
        at workspaceRootURL: URL,
        sourceRootURL: URL,
        sourceFiles: [URL],
        importBlueprint: GoodebotWorkspaceBlueprint
    ) -> VEXcodeImportMaterializationResult? {
        let fm = FileManager.default
        let prosRoot = workspaceRootURL.appendingPathComponent("Pros projects", isDirectory: true)

        do {
            try fm.createDirectory(at: prosRoot, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating Goodecode projects folder for source import: \(error.localizedDescription)")
            return nil
        }

        var generatedProjects: [ProsProject] = []
        var seededMotorMap: [String: [ProsDetectedMotor]] = [:]
        var seededStatusMap: [String: String] = [:]
        var candidateByProjectRelativePath: [String: VEXcodeImportCandidate] = [:]
        var usedDirectoryNames = Set<String>((try? fm.contentsOfDirectory(atPath: prosRoot.path)) ?? [])

        for (index, sourceFile) in sourceFiles.enumerated() {
            let displayName = sanitizeWorkspaceName(sourceFile.deletingPathExtension().lastPathComponent)
            var directoryName = sanitizedProjectDirectoryName(from: displayName, fallback: index + 1)
            var directorySuffix = 2
            while !usedDirectoryNames.insert(directoryName).inserted {
                directoryName = sanitizedProjectDirectoryName(from: "\(displayName)_\(directorySuffix)", fallback: index + 1)
                directorySuffix += 1
            }

            let projectURL = prosRoot.appendingPathComponent(directoryName, isDirectory: true)

            let scaffoldInstalled = installProsProjectScaffold(
                at: projectURL,
                projectName: displayName,
                preserveExistingMainCpp: false,
                replaceProjectFileIfNeeded: true
            )
            if !scaffoldInstalled {
                writeFallbackVEXcodeImportedProject(at: projectURL, projectName: displayName)
            }

            let sourceRelativePath = scaffoldRelativePath(for: sourceFile, under: sourceRootURL)
            let sourceText: String
            if let utf8 = try? String(contentsOf: sourceFile, encoding: .utf8) {
                sourceText = utf8
            } else if let data = try? Data(contentsOf: sourceFile) {
                sourceText = String(decoding: data, as: UTF8.self)
            } else {
                sourceText = ""
            }

            let detected = detectMotors(in: sourceText, relativePath: sourceRelativePath)
            let detectedPneumatics = detectPneumatics(in: sourceText, relativePath: sourceRelativePath)
            let sourceKind = vexcodeSourceKind(for: sourceFile)

            do {
                let importsRoot = projectURL.appendingPathComponent("imports").appendingPathComponent("original")
                let originalDestination = importsRoot.appendingPathComponent(sourceRelativePath)
                try fm.createDirectory(at: originalDestination.deletingLastPathComponent(), withIntermediateDirectories: true)
                if fm.fileExists(atPath: originalDestination.path) {
                    try fm.removeItem(at: originalDestination)
                }
                try fm.copyItem(at: sourceFile, to: originalDestination)

                let manifestURL = projectURL.appendingPathComponent("imports").appendingPathComponent("vexcode_import_manifest.json")
                let manifest: [String: Any] = [
                    "sourceKind": "vexcode-converted",
                    "language": sourceKind,
                    "originalFileName": sourceFile.lastPathComponent,
                    "originalRelativePath": sourceRelativePath,
                    "generatedAt": ISO8601DateFormatter().string(from: Date())
                ]
                let manifestData = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
                try manifestData.write(to: manifestURL, options: .atomic)

                let mainCppURL = projectURL.appendingPathComponent("src").appendingPathComponent("main.cpp")
                try fm.createDirectory(at: mainCppURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                try generatedVEXcodeImportedMainCpp(
                    projectName: displayName,
                    sourceRelativePath: sourceRelativePath,
                    sourceKind: sourceKind,
                    motors: detected,
                    pneumatics: detectedPneumatics
                )
                .write(to: mainCppURL, atomically: true, encoding: .utf8)
            } catch {
                appendLog("Failed writing source import artifacts for \(displayName): \(error.localizedDescription)")
            }

            let relativePath = "Pros projects/\(directoryName)"
            generatedProjects.append(
                ProsProject(
                    name: displayName,
                    relativePath: relativePath,
                    slot: generatedProjects.count + 1
                )
            )
            seededMotorMap[relativePath] = detected
            seededStatusMap[relativePath] = detected.isEmpty
                ? "Imported from robot source (no motors parsed)."
                : "Imported from robot source (\(detected.count) motors parsed)."
            candidateByProjectRelativePath[relativePath] = VEXcodeImportCandidate(
                id: relativePath,
                displayName: displayName,
                primarySourcePath: sourceFile.path,
                sourceRootPath: sourceRootURL.path,
                sourceFilePaths: [sourceFile.path],
                sourceKind: sourceKind,
                detectedMotors: detected,
                detectedPneumatics: detectedPneumatics
            )
        }

        return VEXcodeImportMaterializationResult(
            generatedProjects: generatedProjects,
            seededMotorMap: seededMotorMap,
            seededStatusMap: seededStatusMap,
            candidateByProjectRelativePath: candidateByProjectRelativePath
        )
    }

    private func materializeVEXcodeImportedProjects(
        at workspaceRootURL: URL,
        candidates: [VEXcodeImportCandidate]
    ) -> VEXcodeImportMaterializationResult? {
        let fm = FileManager.default
        let prosRoot = workspaceRootURL.appendingPathComponent("Pros projects", isDirectory: true)

        do {
            try fm.createDirectory(at: prosRoot, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating Goodecode projects folder for source import: \(error.localizedDescription)")
            return nil
        }

        var generatedProjects: [ProsProject] = []
        var seededMotorMap: [String: [ProsDetectedMotor]] = [:]
        var seededStatusMap: [String: String] = [:]
        var candidateByProjectRelativePath: [String: VEXcodeImportCandidate] = [:]
        var usedDirectoryNames = Set<String>((try? fm.contentsOfDirectory(atPath: prosRoot.path)) ?? [])

        for (index, candidate) in candidates.enumerated() {
            let displayName = sanitizeWorkspaceName(candidate.displayName)
            var directoryName = sanitizedProjectDirectoryName(from: displayName, fallback: index + 1)
            var directorySuffix = 2
            while !usedDirectoryNames.insert(directoryName).inserted {
                directoryName = sanitizedProjectDirectoryName(from: "\(displayName)_\(directorySuffix)", fallback: index + 1)
                directorySuffix += 1
            }

            let projectURL = prosRoot.appendingPathComponent(directoryName, isDirectory: true)

            let scaffoldInstalled = installProsProjectScaffold(
                at: projectURL,
                projectName: displayName,
                preserveExistingMainCpp: false,
                replaceProjectFileIfNeeded: true
            )
            if !scaffoldInstalled {
                writeFallbackVEXcodeImportedProject(at: projectURL, projectName: displayName)
            }

            let sourceRootURL = URL(fileURLWithPath: candidate.sourceRootPath)
            let primarySourceURL = URL(fileURLWithPath: candidate.primarySourcePath)
            let sourceRelativePath = scaffoldRelativePath(for: primarySourceURL, under: sourceRootURL)

            do {
                let importsRoot = projectURL.appendingPathComponent("imports").appendingPathComponent("original")
                for sourcePath in candidate.sourceFilePaths {
                    let sourceURL = URL(fileURLWithPath: sourcePath)
                    let relativePath = scaffoldRelativePath(for: sourceURL, under: sourceRootURL)
                    let originalDestination = importsRoot.appendingPathComponent(relativePath)
                    try fm.createDirectory(at: originalDestination.deletingLastPathComponent(), withIntermediateDirectories: true)
                    if fm.fileExists(atPath: originalDestination.path) {
                        try fm.removeItem(at: originalDestination)
                    }
                    try fm.copyItem(at: sourceURL, to: originalDestination)
                }

                let manifestURL = projectURL.appendingPathComponent("imports").appendingPathComponent("vexcode_import_manifest.json")
                let manifest: [String: Any] = [
                    "sourceKind": "vexcode-converted",
                    "language": candidate.sourceKind,
                    "originalFileName": primarySourceURL.lastPathComponent,
                    "originalRelativePath": sourceRelativePath,
                    "originalFiles": candidate.sourceFilePaths.map {
                        scaffoldRelativePath(for: URL(fileURLWithPath: $0), under: sourceRootURL)
                    },
                    "generatedAt": ISO8601DateFormatter().string(from: Date())
                ]
                let manifestData = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
                try manifestData.write(to: manifestURL, options: .atomic)

                let mainCppURL = projectURL.appendingPathComponent("src").appendingPathComponent("main.cpp")
                try fm.createDirectory(at: mainCppURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                try generatedVEXcodeImportedMainCpp(
                    projectName: displayName,
                    sourceRelativePath: sourceRelativePath,
                    sourceKind: candidate.sourceKind,
                    motors: candidate.detectedMotors,
                    pneumatics: candidate.detectedPneumatics
                )
                .write(to: mainCppURL, atomically: true, encoding: .utf8)
            } catch {
                appendLog("Failed writing source import artifacts for \(displayName): \(error.localizedDescription)")
            }

            let relativePath = "Pros projects/\(directoryName)"
            generatedProjects.append(
                ProsProject(
                    name: displayName,
                    relativePath: relativePath,
                    slot: generatedProjects.count + 1
                )
            )
            seededMotorMap[relativePath] = candidate.detectedMotors
            seededStatusMap[relativePath] = candidate.detectedMotors.isEmpty
                ? "Imported from robot source (no motors parsed)."
                : "Imported from robot source (\(candidate.detectedMotors.count) motors parsed)."
            candidateByProjectRelativePath[relativePath] = candidate
        }

        return VEXcodeImportMaterializationResult(
            generatedProjects: generatedProjects,
            seededMotorMap: seededMotorMap,
            seededStatusMap: seededStatusMap,
            candidateByProjectRelativePath: candidateByProjectRelativePath
        )
    }

    private func generatedVEXcodeImportedMainCpp(
        projectName: String,
        sourceRelativePath: String,
        sourceKind: String,
        motors: [ProsDetectedMotor],
        pneumatics: [ProsDetectedPneumatic]
    ) -> String {
        let declarations = motors.enumerated().map { index, motor in
            let identifier = sanitizedCppIdentifier(motor.name, fallback: index)
            return "pros::Motor \(identifier)(\(motor.portValue.signed())); // \(motor.role.rawValue)"
        }
        let motorBlock = declarations.isEmpty
            ? "// No motor declarations were confidently parsed from the original robot source."
            : declarations.joined(separator: "\n")
        let pneumaticDeclarations = pneumatics.enumerated().map { index, pneumatic in
            let identifier = sanitizedCppIdentifier(pneumatic.name, fallback: motors.count + index)
            return "pros::adi::DigitalOut \(identifier)('\(pneumatic.bank.rawValue)');"
        }
        let pneumaticBlock = pneumaticDeclarations.isEmpty
            ? "// No pneumatic bank declarations were confidently parsed from the original robot source."
            : pneumaticDeclarations.joined(separator: "\n")

        return """
#include "main.h"

// Generated by Goodebot from \(sourceKind).
// Original source preserved under imports/original/\(sourceRelativePath).
// This scaffold stays minimal on purpose so imported code remains source-driven.

\(motorBlock)
\(pneumaticBlock.isEmpty ? "" : "\n\n\(pneumaticBlock)")

void initialize() {
  pros::lcd::initialize();
  pros::lcd::set_text(7, "\(escapedCppString(generatedProjectFooterText))");
}

void disabled() {}
void competition_initialize() {}
void autonomous() {}

void opcontrol() {
  while (true) {
    pros::delay(20);
  }
}
"""
    }

    private func importVEXcodeWorkspace(from folderPath: String, sourceFiles: [URL]) -> String? {
        if let accessError = primeDocumentsWorkspaceAccess() {
            return accessError
        }

        let sourceRootURL = URL(fileURLWithPath: folderPath)
        let fm = FileManager.default
        let safeWorkspaceName = sanitizeWorkspaceName(sourceRootURL.lastPathComponent + " Goodecode")
        let workspaceRoot = defaultWorkspaceRootURL

        do {
            try fm.createDirectory(at: workspaceRoot, withIntermediateDirectories: true)
        } catch {
            return "Failed creating workspace folder: \(error.localizedDescription)"
        }

        var rootURL = workspaceRoot.appendingPathComponent(safeWorkspaceName)
        var suffix = 2
        while fm.fileExists(atPath: rootURL.path) {
            rootURL = workspaceRoot.appendingPathComponent("\(safeWorkspaceName)_\(suffix)")
            suffix += 1
        }

        do {
            try fm.createDirectory(at: rootURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: rootURL.appendingPathComponent("Pros projects"), withIntermediateDirectories: true)
        } catch {
            return "Failed creating imported workspace root: \(error.localizedDescription)"
        }

        let importBlueprint = basicImportBlueprint(workspaceName: safeWorkspaceName)
        guard let materialized = materializeVEXcodeImportedProjects(
            at: rootURL,
            sourceRootURL: sourceRootURL,
            sourceFiles: sourceFiles,
            importBlueprint: importBlueprint
        ) else {
            return "Failed creating Goodecode projects from robot sources."
        }

        let generatedProjects = materialized.generatedProjects
        let seededMotorMap = materialized.seededMotorMap
        let seededStatusMap = materialized.seededStatusMap

        guard !generatedProjects.isEmpty else {
            return "No usable robot source entry files were found."
        }

        repoPath = rootURL.path
        persistRepoPath(repoPath)
        setAutoSaveEnabled(false)
        projects = generatedProjects
        applyProjectNameOverrides()
        detectedMotorsByProject = seededMotorMap
        detectedMotorStatusByProject = seededStatusMap
        workspaceName = safeWorkspaceName
        workspaceMode = .importedEZTemplate
        workspaceReady = true
        currentSection = .home
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)
        refreshPortMapSelection()
        applyRepoPersonilizationSnapshotIfCompatible(sourceName: "source import")

        for project in projects {
            guard let path = portMapRepoPath(for: project) else { continue }
            do {
                try writePortMap(inferredPortMap(for: project), to: path)
            } catch {
                appendLog("Failed seeding imported source port map for \(project.name): \(error.localizedDescription)")
            }
        }

        loadReadme()
        loadManual()
        deferLiveWorkspaceDerivation = true
        withDeferredWorkspaceRefresh {
            loadPortMapFromRepoIfAvailable()
            loadControllerMappingFromRepo()
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "source import")
            syncPlannerConfigurationToPrimaryControls()
            ensureValidControllerMappingProgram()
        }
        publishFastWorkspacePlaceholderSnapshots(sourceName: "source import")
        scheduleWorkspaceWarmup(
            sourceName: "source import",
            ensureFooter: true,
            seedGoodecode: true
        )
        appendLog("Imported robot source workspace from: \(folderPath)")
        appendLog("Generated projects from robot sources: \(generatedProjects.count)")
        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    private struct WorkspaceProjectTemplate {
        let directoryName: String
        let displayName: String
    }

    private func primaryWorkspaceProjectDisplayName(for blueprint: GoodebotWorkspaceBlueprint) -> String {
        let trimmed = blueprint.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Primary Runtime" : trimmed
    }

    private func workspaceBlueprintURL(rootURL: URL? = nil) -> URL? {
        let workspaceRoot = rootURL?.path ?? repoPath
        guard !workspaceRoot.isEmpty else {
            return nil
        }
        return URL(fileURLWithPath: workspaceRoot)
            .appendingPathComponent("Developer Extras")
            .appendingPathComponent(workspaceBlueprintFileName)
    }

    private func desiredProjects(for blueprint: GoodebotWorkspaceBlueprint) -> [WorkspaceProjectTemplate] {
        var templates: [WorkspaceProjectTemplate] = []
        templates.append(
            WorkspaceProjectTemplate(
                directoryName: "Sequence_PROS",
                displayName: primaryWorkspaceProjectDisplayName(for: blueprint)
            )
        )

        if blueprint.modules.includeAutonPlanner {
            templates.append(WorkspaceProjectTemplate(directoryName: "Auton_Planner_PROS", displayName: "Auton Planner"))
        }
        if blueprint.modules.includeImageSelector {
            templates.append(WorkspaceProjectTemplate(directoryName: "Image_Selector_PROS", displayName: "Image Selector"))
        }
        if blueprint.modules.includePortDiagnostics {
            templates.append(WorkspaceProjectTemplate(directoryName: "Port_Diagnostics_PROS", displayName: "Port Diagnostics"))
        }

        return templates
    }

    private func ensureWorkspaceProjects(at prosRoot: URL, blueprint: GoodebotWorkspaceBlueprint) -> [ProsProject] {
        let templates = desiredProjects(for: blueprint)
        var generatedProjects: [ProsProject] = []
        for (offset, template) in templates.enumerated() {
            let projectURL = prosRoot.appendingPathComponent(template.directoryName)
            appendLog("Generating fresh Goodecode scaffold for \(template.displayName).")
            writeStarterProject(at: projectURL, projectName: template.displayName, blueprint: blueprint)
            generatedProjects.append(
                ProsProject(
                    name: template.displayName,
                    relativePath: "Pros projects/\(template.directoryName)",
                    slot: offset + 1
                )
            )
        }
        return generatedProjects
    }

    private func deduplicatedPorts(_ ports: [Int]) -> [Int] {
        var seen = Set<Int>()
        return ports.compactMap { port in
            guard (1...21).contains(port), seen.insert(port).inserted else {
                return nil
            }
            return port
        }
    }

    private func defaultBlueprintPorts() -> [GoodebotPortConfig] {
        (1...21).map(GoodebotPortConfig.defaults(port:))
    }

    private func inferredModuleSelection() -> GoodebotModuleSelection {
        let relativePaths = Set(projects.map { $0.relativePath.lowercased() })
        return GoodebotModuleSelection(
            includeAutonPlanner: relativePaths.contains(where: { $0.contains("auton_planner_pros") }),
            includeImageSelector: relativePaths.contains(where: { $0.contains("image_selector_pros") || $0.contains("image selector") }),
            includePortDiagnostics: relativePaths.contains(where: { $0.contains("port_diagnostics_pros") || $0.contains("port_health_pros") })
        )
    }

    private func inferredMultiBrainCount() -> Int {
        1
    }

    private func loadWorkspaceBlueprintDocument() -> GoodebotWorkspaceBlueprint? {
        guard let blueprintURL = workspaceBlueprintURL(),
              let data = try? Data(contentsOf: blueprintURL),
              let document = try? JSONDecoder().decode(GoodebotWorkspaceBlueprintDocument.self, from: data) else {
            return nil
        }
        return document.makeBlueprint()
    }

    private func saveWorkspaceBlueprintDocument(_ blueprint: GoodebotWorkspaceBlueprint, rootURL: URL? = nil) {
        guard let blueprintURL = workspaceBlueprintURL(rootURL: rootURL) else {
            return
        }

        do {
            let parent = blueprintURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
            let document = GoodebotWorkspaceBlueprintDocument(blueprint: blueprint)
            let data = try JSONEncoder().encode(document)
            try data.write(to: blueprintURL, options: .atomic)
            appendLog("Workspace blueprint saved: \(blueprintURL.path)")
        } catch {
            appendLog("Workspace blueprint save failed: \(error.localizedDescription)")
        }
    }

    private func loadWorkspaceAutonSequence() -> [GoodebotBlueprintAutonStep]? {
        guard let blueprintURL = workspaceBlueprintURL() else {
            return nil
        }
        let planURL = blueprintURL.deletingLastPathComponent()
            .appendingPathComponent("VirtualBrainSD")
            .appendingPathComponent("auton_plans_slot1.txt")
        guard let contents = try? String(contentsOf: planURL, encoding: .utf8) else {
            return nil
        }
        let steps = GoodebotAutonPlanBuilder.steps(fromPlanText: contents)
        return steps.isEmpty ? nil : steps
    }

    private func stableJSONString<T: Encodable>(_ value: T) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(value),
              let text = String(data: data, encoding: .utf8) else {
            return ""
        }
        return text
    }

    private func startMainThreadStallMonitor() {
        guard mainThreadStallMonitorTimer == nil else {
            return
        }

        let timer = DispatchSource.makeTimerSource(queue: contentLoadQueue)
        timer.schedule(deadline: .now() + .seconds(2), repeating: .seconds(1))
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            let started = DispatchTime.now()
            let semaphore = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                semaphore.signal()
            }

            let timeout = DispatchTime.now() + .milliseconds(200)
            guard semaphore.wait(timeout: timeout) == .success else {
                let bucket = Int(Date().timeIntervalSince1970 / 5)
                guard bucket != self.lastRecordedMainThreadStallBucket else { return }
                self.lastRecordedMainThreadStallBucket = bucket
                DispatchQueue.main.async {
                    self.workspacePerformanceStatus = "Main thread stall detected"
                    self.workspaceLoadPhase = .degraded
                    var snapshot = self.workspacePerformanceSnapshot
                    snapshot.lastMainThreadStallMs = max(snapshot.lastMainThreadStallMs, 200)
                    snapshot.stallCountOver100Ms += 1
                    snapshot.stallCountOver250Ms += 1
                    self.workspacePerformanceSnapshot = snapshot
                }
                self.appendLog("Performance warning: main thread blocked for more than 200 ms.")
                return
            }

            let elapsedMs = Int(Double(DispatchTime.now().uptimeNanoseconds - started.uptimeNanoseconds) / 1_000_000)
            DispatchQueue.main.async {
                var snapshot = self.workspacePerformanceSnapshot
                snapshot.lastMainThreadStallMs = elapsedMs
                if elapsedMs >= 100 {
                    snapshot.stallCountOver100Ms += 1
                }
                if elapsedMs >= 250 {
                    snapshot.stallCountOver250Ms += 1
                    self.workspaceLoadPhase = .degraded
                }
                self.workspacePerformanceSnapshot = snapshot
            }
            if elapsedMs < 40 {
                DispatchQueue.main.async {
                    self.workspacePerformanceStatus = "Responsive"
                }
            } else if elapsedMs < 120 {
                DispatchQueue.main.async {
                    self.workspacePerformanceStatus = "Busy (\(elapsedMs) ms main-thread hop)"
                }
            }
        }
        timer.resume()
        mainThreadStallMonitorTimer = timer
    }

    private func setWorkspaceLoadPhase(_ phase: GoodebotWorkspaceLoadPhase, status: String? = nil) {
        DispatchQueue.main.async {
            self.workspaceLoadPhase = phase
            if let status, !status.isEmpty {
                self.workspaceAnalysisStatus = status
            }
        }
    }

    private func mutateWorkspacePerformanceSnapshot(
        _ mutate: @escaping (inout GoodebotWorkspacePerformanceSnapshot) -> Void
    ) {
        DispatchQueue.main.async {
            var snapshot = self.workspacePerformanceSnapshot
            mutate(&snapshot)
            self.workspacePerformanceSnapshot = snapshot
        }
    }

    private func recordBlockingWorkspaceOpenLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.blockingOpenMs = elapsedMs
        }
    }

    private func recordInteractiveWorkspaceLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.interactiveOpenMs = elapsedMs
        }
    }

    public func noteSectionRenderLatency(_ section: AppSection, elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastTabSectionRawValue = section.rawValue
            snapshot.lastTabSwitchMs = elapsedMs
        }
    }

    public func noteGoodecodeFileListLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastGoodecodeFileListMs = elapsedMs
        }
    }

    public func noteGoodecodeFilePreviewLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastGoodecodeFilePreviewMs = elapsedMs
        }
    }

    private func noteBrainPreviewLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastBrainPreviewMs = elapsedMs
        }
    }

    private func noteAutonMenuLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastAutonMenuLoadMs = elapsedMs
        }
    }

    private func noteAutonPreviewLatency(_ elapsedMs: Int) {
        mutateWorkspacePerformanceSnapshot { snapshot in
            snapshot.lastAutonPreviewMs = elapsedMs
        }
    }

    private func withDeferredWorkspaceRefresh<T>(_ body: () -> T) -> T {
        bulkWorkspaceRefreshDepth += 1
        defer {
            bulkWorkspaceRefreshDepth = max(0, bulkWorkspaceRefreshDepth - 1)
        }
        return body()
    }

    private func requestWorkspaceRefresh(sourceName: String) {
        if bulkWorkspaceRefreshDepth > 0 {
            pendingDerivedWorkspaceRefreshSources.append(sourceName)
            return
        }
        pendingDerivedWorkspaceRefreshSources.removeAll()
        _ = refreshPersonilizationFromLiveOrSD(sourceName: sourceName)
    }

    private func flushDeferredWorkspaceRefreshes(defaultSourceName: String) {
        guard bulkWorkspaceRefreshDepth == 0 else { return }
        let sourceName = pendingDerivedWorkspaceRefreshSources.last ?? defaultSourceName
        pendingDerivedWorkspaceRefreshSources.removeAll()
        _ = refreshPersonilizationFromLiveOrSD(sourceName: sourceName)
    }

    private func publishWorkspaceSnapshots(
        sourceName: String,
        blueprint overrideBlueprint: GoodebotWorkspaceBlueprint? = nil,
        personilization overridePersonilization: GoodebotWorkspacePersonalization? = nil
    ) {
        let blueprint = overrideBlueprint ?? currentWorkspaceBlueprint()
        let personilization = normalizedWorkspacePersonalizationSections(
            overridePersonilization ?? currentWorkspacePersonalization()
        )
        DispatchQueue.main.async {
            self.workspaceBlueprintSnapshot = blueprint
            self.workspacePersonilizationSnapshot = personilization
            self.workspaceVisibleSections = personilization.visibleSections.isEmpty
                ? AppSection.flowOrder
                : personilization.visibleSections
        }
    }

    private func normalizedWorkspacePersonalizationSections(
        _ profile: GoodebotWorkspacePersonalization
    ) -> GoodebotWorkspacePersonalization {
        var normalized = profile
        let workspaceMode = profile.workspaceMode
        let availablePrograms = profile.availableControllerPrograms

        var sectionSet = Set(profile.visibleSections)
        sectionSet.formUnion([.home, .personalization, .repository, .portMap, .digitalTwin, .settings])

        if workspaceReady || !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            sectionSet.insert(.buildUpload)
        }

        if workspaceMode == .createdInWizard || workspaceMode == .importedGoodecode {
            sectionSet.insert(.controllerMapping)
            sectionSet.insert(.goodecode)
        } else if !availablePrograms.isEmpty {
            sectionSet.insert(.controllerMapping)
        }

        normalized.visibleSections = AppSection.flowOrder.filter { sectionSet.contains($0) }
        return normalized
    }

    private func quickProjectRolePlaceholder(for project: ProsProject) -> GoodebotProjectRole {
        let lowerPath = project.relativePath.lowercased()
        let lowerName = project.name.lowercased()
        let combined = lowerPath + " " + lowerName

        if combined.contains("auton planner") || combined.contains("auton_planner") {
            return .autonPlanner
        }
        if combined.contains("image selector") || combined.contains("image_selector") {
            return .imageSelector
        }
        if combined.contains("port diagnostics")
            || combined.contains("port_diagnostics")
            || combined.contains("port health")
            || combined.contains("port_health") {
            return .portDiagnostics
        }
        if combined.contains("left drive") || combined.contains("left_drive") {
            return .leftDrive
        }
        if combined.contains("right drive") || combined.contains("right_drive") {
            return .rightDrive
        }
        if combined.contains("eject") {
            return .eject
        }
        if projects.count == 1 {
            return .primaryRuntime
        }
        return .utility
    }

    private func placeholderWorkspaceCapabilities(for project: ProsProject) -> GoodebotWorkspaceCapabilities {
        if let storedMap = portMapRepoPath(for: project).flatMap(loadPortMapSnapshot(from:)) {
            return capabilities(from: storedMap, projectCount: max(1, projects.count))
        }
        let motors = detectedMotorsByProject[project.relativePath] ?? []
        let adiEndpoints = detectedADIEndpointsByProject[project.relativePath] ?? []
        let leftDriveCount = motors.filter { $0.role == .driveLeft }.count
        let rightDriveCount = motors.filter { $0.role == .driveRight }.count
        let genericDriveCount = motors.filter { $0.role == .drive }.count
        let intakeCount = motors.filter { $0.role == .intake }.count
        let outakeCount = motors.filter { $0.role == .outake }.count
        return GoodebotWorkspaceCapabilities(
            leftDriveCount: leftDriveCount,
            rightDriveCount: rightDriveCount,
            genericDriveCount: genericDriveCount,
            intakeCount: intakeCount,
            outakeCount: outakeCount,
            ejectCount: 0,
            pneumaticBankCount: 0,
            imuCount: 0,
            adiLinkCount: adiEndpoints.count,
            multiBrainProjectCount: max(1, projects.count)
        )
    }

    private func fastProjectPersonalizationPlaceholder(for project: ProsProject) -> GoodebotProjectPersonalization {
        let role = quickProjectRolePlaceholder(for: project)
        let capabilities = placeholderWorkspaceCapabilities(for: project)
        let supportedPrograms: [ControllerMappingProgram] = {
            switch role {
            case .autonPlanner:
                return [.autonPlanner]
            case .imageSelector:
                return [.imageSelector]
            case .portDiagnostics:
                return [.portHealth]
            default:
                return [.goodebotSequence]
            }
        }()
        let supportedPages: [GoodebotScreenPage] = {
            switch role {
            case .autonPlanner:
                return [.autonPlanner]
            case .imageSelector:
                return [.imageSelector]
            case .portDiagnostics:
                return [.portDiagnostics]
            default:
                return [.home]
            }
        }()
        let supportsAutonSlots = role == .primaryRuntime
            || role == .leftDrive
            || role == .rightDrive
            || role == .eject
            || role == .autonPlanner
            || capabilities.hasDrive
        return GoodebotProjectPersonalization(
            relativePath: project.relativePath,
            displayName: project.name,
            slot: project.slot,
            role: role,
            capabilities: capabilities,
            supportedControllerPrograms: supportedPrograms,
            supportedScreenPages: supportedPages,
            supportsBlueprintEditing: !projects.isEmpty,
            supportsAutonSlots: supportsAutonSlots,
            preferredAutonStorage: supportsAutonSlots && role != .imageSelector && role != .portDiagnostics,
            sourceKind: {
                switch workspaceMode {
                case .createdInWizard:
                    return "goodecode-created"
                case .importedGoodecode:
                    return "goodecode-imported"
                case .importedEZTemplate, .none:
                    return "pros-imported"
                }
            }()
        )
    }

    private func fastWorkspacePersonilizationPlaceholder() -> GoodebotWorkspacePersonalization {
        let projectProfiles = projects.map { fastProjectPersonalizationPlaceholder(for: $0) }

        let availablePrograms = Array(Set(projectProfiles.flatMap(\.supportedControllerPrograms)))
            .sorted { lhs, rhs in
                lhs.rawValue.localizedCaseInsensitiveCompare(rhs.rawValue) == .orderedAscending
            }

        return GoodebotWorkspacePersonalization(
            workspaceName: workspaceName,
            workspaceMode: workspaceMode,
            gameProfile: loadWorkspaceBlueprintDocument()?.gameProfile ?? currentWorkspaceGameProfile(),
            updatedAtISO8601: ISO8601DateFormatter().string(from: Date()),
            visibleSections: AppSection.flowOrder,
            availableControllerPrograms: availablePrograms,
            projects: projectProfiles
        )
    }

    private func publishFastWorkspacePlaceholderSnapshots(sourceName: String) {
        let compatibleSnapshot = compatibleWorkspacePersonilizationSnapshotForFastLoad()
        let placeholder = compatibleSnapshot ?? fastWorkspacePersonilizationPlaceholder()
        let blueprint = workspaceBlueprintSnapshot ?? loadWorkspaceBlueprintDocument()
        publishWorkspaceSnapshots(
            sourceName: sourceName,
            blueprint: blueprint,
            personilization: placeholder
        )
    }

    private func invalidatePerformanceCaches(_ scopes: Set<PerformanceCacheScope> = Set(PerformanceCacheScope.allCases)) {
        if scopes.contains(.workspaceDiscovery) {
            prosProjectDirectoryCache.removeAll()
            resolvedProjectPathCache.removeAll()
            missingResolvedProjectPathKeys.removeAll()
            cachedInterBrainLinksByProject.removeAll()
            cachedInterBrainLinkSignatures.removeAll()
            cachedSourceIndicesByProject.removeAll()
            cachedSourcePreviewsByPath.removeAll()
            cachedBrainScreenPreviewsByProject.removeAll()
            cachedAutonMenuPayloadsByWorkspace.removeAll()
            cachedAutonPreviewsByPath.removeAll()
        }

        if scopes.contains(.selectedProject) || scopes.contains(.portMap) || scopes.contains(.hardwareScan) {
            cachedInterBrainLinksByProject.removeAll()
            cachedInterBrainLinkSignatures.removeAll()
            cachedEffectivePortMapsByProject.removeAll()
            cachedEffectivePortMapSignatures.removeAll()
        }

        if scopes.contains(.selectedProject) || scopes.contains(.workspaceDiscovery) || scopes.contains(.hardwareScan) {
            cachedWorkspaceCapabilitiesByProject.removeAll()
            cachedWorkspaceCapabilitiesSignatures.removeAll()
            cachedProjectRoles.removeAll()
            cachedProjectRoleSignatures.removeAll()
            cachedProjectPersonalizations.removeAll()
            cachedProjectPersonalizationSignatures.removeAll()
        }

        if scopes.contains(.workspaceDiscovery)
            || scopes.contains(.personilization)
            || scopes.contains(.controllerMapping)
            || scopes.contains(.plannerMapping)
            || scopes.contains(.hardwareScan)
            || scopes.contains(.portMap)
            || scopes.contains(.selectedProject) {
            cachedCurrentWorkspacePersonalization = nil
            cachedCurrentWorkspacePersonalizationSignature = ""
        }

        if scopes.contains(.workspaceDiscovery) || scopes.contains(.blueprint) {
            cachedCurrentWorkspaceBlueprint = nil
            cachedCurrentWorkspaceBlueprintSignature = ""
        }

        if scopes.contains(.workspaceDiscovery) || scopes.contains(.hardwareScan) {
            cachedProsImportPreviewCandidates.removeAll()
            cachedProsImportPreviewSignatures.removeAll()
            hardwareScanCacheLock.lock()
            cachedHardwareScansByProjectRoot.removeAll()
            hardwareScanCacheLock.unlock()
        }

        if scopes.contains(.goodecodeIndex) {
            cachedSourceIndicesByProject.removeAll()
            cachedSourcePreviewsByPath.removeAll()
        }

        if scopes.contains(.autonIndex) {
            cachedAutonMenuPayloadsByWorkspace.removeAll()
            cachedAutonPreviewsByPath.removeAll()
        }

        if scopes.contains(.brainPreview) {
            cachedBrainScreenPreviewsByProject.removeAll()
        }

        pendingDerivedWorkspaceRefreshSources.removeAll()
    }

    private func projectResolutionCacheKey(for project: ProsProject) -> String {
        "\(normalizedPath(repoPath))|\(project.relativePath)|\(project.name)|\(project.slot)"
    }

    private func projectBehaviorCacheKey(for project: ProsProject) -> String {
        "\(normalizedPath(repoPath))|\(workspaceMode.rawValue)|\(workspaceName)|\(project.relativePath)|\(project.name)|\(project.slot)"
    }

    private func portMapCacheSignature(_ map: PortMap) -> String {
        let driveValues = (
            map.leftDriveValues + map.rightDriveValues + [map.intakeLeft, map.intakeRight, map.sharedMotor, map.eject]
        )
        .map { "\($0.value):\($0.reversed ? 1 : 0)" }
        .joined(separator: "|")
        let pneumatics = map.resolvedPneumaticBanks.map(\.rawValue).joined(separator: ",")
        let adiLinks = map.resolvedADILinks.map(\.id).joined(separator: ",")
        return "\(driveValues)#sharedOut=\(map.sharedMotorOutakeReversed ? 1 : 0)#imu=\(map.imu)#p=\(pneumatics)#adi=\(adiLinks)"
    }

    private func fileModificationSignature(at path: String?) -> String {
        guard let path,
              !path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return ""
        }

        guard let attributes = try? FileManager.default.attributesOfItem(atPath: path) else {
            return "missing"
        }

        let modificationDate = attributes[.modificationDate] as? Date
        let fileSize = attributes[.size] as? NSNumber
        return "\(modificationDate?.timeIntervalSince1970 ?? 0)|\(fileSize?.int64Value ?? -1)"
    }

    private func workspaceAutonSequencePath() -> String? {
        guard let blueprintURL = workspaceBlueprintURL() else {
            return nil
        }
        return blueprintURL.deletingLastPathComponent()
            .appendingPathComponent("VirtualBrainSD")
            .appendingPathComponent("auton_plans_slot1.txt")
            .path
    }

    private func currentWorkspaceBlueprintCacheSignature() -> String {
        let projectSignature = projects
            .sorted { lhs, rhs in
                lhs.relativePath.localizedCaseInsensitiveCompare(rhs.relativePath) == .orderedAscending
            }
            .map { "\($0.relativePath)|\($0.name)|\($0.slot)" }
            .joined(separator: "||")
        let controllerMappingSignature = ControllerAction.allCases
            .map { action in
                "\(action.rawValue)=\(controllerMapping[action]?.rawValue ?? "")"
            }
            .joined(separator: "|")

        return [
            repoPath,
            workspaceName,
            workspaceMode.rawValue,
            driveControlMode.rawValue,
            driveInverted.description,
            portMapCacheSignature(portMap),
            controllerMappingSignature,
            projectSignature,
            fileModificationSignature(at: workspaceBlueprintURL()?.path),
            fileModificationSignature(at: workspaceAutonSequencePath())
        ].joined(separator: "###")
    }

    private func mergedBlueprintPorts(from base: [GoodebotPortConfig], livePortMap: PortMap? = nil) -> [GoodebotPortConfig] {
        let effectivePortMap = livePortMap ?? portMap
        var byPort = Dictionary(uniqueKeysWithValues: defaultBlueprintPorts().map { ($0.port, $0) })
        for config in base where (1...21).contains(config.port) {
            byPort[config.port] = config
        }

        func applyMotor(_ portValue: PortValue, preferredGroup: GoodebotMotorGroup) {
            guard (1...21).contains(portValue.value) else { return }
            var config = byPort[portValue.value] ?? GoodebotPortConfig.defaults(port: portValue.value)
            config.deviceType = .motor
            config.reversed = portValue.reversed
            config.group = config.group == .other ? preferredGroup : config.group
            byPort[portValue.value] = config
        }

        applyMotor(effectivePortMap.leftOuter1, preferredGroup: .drive)
        applyMotor(effectivePortMap.leftOuter2, preferredGroup: .drive)
        applyMotor(effectivePortMap.leftMiddle, preferredGroup: .drive)
        applyMotor(effectivePortMap.rightOuter1, preferredGroup: .drive)
        applyMotor(effectivePortMap.rightOuter2, preferredGroup: .drive)
        applyMotor(effectivePortMap.rightMiddle, preferredGroup: .drive)
        applyMotor(effectivePortMap.intakeLeft, preferredGroup: .intake)

        if (1...21).contains(effectivePortMap.intakeRight.value) {
            let existingGroup = byPort[effectivePortMap.intakeRight.value]?.group
            applyMotor(effectivePortMap.intakeRight, preferredGroup: existingGroup == .intake ? .intake : .outake)
        }

        applyMotor(effectivePortMap.eject, preferredGroup: .eject)

        if (1...21).contains(effectivePortMap.sharedMotor.value) {
            var config = byPort[effectivePortMap.sharedMotor.value] ?? GoodebotPortConfig.defaults(port: effectivePortMap.sharedMotor.value)
            config.deviceType = .motor
            config.group = .shared
            config.reversed = effectivePortMap.sharedMotor.reversed
            config.sharedIntakeReversed = effectivePortMap.sharedMotor.reversed
            config.sharedOutakeReversed = effectivePortMap.sharedMotorOutakeReversed
            byPort[effectivePortMap.sharedMotor.value] = config
        }

        return (1...21).compactMap { byPort[$0] }
    }

    private func sanitizedSmartPortConfig(_ config: GoodebotPortConfig) -> GoodebotPortConfig {
        guard config.deviceType == .pneumatic else {
            return config
        }
        return GoodebotPortConfig.defaults(port: config.port)
    }

    private func migratedPneumaticBanks(from blueprint: GoodebotWorkspaceBlueprint) -> [GoodebotPneumaticPort] {
        let explicit = GoodebotPneumaticPort.normalized(blueprint.pneumaticBanks)
        if !explicit.isEmpty {
            return explicit
        }

        let legacyCount = blueprint.ports.filter { $0.deviceType == .pneumatic }.count
        if legacyCount > 0 {
            return Array(GoodebotPneumaticPort.allCases.prefix(min(legacyCount, GoodebotPneumaticPort.allCases.count)))
        }

        return portMap.resolvedPneumaticBanks
    }

    private func inferredWorkspaceBlueprint() -> GoodebotWorkspaceBlueprint {
        let importedMotors = workspaceMode == .importedGoodecode
            ? deduplicatedDetectedMotors(projects.flatMap { detectedMotorsByProject[$0.relativePath] ?? [] })
            : []
        let importedPortMap = inferredPortMap(from: importedMotors, pneumaticBanks: [])
        let livePortMap =
            workspaceMode == .importedGoodecode && !importedMotors.isEmpty && !portMap.hasAnyConfiguredDevice
            ? importedPortMap
            : portMap

        return GoodebotWorkspaceBlueprint(
            workspaceName: workspaceName,
            ports: mergedBlueprintPorts(from: [], livePortMap: livePortMap),
            pneumaticBanks: livePortMap.resolvedPneumaticBanks,
            mechanismLabels: configuredMechanismLabels() ?? .defaults,
            sharedMotorBindings: [],
            modules: inferredModuleSelection(),
            setupMode: .standard,
            multiBrainCount: 1,
            runtime: workspaceMode == .importedGoodecode ? .goodebot : .ezTemplate,
            imuPort: min(max(livePortMap.imu, 1), 21),
            driveMode: driveControlMode,
            driveInverted: driveInverted,
            driveLeftPorts: deduplicatedPorts([livePortMap.leftOuter1.value, livePortMap.leftOuter2.value, livePortMap.leftMiddle.value]),
            driveRightPorts: deduplicatedPorts([livePortMap.rightOuter1.value, livePortMap.rightOuter2.value, livePortMap.rightMiddle.value]),
            controllerMapping: controllerMapping,
            autonSequence: loadWorkspaceAutonSequence() ?? [
                GoodebotBlueprintAutonStep(action: .driveForward),
                GoodebotBlueprintAutonStep(action: .wait)
            ]
        )
    }

    private func normalizedWorkspaceBlueprint(_ blueprint: GoodebotWorkspaceBlueprint) -> GoodebotWorkspaceBlueprint {
        var normalized = blueprint
        var portsByNumber = Dictionary(uniqueKeysWithValues: defaultBlueprintPorts().map { ($0.port, $0) })
        for port in blueprint.ports where (1...21).contains(port.port) {
            portsByNumber[port.port] = sanitizedSmartPortConfig(port)
        }
        normalized.ports = (1...21).compactMap { portsByNumber[$0] }
        normalized.pneumaticBanks = migratedPneumaticBanks(from: blueprint)
        normalized.mechanismLabels = blueprint.mechanismLabels.sanitized()
        normalized.sharedMotorBindings = GoodebotSharedMotorBinding.normalized(blueprint.sharedMotorBindings)
        normalized.driveLeftPorts = deduplicatedPorts(blueprint.driveLeftPorts)
        normalized.driveRightPorts = deduplicatedPorts(blueprint.driveRightPorts)
        normalized.imuPort = min(max(blueprint.imuPort, 1), 21)
        normalized.setupMode = .standard
        normalized.multiBrainCount = 1
        normalized.controllerMapping = prunedControllerMapping(normalized.controllerMapping)
        normalized.autonTuning = blueprint.autonTuning.sanitized()
        if normalized.autonSequence.isEmpty {
            normalized.autonSequence = [
                GoodebotBlueprintAutonStep(action: .driveForward),
                GoodebotBlueprintAutonStep(action: .wait)
            ]
        }
        let trimmedName = blueprint.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        normalized.workspaceName = trimmedName.isEmpty ? "Goodebot" : trimmedName
        normalized.operatorButtons = blueprint.operatorButtons.enumerated().map { index, button in
            normalizedOperatorButton(button, index: index)
        }
        .filter { !shouldStripLegacyGoodebotOwnedButton($0) }
        if normalized.robotBuilder.motors.isEmpty && normalized.robotBuilder.sensors.isEmpty && normalized.robotBuilder.pneumatics.isEmpty {
            normalized.robotBuilder = GoodebotRobotBuilderModel.legacy(
                workspaceName: normalized.workspaceName,
                ports: normalized.ports,
                pneumaticBanks: normalized.pneumaticBanks,
                mechanismLabels: normalized.mechanismLabels,
                imuPort: normalized.imuPort,
                driveMode: normalized.driveMode,
                autonTuning: normalized.autonTuning
            )
        }
        if workspaceMode == .importedEZTemplate && !normalized.robotBuilder.importReport.contains(where: { $0.title == "Imported source" }) {
            normalized.robotBuilder.importReport.append(
                GoodebotImportReportItem(
                    severity: .warning,
                    title: "Imported source",
                    mappedFeature: "Goodebot Robot Builder",
                    note: "Review each mapped device before accepting this as the native Goodecode runtime model."
                )
            )
        }
        return normalized
    }

    private func shouldStripLegacyGoodebotOwnedButton(_ button: GoodebotOperatorButtonBlueprint) -> Bool {
        let primaryBlock = primaryScreenCodeBlock(for: button)
        let normalizedTitle = button.title
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let normalizedArgument = primaryBlock.argument
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        switch primaryBlock.kind {
        case .openPage:
            return normalizedArgument == GoodebotScreenPage.home.rawValue.lowercased()
                && normalizedTitle == "home"
        case .runSelectedAutonSlot:
            return normalizedTitle == "run slot" || normalizedTitle == "run selected"
        case .toggleCompetition:
            return normalizedTitle == "comp"
                || normalizedTitle == "competition"
                || normalizedTitle == "comp toggle"
        default:
            return false
        }
    }

    private func normalizedOperatorButton(_ button: GoodebotOperatorButtonBlueprint, index: Int) -> GoodebotOperatorButtonBlueprint {
        var normalized = button
        let blocks = button.blocks.isEmpty
            ? [legacyScreenCodeBlock(from: button)]
            : button.blocks.map(normalizedScreenCodeBlock(_:))
        normalized.blocks = blocks
        let primaryBlock = blocks.first ?? legacyScreenCodeBlock(from: button)
        let fallbackTitle = defaultScreenButtonTitle(for: primaryBlock)
        let trimmedTitle = button.title.trimmingCharacters(in: .whitespacesAndNewlines)
        normalized.title = trimmedTitle.isEmpty ? fallbackTitle : trimmedTitle
        normalized.actionKind = legacyScreenActionKind(for: primaryBlock.kind)
        normalized.action = primaryBlock.action
        normalized.value = primaryBlock.value
        normalized.argument = primaryBlock.argument
        normalized.positionX = min(max(button.positionX, 0.08), 0.92)
        normalized.positionY = min(max(button.positionY, 0.10), 0.90)
        normalized.width = min(max(button.width, 0.16), 0.54)
        normalized.height = min(max(button.height, 0.12), 0.28)
        if normalized.tintHex.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            normalized.tintHex = defaultScreenButtonTintHex(for: primaryBlock.kind)
        }

        if button.positionX == 0.20 && button.positionY == 0.20 && index > 0 {
            let row = index / 2
            let column = index % 2
            normalized.positionX = min(0.82, 0.28 + (Double(column) * 0.34))
            normalized.positionY = min(0.80, 0.22 + (Double(row) * 0.22))
        }

        return normalized
    }

    private func legacyScreenCodeBlock(from button: GoodebotOperatorButtonBlueprint) -> GoodebotScreenCodeBlock {
        GoodebotScreenCodeBlock(
            kind: legacyScreenBlockKind(for: button.actionKind),
            action: button.action,
            value: button.value,
            argument: button.argument
        )
    }

    private func screenCodeBlocks(for button: GoodebotOperatorButtonBlueprint) -> [GoodebotScreenCodeBlock] {
        let blocks = button.blocks.isEmpty ? [legacyScreenCodeBlock(from: button)] : button.blocks
        return blocks.map(normalizedScreenCodeBlock(_:))
    }

    private func primaryScreenCodeBlock(for button: GoodebotOperatorButtonBlueprint) -> GoodebotScreenCodeBlock {
        screenCodeBlocks(for: button).first ?? legacyScreenCodeBlock(from: button)
    }

    private func legacyScreenBlockKind(for kind: GoodebotScreenButtonActionKind) -> GoodebotScreenCodeBlockKind {
        switch kind {
        case .runBlueprintAction:
            return .runBlueprintAction
        case .runAutonSlot:
            return .runAutonSlot
        case .selectAutonSlot:
            return .selectAutonSlot
        case .saveSelectedSlot:
            return .saveSelectedSlot
        case .clearSelectedSlot:
            return .clearSelectedSlot
        case .showImage:
            return .showImage
        case .setSplashImage:
            return .setSplashImage
        case .setAutonImage:
            return .setAutonImage
        case .setDriverImage:
            return .setDriverImage
        case .openPage:
            return .openPage
        case .toggleCompetition:
            return .toggleCompetition
        case .toggleRecording:
            return .toggleRecording
        case .customFunction:
            return .customFunction
        }
    }

    private func legacyScreenActionKind(for kind: GoodebotScreenCodeBlockKind) -> GoodebotScreenButtonActionKind {
        switch kind {
        case .runBlueprintAction:
            return .runBlueprintAction
        case .runAutonSlot, .runSelectedAutonSlot:
            return .runAutonSlot
        case .selectAutonSlot:
            return .selectAutonSlot
        case .saveSelectedSlot:
            return .saveSelectedSlot
        case .clearSelectedSlot:
            return .clearSelectedSlot
        case .showImage:
            return .showImage
        case .setSplashImage:
            return .setSplashImage
        case .setAutonImage:
            return .setAutonImage
        case .setDriverImage:
            return .setDriverImage
        case .openPage:
            return .openPage
        case .setStatusLine, .setLcdLine, .waitMilliseconds, .customFunction, .rawCpp:
            return .customFunction
        case .toggleCompetition:
            return .toggleCompetition
        case .toggleRecording, .startRecording, .stopRecording:
            return .toggleRecording
        }
    }

    private func normalizedScreenCodeBlock(_ block: GoodebotScreenCodeBlock) -> GoodebotScreenCodeBlock {
        var normalized = block
        normalized.argument = block.argument.trimmingCharacters(in: .whitespacesAndNewlines)

        switch block.kind {
        case .runBlueprintAction:
            switch block.action {
            case .driveForward, .driveBackward:
                normalized.value = min(144, max(1, block.value == 0 ? 24 : block.value))
            case .turnLeft, .turnRight:
                normalized.value = min(360, max(5, block.value == 0 ? 90 : block.value))
            case .wait:
                normalized.value = min(5000, max(20, block.value == 0 ? 350 : block.value))
            default:
                normalized.value = min(5000, max(20, block.value == 0 ? 320 : block.value))
            }
        case .runAutonSlot, .selectAutonSlot:
            normalized.value = min(8, max(1, round(block.value == 0 ? 1 : block.value)))
        case .setLcdLine:
            normalized.value = min(7, max(0, round(block.value)))
            if normalized.argument.isEmpty {
                normalized.argument = "Line \(Int(normalized.value))"
            }
        case .waitMilliseconds:
            normalized.value = min(5000, max(20, block.value == 0 ? 250 : block.value))
        case .showImage, .setSplashImage, .setAutonImage, .setDriverImage:
            if normalized.argument.isEmpty {
                normalized.argument = "goodebot_logo.png"
            }
        case .openPage:
            if normalized.argument.isEmpty {
                normalized.argument = GoodebotScreenPage.home.rawValue
            }
        case .setStatusLine:
            if normalized.argument.isEmpty {
                normalized.argument = "Ready"
            }
        case .customFunction:
            if normalized.argument.isEmpty {
                normalized.argument = "goodebot_custom_button_callback"
            }
        case .runSelectedAutonSlot, .saveSelectedSlot, .clearSelectedSlot, .toggleCompetition, .toggleRecording, .startRecording, .stopRecording, .rawCpp:
            break
        }

        return normalized
    }

    private func defaultScreenButtonTitle(
        for kind: GoodebotScreenButtonActionKind,
        action: GoodebotBlueprintAutonAction,
        value: Double,
        argument: String
    ) -> String {
        defaultScreenButtonTitle(
            for: GoodebotScreenCodeBlock(
                kind: legacyScreenBlockKind(for: kind),
                action: action,
                value: value,
                argument: argument
            )
        )
    }

    private func defaultScreenButtonTitle(for block: GoodebotScreenCodeBlock) -> String {
        switch block.kind {
        case .runBlueprintAction:
            return block.action.displayName
        case .runAutonSlot:
            return "Run Slot \(max(1, Int(round(block.value))))"
        case .runSelectedAutonSlot:
            return "Run Selected"
        case .selectAutonSlot:
            return "Select Slot \(max(1, Int(round(block.value))))"
        case .saveSelectedSlot:
            return "Save Slot"
        case .clearSelectedSlot:
            return "Clear Slot"
        case .showImage:
            return block.argument.isEmpty ? "Show Image" : "Show \(block.argument)"
        case .setSplashImage:
            return "Set Splash"
        case .setAutonImage:
            return "Set Auton Art"
        case .setDriverImage:
            return "Set Driver Art"
        case .openPage:
            return block.argument.isEmpty ? "Open Page" : block.argument
        case .setStatusLine:
            return "Status"
        case .setLcdLine:
            return "LCD Line \(Int(round(block.value)))"
        case .waitMilliseconds:
            return "Wait \(Int(round(block.value)))ms"
        case .toggleCompetition:
            return "Comp Toggle"
        case .toggleRecording:
            return "Record Toggle"
        case .startRecording:
            return "Record Start"
        case .stopRecording:
            return "Record Stop"
        case .customFunction:
            return block.argument.isEmpty ? "Custom Action" : block.argument
        case .rawCpp:
            return "Custom Code"
        }
    }

    private func defaultScreenButtonTintHex(for kind: GoodebotScreenButtonActionKind) -> String {
        defaultScreenButtonTintHex(for: legacyScreenBlockKind(for: kind))
    }

    private func defaultScreenButtonTintHex(for kind: GoodebotScreenCodeBlockKind) -> String {
        switch kind {
        case .runBlueprintAction:
            return "#2C7BE5"
        case .runAutonSlot, .runSelectedAutonSlot, .selectAutonSlot:
            return "#10AC84"
        case .saveSelectedSlot:
            return "#F6C85F"
        case .clearSelectedSlot:
            return "#F18A85"
        case .showImage, .setSplashImage, .setAutonImage, .setDriverImage:
            return "#57C8FF"
        case .openPage:
            return "#9B59B6"
        case .setStatusLine, .setLcdLine:
            return "#3DD5C8"
        case .waitMilliseconds:
            return "#74818F"
        case .toggleCompetition:
            return "#C05A40"
        case .toggleRecording, .startRecording, .stopRecording:
            return "#E84393"
        case .customFunction, .rawCpp:
            return "#6C5CE7"
        }
    }

    private func repairedWorkspaceBlueprint(_ blueprint: GoodebotWorkspaceBlueprint) -> GoodebotWorkspaceBlueprint {
        var repaired = normalizedWorkspaceBlueprint(blueprint)
        let driveConfigs = repaired.ports
            .filter { $0.deviceType == .motor && $0.group == .drive }
            .sorted { $0.port < $1.port }
        let drivePortSet = Set(driveConfigs.map(\.port))

        repaired.driveLeftPorts = repaired.driveLeftPorts.filter { drivePortSet.contains($0) }
        repaired.driveRightPorts = repaired.driveRightPorts.filter { drivePortSet.contains($0) }

        if repaired.driveLeftPorts.isEmpty || repaired.driveRightPorts.isEmpty {
            let reversedPorts = driveConfigs.filter { $0.reversed }.map(\.port)
            let forwardPorts = driveConfigs.filter { !$0.reversed }.map(\.port)

            if !reversedPorts.isEmpty && !forwardPorts.isEmpty {
                if repaired.driveLeftPorts.isEmpty {
                    repaired.driveLeftPorts = reversedPorts
                }
                if repaired.driveRightPorts.isEmpty {
                    repaired.driveRightPorts = forwardPorts
                }
            } else if repaired.driveLeftPorts.isEmpty && repaired.driveRightPorts.isEmpty && !driveConfigs.isEmpty {
                let sortedPorts = driveConfigs.map(\.port)
                let midpoint = max(1, sortedPorts.count / 2)
                repaired.driveLeftPorts = Array(sortedPorts.prefix(midpoint))
                repaired.driveRightPorts = Array(sortedPorts.dropFirst(midpoint))
            }
        }

        if repaired.runtime == .ezTemplate && !(1...21).contains(repaired.imuPort) {
            repaired.imuPort = 11
        }

        return normalizedWorkspaceBlueprint(repaired)
    }

    private func workspaceProfilesDirectoryURL() -> URL {
        if !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return URL(fileURLWithPath: repoPath)
                .appendingPathComponent("Developer Extras")
                .appendingPathComponent("Workspace Profiles")
        }
        return defaultWorkspaceProfilesRootURL
    }

    private func ensureWorkspaceProfilesDirectory() throws -> URL {
        let directory = workspaceProfilesDirectoryURL()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func sanitizedWorkspaceProfileName(_ raw: String) -> String {
        let sanitized = sanitizeWorkspaceName(raw).trimmingCharacters(in: .whitespacesAndNewlines)
        return sanitized.isEmpty ? "Goodebot Profile" : sanitized
    }

    private func workspaceProfileURL(named name: String) -> URL {
        workspaceProfilesDirectoryURL().appendingPathComponent("\(sanitizedWorkspaceProfileName(name)).json")
    }

    private func writeWorkspaceProfileDocument(_ document: GoodebotWorkspaceBlueprintDocument, to destinationURL: URL) -> String? {
        do {
            try FileManager.default.createDirectory(at: destinationURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(document)
            try data.write(to: destinationURL, options: .atomic)
            appendLog("Workspace profile saved: \(destinationURL.path)")
            return nil
        } catch {
            return "Failed to write workspace profile: \(error.localizedDescription)"
        }
    }

    private func loadWorkspaceProfileDocument(from url: URL) -> GoodebotWorkspaceBlueprintDocument? {
        guard let data = try? Data(contentsOf: url),
              let document = try? JSONDecoder().decode(GoodebotWorkspaceBlueprintDocument.self, from: data) else {
            return nil
        }
        return document
    }

    private func loadWorkspaceProfile(named name: String) -> GoodebotWorkspaceBlueprint? {
        let url = workspaceProfileURL(named: name)
        guard let document = loadWorkspaceProfileDocument(from: url) else {
            return nil
        }
        return repairedWorkspaceBlueprint(document.makeBlueprint())
    }

    private func saveWorkspaceProfile(_ blueprint: GoodebotWorkspaceBlueprint, named name: String) -> String? {
        let profileName = sanitizedWorkspaceProfileName(name)
        do {
            _ = try ensureWorkspaceProfilesDirectory()
        } catch {
            return "Failed to prepare workspace profile folder: \(error.localizedDescription)"
        }

        let normalizedBlueprint = repairedWorkspaceBlueprint(blueprint)
        let document = GoodebotWorkspaceBlueprintDocument(blueprint: normalizedBlueprint)
        let url = workspaceProfileURL(named: profileName)
        return writeWorkspaceProfileDocument(document, to: url)
    }

    public func workspaceProfilesDirectoryPath() -> String {
        workspaceProfilesDirectoryURL().path
    }

    public func savedWorkspaceProfiles() -> [String] {
        let directory = workspaceProfilesDirectoryURL()
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        return urls
            .filter { $0.pathExtension.lowercased() == "json" }
            .map { $0.deletingPathExtension().lastPathComponent }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    public func scanComputerForWorkspaceProfiles() -> [GoodebotWorkspaceProfileCandidate] {
        appendLog("Scanning this Mac for Goodebot app profiles.")
        let fileManager = FileManager.default

        // The scan is app-bundle focused; skipping heavy folders prevents random JSON and caches from becoming candidates.
        let skippedDirectoryNames: Set<String> = [
            ".Trash",
            ".build",
            ".git",
            ".swiftpm",
            "build",
            "builds",
            "DerivedData",
            "Library",
            "node_modules",
            "Photos Library.photoslibrary",
            "System",
            "tmp"
        ]
        let roots: [URL] = [
            fileManager.homeDirectoryForCurrentUser,
            URL(fileURLWithPath: "/Users/Shared", isDirectory: true),
            URL(fileURLWithPath: "/Applications", isDirectory: true)
        ]
        var candidates: [GoodebotWorkspaceProfileCandidate] = []
        var seenPaths = Set<String>()

        // Standalone Goodebot apps embed their editable robot profile as seed data inside Contents/Resources.
        func appDisplayName(_ appURL: URL) -> String {
            let infoPlistURL = appURL.appendingPathComponent("Contents/Info.plist")
            if let data = try? Data(contentsOf: infoPlistURL),
               let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any] {
                for key in ["CFBundleDisplayName", "CFBundleName"] {
                    if let value = plist[key] as? String,
                       !value.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines).isEmpty {
                        return value
                    }
                }
            }
            return appURL.deletingPathExtension().lastPathComponent
        }

        func profileSeedURLs(in appURL: URL) -> [URL] {
            let resourcesURL = appURL.appendingPathComponent("Contents/Resources", isDirectory: true)
            return [
                resourcesURL.appendingPathComponent("goodebot_seed.json"),
                resourcesURL
                    .appendingPathComponent("Workspace Data", isDirectory: true)
                    .appendingPathComponent("goodebot_workspace_blueprint.json"),
                resourcesURL
                    .appendingPathComponent("Workspace Data", isDirectory: true)
                    .appendingPathComponent("goodebot_seed.json")
            ]
        }

        func considerAppBundle(_ appURL: URL) {
            guard appURL.pathExtension.lowercased() == "app" else { return }
            let standardizedAppPath = appURL.standardizedFileURL.path
            guard seenPaths.insert(standardizedAppPath).inserted else { return }

            // Only apps with a decodable Goodebot seed are shown to the user as importable profiles.
            let seedURL = profileSeedURLs(in: appURL).first { fileManager.fileExists(atPath: $0.path) }
            guard let seedURL,
                  let document = loadWorkspaceProfileDocument(from: seedURL) else {
                return
            }
            let standardizedPath = seedURL.standardizedFileURL.path
            guard seenPaths.insert(standardizedPath).inserted else { return }
            let blueprint = repairedWorkspaceBlueprint(document.makeBlueprint())
            let fallbackName = appDisplayName(appURL)
            let name = blueprint.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                ? fallbackName
                : blueprint.workspaceName
            candidates.append(
                GoodebotWorkspaceProfileCandidate(
                    name: name,
                    path: standardizedPath,
                    sourceFolder: standardizedAppPath,
                    appBundlePath: standardizedAppPath,
                    schemaVersion: document.schemaVersion,
                    migratedFromSchemaVersion: document.migratedFromSchemaVersion
                )
            )
        }

        for root in roots where fileManager.fileExists(atPath: root.path) {
            if root.pathExtension.lowercased() == "app" {
                considerAppBundle(root)
                continue
            }
            guard let enumerator = fileManager.enumerator(
                at: root,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles],
                errorHandler: { _, _ in true }
            ) else {
                continue
            }

            for case let url as URL in enumerator {
                let name = url.lastPathComponent
                if skippedDirectoryNames.contains(name) {
                    enumerator.skipDescendants()
                    continue
                }

                let isDirectory = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                if isDirectory, url.pathExtension.lowercased() == "app" {
                    considerAppBundle(url)
                    enumerator.skipDescendants()
                    continue
                } else if isDirectory {
                    continue
                }
            }
        }

        let sorted = candidates.sorted {
            if $0.name.localizedStandardCompare($1.name) == .orderedSame {
                return $0.path.localizedStandardCompare($1.path) == .orderedAscending
            }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        appendLog("Profile scan found \(sorted.count) Goodebot app profile(s).")
        return sorted
    }

    public func scanComputerForImportableRobotProjects() -> [GoodebotImportScanCandidate] {
        appendLog("Scanning this Mac for importable robot projects.")
        let fileManager = FileManager.default
        let roots = robotProjectScanRoots()
        let skippedDirectoryNames: Set<String> = [
            ".Trash",
            ".build",
            ".git",
            ".swiftpm",
            "build",
            "builds",
            "DerivedData",
            "Library",
            "node_modules",
            "Photos Library.photoslibrary",
            "System",
            "target",
            "tmp"
        ]
        var candidates: [GoodebotImportScanCandidate] = []
        var seenRoots = Set<String>()
        var seenVEXcodeSourceRoots = Set<String>()

        func appendCandidate(_ candidate: GoodebotImportScanCandidate) {
            let key = normalizedPath(candidate.path)
            guard seenRoots.insert(key).inserted else { return }
            if seenRoots.contains(where: { key.hasPrefix($0 + "/") && $0 != key }) {
                return
            }
            seenRoots = seenRoots.filter { !$0.hasPrefix(key + "/") }
            candidates.removeAll { normalizedPath($0.path).hasPrefix(key + "/") }
            candidates.append(candidate)
        }

        func goodecodeSourceFileCount(in rootURL: URL) -> Int {
            discoverReadableGoodecodeFiles(in: rootURL.path, preferredRootNames: ["src", "runtime", "include"])
                .filter { isGoodecodePythonSource($0) }
                .count
        }

        func vexcodeSourceRoot(for fileURL: URL) -> URL {
            let parent = fileURL.deletingLastPathComponent()
            // Most VEXcode text projects keep sources directly in the project
            // folder, while many PROS-style folders use src/. If the source is
            // under src/, present the project folder instead of a loose file.
            if parent.lastPathComponent.lowercased() == "src" {
                return parent.deletingLastPathComponent()
            }
            return parent
        }

        func vexcodeSourceFileCount(in rootURL: URL) -> Int {
            if !isDirectory(rootURL.path) {
                return looksLikeVEXcodeSource(rootURL) ? 1 : 0
            }
            return discoverVEXcodeSourceFiles(in: rootURL.path).count
        }

        func considerGoodecodeRoot(_ rootURL: URL) {
            let normalized = normalizedPath(rootURL.path)
            guard isGoodecodeProjectDirectory(normalized) else { return }
            let name = resolvedGoodecodeWorkspaceName(
                goodecodeRootPath: normalized,
                manifestPath: rootURL.appendingPathComponent("goodecode.toml").path,
                fallbackName: rootURL.deletingPathExtension().lastPathComponent
            )
            appendCandidate(
                GoodebotImportScanCandidate(
                    name: name.isEmpty ? rootURL.deletingPathExtension().lastPathComponent : name,
                    path: normalized,
                    kind: .goodecode,
                    detail: normalized,
                    fileCount: goodecodeSourceFileCount(in: rootURL)
                )
            )
        }

        func considerLegacyProjectRoot(_ rootURL: URL) {
            let normalized = normalizedPath(rootURL.path)
            guard isProsProjectDirectory(normalized) else { return }
            let mainCpp = rootURL.appendingPathComponent("src/main.cpp").path
            guard fileManager.fileExists(atPath: mainCpp) else { return }
            appendCandidate(
                GoodebotImportScanCandidate(
                    name: storedProsProjectDisplayName(at: rootURL) ?? rootURL.lastPathComponent,
                    path: normalized,
                    kind: .legacyProject,
                    detail: normalized,
                    fileCount: discoverReadableGoodecodeFiles(in: normalized, preferredRootNames: ["src", "include"]).count
                )
            )
        }

        func considerSourceFile(_ fileURL: URL) {
            guard looksLikeVEXcodeSource(fileURL) else { return }
            let candidateRoot = isVEXcodeExportFile(fileURL) ? fileURL : vexcodeSourceRoot(for: fileURL)
            let normalized = normalizedPath(candidateRoot.path)
            guard seenVEXcodeSourceRoots.insert(normalized).inserted else { return }
            let fallbackName = isDirectory(normalized)
                ? candidateRoot.lastPathComponent
                : candidateRoot.deletingPathExtension().lastPathComponent
            let detail = isDirectory(normalized)
                ? normalized
                : candidateRoot.deletingLastPathComponent().path
            appendCandidate(
                GoodebotImportScanCandidate(
                    name: sanitizeWorkspaceName(fallbackName),
                    path: normalized,
                    kind: .sourceFiles,
                    detail: detail,
                    fileCount: vexcodeSourceFileCount(in: candidateRoot)
                )
            )
        }

        for root in roots where fileManager.fileExists(atPath: root.path) {
            if root.pathExtension.lowercased() == "app" {
                continue
            }
            if root.pathExtension.lowercased() == "goodecode" {
                considerGoodecodeRoot(root)
                continue
            }
            if !isDirectory(root.path) {
                considerSourceFile(root)
                continue
            }

            guard let enumerator = fileManager.enumerator(
                at: root,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles],
                errorHandler: { _, _ in true }
            ) else {
                continue
            }

            for case let url as URL in enumerator {
                let name = url.lastPathComponent
                if skippedDirectoryNames.contains(name) || url.pathExtension.lowercased() == "app" {
                    enumerator.skipDescendants()
                    continue
                }

                let isDirectoryURL = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                if isDirectoryURL {
                    if url.pathExtension.lowercased() == "goodecode" || fileManager.fileExists(atPath: url.appendingPathComponent("goodecode.toml").path) {
                        considerGoodecodeRoot(url)
                        enumerator.skipDescendants()
                    } else if fileManager.fileExists(atPath: url.appendingPathComponent(prosProjectFileName).path) {
                        considerLegacyProjectRoot(url)
                        enumerator.skipDescendants()
                    }
                    continue
                }

                if url.lastPathComponent == "goodecode.toml" {
                    considerGoodecodeRoot(url.deletingLastPathComponent())
                    continue
                }
                if url.lastPathComponent == prosProjectFileName {
                    considerLegacyProjectRoot(url.deletingLastPathComponent())
                    continue
                }
                considerSourceFile(url)
            }
        }

        let sorted = candidates.sorted { lhs, rhs in
            if lhs.kind.sortRank != rhs.kind.sortRank {
                return lhs.kind.sortRank < rhs.kind.sortRank
            }
            if lhs.name.localizedStandardCompare(rhs.name) != .orderedSame {
                return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
            return lhs.path.localizedStandardCompare(rhs.path) == .orderedAscending
        }
        appendLog("Computer import scan found \(sorted.count) project candidate(s).")
        return sorted
    }

    public func prepareComputerImportScan(
        completion: @escaping ([GoodebotImportScanCandidate]) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let results = self.scanComputerForImportableRobotProjects()
            DispatchQueue.main.async {
                completion(results)
            }
        }
    }

    public func importScannedRobotProjects(_ candidates: [GoodebotImportScanCandidate]) -> String? {
        let selected = candidates.sorted {
            if $0.kind.sortRank != $1.kind.sortRank {
                return $0.kind.sortRank < $1.kind.sortRank
            }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        guard !selected.isEmpty else {
            return "Select at least one scanned project to import."
        }

        var remainingGoodecode = selected.filter { $0.kind == .goodecode }.map(\.path)
        let legacyPaths = selected.filter { $0.kind == .legacyProject }.map(\.path)
        let sourcePaths = selected.filter { $0.kind == .sourceFiles }.map(\.path)

        if !sourcePaths.isEmpty {
            switch previewVEXcodeImportPlan(from: sourcePaths) {
            case .failure(let error):
                return error.message
            case .success(let plan):
                if let error = importVEXcodeCandidates(
                    plan.candidates,
                    workspaceName: plan.suggestedWorkspaceName,
                    workspaceParentPath: nil
                ) {
                    return error
                }
            }
        } else if !legacyPaths.isEmpty {
            let plan = prosImportPlan(fromProjectRoots: legacyPaths)
            if let error = convertProsImportPlanToGoodecodeWorkspace(plan, workspaceParentPath: nil) {
                return error
            }
        } else if let firstGoodecode = remainingGoodecode.first {
            if let error = importGoodecodeWorkspace(from: firstGoodecode) {
                return error
            }
            remainingGoodecode.removeFirst()
        }

        if workspaceReady {
            if !sourcePaths.isEmpty, !legacyPaths.isEmpty,
               let error = addProsProjectsToCurrentWorkspace(from: legacyPaths) {
                return error
            }
            if !remainingGoodecode.isEmpty,
               let error = addGoodecodeProjectsToCurrentWorkspace(from: remainingGoodecode) {
                return error
            }
        }

        appendLog("Imported \(selected.count) scanned project candidate(s).")
        return nil
    }

    private func robotProjectScanRoots() -> [URL] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        let preferred = [
            defaultWorkspaceRootURL,
            home.appendingPathComponent("Documents", isDirectory: true),
            home.appendingPathComponent("Desktop", isDirectory: true),
            home.appendingPathComponent("Downloads", isDirectory: true),
            home.appendingPathComponent("Documents/GitHub", isDirectory: true),
            home
        ]
        var seen = Set<String>()
        return preferred.filter { url in
            let key = normalizedPath(url.path)
            return seen.insert(key).inserted
        }
    }

    private func prosImportPlan(fromProjectRoots paths: [String]) -> ProsImportPlan {
        let urls = paths.map { URL(fileURLWithPath: normalizedPath($0), isDirectory: true) }
        let root = commonAncestorURL(for: urls) ?? urls.first ?? defaultWorkspaceRootURL
        let candidates = urls.map { url in
            ProsImportCandidate(
                displayName: storedProsProjectDisplayName(at: url) ?? url.lastPathComponent,
                relativePath: url.path.replacingOccurrences(of: root.path + "/", with: ""),
                projectRootPath: url.path,
                sourceFileCount: 0,
                detectedMotors: [],
                detectedPneumatics: [],
                detectedInterBrainLinks: [],
                inferredADILinks: [],
                isHydrated: false
            )
        }
        return ProsImportPlan(
            id: root.path + ":\(candidates.count):scan",
            selectionRootPath: root.path,
            importRootPath: root.path,
            suggestedWorkspaceName: sanitizeWorkspaceName(root.lastPathComponent + " Goodecode"),
            candidates: candidates
        )
    }

    public func addGoodecodeProjectsToCurrentWorkspace(from selectionPaths: [String]) -> String? {
        guard workspaceReady, !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before adding Goodecode programs."
        }

        let workspaceRootURL = URL(fileURLWithPath: repoPath, isDirectory: true)
        var addedNames: [String] = []
        for path in selectionPaths {
            let resolved: ResolvedGoodecodeImportSelection
            switch resolvedGoodecodeImportSelection(from: path) {
            case .failure(let error):
                return error.message
            case .success(let value):
                resolved = value
            }

            let sourceURL = URL(fileURLWithPath: resolved.goodecodeRootPath, isDirectory: true)
            if sourceURL.standardizedFileURL.path == workspaceRootURL.standardizedFileURL.path
                || sourceURL.standardizedFileURL.path.hasPrefix(workspaceRootURL.standardizedFileURL.path + "/") {
                appendLog("Skipped Goodecode import already inside workspace: \(resolved.workspaceName)")
                continue
            }

            let destinationURL = uniqueProjectDirectoryURL(
                in: workspaceRootURL,
                preferredName: sourceURL.lastPathComponent.isEmpty ? resolved.workspaceName : sourceURL.lastPathComponent
            )
            do {
                try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
                addedNames.append(destinationURL.lastPathComponent)
            } catch {
                return "Failed importing Goodecode project \(resolved.workspaceName): \(error.localizedDescription)"
            }
        }

        guard !addedNames.isEmpty else {
            return "The selected Goodecode project is already inside this workspace."
        }

        return refreshWorkspaceAfterProgramImport(
            sourceName: "goodecode add",
            statusMessage: "Added \(addedNames.count) Goodecode program(s) to the workspace."
        )
    }

    public func saveCurrentWorkspaceProfile(named name: String) -> String? {
        guard let blueprint = workspaceBlueprintSnapshot ?? currentWorkspaceBlueprint() else {
            return "Create or import a workspace before saving a robot profile."
        }
        return saveWorkspaceProfile(blueprint, named: name)
    }

    public func applyWorkspaceProfile(named name: String) -> String? {
        guard let blueprint = loadWorkspaceProfile(named: name) else {
            return "That robot profile could not be loaded."
        }
        return applyWorkspaceBlueprint(blueprint)
    }

    public func importWorkspaceProfile(from path: String) -> String? {
        let sourceURL = URL(fileURLWithPath: path)
        guard let document = loadWorkspaceProfileDocument(from: sourceURL) else {
            return "That JSON file is not a valid Goodebot robot profile."
        }

        let importedName = sanitizedWorkspaceProfileName(sourceURL.deletingPathExtension().lastPathComponent)
        do {
            _ = try ensureWorkspaceProfilesDirectory()
        } catch {
            return "Failed to prepare workspace profile folder: \(error.localizedDescription)"
        }

        let destinationURL = workspaceProfileURL(named: importedName)
        if let error = writeWorkspaceProfileDocument(document, to: destinationURL) {
            return error
        }

        let importedBlueprint = repairedWorkspaceBlueprint(document.makeBlueprint())
        if !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return applyWorkspaceBlueprint(importedBlueprint)
        }

        appendLog("Workspace profile imported: \(importedName)")
        return nil
    }

    public func importWorkspaceProfileToLibrary(from path: String) -> String? {
        let sourceURL = URL(fileURLWithPath: path)
        guard let document = loadWorkspaceProfileDocument(from: sourceURL) else {
            return "That JSON file is not a valid Goodebot robot profile."
        }

        let importedName = sanitizedWorkspaceProfileName(sourceURL.deletingPathExtension().lastPathComponent)
        do {
            _ = try ensureWorkspaceProfilesDirectory()
        } catch {
            return "Failed to prepare workspace profile folder: \(error.localizedDescription)"
        }

        if let error = writeWorkspaceProfileDocument(document, to: workspaceProfileURL(named: importedName)) {
            return error
        }
        appendLog("Workspace profile added to library without changing the open workspace: \(importedName)")
        return nil
    }

    public func workspaceProfileBlueprint(from path: String) -> GoodebotWorkspaceBlueprint? {
        loadWorkspaceProfileDocument(from: URL(fileURLWithPath: path))
            .map { repairedWorkspaceBlueprint($0.makeBlueprint()) }
    }

    public func addWorkspaceProfileProgram(from path: String) -> String? {
        guard workspaceReady, !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Open a workspace before adding another Goodebot profile."
        }
        guard let importedBlueprint = workspaceProfileBlueprint(from: path) else {
            return "That JSON file is not a valid Goodebot robot profile."
        }

        let workspaceRootURL = URL(fileURLWithPath: repoPath, isDirectory: true)
        let baseProjectName = sanitizedWorkspaceProfileName(importedBlueprint.workspaceName)
        let projectFolderName = uniqueGoodecodeProgramFolderName(baseProjectName, in: workspaceRootURL)
        let projectRootURL = workspaceRootURL.appendingPathComponent(projectFolderName, isDirectory: true)
        let srcURL = projectRootURL.appendingPathComponent("src", isDirectory: true)
        let vscodeURL = projectRootURL.appendingPathComponent(".vscode", isDirectory: true)
        let profileArchiveURL = workspaceRootURL
            .appendingPathComponent("Developer Extras", isDirectory: true)
            .appendingPathComponent("Additional Goodebot Profiles", isDirectory: true)
            .appendingPathComponent(baseProjectName, isDirectory: true)

        do {
            try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: vscodeURL, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: profileArchiveURL, withIntermediateDirectories: true)

            try writeGoodecodeFile(
                nativeGoodecodeManifestContents(workspaceName: baseProjectName),
                to: projectRootURL.appendingPathComponent("goodecode.toml").path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                nativeGoodecodeMainContents(workspaceName: baseProjectName),
                to: srcURL.appendingPathComponent("main.goode.py").path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                nativeGoodecodeScreenContents(workspaceName: baseProjectName),
                to: srcURL.appendingPathComponent("screen.goode.py").path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                nativeGoodecodeReadmeContents(workspaceName: baseProjectName),
                to: projectRootURL.appendingPathComponent("README.md").path,
                overwriteExisting: true
            )
            try writeGoodecodeFile("""
{
  "recommendations": [
    "bansextus.goodecode"
  ]
}
""", to: vscodeURL.appendingPathComponent("extensions.json").path, overwriteExisting: true)
            try writeGoodecodeFile("""
{
  "files.associations": {
    "*.goode.py": "goodecode",
    "*.goodecode": "goodecode"
  }
}
""", to: vscodeURL.appendingPathComponent("settings.json").path, overwriteExisting: true)

            let profileDocument = GoodebotWorkspaceBlueprintDocument(blueprint: importedBlueprint)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let profileData = try encoder.encode(profileDocument)
            try profileData.write(to: projectRootURL.appendingPathComponent("goodebot_workspace_blueprint.json"), options: .atomic)
            try profileData.write(to: profileArchiveURL.appendingPathComponent("goodebot_workspace_blueprint.json"), options: .atomic)
        } catch {
            return "Failed adding \(baseProjectName) as a Goodebot program: \(error.localizedDescription)"
        }

        let nextSlot = min(max((projects.map(\.slot).max() ?? projects.count) + 1, 1), 8)
        let addedProject = ProsProject(
            name: baseProjectName,
            relativePath: projectFolderName,
            slot: nextSlot
        )
        projects.append(addedProject)
        applyProjectNameOverrides()
        if let currentBlueprint = workspaceBlueprintSnapshot ?? currentWorkspaceBlueprint() {
            saveWorkspaceBlueprintDocument(currentBlueprint)
        }
        invalidatePerformanceCaches()
        ensureValidControllerMappingProgram()
        markWorkspaceDirty(reason: "profileProgram")
        appendLog("Added Goodebot profile \(baseProjectName) as an additional program at \(projectRootURL.path).")
        return nil
    }

    private func uniqueGoodecodeProgramFolderName(_ rawName: String, in workspaceRootURL: URL) -> String {
        let sanitized = sanitizedWorkspaceProfileName(rawName)
            .replacingOccurrences(of: " ", with: "-")
        let base = sanitized.hasSuffix(".goodecode") ? sanitized : "\(sanitized).goodecode"
        var candidate = base
        var suffix = 2
        while FileManager.default.fileExists(atPath: workspaceRootURL.appendingPathComponent(candidate).path) {
            let stem = base.replacingOccurrences(of: ".goodecode", with: "")
            candidate = "\(stem)-\(suffix).goodecode"
            suffix += 1
        }
        return candidate
    }

    public func exportCurrentWorkspaceProfile(to path: String) -> String? {
        guard let blueprint = workspaceBlueprintSnapshot ?? currentWorkspaceBlueprint() else {
            return "Create or import a workspace before exporting a robot profile."
        }
        let document = GoodebotWorkspaceBlueprintDocument(blueprint: repairedWorkspaceBlueprint(blueprint))
        return writeWorkspaceProfileDocument(document, to: URL(fileURLWithPath: path))
    }

    public func workspaceGenerationPreview() -> [String] {
        guard let blueprint = workspaceBlueprintSnapshot ?? currentWorkspaceBlueprint() else {
            return []
        }

        let repaired = repairedWorkspaceBlueprint(blueprint)
        let projectNames = desiredProjects(for: repaired).map(\.displayName)
        let driveCount = repaired.ports.filter { $0.deviceType == .motor && $0.group == .drive }.count
        let intakeCount = repaired.ports.filter { $0.deviceType == .motor && $0.group == .intake }.count
        let outakeCount = repaired.ports.filter { $0.deviceType == .motor && $0.group == .outake }.count
        let ejectCount = repaired.ports.filter { $0.deviceType == .motor && $0.group == .eject }.count
        let pneumaticCount = repaired.pneumaticBanks.count
        let sensorCount = repaired.ports.filter { $0.deviceType == .sensor }.count

        return [
            "Workspace layers: \(projectNames.joined(separator: ", "))",
            "Workspace: Goodecode • \(repaired.runtime.rawValue)",
            "Ports: \(driveCount) drive • \(intakeCount) intake • \(outakeCount) outtake • \(ejectCount) eject • \(pneumaticCount) pneumatics • \(sensorCount) sensors",
            "Controls: \(repaired.driveMode.displayName) • \(repaired.driveInverted ? "inverted" : "standard") • \(repaired.controllerMapping.count) mapped actions",
            "Auton: \(repaired.enabledAutonSequence.count) live box\(repaired.enabledAutonSequence.count == 1 ? "" : "es") • \(repaired.enabledAutonFolderCount)/\(repaired.effectiveAutonFolders.count) folders enabled • \(String(format: "%.1f", repaired.autonTuning.robotWeightPounds)) lb robot tune"
        ]
    }

    public func prosPreflightIsReady() -> Bool {
        prosExecutablePath() != nil
    }

    public func prosPreflightSummary() -> String {
        guard let prosPath = prosExecutablePath() else {
            return "Goodecode project tool not found. Install the deploy toolchain first so Goodebot can generate fresh projects in one pass."
        }

        let versionResult = runCommandCaptureSync(
            [prosPath, "--version"],
            timeoutSeconds: 15,
            extraEnv: prosExecutionEnvironment()
        )
        let versionLine = firstMeaningfulLine(versionResult.1)
        if versionResult.0 == 0, !versionLine.isEmpty {
            return "Goodecode project tool ready: \(versionLine)"
        }
        return "Goodecode project tool found at \(prosPath). Fresh project scaffolds will be generated during workspace creation."
    }

    public func workspaceConfigurationIssues() -> [String] {
        var issues: [String] = []

        guard let blueprint = workspaceBlueprintSnapshot ?? currentWorkspaceBlueprint() else {
            issues.append("Create or import a workspace first so Goodebot has a robot model to validate.")
            return issues
        }

        let normalized = normalizedWorkspaceBlueprint(blueprint)
        let driveConfigs = normalized.ports.filter { $0.deviceType == .motor && $0.group == .drive }
        if driveConfigs.isEmpty {
            issues.append("Add at least one drivetrain motor so the Goodecode workspace starts with a usable robot layout.")
        }

        if !driveConfigs.isEmpty && (normalized.driveLeftPorts.isEmpty || normalized.driveRightPorts.isEmpty) {
            issues.append("Assign both left and right drive ports so Goodecode drive helpers know which side is which.")
        }

        if !(1...21).contains(normalized.imuPort) {
            issues.append("Set a valid IMU port from 1–21 so Goodecode turning and heading helpers have a sensor.")
        }

        if normalized.autonSequence.isEmpty {
            issues.append("Add at least one auton action box so the workspace seeds a valid autonomous plan.")
        }

        let conflicts = controllerMappingConflicts()
        if !conflicts.isEmpty {
            let details = conflicts.map { button, actions in
                "\(button.rawValue): \(actions.map(\.displayName).joined(separator: ", "))"
            }.joined(separator: " • ")
            issues.append("Resolve controller conflicts before building. \(details)")
        }

        return issues
    }

    public func applyRecommendedWorkspaceFixes() -> String {
        guard let blueprint = currentWorkspaceBlueprint() else {
            return "Create or import a workspace before applying fixes."
        }

        let repaired = repairedWorkspaceBlueprint(blueprint)
        if let error = applyWorkspaceBlueprint(repaired) {
            return error
        }

        appendLog("Applied recommended workspace fixes.")
        return "Applied recommended workspace fixes."
    }

    public func currentWorkspaceBlueprint() -> GoodebotWorkspaceBlueprint? {
        guard !repoPath.isEmpty else {
            return nil
        }

        let cacheSignature = currentWorkspaceBlueprintCacheSignature()
        if let cachedCurrentWorkspaceBlueprint,
           cachedCurrentWorkspaceBlueprintSignature == cacheSignature {
            return cachedCurrentWorkspaceBlueprint
        }

        var blueprint = loadWorkspaceBlueprintDocument() ?? inferredWorkspaceBlueprint()
        blueprint.workspaceName = workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? blueprint.workspaceName : workspaceName
        if workspaceMode != .importedGoodecode {
            blueprint.modules = inferredModuleSelection()
        }
        blueprint.setupMode = .standard
        blueprint.multiBrainCount = 1
        blueprint.driveMode = driveControlMode
        blueprint.driveInverted = driveInverted
        blueprint.imuPort = min(max(portMap.imu, 1), 21)
        blueprint.controllerMapping = controllerMapping
        blueprint.ports = mergedBlueprintPorts(from: blueprint.ports)
        let livePneumaticBanks = portMap.resolvedPneumaticBanks
        if !livePneumaticBanks.isEmpty {
            blueprint.pneumaticBanks = livePneumaticBanks
        }

        let liveLeftPorts = deduplicatedPorts([portMap.leftOuter1.value, portMap.leftOuter2.value, portMap.leftMiddle.value])
        if !liveLeftPorts.isEmpty {
            blueprint.driveLeftPorts = liveLeftPorts
        }
        let liveRightPorts = deduplicatedPorts([portMap.rightOuter1.value, portMap.rightOuter2.value, portMap.rightMiddle.value])
        if !liveRightPorts.isEmpty {
            blueprint.driveRightPorts = liveRightPorts
        }
        if let liveAutonSequence = loadWorkspaceAutonSequence() {
            blueprint.autonSequence = liveAutonSequence
        }

        let repaired = repairedWorkspaceBlueprint(blueprint)
        cachedCurrentWorkspaceBlueprint = repaired
        cachedCurrentWorkspaceBlueprintSignature = cacheSignature
        return repaired
    }

    public func markWorkspaceDirty(reason: String = "workspace") {
        guard workspaceReady else { return }
        workspaceDirtyReasons.insert(reason)
        publishWorkspaceDirtyState(statusText: "Unsaved changes.")
    }

    public func clearWorkspaceDirty(reason: String? = nil, statusText: String? = nil) {
        if let reason {
            workspaceDirtyReasons.remove(reason)
        } else {
            workspaceDirtyReasons.removeAll()
        }
        publishWorkspaceDirtyState(statusText: statusText)
    }

    public func cachePendingWorkspaceBlueprint(_ blueprint: GoodebotWorkspaceBlueprint?) {
        pendingWorkspaceBlueprintDraft = blueprint
        if blueprint == nil {
            clearWorkspaceDirty(reason: "blueprint")
        } else {
            markWorkspaceDirty(reason: "blueprint")
        }
    }

    public func editableWorkspaceBlueprintForPortMap() -> GoodebotWorkspaceBlueprint? {
        pendingWorkspaceBlueprintDraft ?? currentWorkspaceBlueprint()
    }

    public func updateEditableWorkspaceBlueprintPort(
        originalPort: Int,
        newPort: Int? = nil,
        reversed: Bool? = nil
    ) {
        guard var blueprint = editableWorkspaceBlueprintForPortMap(),
              let index = blueprint.ports.firstIndex(where: { $0.port == originalPort }) else {
            return
        }

        var updatedPort = blueprint.ports[index]
        if let newPort {
            let clampedPort = min(max(newPort, 1), 21)
            updatedPort.port = clampedPort
            blueprint.driveLeftPorts = blueprint.driveLeftPorts.map { $0 == originalPort ? clampedPort : $0 }
            blueprint.driveRightPorts = blueprint.driveRightPorts.map { $0 == originalPort ? clampedPort : $0 }
            blueprint.sharedMotorBindings = blueprint.sharedMotorBindings.map { binding in
                var updatedBinding = binding
                if updatedBinding.sharedPort == originalPort {
                    updatedBinding.sharedPort = clampedPort
                }
                return updatedBinding
            }
        }
        if let reversed {
            updatedPort.reversed = reversed
        }
        blueprint.ports[index] = updatedPort
        cachePendingWorkspaceBlueprint(normalizedWorkspaceBlueprint(blueprint))
    }

    public func updateEditableRobotBuilder(_ robotBuilder: GoodebotRobotBuilderModel) {
        guard var blueprint = editableWorkspaceBlueprintForPortMap() else {
            return
        }
        blueprint.robotBuilder = robotBuilder
        cachePendingWorkspaceBlueprint(normalizedWorkspaceBlueprint(blueprint))
    }

    public func saveCurrentWorkspaceState() -> String? {
        guard workspaceReady, !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before saving."
        }

        if let pendingWorkspaceBlueprintDraft {
            if let error = applyWorkspaceBlueprint(pendingWorkspaceBlueprintDraft) {
                return error
            }
            self.pendingWorkspaceBlueprintDraft = nil
        } else if let blueprint = currentWorkspaceBlueprint() {
            saveWorkspaceBlueprintDocument(blueprint)
        }

        withDeferredWorkspaceRefresh {
            savePortMap(to: portMapRepoPath(), sourceName: "repo")
            saveControllerMapping(to: controllerMappingRepoPath(), sourceName: "repo")

            let shouldSavePlannerMapping =
                currentWorkspaceBlueprint()?.modules.includeAutonPlanner == true
                || FileManager.default.fileExists(atPath: plannerControllerMappingRepoPath())
            if shouldSavePlannerMapping {
                savePlannerControllerMapping(to: plannerControllerMappingRepoPath(), sourceName: "repo")
            }
        }

        pendingDerivedWorkspaceRefreshSources.removeAll()
        workspaceSaveStatus = refreshPersonilizationMirrors(sourceName: "workspace save")
        clearWorkspaceDirty(statusText: "Workspace saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        appendLog("Workspace save complete.")
        return nil
    }

    private func publishWorkspaceDirtyState(statusText: String? = nil) {
        let hasUnsavedChanges = !workspaceDirtyReasons.isEmpty
        DispatchQueue.main.async {
            self.workspaceHasUnsavedChanges = hasUnsavedChanges
            if let statusText {
                self.workspaceSaveStatus = statusText
            } else if !hasUnsavedChanges {
                self.workspaceSaveStatus = "All changes saved."
            }
        }
    }

    public func applyWorkspaceBlueprint(_ blueprint: GoodebotWorkspaceBlueprint) -> String? {
        guard !repoPath.isEmpty else {
            return "Workspace path is missing."
        }

        invalidatePerformanceCaches()
        let normalizedBlueprint = normalizedWorkspaceBlueprint(blueprint)
        let rootURL = URL(fileURLWithPath: repoPath)

        if workspaceMode == .importedGoodecode {
            workspaceName = normalizedBlueprint.workspaceName
            if projects.isEmpty {
                projects = [ProsProject(name: normalizedBlueprint.workspaceName, relativePath: currentGoodecodeRelativePath(), slot: 1)]
            } else {
                projects[0].name = normalizedBlueprint.workspaceName
                projects[0].relativePath = currentGoodecodeRelativePath()
            }
            workspaceMode = .importedGoodecode
            workspaceReady = true
            currentSection = .goodecode
            refreshPortMapSelection()
            portMap = wizardPortMap(from: normalizedBlueprint)
            portMapStatus = "Goodecode workspace updated from the visual editor."

            withDeferredWorkspaceRefresh {
                applyBlueprintControlProfile(normalizedBlueprint)
                saveControllerMapping(to: controllerMappingRepoPath(), sourceName: "repo")
                syncPlannerConfigurationToPrimaryControls()
                if normalizedBlueprint.modules.includeAutonPlanner {
                    savePlannerControllerMapping(to: plannerControllerMappingRepoPath(), sourceName: "repo")
                }
            }
            writeBlueprintAutonSeedFiles(at: rootURL, blueprint: normalizedBlueprint)
            saveWorkspaceBlueprintDocument(normalizedBlueprint, rootURL: rootURL)
            syncNativeGoodecodeSourceFromBlueprint(normalizedBlueprint, sourceName: "goodecode apply")
            do {
                try writePortMap(
                    wizardPortMap(from: normalizedBlueprint),
                    to: portMapRepoPath()
                )
            } catch {
                appendLog("Port map save failed for imported Goodecode workspace: \(error.localizedDescription)")
            }

            ensureValidControllerMappingProgram()
            if let importedProject = projects.first,
               let projectRoot = existingProjectPath(for: importedProject) {
                let scan = scanDetectedMotors(projectPath: projectRoot)
                detectedMotorsByProject[importedProject.relativePath] = scan.motors
                detectedMotorStatusByProject[importedProject.relativePath] = scan.status
            }
            flushDeferredWorkspaceRefreshes(defaultSourceName: "goodecode apply")
            scheduleWorkspaceWarmup(sourceName: "goodecode apply", ensureFooter: true)
            pendingWorkspaceBlueprintDraft = nil
            clearWorkspaceDirty(statusText: "Workspace saved.")
            appendLog("Goodecode workspace blueprint applied.")
            retireCreateImportInstallerIfNeeded(for: repoPath)
            return nil
        }

        let generatedProjects = [primaryGoodecodeProject(for: normalizedBlueprint, workspaceRootURL: rootURL)]

        workspaceName = normalizedBlueprint.workspaceName
        projects = generatedProjects
        detectedMotorsByProject = [:]
        detectedADIEndpointsByProject = [:]
        detectedMotorStatusByProject = [:]
        workspaceMode = .createdInWizard
        workspaceReady = true
        currentSection = .goodecode
        refreshPortMapSelection()

        withDeferredWorkspaceRefresh {
            seedWizardPortMaps(normalizedBlueprint)
            applyBlueprintControlProfile(normalizedBlueprint)
            saveControllerMapping(to: controllerMappingRepoPath(), sourceName: "repo")
            syncPlannerConfigurationToPrimaryControls()
            if normalizedBlueprint.modules.includeAutonPlanner {
                savePlannerControllerMapping(to: plannerControllerMappingRepoPath(), sourceName: "repo")
            }
        }
        writeBlueprintAutonSeedFiles(at: rootURL, blueprint: normalizedBlueprint)
        saveWorkspaceBlueprintDocument(normalizedBlueprint, rootURL: rootURL)
        do {
            _ = try ensureNativeGoodecodeWorkspaceScaffold(
                workspaceName: normalizedBlueprint.workspaceName,
                overwriteExisting: false
            )
            syncNativeGoodecodeSourceFromBlueprint(normalizedBlueprint, sourceName: "wizard apply")
        } catch {
            appendLog("Failed preparing Goodecode scaffold during workspace apply: \(error.localizedDescription)")
        }

        ensureValidControllerMappingProgram()
        flushDeferredWorkspaceRefreshes(defaultSourceName: "wizard apply")
        scheduleWorkspaceWarmup(sourceName: "wizard apply", ensureFooter: true)
        pendingWorkspaceBlueprintDraft = nil
        clearWorkspaceDirty(statusText: "Workspace saved.")
        appendLog("Goodecode project blueprint applied to workspace.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    public func createWizardWorkspace(from blueprint: GoodebotWorkspaceBlueprint) -> String? {
        if let accessError = primeDocumentsWorkspaceAccess() {
            return accessError
        }

        let normalizedBlueprint = normalizedWorkspaceBlueprint(blueprint)
        let safeName = sanitizeWorkspaceName(normalizedBlueprint.workspaceName)
        let rootBase = defaultWorkspaceRootURL
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: rootBase, withIntermediateDirectories: true)
        } catch {
            return "Failed creating workspace folder: \(error.localizedDescription)"
        }

        var rootURL = rootBase.appendingPathComponent(safeName)
        var suffix = 2
        while fm.fileExists(atPath: rootURL.path) {
            rootURL = rootBase.appendingPathComponent("\(safeName)_\(suffix)")
            suffix += 1
        }

        do {
            try fm.createDirectory(at: rootURL, withIntermediateDirectories: true)
        } catch {
            return "Failed creating workspace root: \(error.localizedDescription)"
        }

        repoPath = rootURL.path
        persistRepoPath(repoPath)
        setAutoSaveEnabled(true)
        workspaceName = normalizedBlueprint.workspaceName
        let generatedProjects = [primaryGoodecodeProject(for: normalizedBlueprint, workspaceRootURL: rootURL)]
        projects = generatedProjects
        detectedMotorsByProject = [:]
        detectedADIEndpointsByProject = [:]
        detectedMotorStatusByProject = [:]
        workspaceMode = .createdInWizard
        workspaceReady = true
        currentSection = .goodecode
        refreshPortMapSelection()
        withDeferredWorkspaceRefresh {
            seedWizardPortMaps(normalizedBlueprint)
            applyBlueprintControlProfile(normalizedBlueprint)
            saveControllerMapping(to: controllerMappingRepoPath(), sourceName: "repo")
            syncPlannerConfigurationToPrimaryControls()
            if normalizedBlueprint.modules.includeAutonPlanner {
                savePlannerControllerMapping(to: plannerControllerMappingRepoPath(), sourceName: "repo")
            }
        }
        writeBlueprintAutonSeedFiles(at: rootURL, blueprint: normalizedBlueprint)
        saveWorkspaceBlueprintDocument(normalizedBlueprint, rootURL: rootURL)
        do {
            _ = try ensureNativeGoodecodeWorkspaceScaffold(
                workspaceName: normalizedBlueprint.workspaceName,
                overwriteExisting: false
            )
            syncNativeGoodecodeSourceFromBlueprint(normalizedBlueprint, sourceName: "wizard create")
        } catch {
            appendLog("Failed preparing Goodecode scaffold during workspace create: \(error.localizedDescription)")
        }
        virtualBrain.setDefaultVirtualSDPath(for: repoPath)
        appendLog("Created workspace: \(rootURL.path)")
        appendLog("Generated Goodecode project: \(generatedProjects.first?.relativePath ?? "Goodecode")")
        ensureValidControllerMappingProgram()
        flushDeferredWorkspaceRefreshes(defaultSourceName: "wizard create")
        scheduleWorkspaceWarmup(sourceName: "wizard create", ensureFooter: true)
        clearWorkspaceDirty(statusText: "All changes saved.")
        retireCreateImportInstallerIfNeeded(for: repoPath)
        return nil
    }

    private func applyBlueprintControlProfile(_ blueprint: GoodebotWorkspaceBlueprint) {
        driveControlMode = blueprint.driveMode
        driveInverted = blueprint.driveInverted
        controllerMapping = blueprint.controllerMapping
        controllerMappingStatus = "Blueprint mapping applied"
    }

    private func syncPlannerConfigurationToPrimaryControls() {
        plannerDriveControlMode = driveControlMode
        plannerDriveInverted = driveInverted
        plannerDriveSpeed = driveSpeed
        plannerIntakeSpeed = intakeSpeed
        plannerOutakeSpeed = outakeSpeed

        plannerControllerMapping[.intakeIn] = controllerMapping[.intakeIn] ?? .l1
        plannerControllerMapping[.intakeOut] = controllerMapping[.intakeOut] ?? .l2
        plannerControllerMapping[.outakeOut] = controllerMapping[.outakeOut] ?? .r1
        plannerControllerMapping[.outakeIn] = controllerMapping[.outakeIn] ?? .r2
        plannerControllerMappingStatus = "Synced to primary controls"
        appendLog("Auton Planner controls synced to imported/created drive + mapping profile.")
    }

    private struct ImportedMotorProfile {
        var scannedProjects = 0
        var driveLeft = 0
        var driveRight = 0
        var driveGeneric = 0
        var intake = 0
        var outake = 0
        var other = 0

        var totalDrive: Int {
            driveLeft + driveRight + driveGeneric
        }

        var hasSplitDrive: Bool {
            driveLeft > 0 && driveRight > 0
        }

        var hasAnyDrive: Bool {
            totalDrive > 0
        }

        mutating func append(_ motors: [ProsDetectedMotor]) {
            if !motors.isEmpty {
                scannedProjects += 1
            }
            for motor in motors {
                switch motor.role {
                case .driveLeft:
                    driveLeft += 1
                case .driveRight:
                    driveRight += 1
                case .drive:
                    driveGeneric += 1
                case .intake:
                    intake += 1
                case .outake:
                    outake += 1
                case .other:
                    other += 1
                }
            }
        }
    }

    private func configureAutonPlannerFromImportedProjects(_ importedProjects: [ProsProject], sourceName: String) {
        let repoSnapshot = repoPath
        let cachedMotorsSnapshot = detectedMotorsByProject
        let cachedStatusSnapshot = detectedMotorStatusByProject
        DispatchQueue.global(qos: .userInitiated).async {
            var motorsByProject: [String: [ProsDetectedMotor]] = [:]
            var statusByProject: [String: String] = [:]
            var profile = ImportedMotorProfile()

            for project in importedProjects {
                if let cachedMotors = cachedMotorsSnapshot[project.relativePath],
                   let cachedStatus = cachedStatusSnapshot[project.relativePath] {
                    motorsByProject[project.relativePath] = cachedMotors
                    statusByProject[project.relativePath] = cachedStatus
                    profile.append(cachedMotors)
                    continue
                }

                guard let projectRoot = self.resolveProjectPathForDisplay(project) else {
                    statusByProject[project.relativePath] = "Project path not found."
                    continue
                }
                let scan = self.scanDetectedMotors(projectPath: projectRoot)
                motorsByProject[project.relativePath] = scan.motors
                statusByProject[project.relativePath] = scan.status
                profile.append(scan.motors)
            }

            DispatchQueue.main.async {
                guard self.repoPath == repoSnapshot else {
                    return
                }

                for (relativePath, motors) in motorsByProject {
                    self.detectedMotorsByProject[relativePath] = motors
                }
                for (relativePath, status) in statusByProject {
                    self.detectedMotorStatusByProject[relativePath] = status
                }

                self.applyAutonPlannerImportedMotorProfile(profile, sourceName: sourceName)
                self.refreshAutoProfiledPortMapForCurrentSelection(sourceName: sourceName)
            }
        }
    }

    private func shouldOverwritePlannerMappingWithImportProfile() -> Bool {
        let mappingPath = plannerControllerMappingRepoPath()
        guard FileManager.default.fileExists(atPath: mappingPath) else {
            return true
        }
        guard let text = try? String(contentsOfFile: mappingPath, encoding: .utf8) else {
            return true
        }
        return text.contains("GOODEBOT_AUTO_PROFILED")
    }

    private func applyAutonPlannerImportedMotorProfile(_ profile: ImportedMotorProfile, sourceName: String) {
        guard profile.scannedProjects > 0 else {
            appendLog("Auton Planner auto-profile skipped (\(sourceName)): no motors detected in imported projects.")
            return
        }

        guard shouldOverwritePlannerMappingWithImportProfile() else {
            appendLog("Auton Planner auto-profile skipped (\(sourceName)): existing planner mapping is custom.")
            return
        }

        if profile.hasSplitDrive {
            plannerDriveControlMode = .tank
        } else if profile.hasAnyDrive {
            plannerDriveControlMode = .arcade2
        }
        plannerDriveInverted = driveInverted
        plannerDriveSpeed = profile.hasAnyDrive ? clampControllerSpeed(driveSpeed) : 0
        plannerIntakeSpeed = profile.intake > 0 ? clampControllerSpeed(intakeSpeed) : 0
        plannerOutakeSpeed = profile.outake > 0 ? clampControllerSpeed(outakeSpeed) : 0

        plannerControllerMapping[.intakeIn] = controllerMapping[.intakeIn] ?? .l1
        plannerControllerMapping[.intakeOut] = controllerMapping[.intakeOut] ?? .l2
        plannerControllerMapping[.outakeOut] = controllerMapping[.outakeOut] ?? .r1
        plannerControllerMapping[.outakeIn] = controllerMapping[.outakeIn] ?? .r2

        saveAutoProfiledPlannerControllerMappingToRepo(profile: profile)
        writeImportedPlannerAutonSeed(profile: profile)

        plannerControllerMappingStatus = "Auto-profiled from imported motors"
        appendLog(
            "Auton Planner auto-profiled from imported motors: drive=\(profile.totalDrive) (L\(profile.driveLeft)/R\(profile.driveRight)/G\(profile.driveGeneric)) intake=\(profile.intake) outake=\(profile.outake)"
        )
    }

    private func saveAutoProfiledPlannerControllerMappingToRepo(profile: ImportedMotorProfile) {
        let path = plannerControllerMappingRepoPath()
        let metadata = [
            "# GOODEBOT_AUTO_PROFILED",
            "# IMPORT_DRIVE_TOTAL=\(profile.totalDrive)",
            "# IMPORT_DRIVE_LEFT=\(profile.driveLeft)",
            "# IMPORT_DRIVE_RIGHT=\(profile.driveRight)",
            "# IMPORT_DRIVE_GENERIC=\(profile.driveGeneric)",
            "# IMPORT_INTAKE=\(profile.intake)",
            "# IMPORT_OUTAKE=\(profile.outake)",
            "# IMPORT_OTHER=\(profile.other)",
            ""
        ].joined(separator: "\n")
        let payload = metadata + serializePlannerControllerMapping()

        do {
            let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
            if !FileManager.default.fileExists(atPath: parent) {
                try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
            }
            try payload.write(toFile: path, atomically: true, encoding: .utf8)
            appendLog("Planner controller mapping auto-profiled to repo: \(path)")
        } catch {
            appendLog("Planner controller mapping auto-profile save failed: \(error.localizedDescription)")
        }
    }

    private func writeImportedPlannerAutonSeed(profile: ImportedMotorProfile) {
        var steps: [String] = ["WAIT_MS,200,0,0"]
        if profile.hasAnyDrive {
            steps.append(contentsOf: [
                "DRIVE_MS,90,700,0",
                "WAIT_MS,120,0,0",
                "DRIVE_MS,-90,350,0",
                "WAIT_MS,120,0,0"
            ])
        }
        if profile.intake > 0 {
            steps.append(contentsOf: [
                "INTAKE_ON,0,0,0",
                "WAIT_MS,280,0,0",
                "INTAKE_OFF,0,0,0"
            ])
        }
        if profile.outake > 0 {
            steps.append(contentsOf: [
                "OUTTAKE_ON,0,0,0",
                "WAIT_MS,280,0,0",
                "OUTTAKE_OFF,0,0,0"
            ])
        }
        if steps.count == 1 {
            steps.append("WAIT_MS,350,0,0")
        }

        let planPayload = steps.joined(separator: "\n") + "\n"
        let targets = preferredAutonRepositoryTargets()
        guard !targets.isEmpty else {
            appendLog("Auton seed skip: no personalized auton-storage targets were detected.")
            return
        }

        var wroteTargets: [String] = []
        for project in targets {
            let plannerStatic = URL(fileURLWithPath: repoPath)
                .appendingPathComponent(project.relativePath)
                .appendingPathComponent("static")
            do {
                try FileManager.default.createDirectory(at: plannerStatic, withIntermediateDirectories: true)
                try planPayload.write(
                    to: plannerStatic.appendingPathComponent("auton_plans_slot1.txt"),
                    atomically: true,
                    encoding: .utf8
                )
                if !FileManager.default.fileExists(atPath: plannerStatic.appendingPathComponent("auton_slot.txt").path) {
                    try "1\n".write(
                        to: plannerStatic.appendingPathComponent("auton_slot.txt"),
                        atomically: true,
                        encoding: .utf8
                    )
                }
                wroteTargets.append(project.name)
            } catch {
                appendLog("Auton seed write failed for \(project.name): \(error.localizedDescription)")
            }
        }

        if !wroteTargets.isEmpty {
            appendLog("Auton seed regenerated from imported motor profile for \(wroteTargets.joined(separator: ", ")).")
        }
    }

    private func writeBlueprintAutonSeedFiles(at workspaceRoot: URL, blueprint: GoodebotWorkspaceBlueprint) {
        let sdRoot = workspaceRoot
            .appendingPathComponent("Developer Extras")
            .appendingPathComponent("VirtualBrainSD")
        do {
            try FileManager.default.createDirectory(at: sdRoot, withIntermediateDirectories: true)

            let lines = GoodebotAutonPlanBuilder.renderPlan(
                from: blueprint.enabledAutonSequence,
                tuning: blueprint.autonTuning
            )

            let plansPath = sdRoot.appendingPathComponent("auton_plans_slot1.txt")
            let slotPath = sdRoot.appendingPathComponent("auton_slot.txt")
            let modePath = sdRoot.appendingPathComponent("competition_mode.txt")
            let planPayload = lines.joined(separator: "\n") + "\n"

            try planPayload.write(to: plansPath, atomically: true, encoding: .utf8)
            try "1\n".write(to: slotPath, atomically: true, encoding: .utf8)
            if !FileManager.default.fileExists(atPath: modePath.path) {
                try "Normal mode\nMODE=NORMAL\nCOMPETITION=0\n".write(to: modePath, atomically: true, encoding: .utf8)
            }
            appendLog("Blueprint auton sequence seeded to VirtualBrainSD slot 1.")
        } catch {
            appendLog("Failed to seed blueprint auton files: \(error.localizedDescription)")
        }
    }


    private func sanitizeWorkspaceName(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return "GoodebotWorkspace"
        }
        let allowed = trimmed.map { ch -> Character in
            if ch.isLetter || ch.isNumber || ch == "_" || ch == "-" || ch == " " {
                return ch
            }
            return "_"
        }
        let collapsed = String(allowed).replacingOccurrences(of: "  ", with: " ")
        return collapsed.replacingOccurrences(of: "/", with: "_")
    }

    private func discoverProsProjects(in rootPath: String) -> [ProsProject] {
        let rootURL = URL(fileURLWithPath: rootPath)
        let fm = FileManager.default

        var searchRoots: [URL] = []
        if isProsProjectDirectory(rootPath) {
            searchRoots.append(rootURL)
        }

        let prosProjectsRoot = rootURL.appendingPathComponent("Pros projects", isDirectory: true)
        if fm.fileExists(atPath: prosProjectsRoot.path) {
            searchRoots.append(prosProjectsRoot)
        } else {
            searchRoots.append(rootURL)
        }

        var roots: [URL] = []
        var seen = Set<String>()

        func appendProjectRoot(_ projectRoot: URL) {
            let key = projectRoot.standardizedFileURL.path
            if roots.contains(where: { key.hasPrefix($0.standardizedFileURL.path + "/") }) {
                return
            }
            if seen.insert(key).inserted {
                roots.removeAll { $0.standardizedFileURL.path.hasPrefix(key + "/") }
                roots.append(projectRoot)
            }
        }

        if fm.fileExists(atPath: prosProjectsRoot.path) {
            if isProsProjectDirectory(rootURL.path) {
                appendProjectRoot(rootURL)
            }

            if let entries = try? fm.contentsOfDirectory(
                at: prosProjectsRoot,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            ) {
                for entry in entries {
                    guard (try? entry.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else {
                        continue
                    }
                    let projectFile = entry.appendingPathComponent(prosProjectFileName)
                    let mainCpp = entry.appendingPathComponent("src/main.cpp")
                    guard fm.fileExists(atPath: projectFile.path), fm.fileExists(atPath: mainCpp.path) else {
                        continue
                    }
                    appendProjectRoot(entry)
                }
            }
        } else if let directChildren = try? fm.contentsOfDirectory(
            at: rootURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) {
            for entry in directChildren {
                guard (try? entry.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else {
                    continue
                }
                let projectFile = entry.appendingPathComponent(prosProjectFileName)
                let mainCpp = entry.appendingPathComponent("src/main.cpp")
                guard fm.fileExists(atPath: projectFile.path), fm.fileExists(atPath: mainCpp.path) else {
                    continue
                }
                appendProjectRoot(entry)
            }
        }

        for searchRoot in searchRoots {
            if !roots.isEmpty && searchRoot.standardizedFileURL.path == prosProjectsRoot.standardizedFileURL.path {
                continue
            }
            guard let enumerator = fm.enumerator(
                at: searchRoot,
                includingPropertiesForKeys: [.isDirectoryKey, .isRegularFileKey],
                options: [.skipsHiddenFiles],
                errorHandler: { _, _ in true }
            ) else {
                continue
            }

            for case let fileURL as URL in enumerator {
                if motorScanSkippedDirectoryNames.contains(fileURL.lastPathComponent.lowercased()) {
                    enumerator.skipDescendants()
                    continue
                }
                let standardizedPath = fileURL.standardizedFileURL.path
                if roots.contains(where: { standardizedPath.hasPrefix($0.standardizedFileURL.path + "/") }) {
                    enumerator.skipDescendants()
                    continue
                }
                guard fileURL.lastPathComponent == prosProjectFileName else {
                    continue
                }
                let projectRoot = fileURL.deletingLastPathComponent()
                if projectRoot.path.contains("/Goodebot Output/") {
                    continue
                }
                let mainCpp = projectRoot.appendingPathComponent("src/main.cpp").path
                if !fm.fileExists(atPath: mainCpp) {
                    continue
                }
                appendProjectRoot(projectRoot)
            }
        }

        let sorted = roots.sorted { lhs, rhs in
            lhs.path.localizedCaseInsensitiveCompare(rhs.path) == .orderedAscending
        }

        var discovered: [ProsProject] = sorted.enumerated().map { offset, root in
            let relative: String
            if root.standardizedFileURL.path == rootURL.standardizedFileURL.path {
                relative = ""
            } else {
                relative = root.path.replacingOccurrences(of: rootURL.path + "/", with: "")
            }
            let fallbackName = displayNameFromProjectRootName(root.lastPathComponent)
            let snapshot = loadProjectPersonilizationSnapshot(
                from: root.appendingPathComponent(personilizationFileName).path
            )

            return ProsProject(
                name: snapshot?.displayName ?? storedProsProjectDisplayName(at: root) ?? fallbackName,
                relativePath: relative,
                slot: snapshot?.slot ?? (offset + 1)
            )
        }

        discovered.sort { lhs, rhs in
            if lhs.slot != rhs.slot {
                return lhs.slot < rhs.slot
            }
            return lhs.relativePath.localizedCaseInsensitiveCompare(rhs.relativePath) == .orderedAscending
        }

        return discovered.enumerated().map { index, project in
            ProsProject(name: project.name, relativePath: project.relativePath, slot: index + 1)
        }
    }

    private func displayNameFromProjectRootName(_ name: String) -> String {
        var displayName = name
        if displayName.lowercased().hasSuffix(".pros") {
            displayName = URL(fileURLWithPath: displayName).deletingPathExtension().lastPathComponent
        }
        displayName = displayName.replacingOccurrences(of: "_", with: " ")
        if displayName.uppercased().hasSuffix(" PROS") {
            displayName.removeLast(5)
        }
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.lowercased() == "sequence" {
            return "Goodebot Project"
        }
        return trimmed
    }

    private func storedProsProjectDisplayName(at projectURL: URL) -> String? {
        let projectFileURL = projectURL.appendingPathComponent(prosProjectFileName)
        guard let data = try? Data(contentsOf: projectFileURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let rawName = object["project_name"] as? String else {
            return nil
        }

        var trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.lowercased().hasSuffix(".pros") {
            trimmed = URL(fileURLWithPath: trimmed).deletingPathExtension().lastPathComponent
        }
        if trimmed.uppercased().hasSuffix(" PROS") {
            trimmed.removeLast(5)
            trimmed = trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let lowered = trimmed.lowercased()
        if lowered == "sequence" || lowered == "sequence_pros" {
            return nil
        }
        return trimmed.isEmpty ? nil : trimmed
    }

    private func resolveProsImportPreviewPath(for project: ProsProject, rootPath: String) -> String? {
        let rootURL = URL(fileURLWithPath: rootPath)
        let candidate = rootURL.appendingPathComponent(project.relativePath).path
        if isProsProjectDirectory(candidate) {
            return candidate
        }
        if isProsProjectDirectory(rootPath) {
            return rootPath
        }
        return nil
    }

    private func scanDetectedMotorsResult(for project: ProsProject) -> (motors: [ProsDetectedMotor], status: String) {
        guard let projectRoot = resolveProjectPathForDisplay(project) else {
            return ([], "Project path not found.")
        }
        return scanDetectedMotors(projectPath: projectRoot)
    }

    private func boundedHardwareScanConcurrency() -> Int {
        let cpuCount = max(1, ProcessInfo.processInfo.activeProcessorCount)
        return max(1, min(3, cpuCount / 2))
    }

    private func performBoundedHardwareScans<Input>(
        _ inputs: [Input],
        qos: DispatchQoS.QoSClass = .utility,
        work: @escaping (Input) -> Void
    ) {
        guard !inputs.isEmpty else { return }

        let group = DispatchGroup()
        let semaphore = DispatchSemaphore(value: boundedHardwareScanConcurrency())
        let queue = DispatchQueue.global(qos: qos)

        for input in inputs {
            semaphore.wait()
            group.enter()
            queue.async {
                work(input)
                semaphore.signal()
                group.leave()
            }
        }

        group.wait()
    }

    private func loadScanSourceText(at absolutePath: String) -> String? {
        if let utf8 = try? String(contentsOfFile: absolutePath, encoding: .utf8) {
            return utf8
        }
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: absolutePath), options: [.mappedIfSafe]) else {
            return nil
        }
        return String(decoding: data, as: UTF8.self)
    }

    private func scanProsImportPreviewDetails(projectPath: String) -> ProsImportPreviewScanResult {
        let cacheKey = normalizedPath(projectPath)
        let signature = prosImportPreviewSignature(for: projectPath)

        hardwareScanCacheLock.lock()
        if let cached = cachedHardwareScansByProjectRoot[cacheKey],
           cached.signature == signature {
            hardwareScanCacheLock.unlock()
            return cached.result
        }
        hardwareScanCacheLock.unlock()

        let result = computeProsImportPreviewDetails(projectPath: projectPath)

        hardwareScanCacheLock.lock()
        cachedHardwareScansByProjectRoot[cacheKey] = CachedHardwareScan(signature: signature, result: result)
        hardwareScanCacheLock.unlock()
        return result
    }

    private func computeProsImportPreviewDetails(projectPath: String) -> ProsImportPreviewScanResult {
        let sourceFiles = motorScanFiles(in: projectPath)
        guard !sourceFiles.isEmpty else {
            return ProsImportPreviewScanResult(
                sourceFileCount: 0,
                motors: [],
                motorStatus: "No readable source files were found for motor scan.",
                pneumatics: [],
                smartLinks: [],
                adiEndpoints: []
            )
        }

        var detectedMotors: [ProsDetectedMotor] = []
        var detectedPneumatics: [ProsDetectedPneumatic] = []
        var detectedADIEndpoints: [DetectedADIEndpoint] = []
        var interBrainSources: [(text: String, relativePath: String)] = []
        var integerConstants: [String: Int] = [:]
        var stringConstants: [String: String] = [:]

        for sourceFile in sourceFiles {
            autoreleasepool {
                guard let sourceText = loadScanSourceText(at: sourceFile.absolutePath), !sourceText.isEmpty else {
                    return
                }
                detectedMotors.append(contentsOf: detectMotors(in: sourceText, relativePath: sourceFile.relativePath))
                detectedPneumatics.append(contentsOf: detectPneumatics(in: sourceText, relativePath: sourceFile.relativePath))
                detectedADIEndpoints.append(contentsOf: detectADIEndpoints(in: sourceText, relativePath: sourceFile.relativePath))
                if sourceMayContainInterBrainLinks(sourceText) {
                    interBrainSources.append((text: sourceText, relativePath: sourceFile.relativePath))
                }
                if sourceText.contains("constexpr") || sourceText.contains("const char") {
                    collectInterBrainIntegerConstants(in: sourceText, into: &integerConstants)
                    collectInterBrainStringConstants(in: sourceText, into: &stringConstants)
                }
            }
        }

        var smartLinks: [ProsInterBrainLink] = []
        for source in interBrainSources {
            smartLinks.append(
                contentsOf: detectInterBrainLinks(
                    in: source.text,
                    relativePath: source.relativePath,
                    integerConstants: integerConstants,
                    stringConstants: stringConstants
                )
            )
        }

        var dedupedMotors: [ProsDetectedMotor] = []
        var seenMotorIDs = Set<String>()
        for motor in detectedMotors {
            if seenMotorIDs.insert(motor.id).inserted {
                dedupedMotors.append(motor)
            }
        }

        let maxReasonableDetected = 200
        var filteredMotors = dedupedMotors
        var truncatedMotors = false
        if filteredMotors.count > maxReasonableDetected {
            let scoped = filteredMotors.filter { motor in
                motor.sourcePath.hasPrefix("src/") || motor.sourcePath.hasPrefix("include/")
            }
            if !scoped.isEmpty && scoped.count < filteredMotors.count {
                filteredMotors = scoped
                truncatedMotors = true
            }
            if filteredMotors.count > maxReasonableDetected {
                filteredMotors = Array(filteredMotors.prefix(maxReasonableDetected))
                truncatedMotors = true
            }
        }

        filteredMotors = dedupeDetectedMotorsByPhysicalPort(filteredMotors)

        var dedupedADIEndpoints: [DetectedADIEndpoint] = []
        var seenADIEndpointIDs = Set<String>()
        for endpoint in detectedADIEndpoints {
            if seenADIEndpointIDs.insert(endpoint.id).inserted {
                dedupedADIEndpoints.append(endpoint)
            }
        }

        var dedupedSmartLinks: [ProsInterBrainLink] = []
        var seenSmartLinkIDs = Set<String>()
        for link in smartLinks {
            if seenSmartLinkIDs.insert(link.id).inserted {
                dedupedSmartLinks.append(link)
            }
        }

        dedupedSmartLinks.sort { lhs, rhs in
            if lhs.port != rhs.port {
                return lhs.port < rhs.port
            }
            if lhs.direction.rawValue != rhs.direction.rawValue {
                return lhs.direction.rawValue < rhs.direction.rawValue
            }
            if lhs.label != rhs.label {
                return lhs.label.localizedCaseInsensitiveCompare(rhs.label) == .orderedAscending
            }
            return lhs.sourcePath.localizedCaseInsensitiveCompare(rhs.sourcePath) == .orderedAscending
        }

        dedupedADIEndpoints.sort { lhs, rhs in
            if lhs.port.rawValue != rhs.port.rawValue {
                return lhs.port.rawValue < rhs.port.rawValue
            }
            if lhs.name != rhs.name {
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
            if lhs.sourcePath != rhs.sourcePath {
                return lhs.sourcePath.localizedCaseInsensitiveCompare(rhs.sourcePath) == .orderedAscending
            }
            return lhs.line < rhs.line
        }

        let motorStatus = motorScanStatus(
            for: filteredMotors,
            sourceFileCount: sourceFiles.count,
            truncated: truncatedMotors
        )

        return ProsImportPreviewScanResult(
            sourceFileCount: sourceFiles.count,
            motors: filteredMotors,
            motorStatus: motorStatus,
            pneumatics: deduplicatedDetectedPneumatics(detectedPneumatics),
            smartLinks: dedupedSmartLinks,
            adiEndpoints: dedupedADIEndpoints
        )
    }

    private func scanDetectedPneumatics(projectPath: String) -> [ProsDetectedPneumatic] {
        scanProsImportPreviewDetails(projectPath: projectPath).pneumatics
    }

    private func scanDetectedADIEndpoints(projectPath: String) -> [DetectedADIEndpoint] {
        scanProsImportPreviewDetails(projectPath: projectPath).adiEndpoints
    }

    private struct WorkspaceHardwareScanResult {
        let relativePath: String
        let motors: [ProsDetectedMotor]
        let status: String
        let adiEndpoints: [DetectedADIEndpoint]
    }

    private func scanWorkspaceHardwareSnapshot(for projects: [ProsProject]) -> [WorkspaceHardwareScanResult] {
        let projectRoots = projects.map { project in
            (project, resolveProjectPathForDisplay(project))
        }
        let lock = NSLock()
        var resultsByRelativePath: [String: WorkspaceHardwareScanResult] = [:]

        performBoundedHardwareScans(projectRoots, qos: .userInitiated) { [self] pair in
            let (project, projectRoot) = pair
            let result: WorkspaceHardwareScanResult

            if let projectRoot {
                let motorScan = self.scanDetectedMotors(projectPath: projectRoot)
                let adiEndpoints = self.scanDetectedADIEndpoints(projectPath: projectRoot)
                result = WorkspaceHardwareScanResult(
                    relativePath: project.relativePath,
                    motors: motorScan.motors,
                    status: motorScan.status,
                    adiEndpoints: adiEndpoints
                )
            } else {
                result = WorkspaceHardwareScanResult(
                    relativePath: project.relativePath,
                    motors: [],
                    status: "Project path not found.",
                    adiEndpoints: []
                )
            }

            lock.lock()
            resultsByRelativePath[project.relativePath] = result
            lock.unlock()
        }

        return projects.compactMap { resultsByRelativePath[$0.relativePath] }
    }

    private func applyWorkspaceHardwareSnapshot(
        _ scanResults: [WorkspaceHardwareScanResult],
        sourceName: String
    ) {
        deferLiveWorkspaceDerivation = false
        for result in scanResults {
            detectedMotorsByProject[result.relativePath] = result.motors
            detectedMotorStatusByProject[result.relativePath] = result.status
            detectedADIEndpointsByProject[result.relativePath] = result.adiEndpoints
        }

        invalidatePerformanceCaches([.hardwareScan, .portMap, .brainPreview, .autonIndex, .personilization])
        refreshAutoProfiledPortMapForCurrentSelection(sourceName: sourceName)
        ensureValidControllerMappingProgram()
        requestWorkspaceRefresh(sourceName: sourceName)
        publishWorkspaceSnapshots(sourceName: sourceName)
    }

    private func scheduleWorkspaceWarmup(
        sourceName: String,
        ensureFooter: Bool = false,
        seedGoodecode: Bool = false,
        configureAutonPlanner: Bool = false
    ) {
        let repoSnapshot = normalizedPath(repoPath)
        let projectSnapshot = projects
        guard !repoSnapshot.isEmpty, !projectSnapshot.isEmpty else {
            deferLiveWorkspaceDerivation = false
            setWorkspaceLoadPhase(.idle, status: "Idle")
            return
        }

        workspaceWarmupGeneration += 1
        let generation = workspaceWarmupGeneration
        setWorkspaceLoadPhase(.warming, status: "Analyzing imported workspace…")

        workspaceWarmupQueue.async {
            let startedAt = CFAbsoluteTimeGetCurrent()
            let scanResults = self.scanWorkspaceHardwareSnapshot(for: projectSnapshot)
            let elapsedMs = Int((CFAbsoluteTimeGetCurrent() - startedAt) * 1000)

            DispatchQueue.main.async {
                guard generation == self.workspaceWarmupGeneration,
                      self.normalizedPath(self.repoPath) == repoSnapshot else {
                    return
                }

                self.applyWorkspaceHardwareSnapshot(scanResults, sourceName: "\(sourceName) hardware warmup")
                self.recordInteractiveWorkspaceLatency(elapsedMs)
                self.workspaceLoadPhase = .ready
                self.workspaceAnalysisStatus = "Workspace ready (\(elapsedMs) ms hardware warmup)"
                self.appendLog("Workspace warmup finished in \(elapsedMs) ms during \(sourceName).")

                if configureAutonPlanner {
                    self.configureAutonPlannerFromImportedProjects(self.projects, sourceName: sourceName)
                }

                if ensureFooter {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        guard generation == self.workspaceWarmupGeneration,
                              self.normalizedPath(self.repoPath) == repoSnapshot else {
                            return
                        }
                        _ = self.ensureGoodebotFooterInWorkspaceProjects(sourceName: sourceName)
                    }
                }

                if seedGoodecode {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        guard generation == self.workspaceWarmupGeneration,
                              self.normalizedPath(self.repoPath) == repoSnapshot else {
                            return
                        }
                        self.seedImportedGoodecodeArtifacts(sourceName: sourceName)
                    }
                }
            }
        }
    }

    private func primeDetectedMotors(for project: ProsProject, force: Bool = false) {
        let key = project.relativePath
        if !force,
           detectedMotorsByProject[key] != nil,
           detectedMotorStatusByProject[key] != nil,
           detectedADIEndpointsByProject[key] != nil {
            return
        }

        let scan = scanDetectedMotorsResult(for: project)
        detectedMotorsByProject[key] = scan.motors
        detectedMotorStatusByProject[key] = scan.status
        if let projectRoot = resolveProjectPathForDisplay(project) {
            detectedADIEndpointsByProject[key] = scanDetectedADIEndpoints(projectPath: projectRoot)
        }
    }

    private func primeDetectedMotorsForAllProjects(force: Bool = false) {
        let missingRequiredData = projects.contains { project in
            let key = project.relativePath
            return force
                || detectedMotorsByProject[key] == nil
                || detectedMotorStatusByProject[key] == nil
                || detectedADIEndpointsByProject[key] == nil
        }

        guard missingRequiredData else { return }
        let results = scanWorkspaceHardwareSnapshot(for: projects)
        applyWorkspaceHardwareSnapshot(results, sourceName: "project scan")
    }

    public func refreshDetectedMotors(for project: ProsProject, force: Bool = false) {
        let key = project.relativePath
        if !force,
           detectedMotorsByProject[key] != nil,
           detectedMotorStatusByProject[key] != nil,
           detectedADIEndpointsByProject[key] != nil {
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            let scan = self.scanDetectedMotorsResult(for: project)
            let detectedADIEndpoints = self.resolveProjectPathForDisplay(project).map { self.scanDetectedADIEndpoints(projectPath: $0) } ?? []
            DispatchQueue.main.async {
                let previousMotorSignature = self.detectedMotorRefreshSignature(
                    motors: self.detectedMotorsByProject[key] ?? [],
                    status: self.detectedMotorStatusByProject[key] ?? "",
                    adiEndpoints: self.detectedADIEndpointsByProject[key] ?? []
                )
                let nextMotorSignature = self.detectedMotorRefreshSignature(
                    motors: scan.motors,
                    status: scan.status,
                    adiEndpoints: detectedADIEndpoints
                )

                self.detectedMotorsByProject[key] = scan.motors
                self.detectedMotorStatusByProject[key] = scan.status
                self.detectedADIEndpointsByProject[key] = detectedADIEndpoints

                guard force || previousMotorSignature != nextMotorSignature else {
                    return
                }

                self.invalidatePerformanceCaches([.hardwareScan, .portMap, .brainPreview, .autonIndex, .personilization])
                self.refreshAutoProfiledPortMapForCurrentSelection(sourceName: "project scan")
                self.ensureValidControllerMappingProgram()
                self.requestWorkspaceRefresh(sourceName: "motor scan")
                self.publishWorkspaceSnapshots(sourceName: "motor scan")
            }
        }
    }

    public func refreshDetectedMotorsForAllProjects(force: Bool = false) {
        if force {
            scheduleWorkspaceWarmup(sourceName: "project refresh")
            return
        }
        for project in projects {
            refreshDetectedMotors(for: project, force: force)
        }
    }

    public func detectedMotors(for project: ProsProject?) -> [ProsDetectedMotor] {
        guard let project else { return [] }
        return detectedMotorsByProject[project.relativePath] ?? []
    }

    public func detectedMotorStatus(for project: ProsProject?) -> String {
        guard let project else { return "No project selected." }
        return detectedMotorStatusByProject[project.relativePath] ?? "Motor scan pending."
    }

    private func detectedMotorRefreshSignature(
        motors: [ProsDetectedMotor],
        status: String,
        adiEndpoints: [DetectedADIEndpoint]
    ) -> String {
        let motorSignature = motors
            .map(\.id)
            .sorted()
            .joined(separator: "|")
        let adiSignature = adiEndpoints
            .map(\.id)
            .sorted()
            .joined(separator: "|")
        return "\(status)|\(motorSignature)|\(adiSignature)"
    }

    private func effectivePortMapCacheSignature(for project: ProsProject) -> String {
        let activeRelativePath = currentPortMapProject()?.relativePath ?? portMapProjectRelativePath
        let projectPath = portMapRepoPath(for: project) ?? ""
        let projectPersonilizationPath = projectPersonilizationRepoPath(for: project) ?? ""
        let persistedMapSignature: String

        if project.relativePath == activeRelativePath {
            persistedMapSignature = serializePortMap(portMap)
        } else {
            persistedMapSignature = fileModificationSignature(at: projectPath)
        }

        return [
            currentWorkspaceBlueprintCacheSignature(),
            activeRelativePath,
            persistedMapSignature,
            fileModificationSignature(at: projectPersonilizationPath),
            detectedMotorRefreshSignature(
                motors: detectedMotorsByProject[project.relativePath] ?? [],
                status: detectedMotorStatusByProject[project.relativePath] ?? "",
                adiEndpoints: detectedADIEndpointsByProject[project.relativePath] ?? []
            )
        ].joined(separator: "|")
    }

    private func fastEffectivePortMapPlaceholder(for project: ProsProject) -> PortMap {
        let activeRelativePath = currentPortMapProject()?.relativePath ?? portMapProjectRelativePath
        if project.relativePath == activeRelativePath,
           portMap.hasAnyConfiguredDevice {
            return portMap
        }

        if let path = portMapRepoPath(for: project),
           let stored = loadPortMapSnapshot(from: path) {
            return stored
        }

        let motors = detectedMotorsByProject[project.relativePath] ?? []
        if !motors.isEmpty {
            return inferredPortMap(
                from: motors,
                pneumaticBanks: []
            )
        }

        return emptyWizardPortMap(imuPort: 0)
    }

    public func effectivePortMap(for project: ProsProject?) -> PortMap {
        guard let project else { return portMap }
        if deferLiveWorkspaceDerivation {
            return fastEffectivePortMapPlaceholder(for: project)
        }
        let cacheKey = projectBehaviorCacheKey(for: project)
        let cacheSignature = effectivePortMapCacheSignature(for: project)

        if let cached = cachedEffectivePortMapsByProject[cacheKey],
           cachedEffectivePortMapSignatures[cacheKey] == cacheSignature {
            return cached
        }

        let resolved = directEffectivePortMap(for: project)
        cachedEffectivePortMapsByProject[cacheKey] = resolved
        cachedEffectivePortMapSignatures[cacheKey] = cacheSignature
        return resolved
    }

    public func workspaceCapabilities(for project: ProsProject? = nil) -> GoodebotWorkspaceCapabilities {
        if deferLiveWorkspaceDerivation {
            if let project {
                return workspacePersonilizationSnapshot.projects
                    .first(where: { $0.relativePath == project.relativePath })?
                    .capabilities
                    ?? fastProjectPersonalizationPlaceholder(for: project).capabilities
            }

            let snapshotProjects = workspacePersonilizationSnapshot.projects
            let profiles = snapshotProjects.isEmpty
                ? projects.map { fastProjectPersonalizationPlaceholder(for: $0) }
                : snapshotProjects

            return profiles.reduce(into: GoodebotWorkspaceCapabilities(multiBrainProjectCount: max(1, profiles.count))) {
                $0.merge($1.capabilities)
            }
        }

        if let project {
            return workspaceCapabilitiesForProject(project)
        }

        guard !projects.isEmpty else {
            if let blueprint = currentWorkspaceBlueprint() {
                return capabilities(from: wizardPortMap(from: blueprint), projectCount: 1)
            }
            return capabilities(from: portMap, projectCount: 1)
        }

        return projects.reduce(into: GoodebotWorkspaceCapabilities(multiBrainProjectCount: projects.count)) { combined, project in
            combined.merge(workspaceCapabilitiesForProject(project))
        }
    }

    public func availableControllerActions() -> [ControllerAction] {
        let visibleActions = Set(controllerMapping.keys)
            .union(Array(pendingWorkspaceBlueprintDraft?.controllerMapping.keys ?? [:].keys))
            .union(Array(workspaceBlueprintSnapshot?.controllerMapping.keys ?? [:].keys))
            .union(Array(cachedCurrentWorkspaceBlueprint?.controllerMapping.keys ?? [:].keys))
        return ControllerAction.allCases.filter { visibleActions.contains($0) }
    }

    public func availablePlannerControllerActions() -> [PlannerControllerAction] {
        let runtimeActions = Set(availableControllerActions())
        var actions: [PlannerControllerAction] = [
            .recordStart,
            .recordSave,
            .saveSlot,
            .compToggle,
            .clearSlot,
            .playSlot,
            .nextSlot
        ]

        if runtimeActions.contains(.intakeIn) || runtimeActions.contains(.intakeOut) {
            actions.insert(contentsOf: [.intakeIn, .intakeOut], at: 0)
        }
        if runtimeActions.contains(.outakeOut) || runtimeActions.contains(.outakeIn) {
            let insertionIndex = min(actions.count, runtimeActions.contains(.intakeIn) || runtimeActions.contains(.intakeOut) ? 2 : 0)
            actions.insert(contentsOf: [.outakeOut, .outakeIn], at: insertionIndex)
        }

        return actions
    }

    public func availableBlueprintAutonActions(for project: ProsProject? = nil) -> [GoodebotBlueprintAutonAction] {
        let capabilities = workspaceCapabilities(for: project)
        return GoodebotBlueprintAutonAction.allCases.filter { capabilities.supports($0) }
    }

    private struct MechanismLabelPack {
        var intake: String?
        var outake: String?
        var eject: String?
    }

    private func isLegacyDefaultControllerMapping(_ mapping: [ControllerAction: ControllerButton]) -> Bool {
        guard mapping.count == ControllerAction.allCases.count else { return false }
        return ControllerAction.allCases.allSatisfy { action in
            mapping[action] == action.defaultButton
        }
    }

    private func prunedControllerMapping(_ mapping: [ControllerAction: ControllerButton]) -> [ControllerAction: ControllerButton] {
        if isLegacyDefaultControllerMapping(mapping) {
            return [:]
        }
        return mapping
    }

    private func defaultControllerMappingForCurrentWorkspace() -> [ControllerAction: ControllerButton] {
        let blueprintDefaults = [
            pendingWorkspaceBlueprintDraft?.controllerMapping,
            workspaceBlueprintSnapshot?.controllerMapping,
            cachedCurrentWorkspaceBlueprint?.controllerMapping
        ]
        .compactMap { $0 }
        .map(prunedControllerMapping)
        .first(where: { !$0.isEmpty })

        if let blueprintDefaults {
            return blueprintDefaults
        }

        let actions = availableControllerActions()
        return Dictionary(uniqueKeysWithValues: actions.map { ($0, $0.defaultButton) })
    }

    private func configuredMechanismLabels() -> GoodebotMechanismLabels? {
        if let draft = pendingWorkspaceBlueprintDraft {
            return draft.mechanismLabels.sanitized()
        }
        if let snapshot = workspaceBlueprintSnapshot {
            return snapshot.mechanismLabels.sanitized()
        }
        if let cached = cachedCurrentWorkspaceBlueprint {
            return cached.mechanismLabels.sanitized()
        }
        return nil
    }

    private func controlsReferenceProject() -> ProsProject? {
        if let explicit = projects.first(where: {
            let role = projectRole(for: $0)
            return role == .primaryRuntime || role == .leftDrive || role == .rightDrive || role == .eject
        }) {
            return explicit
        }

        if let detected = projects.first(where: { !detectedMotors(for: $0).isEmpty }) {
            return detected
        }

        return projects.first
    }

    private func mechanismLabelPack(for project: ProsProject?) -> MechanismLabelPack {
        let configuredLabels = configuredMechanismLabels()
        let shouldPreferConfiguredLabels = workspaceMode == .createdInWizard
            || (configuredLabels != nil && configuredLabels != .defaults)

        let motors = detectedMotors(for: project).sorted { lhs, rhs in
            if lhs.portValue.value != rhs.portValue.value {
                return lhs.portValue.value < rhs.portValue.value
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }

        let intakeName = preferredMechanismLabel(
            from: motors.filter { $0.role == .intake },
            defaultLabel: shouldPreferConfiguredLabels ? (configuredLabels?.intake ?? GoodebotMechanismLabels.defaults.intake) : "Intake"
        )
        let outakeName = preferredMechanismLabel(
            from: motors.filter { $0.role == .outake },
            defaultLabel: shouldPreferConfiguredLabels ? (configuredLabels?.outake ?? GoodebotMechanismLabels.defaults.outake) : "Outake"
        )

        let ejectName: String?
        if let project, projectRole(for: project) == .eject {
            ejectName = preferredMechanismLabel(
                from: motors.filter { $0.role == .other },
                defaultLabel: shouldPreferConfiguredLabels ? (configuredLabels?.eject ?? GoodebotMechanismLabels.defaults.eject) : "Eject"
            )
        } else if shouldPreferConfiguredLabels, workspaceMode == .createdInWizard {
            ejectName = configuredLabels?.eject ?? GoodebotMechanismLabels.defaults.eject
        } else {
            ejectName = nil
        }

        return MechanismLabelPack(intake: intakeName, outake: outakeName, eject: ejectName)
    }

    public func workspaceDriveProfile(for project: ProsProject? = nil) -> GoodebotDriveProfile {
        workspaceCapabilities(for: project).driveProfile
    }

    private func storedProjectRole(for project: ProsProject) -> GoodebotProjectRole? {
        if let path = projectPersonilizationRepoPath(for: project),
           let snapshot = loadProjectPersonilizationSnapshot(from: path) {
            return snapshot.role
        }

        if let projectRoot = existingProjectPath(for: project) {
            let fallbackPath = URL(fileURLWithPath: projectRoot)
                .appendingPathComponent(personilizationFileName)
                .path
            return loadProjectPersonilizationSnapshot(from: fallbackPath)?.role
        }

        return nil
    }

    public func projectRole(for project: ProsProject) -> GoodebotProjectRole {
        let cacheKey = projectBehaviorCacheKey(for: project)
        let cacheSignature = [
            currentWorkspaceBlueprintCacheSignature(),
            fileModificationSignature(at: portMapRepoPath(for: project) ?? ""),
            fileModificationSignature(at: projectPersonilizationRepoPath(for: project) ?? ""),
            detectedMotorRefreshSignature(
                motors: detectedMotorsByProject[project.relativePath] ?? [],
                status: detectedMotorStatusByProject[project.relativePath] ?? "",
                adiEndpoints: detectedADIEndpointsByProject[project.relativePath] ?? []
            ),
            "\(projects.count)"
        ].joined(separator: "|")

        if let cached = cachedProjectRoles[cacheKey],
           cachedProjectRoleSignatures[cacheKey] == cacheSignature {
            return cached
        }

        let capabilities = workspaceCapabilities(for: project)
        let resolvedRole: GoodebotProjectRole

        if let storedRole = storedProjectRole(for: project) {
            switch storedRole {
            case .leftDrive, .rightDrive, .eject, .autonPlanner, .imageSelector, .portDiagnostics:
                resolvedRole = storedRole
                cachedProjectRoles[cacheKey] = resolvedRole
                cachedProjectRoleSignatures[cacheKey] = cacheSignature
                return resolvedRole
            case .primaryRuntime:
                if capabilities.hasDrive || capabilities.hasIntake || capabilities.hasOutake || capabilities.hasEject || capabilities.hasPneumatics || projects.count == 1 {
                    resolvedRole = .primaryRuntime
                    cachedProjectRoles[cacheKey] = resolvedRole
                    cachedProjectRoleSignatures[cacheKey] = cacheSignature
                    return resolvedRole
                }
            case .utility:
                if !capabilities.hasDrive && !capabilities.hasIntake && !capabilities.hasOutake && !capabilities.hasEject && !capabilities.hasPneumatics {
                    resolvedRole = .utility
                    cachedProjectRoles[cacheKey] = resolvedRole
                    cachedProjectRoleSignatures[cacheKey] = cacheSignature
                    return resolvedRole
                }
            }
        }

        if let role = interBrainRole(for: project) {
            switch role {
            case .leftDrive:
                resolvedRole = .leftDrive
            case .rightDrive:
                resolvedRole = .rightDrive
            case .eject:
                resolvedRole = .eject
            }
            cachedProjectRoles[cacheKey] = resolvedRole
            cachedProjectRoleSignatures[cacheKey] = cacheSignature
            return resolvedRole
        }

        let key = "\(project.name) \(project.relativePath)".lowercased()
        if key.contains("auton_planner") || key.contains("auton planner") {
            resolvedRole = .autonPlanner
            cachedProjectRoles[cacheKey] = resolvedRole
            cachedProjectRoleSignatures[cacheKey] = cacheSignature
            return resolvedRole
        }
        if key.contains("image_selector") || key.contains("image selector") || key.contains("jerkbot_image_test") {
            resolvedRole = .imageSelector
            cachedProjectRoles[cacheKey] = resolvedRole
            cachedProjectRoleSignatures[cacheKey] = cacheSignature
            return resolvedRole
        }
        if key.contains("port_diagnostics") || key.contains("port diagnostics")
            || key.contains("port_health") || key.contains("port health") {
            resolvedRole = .portDiagnostics
            cachedProjectRoles[cacheKey] = resolvedRole
            cachedProjectRoleSignatures[cacheKey] = cacheSignature
            return resolvedRole
        }

        let map = effectivePortMap(for: project)
        let leftDriveCount = map.leftDriveValues.filter { $0.value > 0 }.count
        let rightDriveCount = map.rightDriveValues.filter { $0.value > 0 }.count

        if projects.count > 1 {
            if capabilities.hasDrive && !capabilities.hasIntake && !capabilities.hasOutake && !capabilities.hasEject {
                if leftDriveCount > 0 && rightDriveCount == 0 {
                    resolvedRole = .leftDrive
                    cachedProjectRoles[cacheKey] = resolvedRole
                    cachedProjectRoleSignatures[cacheKey] = cacheSignature
                    return resolvedRole
                }
                if rightDriveCount > 0 && leftDriveCount == 0 {
                    resolvedRole = .rightDrive
                    cachedProjectRoles[cacheKey] = resolvedRole
                    cachedProjectRoleSignatures[cacheKey] = cacheSignature
                    return resolvedRole
                }
            }

            if !capabilities.hasDrive && (capabilities.hasIntake || capabilities.hasOutake || capabilities.hasEject || capabilities.hasPneumatics) {
                resolvedRole = .eject
                cachedProjectRoles[cacheKey] = resolvedRole
                cachedProjectRoleSignatures[cacheKey] = cacheSignature
                return resolvedRole
            }
        }

        if capabilities.hasDrive || capabilities.hasIntake || capabilities.hasOutake || capabilities.hasEject {
            resolvedRole = .primaryRuntime
        } else {
            resolvedRole = .utility
        }

        cachedProjectRoles[cacheKey] = resolvedRole
        cachedProjectRoleSignatures[cacheKey] = cacheSignature
        return resolvedRole
    }

    private func supportedControllerPrograms(
        for project: ProsProject,
        role: GoodebotProjectRole,
        capabilities: GoodebotWorkspaceCapabilities
    ) -> [ControllerMappingProgram] {
        var programs: [ControllerMappingProgram] = []
        let detected = detectedMotors(for: project)
        let hasRuntimeMotorSurface =
            capabilities.hasDrive
            || capabilities.hasIntake
            || capabilities.hasOutake
            || capabilities.hasEject
            || capabilities.hasPneumatics
            || capabilities.hasIMU
            || detected.contains(where: { $0.role == .other })

        switch role {
        case .primaryRuntime, .leftDrive, .rightDrive, .eject:
            if hasRuntimeMotorSurface {
                programs.append(.goodebotSequence)
            }
        case .autonPlanner:
            programs.append(.autonPlanner)
        case .imageSelector, .portDiagnostics, .utility:
            break
        }

        return programs
    }

    private func supportedScreenPages(for project: ProsProject, role: GoodebotProjectRole) -> [GoodebotScreenPage] {
        switch role {
        case .primaryRuntime, .leftDrive, .rightDrive, .eject, .utility:
            return [.home]
        case .autonPlanner:
            return [.autonPlanner]
        case .imageSelector:
            return [.imageSelector]
        case .portDiagnostics:
            return [.portDiagnostics]
        }
    }

    private func projectSourceKind(for project: ProsProject) -> String {
        guard let projectRoot = existingProjectPath(for: project) else {
            switch workspaceMode {
            case .createdInWizard:
                return "goodecode-created"
            case .importedGoodecode:
                return "goodecode-imported"
            case .importedEZTemplate, .none:
                return "pros-imported"
            }
        }

        let manifestPath = URL(fileURLWithPath: projectRoot)
            .appendingPathComponent("imports")
            .appendingPathComponent("vexcode_import_manifest.json")
            .path
        if FileManager.default.fileExists(atPath: manifestPath) {
            return "vexcode-converted"
        }

        switch workspaceMode {
        case .createdInWizard:
            return "goodecode-created"
        case .importedGoodecode:
            return "goodecode-imported"
        case .importedEZTemplate, .none:
            return "pros-imported"
        }
    }

    public func projectPersonalization(for project: ProsProject?) -> GoodebotProjectPersonalization? {
        guard let project else { return nil }
        if deferLiveWorkspaceDerivation {
            if let snapshotProfile = workspacePersonilizationSnapshot.projects.first(where: { $0.relativePath == project.relativePath }) {
                return snapshotProfile
            }
            return fastProjectPersonalizationPlaceholder(for: project)
        }

        let cacheKey = projectBehaviorCacheKey(for: project)
        let cacheSignature = [
            currentWorkspaceBlueprintCacheSignature(),
            fileModificationSignature(at: portMapRepoPath(for: project) ?? ""),
            fileModificationSignature(at: projectPersonilizationRepoPath(for: project) ?? ""),
            fileModificationSignature(at: existingProjectPath(for: project) ?? ""),
            detectedMotorRefreshSignature(
                motors: detectedMotorsByProject[project.relativePath] ?? [],
                status: detectedMotorStatusByProject[project.relativePath] ?? "",
                adiEndpoints: detectedADIEndpointsByProject[project.relativePath] ?? []
            ),
            "\(projects.count)"
        ].joined(separator: "|")

        if let cached = cachedProjectPersonalizations[cacheKey],
           cachedProjectPersonalizationSignatures[cacheKey] == cacheSignature {
            return cached
        }

        let capabilities = workspaceCapabilities(for: project)
        let role = projectRole(for: project)
        let supportedPrograms = supportedControllerPrograms(for: project, role: role, capabilities: capabilities)
        let supportsAutonSlots =
            role == .primaryRuntime
            || role == .leftDrive
            || role == .rightDrive
            || role == .eject
            || role == .autonPlanner
            || capabilities.hasDrive
        let preferredAutonStorage = supportsAutonSlots && role != .imageSelector && role != .portDiagnostics

        let profile = GoodebotProjectPersonalization(
            relativePath: project.relativePath,
            displayName: project.name,
            slot: project.slot,
            role: role,
            capabilities: capabilities,
            supportedControllerPrograms: supportedPrograms,
            supportedScreenPages: supportedScreenPages(for: project, role: role),
            supportsBlueprintEditing: !projects.isEmpty,
            supportsAutonSlots: supportsAutonSlots,
            preferredAutonStorage: preferredAutonStorage,
            sourceKind: projectSourceKind(for: project)
        )

        cachedProjectPersonalizations[cacheKey] = profile
        cachedProjectPersonalizationSignatures[cacheKey] = cacheSignature
        return profile
    }

    private func currentWorkspacePersonalizationCacheSignature() -> String {
        var components: [String] = [
            repoPath,
            workspaceName,
            workspaceMode.rawValue,
            currentWorkspaceBlueprintCacheSignature(),
            sdMounted ? "sd-mounted" : "sd-defaults"
        ]

        for project in projects.sorted(by: { $0.relativePath < $1.relativePath }) {
            let key = project.relativePath
            let projectSignature = [
                project.name,
                project.relativePath,
                "\(project.slot)",
                fileModificationSignature(at: portMapRepoPath(for: project) ?? ""),
                fileModificationSignature(at: projectPersonilizationRepoPath(for: project) ?? ""),
                fileModificationSignature(at: existingProjectPath(for: project) ?? ""),
                detectedMotorRefreshSignature(
                    motors: detectedMotorsByProject[key] ?? [],
                    status: detectedMotorStatusByProject[key] ?? "",
                    adiEndpoints: detectedADIEndpointsByProject[key] ?? []
                )
            ]
            .joined(separator: "|")
            components.append(projectSignature)
        }

        return components.joined(separator: "||")
    }

    public func currentWorkspacePersonalization() -> GoodebotWorkspacePersonalization {
        if deferLiveWorkspaceDerivation {
            if !workspacePersonilizationSnapshot.projects.isEmpty {
                return normalizedWorkspacePersonalizationSections(workspacePersonilizationSnapshot)
            }
            return normalizedWorkspacePersonalizationSections(fastWorkspacePersonilizationPlaceholder())
        }

        let cacheSignature = currentWorkspacePersonalizationCacheSignature()
        if let cachedCurrentWorkspacePersonalization,
           cachedCurrentWorkspacePersonalizationSignature == cacheSignature {
            return cachedCurrentWorkspacePersonalization
        }

        let projectProfiles = projects.compactMap { projectPersonalization(for: $0) }
        let availablePrograms = Array(
            Set(projectProfiles.flatMap(\.supportedControllerPrograms))
        )
        .sorted { lhs, rhs in
            lhs.rawValue.localizedCaseInsensitiveCompare(rhs.rawValue) == .orderedAscending
        }

        let visibleSections = AppSection.flowOrder.filter { section in
            switch section {
            case .goodecode:
                return workspaceReady
                    && !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    && (workspaceMode == .createdInWizard || workspaceMode == .importedGoodecode)
            case .controllerMapping:
                return !availablePrograms.isEmpty
            case .buildUpload:
                return workspaceReady
            default:
                return true
            }
        }

        let profile = normalizedWorkspacePersonalizationSections(
            GoodebotWorkspacePersonalization(
            workspaceName: workspaceName,
            workspaceMode: workspaceMode,
            gameProfile: currentWorkspaceGameProfile(),
            updatedAtISO8601: ISO8601DateFormatter().string(from: Date()),
            visibleSections: visibleSections,
            availableControllerPrograms: availablePrograms,
            projects: projectProfiles
            )
        )

        cachedCurrentWorkspacePersonalization = profile
        cachedCurrentWorkspacePersonalizationSignature = cacheSignature
        return profile
    }

    public func visibleAppSections() -> [AppSection] {
        if !workspaceVisibleSections.isEmpty {
            return workspaceVisibleSections
        }
        return currentWorkspacePersonalization().visibleSections
    }

    public func workspacePersonilizationRepoFilePath() -> String {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return ""
        }
        return workspacePersonilizationRepoPath()
    }

    public func workspacePersonilizationSDFilePath() -> String {
        guard sdMounted else {
            return ""
        }
        return workspacePersonilizationSDPath()
    }

    public func restoreWorkspacePersonilizationFromSD() -> String {
        guard sdMounted else {
            let status = "SD card is not mounted."
            appendLog(status)
            return status
        }

        if restorePersonilizationMirrorsFromSDIfCompatible(sourceName: "manual restore") {
            let status = "Personalization restored from SD."
            appendLog(status)
            return status
        }

        let status = "SD personalization was not compatible with the current workspace."
        appendLog(status)
        return status
    }

    public func wipeMountedSDAndWriteGoodebotSettings() -> String {
        refreshSDStatus()
        guard sdMounted else {
            let status = "SD card is not mounted."
            appendLog(status)
            return status
        }

        let mountedRoot = URL(fileURLWithPath: sdPath, isDirectory: true).standardizedFileURL
        let mountedPath = mountedRoot.path
        guard mountedPath.hasPrefix("/Volumes/"), mountedPath != "/Volumes" else {
            let status = "Mounted SD path is unsafe to wipe: \(mountedPath)"
            appendLog(status)
            return status
        }

        let fm = FileManager.default
        var isDirectory: ObjCBool = false
        guard fm.fileExists(atPath: mountedPath, isDirectory: &isDirectory), isDirectory.boolValue else {
            let status = "Mounted SD path is unavailable: \(mountedPath)"
            appendLog(status)
            return status
        }

        do {
            let existingEntries = try fm.contentsOfDirectory(at: mountedRoot, includingPropertiesForKeys: nil, options: [])
            for entry in existingEntries {
                try fm.removeItem(at: entry)
            }

            let blueprintForSnapshots = workspaceBlueprintSnapshot
                ?? (workspaceMode == .createdInWizard ? currentWorkspaceBlueprint() : loadWorkspaceBlueprintDocument())
            let profile = stabilizedWorkspacePersonilization(currentWorkspacePersonalization())
            publishWorkspaceSnapshots(
                sourceName: "mounted SD export",
                blueprint: blueprintForSnapshots,
                personilization: profile
            )

            var writtenFiles: [String] = []
            let personilizationPath = workspacePersonilizationSDPath()
            try writeEncodedTextFile(profile, to: personilizationPath)
            writtenFiles.append(URL(fileURLWithPath: personilizationPath).lastPathComponent)

            let exportedPortMapPath = portMapSDPath()
            try writePortMap(portMap, to: exportedPortMapPath)
            writtenFiles.append(URL(fileURLWithPath: exportedPortMapPath).lastPathComponent)

            let exportedControllerMappingPath = controllerMappingSDPath()
            try writePlainTextFile(serializeControllerMapping(), to: exportedControllerMappingPath)
            writtenFiles.append(URL(fileURLWithPath: exportedControllerMappingPath).lastPathComponent)

            if profile.availableControllerPrograms.contains(.autonPlanner) {
                let exportedPlannerMappingPath = plannerControllerMappingSDPath()
                try writePlainTextFile(serializePlannerControllerMapping(), to: exportedPlannerMappingPath)
                writtenFiles.append(URL(fileURLWithPath: exportedPlannerMappingPath).lastPathComponent)
            }

            let status = "Mounted SD wiped and refreshed with \(writtenFiles.joined(separator: ", "))."
            appendLog(
                "Mounted SD replaced with Goodebot settings (\(existingEntries.count) item(s) removed): \(writtenFiles.joined(separator: ", "))."
            )
            return status
        } catch {
            let status = "Could not replace mounted SD contents: \(error.localizedDescription)"
            appendLog(status)
            return status
        }
    }

    public func availableControllerMappingPrograms() -> [ControllerMappingProgram] {
        currentWorkspacePersonalization().availableControllerPrograms
    }

    public func defaultWorkspaceSection() -> AppSection {
        let visible = visibleAppSections()
        if workspaceMode == .createdInWizard,
           visible.contains(.goodecode) {
            return .goodecode
        }
        if visible.contains(.portMap) {
            return .portMap
        }
        return visible.first ?? .home
    }

    public func controllerMappingProgramLabel(_ program: ControllerMappingProgram) -> String {
        let snapshotProjects = workspacePersonilizationSnapshot.projects
        switch program {
        case .goodebotSequence:
            if deferLiveWorkspaceDerivation,
               let snapshotMatch = snapshotProjects.first(where: {
                   $0.role == .primaryRuntime || $0.role == .leftDrive || $0.role == .rightDrive || $0.role == .eject
               }),
               let project = projects.first(where: { $0.relativePath == snapshotMatch.relativePath }) {
                return project.name
            }
            let primary = projects.first {
                let role = projectRole(for: $0)
                return role == .primaryRuntime || role == .leftDrive || role == .rightDrive || role == .eject
            }
            return primary?.name ?? "Primary Robot"
        case .autonPlanner:
            if deferLiveWorkspaceDerivation,
               let snapshotMatch = snapshotProjects.first(where: { $0.role == .autonPlanner }),
               let project = projects.first(where: { $0.relativePath == snapshotMatch.relativePath }) {
                return project.name
            }
            return projects.first(where: { projectRole(for: $0) == .autonPlanner })?.name ?? program.rawValue
        case .basicBonkers, .imageSelector, .portHealth:
            return program.rawValue
        }
    }

    public func controllerActionLabel(_ action: ControllerAction) -> String {
        let labels = mechanismLabelPack(for: controlsReferenceProject())
        let driveMotorCount = max(0, workspaceCapabilities(for: controlsReferenceProject()).effectiveDriveMotorCount)
        switch action {
        case .intakeIn:
            return labels.intake.map { "\($0) Forward" } ?? action.displayName
        case .intakeOut:
            return labels.intake.map { "\($0) Reverse" } ?? action.displayName
        case .outakeOut:
            return labels.outake.map { "\($0) Forward" } ?? action.displayName
        case .outakeIn:
            return labels.outake.map { "\($0) Reverse" } ?? action.displayName
        case .ejecting:
            return labels.eject.map { "\($0) Activate" } ?? action.displayName
        case .sixWheelOn, .sixWheelOff:
            return action.displayName(driveMotorCount: driveMotorCount)
        }
    }

    public func plannerControllerActionLabel(_ action: PlannerControllerAction) -> String {
        let labels = mechanismLabelPack(for: controlsReferenceProject())
        switch action {
        case .intakeIn:
            return labels.intake.map { "\($0) Forward" } ?? action.displayName
        case .intakeOut:
            return labels.intake.map { "\($0) Reverse" } ?? action.displayName
        case .outakeOut:
            return labels.outake.map { "\($0) Forward" } ?? action.displayName
        case .outakeIn:
            return labels.outake.map { "\($0) Reverse" } ?? action.displayName
        case .recordStart, .recordSave, .saveSlot, .compToggle, .clearSlot, .playSlot, .nextSlot:
            return action.displayName
        }
    }

    public func availableScreenPages(for project: ProsProject? = nil) -> [GoodebotScreenPage] {
        if let project, let profile = projectPersonalization(for: project) {
            return profile.supportedScreenPages
        }

        let pages = Array(
            Set(currentWorkspacePersonalization().projects.flatMap(\.supportedScreenPages))
        )
        .sorted { lhs, rhs in
            lhs.rawValue.localizedCaseInsensitiveCompare(rhs.rawValue) == .orderedAscending
        }

        return pages.isEmpty ? [.home] : pages
    }

    public func preferredProject(for role: GoodebotProjectRole) -> ProsProject? {
        if deferLiveWorkspaceDerivation {
            if let snapshotMatch = workspacePersonilizationSnapshot.projects.first(where: { $0.role == role }) {
                return projects.first(where: { $0.relativePath == snapshotMatch.relativePath })
            }
            return projects.first(where: { quickProjectRolePlaceholder(for: $0) == role })
        }
        return projects.first(where: { projectRole(for: $0) == role })
    }

    public func preferredAutonRepositoryTargets() -> [ProsProject] {
        let targets = projects.filter { project in
            projectPersonalization(for: project)?.preferredAutonStorage == true
        }
        if !targets.isEmpty {
            return targets
        }
        if let first = projects.first {
            return [first]
        }
        return []
    }

    public func ensureValidControllerMappingProgram() {
        let available = availableControllerMappingPrograms()
        if available.contains(controllerMappingProgram) {
            return
        }

        controllerMappingProgram = available.first ?? .goodebotSequence
    }

    private func workspaceCapabilitiesForProject(_ project: ProsProject) -> GoodebotWorkspaceCapabilities {
        let cacheKey = projectBehaviorCacheKey(for: project)
        let cacheSignature = [
            currentWorkspaceBlueprintCacheSignature(),
            fileModificationSignature(at: portMapRepoPath(for: project) ?? ""),
            detectedMotorRefreshSignature(
                motors: detectedMotorsByProject[project.relativePath] ?? [],
                status: detectedMotorStatusByProject[project.relativePath] ?? "",
                adiEndpoints: detectedADIEndpointsByProject[project.relativePath] ?? []
            )
        ].joined(separator: "|")

        if let cached = cachedWorkspaceCapabilitiesByProject[cacheKey],
           cachedWorkspaceCapabilitiesSignatures[cacheKey] == cacheSignature {
            return cached
        }

        let projectCount = max(1, projects.count)
        let map = effectivePortMap(for: project)
        let mapProfile = capabilities(from: map, projectCount: projectCount)
        var profile = GoodebotWorkspaceCapabilities(
            leftDriveCount: 0,
            rightDriveCount: 0,
            genericDriveCount: 0,
            intakeCount: 0,
            outakeCount: 0,
            sharedMotorCount: 0,
            ejectCount: 0,
            pneumaticBankCount: mapProfile.pneumaticBankCount,
            imuCount: mapProfile.imuCount,
            adiLinkCount: mapProfile.adiLinkCount,
            multiBrainProjectCount: projectCount
        )

        if let blueprint = workspaceBlueprintSnapshot
            ?? (workspaceMode == .createdInWizard ? currentWorkspaceBlueprint() : nil) {
            let scopedMap = wizardPortMap(from: blueprint)
            profile.merge(capabilities(from: scopedMap, projectCount: projectCount))
        }

        let detected = detectedMotors(for: project)
        if !detected.isEmpty {
            profile.merge(capabilities(fromDetectedMotors: detected, projectCount: projectCount))
        } else {
            profile.merge(mapProfile)
        }

        cachedWorkspaceCapabilitiesByProject[cacheKey] = profile
        cachedWorkspaceCapabilitiesSignatures[cacheKey] = cacheSignature
        return profile
    }

    private func directEffectivePortMap(for project: ProsProject) -> PortMap {
        let activeRelativePath = currentPortMapProject()?.relativePath ?? portMapProjectRelativePath
        if project.relativePath == activeRelativePath,
           portMap.hasAnyConfiguredDevice {
            var resolved = portMap
            resolved.adiLinks = resolvedADILinks(for: project, using: resolved)
            return resolved
        }

        if let path = portMapRepoPath(for: project),
           let stored = loadPortMapSnapshot(from: path) {
            var resolved = stored
            resolved.adiLinks = resolvedADILinks(for: project, using: resolved)
            return resolved
        }

        let motors = detectedMotors(for: project)
        if !motors.isEmpty {
            var inferred = inferredPortMap(
                from: motors,
                pneumaticBanks: []
            )
            inferred.adiLinks = resolvedADILinks(for: project, using: inferred)
            return inferred
        }

        var empty = emptyWizardPortMap(imuPort: 0)
        empty.adiLinks = resolvedADILinks(for: project, using: empty)
        return empty
    }

    private func directWorkspaceCapabilitiesForProject(_ project: ProsProject) -> GoodebotWorkspaceCapabilities {
        let projectCount = max(1, projects.count)
        let directMap = directEffectivePortMap(for: project)
        var profile = capabilities(from: directMap, projectCount: projectCount)

        let detected = detectedMotors(for: project)
        if !detected.isEmpty {
            profile.merge(capabilities(fromDetectedMotors: detected, projectCount: projectCount))
        }

        return profile
    }

    private func capabilities(from map: PortMap, projectCount: Int) -> GoodebotWorkspaceCapabilities {
        GoodebotWorkspaceCapabilities(
            leftDriveCount: map.leftDriveValues.filter { $0.value > 0 }.count,
            rightDriveCount: map.rightDriveValues.filter { $0.value > 0 }.count,
            genericDriveCount: 0,
            intakeCount: map.intakeLeft.value > 0 ? 1 : 0,
            outakeCount: map.intakeRight.value > 0 ? 1 : 0,
            sharedMotorCount: map.sharedMotor.value > 0 ? 1 : 0,
            ejectCount: map.eject.value > 0 ? 1 : 0,
            pneumaticBankCount: map.resolvedPneumaticBanks.count,
            imuCount: map.imu > 0 ? 1 : 0,
            adiLinkCount: map.resolvedADILinks.count,
            multiBrainProjectCount: max(1, projectCount)
        )
    }

    private func capabilities(fromDetectedMotors motors: [ProsDetectedMotor], projectCount: Int) -> GoodebotWorkspaceCapabilities {
        var left = 0
        var right = 0
        var generic = 0
        var intake = 0
        var outake = 0
        var eject = 0

        for motor in motors {
            switch motor.role {
            case .driveLeft:
                left += 1
            case .driveRight:
                right += 1
            case .drive:
                generic += 1
            case .intake:
                intake += 1
            case .outake:
                outake += 1
            case .other:
                eject += 0
            }
        }

        return GoodebotWorkspaceCapabilities(
            leftDriveCount: left,
            rightDriveCount: right,
            genericDriveCount: generic,
            intakeCount: intake,
            outakeCount: outake,
            sharedMotorCount: 0,
            ejectCount: eject,
            pneumaticBankCount: 0,
            imuCount: 0,
            adiLinkCount: 0,
            multiBrainProjectCount: max(1, projectCount)
        )
    }

    private func inferredPortMap(
        for project: ProsProject,
        importedCandidate: VEXcodeImportCandidate? = nil
    ) -> PortMap {
        if let importedCandidate {
            return inferredPortMap(
                from: importedCandidate.detectedMotors,
                pneumaticBanks: importedCandidate.detectedPneumatics.map(\.bank)
            )
        }

        if let blueprint = currentWorkspaceBlueprint(), workspaceMode == .createdInWizard {
            return wizardPortMap(from: blueprint)
        }

        let motors = detectedMotors(for: project)
        return inferredPortMap(
            from: motors,
            pneumaticBanks: []
        )
    }

    private func inferredPortMap(
        from motors: [ProsDetectedMotor],
        pneumaticBanks: [GoodebotPneumaticPort]
    ) -> PortMap {
        guard !motors.isEmpty || !pneumaticBanks.isEmpty else {
            return emptyWizardPortMap(imuPort: 0)
        }

        var inferred = emptyWizardPortMap(imuPort: 0)
        var leftDrive = motors.filter { $0.role == .driveLeft }.sorted { $0.portValue.value < $1.portValue.value }
        var rightDrive = motors.filter { $0.role == .driveRight }.sorted { $0.portValue.value < $1.portValue.value }
        let genericDrive = motors.filter { $0.role == .drive }.sorted { $0.portValue.value < $1.portValue.value }

        if leftDrive.isEmpty && rightDrive.isEmpty {
            let midpoint = max(1, (genericDrive.count + 1) / 2)
            leftDrive = Array(genericDrive.prefix(midpoint))
            rightDrive = Array(genericDrive.dropFirst(midpoint))
        } else {
            for motor in genericDrive {
                if leftDrive.count <= rightDrive.count {
                    leftDrive.append(motor)
                } else {
                    rightDrive.append(motor)
                }
            }
        }

        let intakeMotors = motors.filter { $0.role == .intake }.sorted { $0.portValue.value < $1.portValue.value }
        let outakeMotors = motors.filter { $0.role == .outake }.sorted { $0.portValue.value < $1.portValue.value }

        func apply(_ motors: [ProsDetectedMotor], to keyPaths: [WritableKeyPath<PortMap, PortValue>]) {
            for (index, keyPath) in keyPaths.enumerated() where motors.indices.contains(index) {
                let motor = motors[index]
                inferred[keyPath: keyPath] = PortValue(value: motor.portValue.value, reversed: motor.portValue.reversed)
            }
        }

        apply(leftDrive, to: [\PortMap.leftOuter1, \PortMap.leftOuter2, \PortMap.leftMiddle])
        apply(rightDrive, to: [\PortMap.rightOuter1, \PortMap.rightOuter2, \PortMap.rightMiddle])

        if let intake = intakeMotors.first {
            inferred.intakeLeft = PortValue(value: intake.portValue.value, reversed: intake.portValue.reversed)
        }
        if let outake = outakeMotors.first {
            inferred.intakeRight = PortValue(value: outake.portValue.value, reversed: outake.portValue.reversed)
        }

        inferred.pneumaticBanks = GoodebotPneumaticPort.normalized(pneumaticBanks)
        inferred.pneumatic = PortValue(value: 0, reversed: false)
        return inferred
    }

    private func refreshAutoProfiledPortMapForCurrentSelection(sourceName: String) {
        guard let project = currentPortMapProject(),
              let path = portMapRepoPath(for: project),
              !FileManager.default.fileExists(atPath: path) else {
            return
        }

        if deferLiveWorkspaceDerivation {
            DispatchQueue.main.async {
                if !self.portMap.hasAnyConfiguredDevice {
                    self.portMap = PortMap()
                }
                self.portMapStatus = "Profiling hardware from \(sourceName)…"
            }
            return
        }

        var inferred = inferredPortMap(for: project)
        inferred.adiLinks = resolvedADILinks(for: project, using: inferred)
        DispatchQueue.main.async {
            self.portMap = inferred
            self.portMapStatus = inferred.hasAnyConfiguredDevice
                ? "Auto-profiled from \(sourceName)"
                : "No saved port map for this project yet."
        }
    }

    public func detectedInterBrainLinks(for project: ProsProject?) -> [ProsInterBrainLink] {
        guard let project,
              let projectRoot = existingProjectPath(for: project) else {
            return []
        }

        let cacheKey = projectBehaviorCacheKey(for: project)
        let cacheSignature = interBrainLinkCacheSignature(for: projectRoot)
        if let cached = cachedInterBrainLinksByProject[cacheKey],
           cachedInterBrainLinkSignatures[cacheKey] == cacheSignature {
            return cached
        }

        let detected = scanDetectedInterBrainLinks(projectPath: projectRoot)
        let resolved: [ProsInterBrainLink]
        if detected.isEmpty {
            resolved = defaultInterBrainLinks(for: project)
        } else {
            resolved = detected
        }
        cachedInterBrainLinksByProject[cacheKey] = resolved
        cachedInterBrainLinkSignatures[cacheKey] = cacheSignature
        return resolved
    }

    private func interBrainLinkCacheSignature(for projectRoot: String) -> String {
        let rootURL = URL(fileURLWithPath: projectRoot)
        let signaturePaths = [
            rootURL.appendingPathComponent(prosProjectFileName).path,
            rootURL.appendingPathComponent("src").path,
            rootURL.appendingPathComponent("include").path,
            rootURL.appendingPathComponent("imports").path
        ]
        return signaturePaths
            .map(fileModificationSignature(at:))
            .joined(separator: "|")
    }

    private func scanDetectedInterBrainLinks(projectPath: String) -> [ProsInterBrainLink] {
        scanProsImportPreviewDetails(projectPath: projectPath).smartLinks
    }

    private func scanDetectedMotors(projectPath: String) -> (motors: [ProsDetectedMotor], status: String) {
        let result = scanProsImportPreviewDetails(projectPath: projectPath)
        return (result.motors, result.motorStatus)
    }

    private func motorScanStatus(
        for motors: [ProsDetectedMotor],
        sourceFileCount: Int,
        truncated: Bool
    ) -> String {
        guard sourceFileCount > 0 else {
            return "No readable source files were found for motor scan."
        }

        guard !motors.isEmpty else {
            return "No motor declarations were detected in this project."
        }

        let ports = Array(Set(motors.map(\.portValue.value))).sorted()
        let portLabel = ports.map { "P\($0)" }.joined(separator: ", ")
        if truncated {
            return "Large project scan trimmed to \(motors.count) detected motor(s) on \(portLabel)."
        }
        return "Detected \(motors.count) motors on \(portLabel)."
    }

    private func existingProjectPath(for project: ProsProject) -> String? {
        let cacheKey = projectResolutionCacheKey(for: project)
        if missingResolvedProjectPathKeys.contains(cacheKey) {
            return nil
        }
        if let cached = resolvedProjectPathCache[cacheKey],
           isProsProjectDirectory(cached) || isGoodecodeProjectDirectory(cached) {
            return cached
        }

        let primary = projectPath(project)
        if isProsProjectDirectory(primary) || isGoodecodeProjectDirectory(primary) {
            resolvedProjectPathCache[cacheKey] = primary
            missingResolvedProjectPathKeys.remove(cacheKey)
            return primary
        }

        for alternative in projectAlternativeRelativePaths(for: project) {
            let candidate = URL(fileURLWithPath: repoPath).appendingPathComponent(alternative).path
            if isProsProjectDirectory(candidate) || isGoodecodeProjectDirectory(candidate) {
                resolvedProjectPathCache[cacheKey] = candidate
                missingResolvedProjectPathKeys.remove(cacheKey)
                return candidate
            }
        }

        resolvedProjectPathCache.removeValue(forKey: cacheKey)
        missingResolvedProjectPathKeys.insert(cacheKey)
        return nil
    }

    private func cppFunctionBodyRange(named functionName: String, in source: String) -> Range<String.Index>? {
        guard let signatureRange = source.range(of: "void \(functionName)("),
              let openBrace = source[signatureRange.upperBound...].firstIndex(of: "{") else {
            return nil
        }

        var depth = 0
        var index = openBrace
        while index < source.endIndex {
            let character = source[index]
            if character == "{" {
                depth += 1
            } else if character == "}" {
                depth -= 1
                if depth == 0 {
                    return openBrace..<source.index(after: index)
                }
            }
            index = source.index(after: index)
        }

        return nil
    }

    @discardableResult
    private func ensureGoodebotFooterInWorkspaceProjects(sourceName: String) -> Int {
        var patchedCount = 0
        for project in projects {
            if ensureGoodebotFooterInProject(project) {
                patchedCount += 1
            }
        }

        if patchedCount > 0 {
            appendLog("Injected Goodebot LCD footer into \(patchedCount) project(s) during \(sourceName).")
        }

        return patchedCount
    }

    private func seedImportedGoodecodeArtifacts(sourceName: String) {
        guard workspaceMode == .importedEZTemplate,
              !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        guard var blueprint = currentWorkspaceBlueprint() else {
            appendLog("Blocks seed skipped (\(sourceName)): workspace blueprint unavailable.")
            return
        }

        if blueprint.operatorButtons.isEmpty {
            blueprint.operatorButtons = defaultImportedGoodecodeButtons()
        }

        let rootURL = URL(fileURLWithPath: repoPath)
        saveWorkspaceBlueprintDocument(blueprint, rootURL: rootURL)

        var wroteArtifacts = 0
        for project in projects {
            guard let projectRoot = existingProjectPath(for: project) else { continue }
            let projectURL = URL(fileURLWithPath: projectRoot)
            writeGeneratedScreenLayoutArtifacts(
                at: projectURL,
                projectName: project.name,
                blueprint: blueprint,
                languageLabel: "Goodecode",
                prefersMergedGoodecodeHome: true
            )
            if ensureGoodecodeRuntimeInProject(project) {
                wroteArtifacts += 1
            }
        }

        appendLog("Seeded imported Blocks for \(projects.count) project(s) during \(sourceName). Runtime hooks updated in \(wroteArtifacts) project(s).")
    }

    @discardableResult
    private func ensureGoodebotFooterInProject(_ project: ProsProject) -> Bool {
        guard let projectRoot = existingProjectPath(for: project) else {
            return false
        }

        let mainURL = URL(fileURLWithPath: projectRoot)
            .appendingPathComponent("src")
            .appendingPathComponent("main.cpp")
        guard FileManager.default.fileExists(atPath: mainURL.path),
              var source = try? String(contentsOf: mainURL, encoding: .utf8) else {
            return false
        }

        var changed = false

        if !source.contains("#include <cstdio>") {
            if let includeRange = source.range(of: #"#include "main.h""#) {
                source.insert(contentsOf: "\n#include <cstdio>", at: includeRange.upperBound)
            } else {
                source = "#include <cstdio>\n" + source
            }
            changed = true
        }

        let personalizationStatusHelper = """

static bool goodebot_sd_personilization_loaded() {
  FILE* goodebot_personilization_file = fopen("/usd/\(personilizationFileName)", "r");
  if (goodebot_personilization_file != nullptr) {
    fclose(goodebot_personilization_file);
    return true;
  }
  return false;
}

static void goodebot_render_personilization_status() {
  const char* goodebot_personilization_label = goodebot_sd_personilization_loaded() ? "SD: LOADED" : "SD: DEFAULT";
  pros::screen::set_pen(0x00FFFFFF);
  pros::screen::print(TEXT_MEDIUM_CENTER, 240, 220, "%s", goodebot_personilization_label);
}

"""

        if !source.contains("goodebot_sd_personilization_loaded()") {
            if let insertionRange = source.range(of: "void initialize(")
                ?? source.range(of: "void disabled(")
                ?? source.range(of: "void competition_initialize(")
                ?? source.range(of: "void autonomous(")
                ?? source.range(of: "void opcontrol(") {
                source.insert(contentsOf: personalizationStatusHelper, at: insertionRange.lowerBound)
            } else {
                source.append(personalizationStatusHelper)
            }
            changed = true
        }

        let escapedFooter = escapedCppString(generatedProjectFooterText)
        let footerLine = "  pros::lcd::set_text(7, \"\(escapedFooter)\");"
        let personilizationStatusLine = "  goodebot_render_personilization_status();"

        if let initializeBodyRange = cppFunctionBodyRange(named: "initialize", in: source) {
            var body = String(source[initializeBodyRange])
            if !body.contains(generatedProjectFooterText) {
                if let lcdInitRange = body.range(of: "pros::lcd::initialize();") {
                    body.insert(contentsOf: "\n\(footerLine)", at: lcdInitRange.upperBound)
                } else if let braceIndex = body.firstIndex(of: "{") {
                    body.insert(
                        contentsOf: "\n  pros::lcd::initialize();\n\(footerLine)",
                        at: body.index(after: braceIndex)
                    )
                } else {
                    return false
                }
                changed = true
            }

            if !body.contains("goodebot_render_personilization_status();") {
                if let footerRange = body.range(of: footerLine) {
                    body.insert(contentsOf: "\n\(personilizationStatusLine)", at: footerRange.upperBound)
                } else if let lcdInitRange = body.range(of: "pros::lcd::initialize();") {
                    body.insert(contentsOf: "\n\(personilizationStatusLine)", at: lcdInitRange.upperBound)
                } else if let braceIndex = body.firstIndex(of: "{") {
                    body.insert(contentsOf: "\n\(personilizationStatusLine)", at: body.index(after: braceIndex))
                }
                changed = true
            }
            source.replaceSubrange(initializeBodyRange, with: body)
        } else {
            let initializeBlock = """

void initialize() {
  pros::lcd::initialize();
\(footerLine)
\(personilizationStatusLine)
}

"""
            if let insertionRange = source.range(of: "void disabled(")
                ?? source.range(of: "void competition_initialize(")
                ?? source.range(of: "void autonomous(")
                ?? source.range(of: "void opcontrol(") {
                source.insert(contentsOf: initializeBlock, at: insertionRange.lowerBound)
            } else {
                source.append("\n\(initializeBlock)")
            }
            changed = true
        }

        guard changed else {
            return false
        }

        do {
            try source.write(to: mainURL, atomically: true, encoding: .utf8)
            return true
        } catch {
            appendLog("Failed injecting Goodebot footer into \(project.name): \(error.localizedDescription)")
            return false
        }
    }

    private func defaultImportedGoodecodeButtons() -> [GoodebotOperatorButtonBlueprint] {
        let referenceProject = controlsReferenceProject()
        let mechanismLabels = mechanismLabelPack(for: referenceProject)
        let capabilities = workspaceCapabilities(for: referenceProject)
        var specs: [(title: String, block: GoodebotScreenCodeBlock, tintHex: String)] = []

        if let intake = mechanismLabels.intake, capabilities.hasIntake {
            specs.append((
                title: intake,
                block: GoodebotScreenCodeBlock(kind: .runBlueprintAction, action: .intakeIn, value: 320),
                tintHex: "#FFCA6F"
            ))
        }

        if let outake = mechanismLabels.outake, capabilities.hasOutake {
            specs.append((
                title: outake,
                block: GoodebotScreenCodeBlock(kind: .runBlueprintAction, action: .outakeOut, value: 320),
                tintHex: "#FFA76A"
            ))
        }

        let customMechanisms = projects
            .flatMap { detectedMotors(for: $0) }
            .filter { $0.role == .other }
            .compactMap { cleanedMechanismLabel(from: $0.name) }
        for label in Array(NSOrderedSet(array: customMechanisms)).compactMap({ $0 as? String }).prefix(2) {
            specs.append((
                title: label,
                block: GoodebotScreenCodeBlock(kind: .customFunction, argument: label),
                tintHex: "#C9A0FF"
            ))
        }

        return specs.prefix(6).enumerated().map { index, spec in
            let row = index / 2
            let column = index % 2
            return GoodebotOperatorButtonBlueprint(
                title: spec.title,
                actionKind: legacyScreenActionKind(for: spec.block.kind),
                action: spec.block.action,
                value: spec.block.value,
                argument: spec.block.argument,
                positionX: min(0.82, 0.28 + (Double(column) * 0.34)),
                positionY: min(0.80, 0.22 + (Double(row) * 0.22)),
                width: 0.28,
                height: 0.16,
                tintHex: spec.tintHex,
                blocks: [spec.block]
            )
        }
    }

    @discardableResult
    private func ensureGoodecodeRuntimeInProject(_ project: ProsProject) -> Bool {
        guard let projectRoot = existingProjectPath(for: project) else {
            return false
        }

        let mainURL = URL(fileURLWithPath: projectRoot)
            .appendingPathComponent("src")
            .appendingPathComponent("main.cpp")
        guard FileManager.default.fileExists(atPath: mainURL.path),
              var source = try? String(contentsOf: mainURL, encoding: .utf8) else {
            return false
        }

        var changed = false

        if !source.contains(#"#include "goodebot_screen_layout.h""#) {
            if let includeRange = source.range(of: #"#include "main.h""#) {
                source.insert(contentsOf: "\n#include \"goodebot_screen_layout.h\"", at: includeRange.upperBound)
            } else {
                source = "#include \"goodebot_screen_layout.h\"\n" + source
            }
            changed = true
        }

        if let initializeBodyRange = cppFunctionBodyRange(named: "initialize", in: source) {
            var body = String(source[initializeBodyRange])
            var bodyChanged = false
            if body.contains("goodebot_refresh_screen_state();") && !body.contains("goodebot_initialize_runtime();") {
                body = body.replacingOccurrences(of: "goodebot_refresh_screen_state();", with: "goodebot_initialize_runtime();")
                bodyChanged = true
                changed = true
            }
            if !body.contains("goodebot_initialize_runtime();") {
                if let lcdInitRange = body.range(of: "pros::lcd::initialize();") {
                    body.insert(contentsOf: "\n  goodebot_initialize_runtime();", at: lcdInitRange.upperBound)
                } else if let braceIndex = body.firstIndex(of: "{") {
                    body.insert(contentsOf: "\n  pros::lcd::initialize();\n  goodebot_initialize_runtime();", at: body.index(after: braceIndex))
                }
                bodyChanged = true
                changed = true
            }
            if bodyChanged {
                source.replaceSubrange(initializeBodyRange, with: body)
            }
        }

        if let opcontrolBodyRange = cppFunctionBodyRange(named: "opcontrol", in: source) {
            var body = String(source[opcontrolBodyRange])
            let marker = "GOODEBOT_GOODECODE_RUNTIME"
            let legacySnippet = """

    // GOODEBOT_GOODECODE_RUNTIME
    static pros::Controller goodebot_screen_controller(pros::E_CONTROLLER_MASTER);
    static int goodebot_active_button_index = 0;
    if (GOODEBOT_SCREEN_BUTTON_COUNT > 0) {
      if (goodebot_screen_controller.get_digital_new_press(DIGITAL_RIGHT)) {
        goodebot_active_button_index = (goodebot_active_button_index + 1) % GOODEBOT_SCREEN_BUTTON_COUNT;
        pros::lcd::set_text(6, GOODEBOT_SCREEN_BUTTONS[goodebot_active_button_index].title);
      }
      if (goodebot_screen_controller.get_digital_new_press(DIGITAL_LEFT)) {
        goodebot_active_button_index = (goodebot_active_button_index - 1 + GOODEBOT_SCREEN_BUTTON_COUNT) % GOODEBOT_SCREEN_BUTTON_COUNT;
        pros::lcd::set_text(6, GOODEBOT_SCREEN_BUTTONS[goodebot_active_button_index].title);
      }
      if (goodebot_screen_controller.get_digital_new_press(DIGITAL_A)) {
        goodebot_dispatch_button(goodebot_active_button_index);
        pros::lcd::set_text(6, GOODEBOT_SCREEN_BUTTONS[goodebot_active_button_index].title);
      }
    }
"""
                let snippet = """

    // GOODEBOT_GOODECODE_RUNTIME
    static pros::Controller goodebot_screen_controller(pros::E_CONTROLLER_MASTER);
    goodebot_handle_controller_input(goodebot_screen_controller);
"""

            if body.contains(legacySnippet) {
                body = body.replacingOccurrences(of: legacySnippet, with: snippet)
                source.replaceSubrange(opcontrolBodyRange, with: body)
                changed = true
            } else if !body.contains(marker) {

                if let whileRange = body.range(of: #"while\s*\(\s*true\s*\)\s*\{"#, options: .regularExpression) {
                    body.insert(contentsOf: snippet, at: whileRange.upperBound)
                } else if let braceIndex = body.firstIndex(of: "{") {
                    body.insert(contentsOf: snippet, at: body.index(after: braceIndex))
                }
                source.replaceSubrange(opcontrolBodyRange, with: body)
                changed = true
            }
        }

        guard changed else {
            return false
        }

        do {
            try source.write(to: mainURL, atomically: true, encoding: .utf8)
            return true
        } catch {
            appendLog("Failed injecting Blocks runtime into \(project.name): \(error.localizedDescription)")
            return false
        }
    }

    private func defaultInterBrainLinks(for project: ProsProject) -> [ProsInterBrainLink] {
        guard let role = interBrainRole(for: project) else {
            return []
        }

        switch role {
        case .leftDrive:
            return [
                ProsInterBrainLink(port: 20, label: "GB_RIGHT_DRIVE", direction: .tx, sourcePath: "generated"),
                ProsInterBrainLink(port: 21, label: "GB_EJECT", direction: .tx, sourcePath: "generated")
            ]
        case .rightDrive:
            return [
                ProsInterBrainLink(port: 20, label: "GB_RIGHT_DRIVE", direction: .rx, sourcePath: "generated")
            ]
        case .eject:
            return [
                ProsInterBrainLink(port: 21, label: "GB_EJECT", direction: .rx, sourcePath: "generated")
            ]
        }
    }

    private func collectInterBrainIntegerConstants(in source: String, into constants: inout [String: Int]) {
        let pattern = #"constexpr\s+(?:std::u?int\d+_t|std::size_t|int|unsigned\s+int|auto)\s+([A-Za-z_]\w*)\s*=\s*(\d+)\s*;"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
        let nsSource = source as NSString
        let range = NSRange(location: 0, length: nsSource.length)
        for match in regex.matches(in: source, range: range) where match.numberOfRanges >= 3 {
            let name = nsSource.substring(with: match.range(at: 1))
            let valueText = nsSource.substring(with: match.range(at: 2))
            if let value = Int(valueText) {
                constants[name] = value
            }
        }
    }

    private func collectInterBrainStringConstants(in source: String, into constants: inout [String: String]) {
        let pattern = #"constexpr\s+(?:char|const\s+char)\s+([A-Za-z_]\w*)(?:\[\])?\s*=\s*"([^"]+)""#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
        let nsSource = source as NSString
        let range = NSRange(location: 0, length: nsSource.length)
        for match in regex.matches(in: source, range: range) where match.numberOfRanges >= 3 {
            let name = nsSource.substring(with: match.range(at: 1))
            let value = nsSource.substring(with: match.range(at: 2))
            constants[name] = value
        }
    }

    private func detectInterBrainLinks(
        in source: String,
        relativePath: String,
        integerConstants: [String: Int],
        stringConstants: [String: String]
    ) -> [ProsInterBrainLink] {
        guard sourceMayContainInterBrainLinks(source) else {
            return []
        }

        let pattern = #"pros::Link\s+\w+\s*\(\s*([^,]+)\s*,\s*([^,]+)\s*,\s*pros::(E_LINK_TX|E_LINK_RX)\s*\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let nsSource = source as NSString
        let range = NSRange(location: 0, length: nsSource.length)

        var links: [ProsInterBrainLink] = []
        for match in regex.matches(in: source, range: range) where match.numberOfRanges >= 4 {
            let portArgument = nsSource.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            let labelArgument = nsSource.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
            let directionArgument = nsSource.substring(with: match.range(at: 3))

            let port: Int?
            if let literalPort = Int(portArgument) {
                port = literalPort
            } else {
                port = integerConstants[portArgument]
            }

            guard let port, (1...21).contains(port) else { continue }

            let resolvedLabel: String
            if labelArgument.hasPrefix("\""), labelArgument.hasSuffix("\"") {
                resolvedLabel = String(labelArgument.dropFirst().dropLast())
            } else if let constantLabel = stringConstants[labelArgument] {
                resolvedLabel = constantLabel
            } else {
                resolvedLabel = labelArgument
            }

            let direction: ProsInterBrainLink.Direction = directionArgument.contains("TX") ? .tx : .rx
            links.append(
                ProsInterBrainLink(
                    port: port,
                    label: resolvedLabel,
                    direction: direction,
                    sourcePath: relativePath
                )
            )
        }

        return links
    }

    private func detectADIEndpoints(in source: String, relativePath: String) -> [DetectedADIEndpoint] {
        guard sourceMayContainADIEndpoints(source) else {
            return []
        }

        let ns = source as NSString
        let range = NSRange(location: 0, length: ns.length)
        var endpoints: [DetectedADIEndpoint] = []

        prosADIDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges >= 4 else { return }
            let typeName = ns.substring(with: match.range(at: 1))
            let name = ns.substring(with: match.range(at: 2))
            let arguments = ns.substring(with: match.range(at: 3))
            guard let port = parseADIPortExpression(arguments) else { return }
            endpoints.append(
                DetectedADIEndpoint(
                    name: name,
                    port: port,
                    mode: detectedADIEndpointMode(for: typeName),
                    sourcePath: relativePath,
                    line: lineNumber(utf16Location: match.range.location, in: source)
                )
            )
        }

        return endpoints
    }

    private func parseADIPortExpression(_ expression: String) -> GoodebotADIPort? {
        let trimmed = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if let quotedRange = trimmed.range(
            of: #"['"]([A-Ha-h])['"]"#,
            options: .regularExpression
        ) {
            let token = String(trimmed[quotedRange])
                .replacingOccurrences(of: #"[^A-Ha-h]"#, with: "", options: .regularExpression)
            return GoodebotADIPort.from(string: token)
        }

        if let enumRange = trimmed.range(
            of: #"(?i)(?:pros::)?E_ADI_PORT_([A-H])\b"#,
            options: .regularExpression
        ) {
            let token = String(trimmed[enumRange])
                .replacingOccurrences(of: #"(?i)[^A-H]"#, with: "", options: .regularExpression)
            return GoodebotADIPort.from(string: String(token.suffix(1)))
        }

        return nil
    }

    private func detectedADIEndpointMode(for typeName: String) -> DetectedADIEndpointMode {
        let lower = typeName.lowercased()
        if lower.contains("digitalout") || lower.contains("analogout") {
            return .output
        }
        if lower.contains("digitalin")
            || lower.contains("analogin")
            || lower.contains("button")
            || lower.contains("limit")
            || lower.contains("line")
            || lower.contains("potentiometer")
            || lower.contains("encoder")
            || lower.contains("ultrasonic")
            || lower.contains("gyro") {
            return .input
        }
        return .unknown
    }

    private func normalizedADIEndpointMatchKey(_ rawName: String) -> String {
        let separated = rawName
            .replacingOccurrences(
                of: #"([a-z0-9])([A-Z])"#,
                with: "$1 $2",
                options: .regularExpression
            )
            .replacingOccurrences(of: #"[.\[\]\(\)_\-]+"#, with: " ", options: .regularExpression)
            .lowercased()

        let ignoredTokens = Set([
            "adi", "port", "ports", "digital", "analog", "signal", "sig",
            "input", "output", "in", "out", "tx", "rx", "channel", "line",
            "value", "state", "sensor", "switch", "button"
        ])

        let tokens = separated
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }
            .filter { token in
                !ignoredTokens.contains(token)
                    && token.range(of: #"^\d+$"#, options: .regularExpression) == nil
            }

        if !tokens.isEmpty {
            return tokens.joined(separator: " ")
        }

        return separated.replacingOccurrences(of: #"[^a-z0-9]+"#, with: "", options: .regularExpression)
    }

    private func detectedADIEndpointLookup(for project: ProsProject?) -> [DetectedADIEndpoint] {
        guard let project else { return [] }
        let key = project.relativePath
        if let cached = detectedADIEndpointsByProject[key] {
            return cached
        }
        guard let projectRoot = existingProjectPath(for: project) else {
            return []
        }
        let scanned = scanDetectedADIEndpoints(projectPath: projectRoot)
        detectedADIEndpointsByProject[key] = scanned
        return scanned
    }

    private func inferredADILinks(for project: ProsProject) -> [GoodebotADILink] {
        inferredADILinks(
            forProjectRelativePath: project.relativePath,
            endpointsByProject: Dictionary(
                uniqueKeysWithValues: projects.map { candidate in
                    (candidate.relativePath, detectedADIEndpointLookup(for: candidate))
                }
            )
        )
    }

    private func inferredADILinks(
        forProjectRelativePath projectRelativePath: String,
        endpointsByProject: [String: [DetectedADIEndpoint]]
    ) -> [GoodebotADILink] {
        let localEndpoints = endpointsByProject[projectRelativePath] ?? []
        guard !localEndpoints.isEmpty else {
            return []
        }

        let otherProjectEndpoints = endpointsByProject
            .filter { $0.key != projectRelativePath }
            .sorted { lhs, rhs in
                lhs.key.localizedCaseInsensitiveCompare(rhs.key) == .orderedAscending
            }

        var inferred: [GoodebotADILink] = []
        for endpoint in localEndpoints {
            let localKey = normalizedADIEndpointMatchKey(endpoint.name)
            var bestMatch: (project: String, endpoint: DetectedADIEndpoint, score: Int)?

            for (otherProjectRelativePath, endpoints) in otherProjectEndpoints {
                for candidate in endpoints {
                    var score = 0
                    let candidateKey = normalizedADIEndpointMatchKey(candidate.name)

                    if !localKey.isEmpty && localKey == candidateKey {
                        score += 20
                    } else if endpoint.port == candidate.port {
                        score += 6
                    } else {
                        continue
                    }

                    switch (endpoint.mode, candidate.mode) {
                    case (.output, .input), (.input, .output):
                        score += 8
                    case (.unknown, _), (_, .unknown):
                        score += 2
                    default:
                        score -= 4
                    }

                    if endpoint.port == candidate.port {
                        score += 2
                    }
                    if candidate.sourcePath.hasPrefix("src/") {
                        score += 1
                    }

                    if score >= 10, (bestMatch == nil || score > bestMatch!.score) {
                        bestMatch = (otherProjectRelativePath, candidate, score)
                    }
                }
            }

            if let bestMatch {
                inferred.append(
                    GoodebotADILink(
                        sourcePort: endpoint.port,
                        targetProjectRelativePath: bestMatch.project,
                        targetPort: bestMatch.endpoint.port
                    )
                )
            }
        }

        return GoodebotADILink.normalized(inferred)
    }

    private func resolvedADILinks(for project: ProsProject, using map: PortMap) -> [GoodebotADILink] {
        let explicit = map.resolvedADILinks
        if !explicit.isEmpty {
            return explicit
        }
        return inferredADILinks(for: project)
    }

    private func dedupeDetectedMotorsByPhysicalPort(_ motors: [ProsDetectedMotor]) -> [ProsDetectedMotor] {
        var bestByPort: [Int: ProsDetectedMotor] = [:]

        for motor in motors {
            let key = motor.portValue.value
            guard (1...21).contains(key) else { continue }

            if let existing = bestByPort[key] {
                if shouldPreferDetectedMotor(motor, over: existing) {
                    bestByPort[key] = motor
                }
            } else {
                bestByPort[key] = motor
            }
        }

        return bestByPort.values.sorted { lhs, rhs in
            if lhs.portValue.value != rhs.portValue.value {
                return lhs.portValue.value < rhs.portValue.value
            }
            if lhs.role.rawValue != rhs.role.rawValue {
                return lhs.role.rawValue < rhs.role.rawValue
            }
            if lhs.sourcePath != rhs.sourcePath {
                return lhs.sourcePath.localizedCaseInsensitiveCompare(rhs.sourcePath) == .orderedAscending
            }
            return lhs.line < rhs.line
        }
    }

    private func detectedMotorSpecificityScore(_ motor: ProsDetectedMotor) -> Int {
        var score = 0

        switch motor.role {
        case .driveLeft, .driveRight:
            score += 6
        case .drive:
            score += 5
        case .intake, .outake:
            score += 4
        case .other:
            score += 1
        }

        if motor.sourcePath.hasPrefix("src/") {
            score += 3
        } else if motor.sourcePath.hasPrefix("include/") {
            score += 2
        }

        let lowerName = motor.name.lowercased()
        if lowerName.contains("left") || lowerName.contains("right") {
            score += 2
        }
        if lowerName.contains("drive") || lowerName.contains("intake") || lowerName.contains("outtake") || lowerName.contains("outake") {
            score += 1
        }

        if lowerName.contains("smart") || lowerName.contains("group") {
            score += 1
        }

        if isGenericDetectedMotorName(lowerName) {
            score -= 3
        } else {
            score += 1
        }

        if !lowerName.contains("[") {
            score += 1
        }

        return score
    }

    private func shouldPreferDetectedMotor(_ candidate: ProsDetectedMotor, over existing: ProsDetectedMotor) -> Bool {
        let candidateScore = detectedMotorSpecificityScore(candidate)
        let existingScore = detectedMotorSpecificityScore(existing)
        if candidateScore != existingScore {
            return candidateScore > existingScore
        }
        if candidate.sourcePath != existing.sourcePath {
            return candidate.sourcePath.localizedCaseInsensitiveCompare(existing.sourcePath) == .orderedDescending
        }
        if candidate.line != existing.line {
            return candidate.line > existing.line
        }
        if candidate.name.count != existing.name.count {
            return candidate.name.count > existing.name.count
        }
        return candidate.name.localizedCaseInsensitiveCompare(existing.name) == .orderedDescending
    }

    private func isGenericDetectedMotorName(_ lowerName: String) -> Bool {
        lowerName.range(of: #"^(?:left_|right_)?motor(?:_[0-9a-z]+)?$"#, options: .regularExpression) != nil
    }

    private func preferredMechanismLabel(from motors: [ProsDetectedMotor], defaultLabel: String) -> String? {
        let labels = motors.compactMap { cleanedMechanismLabel(from: $0.name) }
        guard !labels.isEmpty else {
            return nil
        }

        let counts = labels.reduce(into: [String: Int]()) { partial, label in
            partial[label, default: 0] += 1
        }

        return counts.sorted { lhs, rhs in
            if lhs.value != rhs.value {
                return lhs.value > rhs.value
            }
            if lhs.key.count != rhs.key.count {
                return lhs.key.count > rhs.key.count
            }
            return lhs.key.localizedCaseInsensitiveCompare(rhs.key) == .orderedAscending
        }
        .first?.key ?? defaultLabel
    }

    private func cleanedMechanismLabel(from rawName: String) -> String? {
        let separated = rawName
            .replacingOccurrences(
                of: #"([a-z0-9])([A-Z])"#,
                with: "$1 $2",
                options: .regularExpression
            )
            .replacingOccurrences(of: #"[.\[\]\(\)_\-]+"#, with: " ", options: .regularExpression)

        let ignoredTokens = Set([
            "left", "right", "front", "rear", "back", "upper", "lower",
            "inner", "outer", "middle", "mid", "top", "bottom",
            "smart", "group", "motor", "motors", "a", "b", "c", "d"
        ])

        let tokens = separated
            .split(separator: " ")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
            .filter { token in
                !ignoredTokens.contains(token) && token.range(of: #"^\d+$"#, options: .regularExpression) == nil
            }

        guard !tokens.isEmpty else {
            return nil
        }

        return tokens.map { token in
            switch token {
            case "outtake":
                return "Outtake"
            case "outake":
                return "Outake"
            default:
                return token.capitalized
            }
        }
        .joined(separator: " ")
    }

    private func recursivelyEnumeratedFiles(
        in rootURL: URL,
        skippingDirectories skippedDirectoryNames: Set<String>
    ) -> [URL] {
        let fm = FileManager.default
        var pendingDirectories = [rootURL]
        var discoveredFiles: [URL] = []

        while let directoryURL = pendingDirectories.popLast() {
            guard let entryNames = try? fm.contentsOfDirectory(atPath: directoryURL.path) else {
                continue
            }

            for entryName in entryNames {
                let entry = directoryURL.appendingPathComponent(entryName)
                var isDirectoryFlag = ObjCBool(false)
                guard fm.fileExists(atPath: entry.path, isDirectory: &isDirectoryFlag) else {
                    continue
                }

                if isDirectoryFlag.boolValue {
                    if shouldSkipScanDirectory(entry.lastPathComponent.lowercased(), skippedDirectoryNames: skippedDirectoryNames) {
                        continue
                    }
                    pendingDirectories.append(entry)
                    continue
                }

                discoveredFiles.append(entry)
            }
        }

        return discoveredFiles
    }

    private func motorScanFiles(in projectPath: String) -> [(absolutePath: String, relativePath: String)] {
        let fm = FileManager.default
        let rootURL = URL(fileURLWithPath: projectPath)
        let isGoodecodeRoot = isGoodecodeProjectDirectory(projectPath)
        let preferredRoots = ["src", "include", "imports"]
            .map { rootURL.appendingPathComponent($0, isDirectory: true) }
            .filter { isDirectory($0.path) }

        var files: [(absolutePath: String, relativePath: String)] = []
        var seen = Set<String>()

        func appendFile(_ fileURL: URL) {
            let lowerName = fileURL.lastPathComponent.lowercased()
            if motorScanIgnoredFileSuffixes.contains(where: { lowerName.hasSuffix($0) }) {
                return
            }
            let ext = fileURL.pathExtension.lowercased()
            guard motorScanFileExtensions.contains(ext) else {
                return
            }
            let absolutePath = fileURL.path
            var relativePath = absolutePath
            if relativePath.hasPrefix(projectPath + "/") {
                relativePath = String(relativePath.dropFirst(projectPath.count + 1))
            } else {
                relativePath = fileURL.lastPathComponent
            }
            if isGoodecodeRoot && relativePath.hasPrefix("imports/original/") {
                return
            }
            guard seen.insert(relativePath).inserted else {
                return
            }
            files.append((absolutePath: absolutePath, relativePath: relativePath))
        }

        if preferredRoots.isEmpty {
            recursivelyEnumeratedFiles(in: rootURL, skippingDirectories: motorScanSkippedDirectoryNames).forEach(appendFile)
        } else {
            if let rootEntryNames = try? fm.contentsOfDirectory(atPath: rootURL.path) {
                for entryName in rootEntryNames {
                    let entry = rootURL.appendingPathComponent(entryName)
                    var isDirectoryFlag = ObjCBool(false)
                    guard fm.fileExists(atPath: entry.path, isDirectory: &isDirectoryFlag) else {
                        continue
                    }
                    if !isDirectoryFlag.boolValue {
                        appendFile(entry)
                    }
                }
            }
            for scanRootURL in preferredRoots {
                recursivelyEnumeratedFiles(in: scanRootURL, skippingDirectories: motorScanSkippedDirectoryNames)
                    .forEach(appendFile)
            }
        }

        return files.sorted { lhs, rhs in
            lhs.relativePath.localizedCaseInsensitiveCompare(rhs.relativePath) == .orderedAscending
        }
    }

    private func shouldSkipScanDirectory(
        _ lowerName: String,
        skippedDirectoryNames: Set<String>
    ) -> Bool {
        if skippedDirectoryNames.contains(lowerName) {
            return true
        }
        if lowerName.hasSuffix(" 2") {
            let baseName = String(lowerName.dropLast(2))
            return skippedDirectoryNames.contains(baseName)
        }
        return false
    }

    private func detectMotors(in source: String, relativePath: String) -> [ProsDetectedMotor] {
        guard sourceMayContainMotorDeclarations(source) else {
            return []
        }

        let ns = source as NSString
        let range = NSRange(location: 0, length: ns.length)
        var output: [ProsDetectedMotor] = []
        var vexNamedMotors: [String: ProsDetectedMotor] = [:]

        prosMotorDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let name = ns.substring(with: match.range(at: 1))
            let portExpr = ns.substring(with: match.range(at: 2))
            guard let port = parsePortExpression(portExpr) else { return }
            let role = inferDetectedMotorRole(for: name)
            let line = lineNumber(utf16Location: match.range.location, in: source)
            output.append(
                ProsDetectedMotor(
                    name: name,
                    portValue: port,
                    role: role,
                    sourcePath: relativePath,
                    line: line
                )
            )
        }

        prosMotorGroupDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let groupName = ns.substring(with: match.range(at: 1))
            let listExpr = ns.substring(with: match.range(at: 2))
            let ports = parsePortList(listExpr)
            let baseRole = inferDetectedMotorRole(for: groupName)
            let line = lineNumber(utf16Location: match.range.location, in: source)
            for (index, port) in ports.enumerated() {
                output.append(
                    ProsDetectedMotor(
                        name: "\(groupName)[\(index + 1)]",
                        portValue: port,
                        role: baseRole,
                        sourcePath: relativePath,
                        line: line
                    )
                )
            }
        }

        ezDriveDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 3 else { return }
            let driveName = ns.substring(with: match.range(at: 1))
            let leftExpr = ns.substring(with: match.range(at: 2))
            let rightExpr = ns.substring(with: match.range(at: 3))
            let leftPorts = parsePortList(leftExpr)
            let rightPorts = parsePortList(rightExpr)
            let line = lineNumber(utf16Location: match.range.location, in: source)

            for (index, port) in leftPorts.enumerated() {
                output.append(
                    ProsDetectedMotor(
                        name: "\(driveName).left\(index + 1)",
                        portValue: port,
                        role: .driveLeft,
                        sourcePath: relativePath,
                        line: line
                    )
                )
            }
            for (index, port) in rightPorts.enumerated() {
                output.append(
                    ProsDetectedMotor(
                        name: "\(driveName).right\(index + 1)",
                        portValue: port,
                        role: .driveRight,
                        sourcePath: relativePath,
                        line: line
                    )
                )
            }
        }

        vexcodeMotorDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let name = ns.substring(with: match.range(at: 1))
            let arguments = ns.substring(with: match.range(at: 2))
            guard let parsed = parseVEXcodeMotorArguments(arguments, language: .cpp) else { return }
            let role = inferDetectedMotorRole(for: name)
            let line = lineNumber(utf16Location: match.range.location, in: source)
            output.append(
                ProsDetectedMotor(
                    name: name,
                    portValue: parsed,
                    role: role,
                    sourcePath: relativePath,
                    line: line
                )
            )
            if let latest = output.last {
                vexNamedMotors[name] = latest
            }
        }

        vexcodePythonMotorDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let name = ns.substring(with: match.range(at: 1))
            let arguments = ns.substring(with: match.range(at: 2))
            guard let parsed = parseVEXcodeMotorArguments(arguments, language: .python) else { return }
            let role = inferDetectedMotorRole(for: name)
            let line = lineNumber(utf16Location: match.range.location, in: source)
            output.append(
                ProsDetectedMotor(
                    name: name,
                    portValue: parsed,
                    role: role,
                    sourcePath: relativePath,
                    line: line
                )
            )
            if let latest = output.last {
                vexNamedMotors[name] = latest
            }
        }

        goodecodeMotorStartRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 1 else { return }
            let variableName = ns.substring(with: match.range(at: 1))
            let openParenLocation = max(match.range.location, match.range.location + match.range.length - 1)
            guard let contents = balancedParentheticalContents(in: source, openParenUTF16Location: openParenLocation),
                  let parsed = parseGoodecodeMotorArguments(contents) else {
                return
            }

            let displayName = parsed.displayName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let detectedName = (displayName?.isEmpty == false) ? displayName! : variableName
            let roleHint = [variableName, displayName]
                .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .joined(separator: " ")
            let role = inferDetectedMotorRole(for: roleHint.isEmpty ? detectedName : roleHint)
            let line = lineNumber(utf16Location: match.range.location, in: source)

            output.append(
                ProsDetectedMotor(
                    name: detectedName,
                    portValue: parsed.port,
                    role: role,
                    sourcePath: relativePath,
                    line: line
                )
            )
        }

        vexcodeMotorGroupStartRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 1 else { return }
            let groupName = ns.substring(with: match.range(at: 1))
            let openParenLocation = max(match.range.location, match.range.location + match.range.length - 1)
            guard let contents = balancedParentheticalContents(in: source, openParenUTF16Location: openParenLocation) else {
                return
            }

            output.append(
                contentsOf: parseVEXcodeMotorGroupEntries(
                    groupArguments: contents,
                    groupName: groupName,
                    namedMotors: vexNamedMotors,
                    sourcePath: relativePath,
                    line: lineNumber(utf16Location: match.range.location, in: source)
                )
            )
        }

        goodecodeMotorGroupStartRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 1 else { return }
            let variableName = ns.substring(with: match.range(at: 1))
            let openParenLocation = max(match.range.location, match.range.location + match.range.length - 1)
            guard let contents = balancedParentheticalContents(in: source, openParenUTF16Location: openParenLocation),
                  let parsed = parseGoodecodeMotorGroupArguments(contents) else {
                return
            }

            let displayName = parsed.displayName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let baseName = (displayName?.isEmpty == false) ? displayName! : variableName
            let roleHint = [variableName, displayName]
                .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
                .joined(separator: " ")
            let baseRole = inferDetectedMotorRole(for: roleHint.isEmpty ? baseName : roleHint)
            let line = lineNumber(utf16Location: match.range.location, in: source)

            for (index, port) in parsed.ports.enumerated() {
                output.append(
                    ProsDetectedMotor(
                        name: groupedDetectedMotorName(baseName: baseName, index: index, total: parsed.ports.count),
                        portValue: port,
                        role: baseRole,
                        sourcePath: relativePath,
                        line: line
                    )
                )
            }
        }

        goodecodeInlineMotorStartRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match else { return }
            let openParenLocation = max(match.range.location, match.range.location + match.range.length - 1)
            guard let contents = balancedParentheticalContents(in: source, openParenUTF16Location: openParenLocation),
                  let parsed = parseGoodecodeMotorArguments(contents) else {
                return
            }

            let displayName = parsed.displayName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let detectedName = (displayName?.isEmpty == false) ? displayName! : "Motor P\(parsed.port.value)"
            let role = inferDetectedMotorRole(for: detectedName)
            let line = lineNumber(utf16Location: match.range.location, in: source)

            output.append(
                ProsDetectedMotor(
                    name: detectedName,
                    portValue: parsed.port,
                    role: role,
                    sourcePath: relativePath,
                    line: line
                )
            )
        }

        goodecodeInlineMotorGroupStartRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match else { return }
            let openParenLocation = max(match.range.location, match.range.location + match.range.length - 1)
            guard let contents = balancedParentheticalContents(in: source, openParenUTF16Location: openParenLocation),
                  let parsed = parseGoodecodeMotorGroupArguments(contents) else {
                return
            }

            let displayName = parsed.displayName?.trimmingCharacters(in: .whitespacesAndNewlines)
            let baseName = (displayName?.isEmpty == false) ? displayName! : "Motor Group"
            let baseRole = inferDetectedMotorRole(for: baseName)
            let line = lineNumber(utf16Location: match.range.location, in: source)

            for (index, port) in parsed.ports.enumerated() {
                output.append(
                    ProsDetectedMotor(
                        name: groupedDetectedMotorName(baseName: baseName, index: index, total: parsed.ports.count),
                        portValue: port,
                        role: baseRole,
                        sourcePath: relativePath,
                        line: line
                    )
                )
            }
        }

        return deduplicatedDetectedMotors(output)
    }

    private func detectPneumatics(in source: String, relativePath: String) -> [ProsDetectedPneumatic] {
        guard sourceMayContainPneumatics(source) else {
            return []
        }

        let ns = source as NSString
        let range = NSRange(location: 0, length: ns.length)
        var output: [ProsDetectedPneumatic] = []

        vexcodePneumaticDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let name = ns.substring(with: match.range(at: 1))
            let arguments = ns.substring(with: match.range(at: 2))
            guard let bank = parseVEXcodePneumaticBank(arguments) else { return }
            output.append(
                ProsDetectedPneumatic(
                    name: name,
                    bank: bank,
                    sourcePath: relativePath,
                    line: lineNumber(utf16Location: match.range.location, in: source)
                )
            )
        }

        vexcodePythonPneumaticDeclarationRegex.enumerateMatches(in: source, options: [], range: range) { match, _, _ in
            guard let match, match.numberOfRanges > 2 else { return }
            let name = ns.substring(with: match.range(at: 1))
            let arguments = ns.substring(with: match.range(at: 2))
            guard let bank = parseVEXcodePneumaticBank(arguments) else { return }
            output.append(
                ProsDetectedPneumatic(
                    name: name,
                    bank: bank,
                    sourcePath: relativePath,
                    line: lineNumber(utf16Location: match.range.location, in: source)
                )
            )
        }

        return deduplicatedDetectedPneumatics(output)
    }

    private func sourceMayContainMotorDeclarations(_ source: String) -> Bool {
        source.contains("Motor")
            || source.contains("motor")
            || source.contains("MotorGroup")
            || source.contains("motor_group")
            || source.contains("ez::Drive")
    }

    private func sourceMayContainPneumatics(_ source: String) -> Bool {
        source.contains("DigitalOut")
            || source.contains("digital_out")
            || source.contains("pneumatic")
            || source.contains("solenoid")
    }

    private func sourceMayContainADIEndpoints(_ source: String) -> Bool {
        source.contains("ADI")
            || source.contains("adi::")
            || source.contains("DigitalOut")
            || source.contains("DigitalIn")
            || source.contains("Analog")
            || source.contains("LineSensor")
            || source.contains("LimitSwitch")
            || source.contains("Ultrasonic")
            || source.contains("Gyro")
    }

    private func sourceMayContainInterBrainLinks(_ source: String) -> Bool {
        source.contains("pros::Link")
            || source.contains("Link(")
            || source.contains("link(")
    }

    private enum VEXcodeLanguage {
        case cpp
        case python
    }

    private func parseVEXcodeMotorArguments(
        _ arguments: String,
        language: VEXcodeLanguage
    ) -> PortValue? {
        let tokens = splitTopLevelArguments(arguments)
            .filter { !$0.isEmpty }
        guard let portToken = tokens.first,
              var port = parseVEXcodePortExpression(portToken) else {
            return nil
        }

        _ = language
        if tokens.contains(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "true" }) {
            port.reversed = true
        }
        return port
    }

    private func goodecodeKeywordValue(named key: String, in tokens: [String]) -> String? {
        for token in tokens {
            let parts = token.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { continue }
            let candidate = String(parts[0]).trimmingCharacters(in: .whitespacesAndNewlines)
            if candidate.caseInsensitiveCompare(key) == .orderedSame {
                let value = String(parts[1]).trimmingCharacters(in: .whitespacesAndNewlines)
                return value.isEmpty ? nil : value
            }
        }
        return nil
    }

    private func parseGoodecodeBool(_ token: String) -> Bool? {
        switch token.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "true":
            return true
        case "false":
            return false
        default:
            return nil
        }
    }

    private func parseGoodecodeStringLiteral(_ token: String) -> String? {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return nil }
        guard let first = trimmed.first,
              let last = trimmed.last,
              first == last,
              first == "\"" || first == "'" else {
            return nil
        }

        let inner = trimmed.dropFirst().dropLast().trimmingCharacters(in: .whitespacesAndNewlines)
        return inner.isEmpty ? nil : inner
    }

    private func parseGoodecodeMotorArguments(_ arguments: String) -> (port: PortValue, displayName: String?)? {
        let tokens = splitTopLevelArguments(arguments)
            .filter { !$0.isEmpty }
        let portToken = goodecodeKeywordValue(named: "port", in: tokens) ?? tokens.first
        guard let portToken,
              var port = parsePortExpression(portToken) ?? parseVEXcodePortExpression(portToken) else {
            return nil
        }

        let reversedToken = goodecodeKeywordValue(named: "reversed", in: tokens)
            ?? (tokens.count > 1 ? tokens[1] : nil)
        if let reversedToken, let reversed = parseGoodecodeBool(reversedToken) {
            port.reversed = reversed
        }

        let displayName = goodecodeKeywordValue(named: "name", in: tokens).flatMap(parseGoodecodeStringLiteral)
        return (port, displayName)
    }

    private func parseGoodecodeMotorGroupArguments(_ arguments: String) -> (ports: [PortValue], displayName: String?)? {
        let tokens = splitTopLevelArguments(arguments)
            .filter { !$0.isEmpty }
        let listToken = goodecodeKeywordValue(named: "ports", in: tokens) ?? tokens.first
        guard let listToken else { return nil }

        var ports = parsePortList(listToken)
        guard !ports.isEmpty else { return nil }

        if let reversedToken = goodecodeKeywordValue(named: "reversed", in: tokens),
           let reversed = parseGoodecodeBool(reversedToken) {
            ports = ports.map { port in
                var updated = port
                updated.reversed = reversed
                return updated
            }
        }

        let displayName = goodecodeKeywordValue(named: "name", in: tokens).flatMap(parseGoodecodeStringLiteral)
        return (ports, displayName)
    }

    private func splitTopLevelArguments(_ arguments: String) -> [String] {
        var parts: [String] = []
        var current = ""
        var parenDepth = 0
        var bracketDepth = 0
        var braceDepth = 0
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaped = false

        for character in arguments {
            if escaped {
                current.append(character)
                escaped = false
                continue
            }

            if character == "\\" {
                current.append(character)
                escaped = true
                continue
            }

            if character == "'" && !inDoubleQuote {
                inSingleQuote.toggle()
                current.append(character)
                continue
            }

            if character == "\"" && !inSingleQuote {
                inDoubleQuote.toggle()
                current.append(character)
                continue
            }

            if !inSingleQuote && !inDoubleQuote {
                switch character {
                case "(":
                    parenDepth += 1
                case ")":
                    parenDepth = max(0, parenDepth - 1)
                case "[":
                    bracketDepth += 1
                case "]":
                    bracketDepth = max(0, bracketDepth - 1)
                case "{":
                    braceDepth += 1
                case "}":
                    braceDepth = max(0, braceDepth - 1)
                case "," where parenDepth == 0 && bracketDepth == 0 && braceDepth == 0:
                    let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        parts.append(trimmed)
                    }
                    current.removeAll(keepingCapacity: true)
                    continue
                default:
                    break
                }
            }

            current.append(character)
        }

        let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            parts.append(trimmed)
        }
        return parts
    }

    private func balancedParentheticalContents(in source: String, openParenUTF16Location: Int) -> String? {
        let ns = source as NSString
        guard openParenUTF16Location >= 0,
              openParenUTF16Location < ns.length,
              ns.character(at: openParenUTF16Location) == unichar(40) else {
            return nil
        }

        var depth = 0
        var index = openParenUTF16Location
        let contentStart = openParenUTF16Location + 1

        while index < ns.length {
            let character = ns.character(at: index)
            if character == unichar(40) {
                depth += 1
            } else if character == unichar(41) {
                depth -= 1
                if depth == 0 {
                    return ns.substring(with: NSRange(location: contentStart, length: index - contentStart))
                }
            }
            index += 1
        }

        return nil
    }

    private func callArgumentList(in token: String, calleePatterns: [String]) -> String? {
        for pattern in calleePatterns {
            if let range = token.range(of: pattern, options: .regularExpression),
               let openParen = token[range.lowerBound...].firstIndex(of: "(") {
                var depth = 0
                var index = openParen
                let contentStart = token.index(after: openParen)
                while index < token.endIndex {
                    let character = token[index]
                    if character == "(" {
                        depth += 1
                    } else if character == ")" {
                        depth -= 1
                        if depth == 0 {
                            return String(token[contentStart..<index])
                        }
                    }
                    index = token.index(after: index)
                }
            }
        }
        return nil
    }

    private func parseVEXcodeMotorGroupEntries(
        groupArguments: String,
        groupName: String,
        namedMotors: [String: ProsDetectedMotor],
        sourcePath: String,
        line: Int
    ) -> [ProsDetectedMotor] {
        let members = splitTopLevelArguments(groupArguments)
        let groupRole = inferDetectedMotorRole(for: groupName)
        let baseName = normalizedDetectedMotorBaseName(groupName)
        var resolved: [ProsDetectedMotor] = []

        for member in members {
            let trimmed = member.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }

            if let named = namedMotors[trimmed] {
                resolved.append(named)
                continue
            }

            if let inlineArguments = callArgumentList(
                in: trimmed,
                calleePatterns: [#"(?i)\bMotor\s*\("#, #"(?i)\b(?:vex::)?motor\s*\("#]
            ),
               let parsed = parseVEXcodeMotorArguments(inlineArguments, language: .python) {
                let resolvedRole = groupRole == .other ? inferDetectedMotorRole(for: baseName) : groupRole
                resolved.append(
                    ProsDetectedMotor(
                        name: baseName,
                        portValue: parsed,
                        role: resolvedRole,
                        sourcePath: sourcePath,
                        line: line
                    )
                )
            }
        }

        return resolved.enumerated().map { index, motor in
            ProsDetectedMotor(
                name: groupedDetectedMotorName(baseName: baseName, index: index, total: resolved.count),
                portValue: motor.portValue,
                role: groupRole == .other ? motor.role : groupRole,
                sourcePath: sourcePath,
                line: line
            )
        }
    }

    private func groupedDetectedMotorName(baseName: String, index: Int, total: Int) -> String {
        let cleaned = normalizedDetectedMotorBaseName(baseName)
        guard total > 1 else {
            return cleaned
        }
        return "\(cleaned)_\(index + 1)"
    }

    private func normalizedDetectedMotorBaseName(_ rawName: String) -> String {
        var name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        for suffix in ["_smart", "_motors", "_motor_group", "_motorgroup", "_group"] where name.lowercased().hasSuffix(suffix) {
            name.removeLast(suffix.count)
            break
        }
        return name.isEmpty ? rawName : name
    }

    private func parseVEXcodePortExpression(_ expression: String) -> PortValue? {
        let trimmed = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if let match = trimmed.range(
            of: #"(?i)(?:ports\.)?port\s*([0-9]{1,2})"#,
            options: .regularExpression
        ) {
            let token = String(trimmed[match])
            let digits = token.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
            if let parsed = Int(digits), parsed != 0 {
                return PortValue(value: clampPortNumber(parsed), reversed: false)
            }
        }
        return nil
    }

    private func parseVEXcodePneumaticBank(_ expression: String) -> GoodebotPneumaticPort? {
        let trimmed = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        guard let match = trimmed.range(
            of: #"(?i)(?:three[_]?wire[_]?port|threewireport)\.([A-H])\b"#,
            options: .regularExpression
        ) else {
            return nil
        }

        let token = String(trimmed[match])
        let bankLetter = token.replacingOccurrences(of: #"[^A-Ha-h]"#, with: "", options: .regularExpression).uppercased()
        return GoodebotPneumaticPort.from(string: bankLetter)
    }

    private func deduplicatedDetectedMotors(_ motors: [ProsDetectedMotor]) -> [ProsDetectedMotor] {
        var seen = Set<String>()
        return motors.filter { motor in
            let key = "\(motor.name.lowercased())|\(motor.portValue.signed())|\(motor.role.rawValue)"
            return seen.insert(key).inserted
        }
        .sorted { lhs, rhs in
            if lhs.portValue.value != rhs.portValue.value {
                return lhs.portValue.value < rhs.portValue.value
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private func deduplicatedDetectedPneumatics(_ pneumatics: [ProsDetectedPneumatic]) -> [ProsDetectedPneumatic] {
        var seen = Set<String>()
        return pneumatics.filter { pneumatic in
            let key = "\(pneumatic.name.lowercased())|\(pneumatic.bank.rawValue)|\(pneumatic.sourcePath)"
            return seen.insert(key).inserted
        }
        .sorted { lhs, rhs in
            if lhs.bank.rawValue != rhs.bank.rawValue {
                return lhs.bank.rawValue < rhs.bank.rawValue
            }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private func parsePortExpression(_ expression: String) -> PortValue? {
        let trimmed = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if let match = trimmed.range(of: #"(?i)PORT\s*([0-9]{1,2})"#, options: .regularExpression) {
            let token = String(trimmed[match])
            let digits = token.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
            if let parsed = Int(digits) {
                let clamped = clampPortNumber(parsed)
                return PortValue(value: clamped, reversed: false)
            }
        }

        if let match = trimmed.range(of: #"-?\s*[0-9]{1,2}"#, options: .regularExpression) {
            let token = String(trimmed[match]).replacingOccurrences(of: " ", with: "")
            if let parsed = Int(token), parsed != 0 {
                let clamped = clampPortNumber(abs(parsed))
                return PortValue(value: clamped, reversed: parsed < 0)
            }
        }
        return nil
    }

    private func parsePortList(_ listExpr: String) -> [PortValue] {
        let ns = listExpr as NSString
        let range = NSRange(location: 0, length: ns.length)
        let regex = try! NSRegularExpression(pattern: #"(?i)PORT\s*[0-9]{1,2}|-?\s*[0-9]{1,2}"#)
        var ports: [PortValue] = []
        regex.enumerateMatches(in: listExpr, options: [], range: range) { match, _, _ in
            guard let match else { return }
            let token = ns.substring(with: match.range)
            if let parsed = parsePortExpression(token) {
                ports.append(parsed)
            }
        }
        return ports
    }

    private func inferDetectedMotorRole(for name: String) -> ProsDetectedMotorRole {
        let lower = name.lowercased()
        if lower.contains("intake") || lower.contains("roller") {
            return .intake
        }
        if lower.contains("outake") || lower.contains("outtake") || lower.contains("indexer") || lower.contains("shooter") {
            return .outake
        }

        let driveHint = lower.contains("drive")
            || lower.contains("chassis")
            || lower.contains("base")
            || lower.contains("left")
            || lower.contains("right")
        if driveHint {
            if lower.contains("left") || lower.hasPrefix("l_") || lower.hasPrefix("left") {
                return .driveLeft
            }
            if lower.contains("right") || lower.hasPrefix("r_") || lower.hasPrefix("right") {
                return .driveRight
            }
            return .drive
        }

        return .other
    }

    private func lineNumber(utf16Location: Int, in source: String) -> Int {
        guard utf16Location > 0 else {
            return 1
        }
        let ns = source as NSString
        let capped = min(max(utf16Location, 0), ns.length)
        let prefix = ns.substring(with: NSRange(location: 0, length: capped))
        return prefix.reduce(1) { count, char in
            char == "\n" ? count + 1 : count
        }
    }

    private enum InterBrainRole: String, CaseIterable {
        case leftDrive
        case rightDrive
        case eject

        var projectTag: String {
            switch self {
            case .leftDrive:
                return "project-left-drive"
            case .rightDrive:
                return "project-right-drive"
            case .eject:
                return "project-eject"
            }
        }
    }

    private func interBrainRole(forProjectName name: String) -> InterBrainRole? {
        let lower = name.lowercased()
        if lower.contains("project-left-drive")
            || lower.contains("left drive")
            || lower.contains("left-drive")
            || lower.contains("left_drive")
            || lower.contains("gale") {
            return .leftDrive
        }
        if lower.contains("project-right-drive")
            || lower.contains("right drive")
            || lower.contains("right-drive")
            || lower.contains("right_drive")
            || lower.contains("annabelle") {
            return .rightDrive
        }
        if lower.contains("project-eject")
            || lower.contains("eject brain")
            || lower.contains("brain eject")
            || lower.contains("nug") {
            return .eject
        }
        return nil
    }

    private func interBrainRole(for project: ProsProject) -> InterBrainRole? {
        if let storedRole = storedProjectRole(for: project) {
            switch storedRole {
            case .leftDrive:
                return .leftDrive
            case .rightDrive:
                return .rightDrive
            case .eject:
                return .eject
            default:
                break
            }
        }

        if let explicit = interBrainRole(forProjectName: "\(project.name) \(project.relativePath)") {
            return explicit
        }

        guard projects.count > 1 else {
            return nil
        }

        // Keep role inference independent from blueprint generation so imports
        // cannot recurse through currentWorkspaceBlueprint().
        let capabilities = directWorkspaceCapabilitiesForProject(project)
        let map = directEffectivePortMap(for: project)
        let leftDriveCount = map.leftDriveValues.filter { $0.value > 0 }.count
        let rightDriveCount = map.rightDriveValues.filter { $0.value > 0 }.count

        if capabilities.hasDrive && !capabilities.hasIntake && !capabilities.hasOutake && !capabilities.hasEject {
            if leftDriveCount > 0 && rightDriveCount == 0 {
                return .leftDrive
            }
            if rightDriveCount > 0 && leftDriveCount == 0 {
                return .rightDrive
            }
        }

        if !capabilities.hasDrive && (capabilities.hasIntake || capabilities.hasOutake || capabilities.hasEject || capabilities.hasPneumatics) {
            return .eject
        }

        return nil
    }

    private func escapedCppString(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
    }

    private func screenButtonActionCode(_ kind: GoodebotScreenCodeBlockKind) -> String {
        kind.rawValue
            .uppercased()
            .replacingOccurrences(of: " ", with: "_")
    }

    private func screenButtonArgument(for button: GoodebotOperatorButtonBlueprint) -> String {
        let primaryBlock = primaryScreenCodeBlock(for: button)
        switch primaryBlock.kind {
        case .runBlueprintAction:
            return primaryBlock.action.rawValue
        case .openPage:
            return primaryBlock.argument.isEmpty ? GoodebotScreenPage.home.rawValue : primaryBlock.argument
        default:
            return primaryBlock.argument
        }
    }

    private func screenButtonNumericValue(for button: GoodebotOperatorButtonBlueprint) -> Int {
        let primaryBlock = primaryScreenCodeBlock(for: button)
        switch primaryBlock.kind {
        case .runAutonSlot, .runSelectedAutonSlot, .selectAutonSlot:
            return min(8, max(1, Int(round(primaryBlock.value))))
        case .setLcdLine:
            return min(7, max(0, Int(round(primaryBlock.value))))
        default:
            return Int(round(primaryBlock.value))
        }
    }

    private func screenButtonHandlerName(for button: GoodebotOperatorButtonBlueprint) -> String {
        "goodebot_button_\(button.id.uuidString.replacingOccurrences(of: "-", with: "").lowercased())"
    }

    private func generatedScreenBlockCpp(_ block: GoodebotScreenCodeBlock) -> [String] {
        let normalized = normalizedScreenCodeBlock(block)
        let escapedArgument = escapedCppString(normalized.argument)

        switch normalized.kind {
        case .runBlueprintAction:
            switch normalized.action {
            case .wait:
                return [
                    "goodebot_status_line = \"Wait \(Int(round(normalized.value))) ms\";",
                    "pros::delay(\(Int(round(normalized.value))));"
                ]
            default:
                return [
                    "goodebot_status_line = \"\(escapedCppString(normalized.action.displayName))\";",
                    "pros::lcd::set_text(6, \"\(escapedCppString(normalized.action.displayName))  value=\(Int(round(normalized.value)))\");"
                ]
            }
        case .runAutonSlot:
            let slot = min(8, max(1, Int(round(normalized.value))))
            return [
                "goodebot_selected_auton_slot = \(slot);",
                "goodebot_status_line = \"Run slot \(slot)\";"
            ]
        case .runSelectedAutonSlot:
            return [
                "goodebot_status_line = std::string(\"Run slot \") + std::to_string(goodebot_selected_auton_slot);"
            ]
        case .selectAutonSlot:
            let slot = min(8, max(1, Int(round(normalized.value))))
            return [
                "goodebot_selected_auton_slot = \(slot);",
                "goodebot_status_line = \"Selected slot \(slot)\";"
            ]
        case .saveSelectedSlot:
            return [
                "goodebot_save_selected_slot_to_sd();"
            ]
        case .clearSelectedSlot:
            return [
                "goodebot_clear_selected_slot_on_sd();"
            ]
        case .showImage, .setSplashImage, .setAutonImage, .setDriverImage:
            return [
                "goodebot_active_image = \"\(escapedArgument)\";",
                "goodebot_status_line = \"Image: \(escapedArgument)\";"
            ]
        case .openPage:
            return [
                "goodebot_active_page = \"\(escapedArgument.isEmpty ? escapedCppString(GoodebotScreenPage.home.rawValue) : escapedArgument)\";",
                "goodebot_status_line = std::string(\"Page: \") + goodebot_active_page;"
            ]
        case .setStatusLine:
            return [
                "goodebot_status_line = \"\(escapedArgument)\";"
            ]
        case .setLcdLine:
            let line = min(7, max(0, Int(round(normalized.value))))
            return [
                "pros::lcd::set_text(\(line), \"\(escapedArgument)\");"
            ]
        case .waitMilliseconds:
            return [
                "goodebot_status_line = \"Wait \(Int(round(normalized.value))) ms\";",
                "pros::delay(\(Int(round(normalized.value))));"
            ]
        case .toggleCompetition:
            return [
                "goodebot_competition_mode = !goodebot_competition_mode;",
                "goodebot_status_line = goodebot_competition_mode ? \"Competition mode\" : \"Practice mode\";"
            ]
        case .toggleRecording:
            return [
                "goodebot_recording_enabled = !goodebot_recording_enabled;",
                "goodebot_status_line = goodebot_recording_enabled ? \"Recording on\" : \"Recording off\";"
            ]
        case .startRecording:
            return [
                "goodebot_recording_enabled = true;",
                "goodebot_status_line = \"Recording on\";"
            ]
        case .stopRecording:
            return [
                "goodebot_recording_enabled = false;",
                "goodebot_status_line = \"Recording off\";"
            ]
        case .customFunction:
            return [
                "goodebot_custom_button_callback(\"\(escapedArgument)\");"
            ]
        case .rawCpp:
            let rawLines = normalized.argument
                .split(separator: "\n", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            return rawLines.isEmpty ? ["// Custom C++ block is empty."] : rawLines
        }
    }

    private func generatedScreenButtonHandlerCpp(_ button: GoodebotOperatorButtonBlueprint) -> String {
        let handlerName = screenButtonHandlerName(for: button)
        let blockLines = screenCodeBlocks(for: button).flatMap(generatedScreenBlockCpp(_:))
        let bodyLines = (blockLines.isEmpty ? ["goodebot_status_line = \"\(escapedCppString(button.title))\";"] : blockLines) + ["goodebot_refresh_screen_state();"]
        let indentedBody = bodyLines.map { "  \($0)" }.joined(separator: "\n")
        return """
inline void \(handlerName)() {
\(indentedBody)
}
"""
    }

    private struct GeneratedBrainHardwareEntry {
        let port: Int
        let label: String
        let expectedTypeExpression: String
    }

    private struct GeneratedBrainMotorGroupEntry {
        let title: String
        let summary: String
        let isActive: Bool
    }

    private struct GeneratedBrainDeclaredDeviceEntry {
        let label: String
    }

    private func generatedBrainHardwareEntries(
        for blueprint: GoodebotWorkspaceBlueprint
    ) -> [GeneratedBrainHardwareEntry] {
        let mechanismLabels = blueprint.mechanismLabels.sanitized()
        return blueprint.ports
            .filter { $0.deviceType != .none }
            .sorted { $0.port < $1.port }
            .compactMap { config in
                switch config.deviceType {
                case .none:
                    return nil
                case .motor:
                    let label: String
                    switch config.group {
                    case .drive:
                        label = "Drive"
                    case .intake:
                        label = mechanismLabels.intake
                    case .outake:
                        label = mechanismLabels.outake
                    case .shared:
                        label = "Shared Motor"
                    case .eject:
                        label = mechanismLabels.eject
                    case .other:
                        label = "Motor"
                    }
                    return GeneratedBrainHardwareEntry(
                        port: config.port,
                        label: label,
                        expectedTypeExpression: "pros::DeviceType::motor"
                    )
                case .sensor:
                    return GeneratedBrainHardwareEntry(
                        port: config.port,
                        label: "Sensor",
                        expectedTypeExpression: "pros::DeviceType::undefined"
                    )
                case .pneumatic:
                    return nil
                }
            }
    }

    private func generatedBrainMotorGroupEntries(
        for blueprint: GoodebotWorkspaceBlueprint
    ) -> [GeneratedBrainMotorGroupEntry] {
        let mechanismLabels = blueprint.mechanismLabels.sanitized()
        let motors = blueprint.ports
            .filter { $0.deviceType == .motor }
            .sorted { $0.port < $1.port }

        func portSummary(for group: GoodebotMotorGroup) -> String {
            let ports = motors
                .filter { $0.group == group }
                .map { "P\($0.port)\($0.reversed ? "R" : "")" }
            return ports.isEmpty ? "Off" : ports.joined(separator: ", ")
        }

        let pneumaticSummary = blueprint.pneumaticBanks
            .map(\.rawValue)
            .sorted()
            .joined(separator: ", ")

        return [
            GeneratedBrainMotorGroupEntry(
                title: "Drive",
                summary: portSummary(for: .drive),
                isActive: motors.contains { $0.group == .drive }
            ),
            GeneratedBrainMotorGroupEntry(
                title: mechanismLabels.intake,
                summary: portSummary(for: .intake),
                isActive: motors.contains { $0.group == .intake }
            ),
            GeneratedBrainMotorGroupEntry(
                title: mechanismLabels.outake,
                summary: portSummary(for: .outake),
                isActive: motors.contains { $0.group == .outake }
            ),
            GeneratedBrainMotorGroupEntry(
                title: "Shared",
                summary: portSummary(for: .shared),
                isActive: motors.contains { $0.group == .shared }
            ),
            GeneratedBrainMotorGroupEntry(
                title: mechanismLabels.eject,
                summary: portSummary(for: .eject),
                isActive: motors.contains { $0.group == .eject }
            ),
            GeneratedBrainMotorGroupEntry(
                title: "Pneumatics",
                summary: pneumaticSummary.isEmpty ? "Off" : pneumaticSummary,
                isActive: !blueprint.pneumaticBanks.isEmpty
            )
        ]
    }

    private func generatedBrainDeclaredDeviceEntries(
        for blueprint: GoodebotWorkspaceBlueprint
    ) -> [GeneratedBrainDeclaredDeviceEntry] {
        let mechanismLabels = blueprint.mechanismLabels.sanitized()
        var labels: [String] = blueprint.ports
            .filter { $0.deviceType != .none }
            .sorted { lhs, rhs in lhs.port < rhs.port }
            .map { config in
                switch config.deviceType {
                case .none:
                    return ""
                case .motor:
                    let title: String
                    switch config.group {
                    case .drive:
                        title = "Drive"
                    case .intake:
                        title = mechanismLabels.intake
                    case .outake:
                        title = mechanismLabels.outake
                    case .shared:
                        title = "Shared"
                    case .eject:
                        title = mechanismLabels.eject
                    case .other:
                        title = "Motor"
                    }
                    return "\(title) P\(config.port)\(config.reversed ? " reversed" : "")"
                case .sensor:
                    return "Sensor P\(config.port)"
                case .pneumatic:
                    return "Pneumatic P\(config.port)"
                }
            }
            .filter { !$0.isEmpty }

        labels.append(
            contentsOf: blueprint.pneumaticBanks
                .sorted { $0.rawValue < $1.rawValue }
                .map { "Pneumatic Bank \($0.rawValue)" }
        )

        if labels.isEmpty {
            labels = ["No declared motors or pneumatics"]
        }

        return labels.map(GeneratedBrainDeclaredDeviceEntry.init(label:))
    }

    private func generatedBrainAutonTitles(
        for blueprint: GoodebotWorkspaceBlueprint
    ) -> [String] {
        let titles = blueprint.effectiveAutonSlots.map { slot in
            guard slot.isEnabled else { return "" }
            let trimmedTitle = slot.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmedTitle.isEmpty ? "Auton \(slot.number)" : trimmedTitle
        }

        if titles.allSatisfy(\.isEmpty) {
            return ["No Auton", "", "", ""]
        }

        return titles
    }

    private func projectHasExternalBrainUI(at projectURL: URL, projectName: String) -> Bool {
        let screenPatterns = [
            #"(?:^|[^A-Za-z0-9_])(?:pros::)?lcd::(?:set_text|print)\s*\("#,
            #"(?:^|[^A-Za-z0-9_])(?:pros::)?screen::(?:print|draw_[A-Za-z0-9_]+)\s*\("#,
            #"(?:^|[^A-Za-z0-9_])lv_[A-Za-z0-9_]+\s*\("#
        ]
        let ignoredNormalizedLines: Set<String> = [
            #"pros::lcd::set_text(0,"\#(projectName)");"#,
            #"pros::lcd::set_text(0,"Aux Brain");"#
        ]
        .map { $0.replacingOccurrences(of: " ", with: "") }
        .reduce(into: Set<String>()) { partialResult, line in
            partialResult.insert(line)
        }

        for sourceFile in motorScanFiles(in: projectURL.path) {
            let lowerRelativePath = sourceFile.relativePath.lowercased()
            if lowerRelativePath.contains("goodebot_screen_layout") {
                continue
            }

            guard let sourceText = loadScanSourceText(at: sourceFile.absolutePath) else {
                continue
            }

            let filteredSource = sourceText
                .components(separatedBy: .newlines)
                .filter { line in
                    let normalizedLine = line.replacingOccurrences(of: " ", with: "")
                    return !line.contains("goodebot_")
                        && !line.contains("GOODEBOT_")
                        && !line.contains(generatedProjectFooterText)
                        && !line.contains(#"#include "goodebot_screen_layout.h""#)
                        && !ignoredNormalizedLines.contains(normalizedLine)
                }
                .joined(separator: "\n")

            for pattern in screenPatterns {
                if filteredSource.range(of: pattern, options: .regularExpression) != nil {
                    return true
                }
            }
        }

        return false
    }

    private func generatedScreenLayoutHeaderContents(
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint,
        hasExternalUserInterface: Bool,
        languageLabel: String = "Blocks",
        prefersMergedGoodecodeHome: Bool = false
    ) -> String {
        let trimmedProjectName = projectName.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedProjectName = trimmedProjectName.isEmpty ? "Goodebot" : trimmedProjectName
        let normalizedButtons = blueprint.operatorButtons.enumerated().map { index, button in
            normalizedOperatorButton(button, index: index)
        }
        let page = normalizedButtons
            .flatMap(screenCodeBlocks(for:))
            .first(where: { $0.kind == .openPage })?
            .argument
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let primaryPage = page?.isEmpty == false ? page! : GoodebotScreenPage.home.rawValue
        let statusLine = "Buttons: \(normalizedButtons.count) ready"
        let hardwareEntries = generatedBrainHardwareEntries(for: blueprint)
        let motorGroupEntries = generatedBrainMotorGroupEntries(for: blueprint)
        let declaredDeviceEntries = generatedBrainDeclaredDeviceEntries(for: blueprint)
        let autonTitles = generatedBrainAutonTitles(for: blueprint)

        let buttonLines: [String]
        if normalizedButtons.isEmpty {
            buttonLines = [
                "  {\"Goodebot\", \"NONE\", \"\", 0, 0, 0, 0, 0, \"#2C7BE5\", \"goodebot_button_noop\"}"
            ]
        } else {
            buttonLines = normalizedButtons.map { button in
                let primaryBlock = primaryScreenCodeBlock(for: button)
                let x = Int(round(button.positionX * 480))
                let y = Int(round(button.positionY * 240))
                let width = Int(round(button.width * 480))
                let height = Int(round(button.height * 240))
                return "  {\"\(escapedCppString(button.title))\", \"\(screenButtonActionCode(primaryBlock.kind))\", \"\(escapedCppString(screenButtonArgument(for: button)))\", \(screenButtonNumericValue(for: button)), \(x), \(y), \(width), \(height), \"\(escapedCppString(button.tintHex))\", \"\(screenButtonHandlerName(for: button))\"}"
            }
        }

        let hardwareLines: [String]
        if hardwareEntries.isEmpty {
            hardwareLines = [
                "  {0, \"No Hardware\", pros::DeviceType::none}"
            ]
        } else {
            hardwareLines = hardwareEntries.map { entry in
                "  {\(entry.port), \"\(escapedCppString(entry.label))\", \(entry.expectedTypeExpression)}"
            }
        }

        let motorGroupLines = motorGroupEntries.map { entry in
            "  {\"\(escapedCppString(entry.title))\", \"\(escapedCppString(entry.summary))\", \(entry.isActive ? "true" : "false")}"
        }

        let declaredDeviceLines = declaredDeviceEntries.map { entry in
            "  {\"\(escapedCppString(entry.label))\"}"
        }

        let autonLines = (0..<4).map { index in
            "  {\(index + 1), \"\(escapedCppString(autonTitles[index]))\"}"
        }

        let generatedHandlers = normalizedButtons.map(generatedScreenButtonHandlerCpp(_:)).joined(separator: "\n\n")
        let dispatchCases = normalizedButtons.enumerated().map { index, button in
            "    case \(index): \(screenButtonHandlerName(for: button))(); break;"
        }.joined(separator: "\n")

        let buttonCount = normalizedButtons.count
        let hasGoodecodeUI = buttonCount > 0
        let hasUserUI = hasGoodecodeUI || hasExternalUserInterface
        return """
#pragma once

#include "main.h"
#include <cstdio>
#include <cstring>
#include <string>

struct GoodebotScreenButtonSpec {
  const char* title;
  const char* action_kind;
  const char* argument;
  int numeric_value;
  int x;
  int y;
  int width;
  int height;
  const char* tint;
  const char* handler_name;
};

struct GoodebotScreenHardwareSpec {
  int port;
  const char* label;
  pros::DeviceType expected_type;
};

struct GoodebotScreenMotorGroupSpec {
  const char* title;
  const char* summary;
  bool active;
};

struct GoodebotScreenDeclaredDeviceSpec {
  const char* label;
};

struct GoodebotScreenAutonSlotSpec {
  int slot;
  const char* title;
};

static const char* GOODEBOT_SCREEN_PROJECT = "\(escapedCppString(resolvedProjectName))";
static const char* GOODEBOT_SCREEN_LANGUAGE = "\(escapedCppString(languageLabel))";
static const char* GOODEBOT_SCREEN_PRIMARY_PAGE = "\(escapedCppString(primaryPage))";
static const char* GOODEBOT_SCREEN_STATUS_LINE = "\(escapedCppString(statusLine))";
static const char* GOODEBOT_SCREEN_FOOTER = "Bansextus(343B); : Goodebot";
static const char* GOODEBOT_SCREEN_CREDITS = "Goodebot by Bansextus(343B)";
static const bool GOODEBOT_SCREEN_PREFER_MERGED_HOME = \(prefersMergedGoodecodeHome ? "true" : "false");
static const bool GOODEBOT_SCREEN_HAS_GOODECODE_UI = \(hasGoodecodeUI ? "true" : "false");
static const bool GOODEBOT_SCREEN_HAS_EXTERNAL_UI = \(hasExternalUserInterface ? "true" : "false");
static const bool GOODEBOT_SCREEN_HAS_USER_UI = \(hasUserUI ? "true" : "false");
static const int GOODEBOT_SCREEN_BUTTON_COUNT = \(buttonCount);
static const int GOODEBOT_SCREEN_HARDWARE_COUNT = \(hardwareEntries.count);
static const int GOODEBOT_SCREEN_MOTOR_GROUP_COUNT = \(motorGroupEntries.count);
static const int GOODEBOT_SCREEN_DECLARED_DEVICE_COUNT = \(declaredDeviceEntries.count);
static const GoodebotScreenButtonSpec GOODEBOT_SCREEN_BUTTONS[\(max(buttonCount, 1))] = {
\(buttonLines.joined(separator: ",\n"))
};
static const GoodebotScreenHardwareSpec GOODEBOT_SCREEN_HARDWARE[\(max(hardwareEntries.count, 1))] = {
\(hardwareLines.joined(separator: ",\n"))
};
static const GoodebotScreenMotorGroupSpec GOODEBOT_SCREEN_MOTOR_GROUPS[\(max(motorGroupEntries.count, 1))] = {
\(motorGroupLines.joined(separator: ",\n"))
};
static const GoodebotScreenDeclaredDeviceSpec GOODEBOT_SCREEN_DECLARED_DEVICES[\(max(declaredDeviceEntries.count, 1))] = {
\(declaredDeviceLines.joined(separator: ",\n"))
};
static const GoodebotScreenAutonSlotSpec GOODEBOT_SCREEN_AUTON_SLOTS[4] = {
\(autonLines.joined(separator: ",\n"))
};

inline int goodebot_selected_auton_slot = 1;
inline bool goodebot_recording_enabled = false;
inline bool goodebot_competition_mode = false;
inline bool goodebot_match_control_active = false;
inline bool goodebot_match_started = false;
inline bool goodebot_auton_selection_locked = false;
inline std::string goodebot_active_page = GOODEBOT_SCREEN_PRIMARY_PAGE;
inline std::string goodebot_status_line = GOODEBOT_SCREEN_STATUS_LINE;
inline std::string goodebot_active_image = "goodebot_logo.png";
inline bool goodebot_show_info_page = true;
inline int goodebot_hardware_page_index = 0;
inline int goodebot_active_button_index = 0;
inline int goodebot_last_touch_release_count = -1;
inline bool goodebot_screen_refresh_task_started = false;

inline const char* goodebot_device_type_name(pros::DeviceType type) {
  switch (type) {
    case pros::DeviceType::motor: return "Motor";
    case pros::DeviceType::rotation: return "Rotation";
    case pros::DeviceType::imu: return "IMU";
    case pros::DeviceType::distance: return "Distance";
    case pros::DeviceType::radio: return "Radio";
    case pros::DeviceType::vision: return "Vision";
    case pros::DeviceType::adi: return "ADI";
    case pros::DeviceType::optical: return "Optical";
    case pros::DeviceType::gps: return "GPS";
    case pros::DeviceType::aivision: return "AI Vision";
    case pros::DeviceType::serial: return "Serial";
    case pros::DeviceType::none: return "Missing";
    default: return "Unknown";
  }
}

inline int goodebot_hardware_page_count() {
  const int visibleCount = GOODEBOT_SCREEN_HARDWARE_COUNT <= 0 ? 1 : GOODEBOT_SCREEN_HARDWARE_COUNT;
  return (visibleCount + 1) / 2;
}

inline std::string goodebot_hardware_status_line(int slot_index) {
  if (GOODEBOT_SCREEN_HARDWARE_COUNT <= 0) {
    return slot_index == 0 ? "No configured smart ports" : "Brain info active";
  }

  const int absolute_index = (goodebot_hardware_page_index * 2) + slot_index;
  if (absolute_index >= GOODEBOT_SCREEN_HARDWARE_COUNT) {
    return "";
  }

  const auto& spec = GOODEBOT_SCREEN_HARDWARE[absolute_index];
  pros::Device device(spec.port);
  const bool installed = device.is_installed();
  const pros::DeviceType plugged = pros::Device::get_plugged_type(spec.port);

  std::string line = std::string(installed ? "OK " : "MISS ");
  line += "P" + std::to_string(spec.port) + " ";
  line += spec.label;

  if (spec.expected_type == pros::DeviceType::undefined && plugged != pros::DeviceType::none) {
    line += " (" + std::string(goodebot_device_type_name(plugged)) + ")";
  } else if (spec.expected_type != pros::DeviceType::none
      && spec.expected_type != pros::DeviceType::undefined
      && plugged != pros::DeviceType::none
      && plugged != spec.expected_type) {
    line += " (" + std::string(goodebot_device_type_name(plugged)) + ")";
  }

  return line;
}

inline std::string goodebot_connection_summary_line() {
  pros::Controller master(pros::E_CONTROLLER_MASTER);
  const bool controllerConnected = master.is_connected();
  const bool sdInstalled = pros::usd::is_installed();
  std::string line = controllerConnected ? "CTRL OK" : "CTRL MISS";
  line += "  ";
  line += sdInstalled ? "SD OK" : "SD MISS";
  return line;
}

inline bool goodebot_file_exists_on_sd(const char* path) {
  if (!pros::usd::is_installed() || path == nullptr) {
    return false;
  }

  std::FILE* file = std::fopen(path, "r");
  if (file == nullptr) {
    return false;
  }
  std::fclose(file);
  return true;
}

inline std::string goodebot_sd_loader_slot_path() {
  return std::string("/usd/auton_plans_slot") + std::to_string(goodebot_selected_auton_slot) + ".txt";
}

inline bool goodebot_sd_loader_package_present() {
  return goodebot_file_exists_on_sd("/usd/goodecode_runtime.gcrun");
}

inline bool goodebot_sd_loader_legacy_runtime_present() {
  return goodebot_file_exists_on_sd("/usd/goodebot_runtime.txt");
}

inline bool goodebot_sd_loader_slot_present() {
  const std::string path = goodebot_sd_loader_slot_path();
  return goodebot_file_exists_on_sd(path.c_str());
}

inline std::string goodebot_sd_loader_source_label() {
  if (!pros::usd::is_installed()) {
    return "SD missing";
  }
  if (goodebot_sd_loader_package_present()) {
    return "goodecode_runtime.gcrun";
  }
  if (goodebot_sd_loader_legacy_runtime_present()) {
    return "goodebot_runtime.txt";
  }
  if (goodebot_sd_loader_slot_present()) {
    return std::string("slot ") + std::to_string(goodebot_selected_auton_slot) + " file";
  }
  return "built-in fallback";
}

inline std::string goodebot_sd_loader_status_line() {
  if (!pros::usd::is_installed()) {
    return "SD Loader: card missing";
  }
  if (goodebot_sd_loader_package_present()) {
    return "SD Loader: Goodecode file ready";
  }
  if (goodebot_sd_loader_legacy_runtime_present() || goodebot_sd_loader_slot_present()) {
    return "SD Loader: compatibility files";
  }
  return "SD Loader: built-in fallback";
}

inline std::string goodebot_info_page_line() {
  return std::string("Info ")
    + std::to_string(goodebot_hardware_page_index + 1)
    + "/"
    + std::to_string(goodebot_hardware_page_count());
}

inline void goodebot_dispatch_button(int index);
inline void goodebot_refresh_screen_state();

inline bool goodebot_point_inside(int x, int y, int x0, int y0, int x1, int y1) {
  return x >= x0 && x <= x1 && y >= y0 && y <= y1;
}

inline void goodebot_clear_page_switch_indicator() {
  pros::screen::set_pen(0x00000000);
  pros::screen::fill_rect(6, 6, 38, 34);
  pros::screen::fill_rect(442, 6, 474, 34);
}

inline void goodebot_draw_page_switch_indicator(bool towardUserPage) {
  if (!GOODEBOT_SCREEN_HAS_USER_UI) {
    goodebot_clear_page_switch_indicator();
    return;
  }

  goodebot_clear_page_switch_indicator();
  pros::screen::set_pen(0x00FFFFFF);

  if (towardUserPage) {
    pros::screen::fill_rect(450, 10, 452, 30);
    pros::screen::draw_line(450, 10, 464, 20);
    pros::screen::draw_line(450, 30, 464, 20);
  } else {
    pros::screen::fill_rect(28, 10, 30, 30);
    pros::screen::draw_line(28, 10, 14, 20);
    pros::screen::draw_line(28, 30, 14, 20);
  }
}

inline const char* goodebot_auton_title(int slot) {
  if (slot < 1 || slot > 4) {
    return "";
  }
  return GOODEBOT_SCREEN_AUTON_SLOTS[slot - 1].title;
}

inline bool goodebot_auton_slot_declared(int slot) {
  const char* title = goodebot_auton_title(slot);
  return title != nullptr && title[0] != '\\0';
}

inline void goodebot_cycle_auton_slot(int delta) {
  if (goodebot_auton_selection_locked) {
    goodebot_status_line = "Auton locked";
    return;
  }

  int next = goodebot_selected_auton_slot;
  for (int attempt = 0; attempt < 4; ++attempt) {
    next += delta;
    if (next < 1) {
      next = 4;
    } else if (next > 4) {
      next = 1;
    }
    if (goodebot_auton_slot_declared(next)) {
      goodebot_selected_auton_slot = next;
      return;
    }
  }
}

inline std::string goodebot_compact_text(const std::string& value, int max_chars) {
  if (max_chars <= 3 || static_cast<int>(value.size()) <= max_chars) {
    return value;
  }
  return value.substr(0, max_chars - 3) + "...";
}

inline std::string goodebot_compact_text(const char* value, int max_chars) {
  if (value == nullptr) {
    return "";
  }
  return goodebot_compact_text(std::string(value), max_chars);
}

inline bool goodebot_save_selected_slot_to_sd() {
  if (!pros::usd::is_installed()) {
    goodebot_status_line = "SD card missing";
    return false;
  }

  std::FILE* file = std::fopen("/usd/auton_slot.txt", "w");
  if (file == nullptr) {
    goodebot_status_line = "SD save failed";
    return false;
  }

  std::fprintf(file, "%d\\n", goodebot_selected_auton_slot);
  std::fclose(file);
  goodebot_status_line = std::string("Saved slot ") + std::to_string(goodebot_selected_auton_slot) + " to SD";
  return true;
}

inline bool goodebot_load_selected_slot_from_sd() {
  if (!pros::usd::is_installed()) {
    return false;
  }

  std::FILE* file = std::fopen("/usd/auton_slot.txt", "r");
  if (file == nullptr) {
    return false;
  }

  int slot = 0;
  const int parsed = std::fscanf(file, "%d", &slot);
  std::fclose(file);
  if (parsed != 1 || !goodebot_auton_slot_declared(slot)) {
    return false;
  }

  goodebot_selected_auton_slot = slot;
  goodebot_status_line = std::string("Loaded slot ") + std::to_string(slot) + " from SD";
  return true;
}

inline bool goodebot_clear_selected_slot_on_sd() {
  if (!pros::usd::is_installed()) {
    goodebot_status_line = "SD card missing";
    return false;
  }

  const int removed = std::remove("/usd/auton_slot.txt");
  if (removed == 0) {
    goodebot_status_line = "Cleared SD slot";
    return true;
  }

  goodebot_status_line = "No SD slot file";
  return false;
}

inline void goodebot_activate_auton_slot(int slot) {
  if (goodebot_auton_selection_locked) {
    goodebot_status_line = "Auton locked";
    return;
  }
  if (!goodebot_auton_slot_declared(slot)) {
    return;
  }
  goodebot_selected_auton_slot = slot;

  for (int index = 0; index < GOODEBOT_SCREEN_BUTTON_COUNT; ++index) {
    const auto& spec = GOODEBOT_SCREEN_BUTTONS[index];
    if (spec.numeric_value != slot) {
      continue;
    }
    if (std::strcmp(spec.action_kind, "SELECT_AUTON_SLOT") == 0
        || std::strcmp(spec.action_kind, "RUN_AUTON_SLOT") == 0) {
      goodebot_dispatch_button(index);
      return;
    }
  }

  goodebot_status_line = std::string("Selected ") + goodebot_auton_title(slot);
}

inline int goodebot_auton_slot_at_point(int x, int y) {
  for (int slot = 1; slot <= 4; ++slot) {
    const int column = (slot - 1) % 2;
    const int row = (slot - 1) / 2;
    const int x0 = 22 + (column * 102);
    const int y0 = 100 + (row * 42);
    const int x1 = x0 + 94;
    const int y1 = y0 + 38;
    if (goodebot_point_inside(x, y, x0, y0, x1, y1)) {
      return slot;
    }
  }
  return 0;
}

inline bool goodebot_mode_pill_hit(int x, int y) {
  return goodebot_point_inside(x, y, 330, 42, 462, 76);
}

inline bool goodebot_save_sd_hit(int x, int y) {
  return goodebot_point_inside(x, y, 22, 184, 226, 226);
}

inline void goodebot_render_goodecode_home() {
  pros::screen::set_eraser(0x00091520);
  pros::screen::erase();

  const std::string projectTitle = goodebot_compact_text(GOODEBOT_SCREEN_PROJECT, 16);
  const std::string statusLine = goodebot_compact_text(goodebot_status_line, 34);
  const std::string connectionLine = goodebot_compact_text(goodebot_connection_summary_line(), 18);

  pros::screen::set_pen(0x00101A27);
  pros::screen::fill_rect(8, 36, 472, 232);
  pros::screen::set_pen(0x00284361);
  pros::screen::draw_rect(8, 36, 472, 232);

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(18, 44, 462, 76);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(18, 44, 462, 76);

  pros::screen::set_pen(0x000F5BA7);
  pros::screen::fill_rect(28, 50, 70, 92);
  pros::screen::set_pen(0x00F4D03F);
  pros::screen::draw_rect(28, 50, 70, 92);
  pros::screen::print(TEXT_MEDIUM_CENTER, 49, 66, "GC");

  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_MEDIUM, 82, 50, "%s", projectTitle.c_str());
  pros::screen::print(TEXT_SMALL, 84, 66, "%s", GOODEBOT_SCREEN_LANGUAGE);

  pros::screen::set_pen(goodebot_competition_mode ? 0x00C56CF0 : 0x0036D17D);
  pros::screen::fill_rect(330, 42, 462, 76);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::draw_rect(330, 42, 462, 76);
  pros::screen::print(TEXT_SMALL, 356, 54, "%s", goodebot_competition_mode ? "Competition" : "Practice");

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(18, 82, 230, 226);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(18, 82, 230, 226);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::print(TEXT_SMALL, 28, 88, "Tap Auton");

  for (int slot = 1; slot <= 4; ++slot) {
    const bool selected = goodebot_selected_auton_slot == slot;
    const bool declared = goodebot_auton_slot_declared(slot);
    const int column = (slot - 1) % 2;
    const int row = (slot - 1) / 2;
    const int x0 = 22 + (column * 102);
    const int y0 = 106 + (row * 42);
    const int x1 = x0 + 94;
    const int y1 = y0 + 34;
    const std::string slotTitle = declared
      ? goodebot_compact_text(goodebot_auton_title(slot), 8)
      : "Open";

    pros::screen::set_pen(selected ? 0x0036D17D : (declared ? 0x00203A52 : 0x00111824));
    pros::screen::fill_rect(x0, y0, x1, y1);
    pros::screen::set_pen(selected ? 0x0087F5B1 : 0x004C6982);
    pros::screen::draw_rect(x0, y0, x1, y1);
    pros::screen::set_pen(selected ? 0x00091520 : 0x00F7FBFF);
    pros::screen::print(TEXT_MEDIUM, x0 + 8, y0 + 8, "%d", slot);
    pros::screen::print(TEXT_SMALL, x0 + 34, y0 + 11, "%s", slotTitle.c_str());
  }

  pros::screen::set_pen(0x00203A52);
  pros::screen::fill_rect(22, 184, 226, 226);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::draw_rect(22, 184, 226, 226);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_MEDIUM, 58, 198, "Save Slot");

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(240, 82, 462, 154);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(240, 82, 462, 154);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::print(TEXT_SMALL, 250, 90, "Motors");
  const int visibleMotorCount = GOODEBOT_SCREEN_MOTOR_GROUP_COUNT < 3 ? GOODEBOT_SCREEN_MOTOR_GROUP_COUNT : 3;
  for (int index = 0; index < visibleMotorCount; ++index) {
    const auto& spec = GOODEBOT_SCREEN_MOTOR_GROUPS[index];
    const int y = 110 + (index * 13);
    pros::screen::set_pen(spec.active ? 0x0036D17D : 0x00D9534F);
    pros::screen::fill_circle(252, y + 5, 4);
    pros::screen::set_pen(0x00F7FBFF);
    pros::screen::print(TEXT_SMALL, 262, y, "%s", goodebot_compact_text(spec.title, 13).c_str());
    pros::screen::print(TEXT_SMALL, 360, y, "%s", goodebot_compact_text(spec.summary, 8).c_str());
  }

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(240, 162, 462, 226);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(240, 162, 462, 226);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::print(TEXT_SMALL, 250, 170, "Status");
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_SMALL, 250, 188, "%s", connectionLine.c_str());
  pros::screen::print(TEXT_SMALL, 250, 204, "%s", statusLine.c_str());
  const int visibleDeviceCount = GOODEBOT_SCREEN_DECLARED_DEVICE_COUNT < 1 ? GOODEBOT_SCREEN_DECLARED_DEVICE_COUNT : 1;
  for (int index = 0; index < visibleDeviceCount; ++index) {
    pros::screen::set_pen(0x00F7FBFF);
    pros::screen::print(TEXT_SMALL, 250, 220, "%s", goodebot_compact_text(GOODEBOT_SCREEN_DECLARED_DEVICES[index].label, 20).c_str());
  }

  goodebot_draw_page_switch_indicator(true);
}

inline void goodebot_render_info_page() {
  if (GOODEBOT_SCREEN_PREFER_MERGED_HOME) {
    goodebot_render_goodecode_home();
    return;
  }

  const std::string hardwareLineOne = goodebot_hardware_status_line(0);
  const std::string hardwareLineTwo = goodebot_hardware_status_line(1);
  const std::string connectionLine = goodebot_connection_summary_line();
  const std::string pageLine = goodebot_info_page_line();

  goodebot_draw_page_switch_indicator(true);
}

inline void goodebot_render_user_page() {
  const std::string sourceLabel = goodebot_compact_text(goodebot_sd_loader_source_label(), 24);
  const std::string loaderStatus = goodebot_compact_text(goodebot_sd_loader_status_line(), 28);
  const std::string projectTitle = goodebot_compact_text(GOODEBOT_SCREEN_PROJECT, 20);
  const bool sdInstalled = pros::usd::is_installed();
  const bool packagePresent = goodebot_sd_loader_package_present();
  const bool slotPresent = goodebot_sd_loader_slot_present();

  pros::screen::set_eraser(0x00091520);
  pros::screen::erase();
  pros::screen::set_pen(0x00101A27);
  pros::screen::fill_rect(8, 8, 472, 232);
  pros::screen::set_pen(0x00284361);
  pros::screen::draw_rect(8, 8, 472, 232);

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(18, 18, 462, 62);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(18, 18, 462, 62);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_MEDIUM, 28, 28, "Goodecode SD Loader");
  pros::screen::print(TEXT_SMALL, 28, 48, "%s", projectTitle.c_str());

  pros::screen::set_pen(sdInstalled ? 0x0036D17D : 0x00D9534F);
  pros::screen::fill_rect(356, 28, 452, 50);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::draw_rect(356, 28, 452, 50);
  pros::screen::print(TEXT_SMALL, 378, 36, "%s", sdInstalled ? "SD Ready" : "No SD");

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(18, 78, 226, 188);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(18, 78, 226, 188);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::print(TEXT_MEDIUM, 28, 90, "Loaded File");
  pros::screen::set_pen(packagePresent ? 0x0036D17D : 0x00F4B860);
  pros::screen::fill_circle(34, 124, 5);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_SMALL, 48, 118, "%s", sourceLabel.c_str());
  pros::screen::print(TEXT_SMALL, 28, 144, "Slot %d", goodebot_selected_auton_slot);
  pros::screen::print(TEXT_SMALL, 28, 162, "%s", slotPresent ? "Auton slot file OK" : "Slot file fallback");

  pros::screen::set_pen(0x00172A3F);
  pros::screen::fill_rect(240, 78, 462, 188);
  pros::screen::set_pen(0x00325473);
  pros::screen::draw_rect(240, 78, 462, 188);
  pros::screen::set_pen(0x008FD3FE);
  pros::screen::print(TEXT_MEDIUM, 250, 90, "How It Runs");
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_SMALL, 250, 116, "1. Loader starts");
  pros::screen::print(TEXT_SMALL, 250, 132, "2. Reads Goodecode file");
  pros::screen::print(TEXT_SMALL, 250, 148, "3. Runs selected auton");
  pros::screen::print(TEXT_SMALL, 250, 164, "4. Falls back if missing");

  pros::screen::set_pen(0x00111C2A);
  pros::screen::fill_rect(18, 198, 462, 224);
  pros::screen::set_pen(0x00F7FBFF);
  pros::screen::print(TEXT_SMALL, 28, 206, "%s", loaderStatus.c_str());
  pros::screen::print(TEXT_SMALL, 322, 206, "X home  Y save");

  std::string slotLine = std::string(GOODEBOT_SCREEN_LANGUAGE)
    + "  Slot "
    + std::to_string(goodebot_selected_auton_slot)
    + (goodebot_recording_enabled ? "  REC" : "  LIVE");
  std::string actionLine;
  if (GOODEBOT_SCREEN_BUTTON_COUNT > 0) {
    actionLine = GOODEBOT_SCREEN_BUTTONS[goodebot_active_button_index].title;
  }
  goodebot_draw_page_switch_indicator(false);
}

inline void goodebot_handle_touch_input() {
  const auto status = pros::screen::touch_status();
  if (status.release_count <= 0 || status.release_count == goodebot_last_touch_release_count) {
    return;
  }
  if (status.x < 0 || status.y < 0) {
    return;
  }

  goodebot_last_touch_release_count = status.release_count;

  if (goodebot_show_info_page) {
    if (GOODEBOT_SCREEN_PREFER_MERGED_HOME) {
      if (goodebot_mode_pill_hit(status.x, status.y)) {
        if (goodebot_match_control_active) {
          goodebot_status_line = "Field control active";
        } else if (goodebot_auton_selection_locked) {
          goodebot_status_line = "Match running";
        } else {
          goodebot_competition_mode = !goodebot_competition_mode;
          goodebot_status_line = goodebot_competition_mode ? "Competition mode on" : "Practice mode on";
        }
        goodebot_refresh_screen_state();
        return;
      }

      if (goodebot_save_sd_hit(status.x, status.y)) {
        goodebot_save_selected_slot_to_sd();
        goodebot_refresh_screen_state();
        return;
      }
    }

    if (GOODEBOT_SCREEN_HAS_USER_UI && goodebot_point_inside(status.x, status.y, 442, 6, 474, 34)) {
      goodebot_show_info_page = false;
      goodebot_refresh_screen_state();
      return;
    }

    if (GOODEBOT_SCREEN_PREFER_MERGED_HOME) {
      const int tappedSlot = goodebot_auton_slot_at_point(status.x, status.y);
      if (tappedSlot > 0) {
        goodebot_activate_auton_slot(tappedSlot);
        goodebot_refresh_screen_state();
      }
      return;
    }
    return;
  }

  if (GOODEBOT_SCREEN_HAS_USER_UI && goodebot_point_inside(status.x, status.y, 6, 6, 38, 34)) {
    goodebot_show_info_page = true;
    goodebot_refresh_screen_state();
  }
}

inline void goodebot_refresh_screen_state() {
  if (goodebot_show_info_page) {
    goodebot_render_info_page();
    return;
  }
  if (GOODEBOT_SCREEN_HAS_EXTERNAL_UI) {
    goodebot_draw_page_switch_indicator(false);
    return;
  }
  if (GOODEBOT_SCREEN_HAS_GOODECODE_UI) {
    goodebot_render_user_page();
    return;
  }
  goodebot_clear_page_switch_indicator();
}

inline void goodebot_shift_hardware_page(int delta) {
  const int pageCount = goodebot_hardware_page_count();
  if (pageCount <= 1) {
    return;
  }
  goodebot_hardware_page_index = (goodebot_hardware_page_index + delta + pageCount) % pageCount;
}

inline void goodebot_screen_refresh_task(void*) {
  while (true) {
    goodebot_handle_touch_input();
    if (goodebot_show_info_page) {
      goodebot_render_info_page();
    } else if (GOODEBOT_SCREEN_HAS_EXTERNAL_UI && GOODEBOT_SCREEN_HAS_USER_UI) {
      goodebot_draw_page_switch_indicator(false);
    }
    pros::delay(150);
  }
}

inline void goodebot_initialize_runtime() {
  if (!goodebot_screen_refresh_task_started) {
    static pros::Task goodebot_runtime_task(goodebot_screen_refresh_task, nullptr, "Goodebot UI");
    goodebot_screen_refresh_task_started = true;
  }
  goodebot_refresh_screen_state();
}

inline void goodebot_custom_button_callback(const char* function_name) {
  goodebot_status_line = function_name;
  goodebot_refresh_screen_state();
}

inline void goodebot_button_noop() {
  goodebot_refresh_screen_state();
}

\(generatedHandlers.isEmpty ? "" : generatedHandlers + "\n")

inline void goodebot_dispatch_button(int index) {
  switch (index) {
\(dispatchCases.isEmpty ? "    default: goodebot_button_noop(); break;" : dispatchCases + "\n    default: goodebot_button_noop(); break;")
  }
}

inline void goodebot_handle_controller_input(pros::Controller& controller) {
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = goodebot_competition_mode || goodebot_match_control_active;

  if (GOODEBOT_SCREEN_HAS_USER_UI && controller.get_digital_new_press(DIGITAL_X)) {
    goodebot_show_info_page = !goodebot_show_info_page;
    goodebot_refresh_screen_state();
  }

  if (goodebot_show_info_page) {
    if (GOODEBOT_SCREEN_PREFER_MERGED_HOME) {
      if (controller.get_digital_new_press(DIGITAL_LEFT) || controller.get_digital_new_press(DIGITAL_UP)) {
        goodebot_cycle_auton_slot(-1);
        goodebot_refresh_screen_state();
      }
      if (controller.get_digital_new_press(DIGITAL_RIGHT) || controller.get_digital_new_press(DIGITAL_DOWN)) {
        goodebot_cycle_auton_slot(1);
        goodebot_refresh_screen_state();
      }
      if (controller.get_digital_new_press(DIGITAL_A)) {
        goodebot_activate_auton_slot(goodebot_selected_auton_slot);
        goodebot_refresh_screen_state();
      }
      if (!goodebot_match_control_active && !goodebot_auton_selection_locked && controller.get_digital_new_press(DIGITAL_B)) {
        goodebot_competition_mode = !goodebot_competition_mode;
        goodebot_status_line = goodebot_competition_mode ? "Competition mode on" : "Practice mode on";
        goodebot_refresh_screen_state();
      }
      if (controller.get_digital_new_press(DIGITAL_Y)) {
        goodebot_save_selected_slot_to_sd();
        goodebot_refresh_screen_state();
      }
      return;
    }

    if (controller.get_digital_new_press(DIGITAL_UP)) {
      goodebot_shift_hardware_page(-1);
      goodebot_refresh_screen_state();
    }
    if (controller.get_digital_new_press(DIGITAL_DOWN)) {
      goodebot_shift_hardware_page(1);
      goodebot_refresh_screen_state();
    }
    return;
  }

  if (!GOODEBOT_SCREEN_HAS_EXTERNAL_UI && GOODEBOT_SCREEN_BUTTON_COUNT > 0) {
    const int goodebot_button_count_safe = GOODEBOT_SCREEN_BUTTON_COUNT > 0 ? GOODEBOT_SCREEN_BUTTON_COUNT : 1;
    if (controller.get_digital_new_press(DIGITAL_RIGHT)) {
      goodebot_active_button_index = (goodebot_active_button_index + 1) % goodebot_button_count_safe;
      goodebot_refresh_screen_state();
    }
    if (controller.get_digital_new_press(DIGITAL_LEFT)) {
      goodebot_active_button_index = (goodebot_active_button_index - 1 + goodebot_button_count_safe) % goodebot_button_count_safe;
      goodebot_refresh_screen_state();
    }
    if (controller.get_digital_new_press(DIGITAL_A)) {
      goodebot_dispatch_button(goodebot_active_button_index);
      goodebot_refresh_screen_state();
    }
  }
}
"""
    }

    private func generatedScreenLayoutJSONData(
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint
    ) -> Data? {
        GoodecodeCompiler
            .compileScreenArtifacts(projectName: projectName, buttons: blueprint.operatorButtons)
            .layoutJSONContents
            .data(using: .utf8)
    }

    private func writeGeneratedScreenLayoutArtifacts(
        at projectURL: URL,
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint,
        languageLabel: String = "Blocks",
        prefersMergedGoodecodeHome: Bool = false
    ) {
        let fm = FileManager.default
        let includeURL = projectURL.appendingPathComponent("include")
        let staticURL = projectURL.appendingPathComponent("static")
        let hasExternalUserInterface = projectHasExternalBrainUI(at: projectURL, projectName: projectName)

        do {
            try fm.createDirectory(at: includeURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: staticURL, withIntermediateDirectories: true)
            try generatedScreenLayoutHeaderContents(
                projectName: projectName,
                blueprint: blueprint,
                hasExternalUserInterface: hasExternalUserInterface,
                languageLabel: languageLabel,
                prefersMergedGoodecodeHome: prefersMergedGoodecodeHome
            )
                .write(to: includeURL.appendingPathComponent("goodebot_screen_layout.h"), atomically: true, encoding: .utf8)
            if let jsonData = generatedScreenLayoutJSONData(projectName: projectName, blueprint: blueprint) {
                try jsonData.write(to: staticURL.appendingPathComponent("goodebot_screen_layout.json"), options: .atomic)
            }
        } catch {
            appendLog("Failed writing screen layout artifacts for \(projectName): \(error.localizedDescription)")
        }
    }

    private func generatedStarterMainCpp(
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint
    ) -> String {
        let portsSummary = blueprint.ports
            .sorted { $0.port < $1.port }
            .filter { $0.deviceType != .none }
            .map { cfg in
                "// P\(cfg.port) \(cfg.deviceType.rawValue) group=\(cfg.group.rawValue) power=\(cfg.power) reversed=\(cfg.reversed)"
            }
            .joined(separator: "\n")
        let escapedProjectName = escapedCppString(projectName)

        return """
#include "main.h"
#include "goodebot_screen_layout.h"

void initialize() {
  pros::lcd::initialize();
  pros::lcd::set_text(0, "\(escapedProjectName)");
  goodebot_initialize_runtime();
}

void disabled() {}
void competition_initialize() {}
void autonomous() {}

void opcontrol() {
\(portsSummary.isEmpty ? "  // Configure motors from Goodebot wizard." : portsSummary)
  // X toggles between the Goodebot info page and any project UI.
  // On the info page, Up/Down scroll hardware status.
  // On the Goodecode page, Left/Right cycles the active button and A runs it.
  pros::Controller master(pros::E_CONTROLLER_MASTER);
  while (true) {
    goodebot_handle_controller_input(master);
    pros::delay(20);
  }
}
"""
    }

    private func fallbackProsProjectContents(projectName: String) -> String {
        """
{
  "target": "v5",
  "project_name": "\(projectName)",
  "template": "goodebot_wizard"
}
"""
    }

    private func fallbackImportedProsProjectContents(projectName: String) -> String {
        """
{
  "target": "v5",
  "project_name": "\(projectName)",
  "template": "vexcode_import"
}
"""
    }

    private func fallbackImportedMainHeaderContents() -> String {
        """
#pragma once

#if __has_include("api.h")
#include "api.h"
#else
#include <cstdint>

namespace pros {
namespace lcd {
inline void initialize() {}
inline void set_text(int, const char*) {}
}

inline void delay(std::uint32_t) {}

class Motor {
public:
  explicit Motor(int) {}
};
} // namespace pros
#endif
"""
    }

    private func shouldRefreshProsProjectFile(at projectURL: URL) -> Bool {
        let projectProsURL = projectURL.appendingPathComponent(prosProjectFileName)
        guard let data = try? Data(contentsOf: projectProsURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return true
        }
        if let template = object["template"] as? String, template == "goodebot_wizard" {
            return true
        }
        return object["templates"] == nil && object["kernel"] == nil
    }

    private func updateProsProjectMetadata(at projectURL: URL, projectName: String) {
        let projectProsURL = projectURL.appendingPathComponent(prosProjectFileName)
        guard let data = try? Data(contentsOf: projectProsURL),
              var object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }

        object["project_name"] = projectName
        guard let updated = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
              var text = String(data: updated, encoding: .utf8) else {
            return
        }
        if !text.hasSuffix("\n") {
            text.append("\n")
        }
        try? text.write(to: projectProsURL, atomically: true, encoding: .utf8)
    }

    private func scaffoldRelativePath(for entry: URL, under sourceRoot: URL) -> String {
        let rootCandidates = [
            sourceRoot.resolvingSymlinksInPath().standardizedFileURL.path,
            sourceRoot.standardizedFileURL.path,
            sourceRoot.path
        ]
        let entryCandidates = [
            entry.resolvingSymlinksInPath().standardizedFileURL.path,
            entry.standardizedFileURL.path,
            entry.path
        ]

        for rootPath in rootCandidates {
            let prefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
            for entryPath in entryCandidates where entryPath.hasPrefix(prefix) {
                return String(entryPath.dropFirst(prefix.count))
            }
        }

        return entry.lastPathComponent
    }

    private func repairedLegacyProsScaffoldEntryName(_ name: String) -> String? {
        guard name.hasPrefix("private"), name.count > "private".count else {
            return nil
        }
        let repaired = String(name.dropFirst("private".count))
        return repaired.isEmpty ? nil : repaired
    }

    @discardableResult
    private func repairLegacyPrivateProsScaffoldIfNeeded(at projectURL: URL) -> Bool {
        let fm = FileManager.default
        guard isDirectory(projectURL.path),
              let entries = try? fm.contentsOfDirectory(at: projectURL, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else {
            return false
        }

        let malformed = entries.compactMap { entry -> (URL, String)? in
            guard let repairedName = repairedLegacyProsScaffoldEntryName(entry.lastPathComponent) else {
                return nil
            }
            return (entry, repairedName)
        }

        guard !malformed.isEmpty else {
            return false
        }

        appendLog("Repairing malformed Goodecode scaffold filenames for \(projectURL.lastPathComponent).")
        var repairedAny = false

        for (entry, repairedName) in malformed {
            let destinationURL = projectURL.appendingPathComponent(repairedName)
            let isDirectoryEntry = (try? entry.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true

            do {
                if isDirectoryEntry {
                    try copyProsScaffoldContents(
                        from: entry,
                        to: destinationURL,
                        preserveExistingMainCpp: repairedName == "src"
                    )
                    try fm.removeItem(at: entry)
                } else if fm.fileExists(atPath: destinationURL.path) {
                    try fm.removeItem(at: entry)
                } else {
                    try fm.moveItem(at: entry, to: destinationURL)
                }
                repairedAny = true
            } catch {
                appendLog("Failed repairing malformed Goodecode scaffold entry \(entry.lastPathComponent): \(error.localizedDescription)")
            }
        }

        if repairedAny {
            appendLog("Malformed Goodecode scaffold repaired for \(projectURL.lastPathComponent).")
        }

        return repairedAny
    }

    private func copyProsScaffoldContents(
        from sourceRoot: URL,
        to destinationRoot: URL,
        replacing relativePathsToReplace: Set<String> = [],
        preserveExistingMainCpp: Bool
    ) throws {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: sourceRoot,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [],
            errorHandler: { _, _ in true }
        ) else {
            return
        }

        for case let entry as URL in enumerator {
            let resourceValues = try entry.resourceValues(forKeys: [.isDirectoryKey])
            let relativePath = scaffoldRelativePath(for: entry, under: sourceRoot)
            if relativePath.isEmpty {
                continue
            }

            let destinationURL = destinationRoot.appendingPathComponent(relativePath)
            if resourceValues.isDirectory == true {
                try fm.createDirectory(at: destinationURL, withIntermediateDirectories: true)
                continue
            }

            if preserveExistingMainCpp,
               relativePath == "src/main.cpp",
               fm.fileExists(atPath: destinationURL.path) {
                continue
            }

            let shouldReplace = relativePathsToReplace.contains(relativePath)
            if fm.fileExists(atPath: destinationURL.path) {
                guard shouldReplace else {
                    continue
                }
                try fm.removeItem(at: destinationURL)
            } else {
                let parent = destinationURL.deletingLastPathComponent()
                try fm.createDirectory(at: parent, withIntermediateDirectories: true)
            }

            try fm.copyItem(at: entry, to: destinationURL)
        }
    }

    private func runCommandCaptureSync(
        _ cmd: [String],
        cwd: String? = nil,
        timeoutSeconds: TimeInterval = 240,
        nonInteractive: Bool = false,
        extraEnv: [String: String] = [:]
    ) -> (Int32, String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: cmd.first ?? "")
        process.arguments = Array(cmd.dropFirst())

        var env = ProcessInfo.processInfo.environment
        if nonInteractive {
            env["GIT_TERMINAL_PROMPT"] = "0"
            env["GCM_INTERACTIVE"] = "Never"
            env["GH_PROMPT_DISABLED"] = "1"
            env["CI"] = "1"
        }
        for (key, value) in extraEnv {
            env[key] = value
        }
        process.environment = env
        if let cwd {
            process.currentDirectoryURL = URL(fileURLWithPath: cwd)
        }

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        let inputPipe = Pipe()
        process.standardInput = inputPipe
        inputPipe.fileHandleForWriting.closeFile()

        let outputLock = NSLock()
        var capturedOutput = ""

        do {
            try process.run()
        } catch {
            return (-1, "Failed: \(error.localizedDescription)")
        }

        let handle = pipe.fileHandleForReading
        handle.readabilityHandler = { fh in
            let data = fh.availableData
            guard !data.isEmpty,
                  let text = String(data: data, encoding: .utf8),
                  !text.isEmpty else {
                return
            }
            outputLock.lock()
            capturedOutput.append(text)
            outputLock.unlock()
        }

        let started = Date()
        var didTimeout = false
        while process.isRunning {
            if Date().timeIntervalSince(started) > timeoutSeconds {
                didTimeout = true
                process.terminate()
                let killDeadline = Date().addingTimeInterval(2.0)
                while process.isRunning && Date() < killDeadline {
                    Thread.sleep(forTimeInterval: 0.05)
                }
                if process.isRunning {
                    process.terminate()
                }
                break
            }
            Thread.sleep(forTimeInterval: 0.15)
        }

        process.waitUntilExit()
        handle.readabilityHandler = nil
        outputLock.lock()
        let output = capturedOutput
        outputLock.unlock()
        return (didTimeout ? -2 : process.terminationStatus, output)
    }

    @discardableResult
    private func installProsProjectScaffold(
        at projectURL: URL,
        projectName: String,
        preserveExistingMainCpp: Bool,
        replaceProjectFileIfNeeded: Bool
    ) -> Bool {
        let fm = FileManager.default

        do {
            try fm.createDirectory(at: projectURL, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating project folder for \(projectName): \(error.localizedDescription)")
            return false
        }

        guard let prosPath = prosExecutablePath() else {
            appendLog("Goodecode scaffold skipped for \(projectName): project tool not found.")
            return false
        }

        let tempRoot = fm.temporaryDirectory.appendingPathComponent("GoodebotProsScaffold-\(UUID().uuidString)")
        let scaffoldURL = tempRoot.appendingPathComponent(projectURL.lastPathComponent)
        defer {
            if fm.fileExists(atPath: tempRoot.path) {
                try? fm.removeItem(at: tempRoot)
                appendLog("Temporary Goodecode scaffold deleted for \(projectName).")
            }
        }

        do {
            try fm.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating temp scaffold folder for \(projectName): \(error.localizedDescription)")
            return false
        }

        let command = [prosPath, "c", "new-project", scaffoldURL.path, "v5", "--no-default-libs"]
        appendLog("$ pros c new-project \(projectURL.path) v5 --no-default-libs [\(projectName)]")
        let (status, output) = runCommandCaptureSync(
            command,
            cwd: tempRoot.path,
            timeoutSeconds: 120,
            extraEnv: prosExecutionEnvironment()
        )
        let trimmedOutput = output.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedOutput.isEmpty {
            appendLog(trimmedOutput)
        }
        guard status == 0 else {
            appendLog("Goodecode scaffold generation failed for \(projectName) (code \(status)).")
            return false
        }

        let replacePaths = replaceProjectFileIfNeeded && shouldRefreshProsProjectFile(at: projectURL)
            ? Set([prosProjectFileName])
            : []

        do {
            try copyProsScaffoldContents(
                from: scaffoldURL,
                to: projectURL,
                replacing: replacePaths,
                preserveExistingMainCpp: preserveExistingMainCpp
            )
            updateProsProjectMetadata(at: projectURL, projectName: projectName)
            appendLog("Goodecode scaffold ready for \(projectName): \(projectURL.path)")
            return true
        } catch {
            appendLog("Failed installing Goodecode scaffold for \(projectName): \(error.localizedDescription)")
            return false
        }
    }

    private func writeFallbackStarterProject(
        at projectURL: URL,
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint
    ) {
        let fm = FileManager.default
        let srcURL = projectURL.appendingPathComponent("src")
        do {
            try fm.createDirectory(at: srcURL, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating fallback starter project directory: \(projectName)")
            return
        }

        try? fallbackProsProjectContents(projectName: projectName)
            .write(to: projectURL.appendingPathComponent(prosProjectFileName), atomically: true, encoding: .utf8)
        try? generatedStarterMainCpp(projectName: projectName, blueprint: blueprint)
            .write(to: srcURL.appendingPathComponent("main.cpp"), atomically: true, encoding: .utf8)
        writeGeneratedScreenLayoutArtifacts(at: projectURL, projectName: projectName, blueprint: blueprint)
    }

    private func writeFallbackVEXcodeImportedProject(at projectURL: URL, projectName: String) {
        let fm = FileManager.default
        let srcURL = projectURL.appendingPathComponent("src")
        let includeURL = projectURL.appendingPathComponent("include")
        do {
            try fm.createDirectory(at: srcURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: includeURL, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed creating source fallback project directory: \(projectName)")
            return
        }

        try? fallbackImportedProsProjectContents(projectName: projectName)
            .write(to: projectURL.appendingPathComponent(prosProjectFileName), atomically: true, encoding: .utf8)
        try? fallbackImportedMainHeaderContents()
            .write(to: includeURL.appendingPathComponent("main.h"), atomically: true, encoding: .utf8)
    }

    private func writeStarterProject(
        at projectURL: URL,
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint
    ) {
        let scaffoldInstalled = installProsProjectScaffold(
            at: projectURL,
            projectName: projectName,
            preserveExistingMainCpp: false,
            replaceProjectFileIfNeeded: true
        )

        if !scaffoldInstalled {
            writeFallbackStarterProject(at: projectURL, projectName: projectName, blueprint: blueprint)
        }

        let srcURL = projectURL.appendingPathComponent("src")
        do {
            try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
            try generatedStarterMainCpp(projectName: projectName, blueprint: blueprint)
                .write(to: srcURL.appendingPathComponent("main.cpp"), atomically: true, encoding: .utf8)
            writeGeneratedScreenLayoutArtifacts(at: projectURL, projectName: projectName, blueprint: blueprint)
        } catch {
            appendLog("Failed writing starter source for \(projectName): \(error.localizedDescription)")
        }
    }

    private enum GoodecodeDeployMotorSlot {
        case driveLeft
        case driveRight
        case intake
        case outake
        case eject
    }

    private struct GoodecodeDeployBasicStep {
        let kind: String
        let value1: Int
        let value2: Int
        let value3: Int
    }

    private func signedGoodecodeDeployPort(_ port: Int, reversed: Bool) -> Int {
        reversed ? -abs(port) : abs(port)
    }

    private func uniqueSignedGoodecodeDeployPorts(_ ports: [Int]) -> [Int] {
        var seen = Set<Int>()
        return ports.filter { port in
            guard port != 0 else { return false }
            return seen.insert(port).inserted
        }
    }

    private func goodecodeDeployPortNumbers(
        for slot: GoodecodeDeployMotorSlot,
        blueprint: GoodebotWorkspaceBlueprint
    ) -> [Int] {
        let motorConfigs = blueprint.ports
            .filter { $0.deviceType == .motor }
            .sorted { $0.port < $1.port }
        let configByPort = Dictionary(uniqueKeysWithValues: motorConfigs.map { ($0.port, $0) })

        let basePorts: [Int] = {
            switch slot {
            case .driveLeft:
                return blueprint.driveLeftPorts.compactMap { port in
                    guard let config = configByPort[port] else { return nil }
                    return signedGoodecodeDeployPort(config.port, reversed: config.reversed)
                }
            case .driveRight:
                return blueprint.driveRightPorts.compactMap { port in
                    guard let config = configByPort[port] else { return nil }
                    return signedGoodecodeDeployPort(config.port, reversed: config.reversed)
                }
            case .intake:
                return motorConfigs
                    .filter { $0.group == .intake }
                    .map { signedGoodecodeDeployPort($0.port, reversed: $0.reversed) }
            case .outake:
                return motorConfigs
                    .filter { $0.group == .outake }
                    .map { signedGoodecodeDeployPort($0.port, reversed: $0.reversed) }
            case .eject:
                return motorConfigs
                    .filter { $0.group == .eject }
                    .map { signedGoodecodeDeployPort($0.port, reversed: $0.reversed) }
            }
        }()

        let sharedConfigs = motorConfigs.filter { $0.group == .shared }
        let sharedPorts: [Int] = sharedConfigs.flatMap { config in
            let bindings = blueprint.sharedMotorBindings.filter { $0.sharedPort == config.port }
            switch slot {
            case .driveLeft:
                return bindings
                    .filter { $0.targetSlot == .driveLeft }
                    .map { signedGoodecodeDeployPort(config.port, reversed: $0.reversed) }
            case .driveRight:
                return bindings
                    .filter { $0.targetSlot == .driveRight }
                    .map { signedGoodecodeDeployPort(config.port, reversed: $0.reversed) }
            case .intake:
                let matching = bindings.filter { $0.targetSlot == .intake }
                if !matching.isEmpty {
                    return matching.map { signedGoodecodeDeployPort(config.port, reversed: $0.reversed) }
                }
                if bindings.isEmpty {
                    return [signedGoodecodeDeployPort(config.port, reversed: config.effectiveSharedIntakeReversed)]
                }
                return []
            case .outake:
                let matching = bindings.filter { $0.targetSlot == .outake }
                if !matching.isEmpty {
                    return matching.map { signedGoodecodeDeployPort(config.port, reversed: $0.reversed) }
                }
                if bindings.isEmpty {
                    return [signedGoodecodeDeployPort(config.port, reversed: config.effectiveSharedOutakeReversed)]
                }
                return []
            case .eject:
                return bindings
                    .filter { $0.targetSlot == .eject }
                    .map { signedGoodecodeDeployPort(config.port, reversed: $0.reversed) }
            }
        }

        return uniqueSignedGoodecodeDeployPorts(basePorts + sharedPorts)
    }

    private func parsedGoodecodeDeployBasicSteps(from artifact: GoodecodeRuntimeArtifact) -> [GoodecodeDeployBasicStep] {
        artifact.basicSteps.compactMap { rawStep in
            let parts = rawStep.split(separator: ",", omittingEmptySubsequences: false)
            guard let first = parts.first else {
                return nil
            }
            let kind = first.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            guard !kind.isEmpty else {
                return nil
            }
            let values = parts.dropFirst().map { Int($0.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 }
            return GoodecodeDeployBasicStep(
                kind: kind,
                value1: values.count > 0 ? values[0] : 0,
                value2: values.count > 1 ? values[1] : 0,
                value3: values.count > 2 ? values[2] : 0
            )
        }
    }

    private func goodecodeDeployControllerDigital(_ button: ControllerButton?) -> String {
        guard let button else {
            return "false"
        }

        let digital: String
        switch button {
        case .l1:
            digital = "DIGITAL_L1"
        case .l2:
            digital = "DIGITAL_L2"
        case .r1:
            digital = "DIGITAL_R1"
        case .r2:
            digital = "DIGITAL_R2"
        case .a:
            digital = "DIGITAL_A"
        case .b:
            digital = "DIGITAL_B"
        case .x:
            digital = "DIGITAL_X"
        case .y:
            digital = "DIGITAL_Y"
        case .up:
            digital = "DIGITAL_UP"
        case .down:
            digital = "DIGITAL_DOWN"
        case .left:
            digital = "DIGITAL_LEFT"
        case .right:
            digital = "DIGITAL_RIGHT"
        }

        return "master.get_digital(\(digital))"
    }

    private func goodecodeDeployControllerButtonLiteral(_ button: ControllerButton?) -> String {
        guard let button else {
            return "GoodecodeControllerButton::none"
        }

        switch button {
        case .l1:
            return "GoodecodeControllerButton::l1"
        case .l2:
            return "GoodecodeControllerButton::l2"
        case .r1:
            return "GoodecodeControllerButton::r1"
        case .r2:
            return "GoodecodeControllerButton::r2"
        case .a:
            return "GoodecodeControllerButton::a"
        case .b:
            return "GoodecodeControllerButton::b"
        case .x:
            return "GoodecodeControllerButton::x"
        case .y:
            return "GoodecodeControllerButton::y"
        case .up:
            return "GoodecodeControllerButton::up"
        case .down:
            return "GoodecodeControllerButton::down"
        case .left:
            return "GoodecodeControllerButton::left"
        case .right:
            return "GoodecodeControllerButton::right"
        }
    }

    private func generatedGoodecodePortArray(named name: String, signedPorts: [Int]) -> String {
        if signedPorts.isEmpty {
            return "static const std::array<int, 0> \(name) = {};"
        }
        let literal = signedPorts.map(String.init).joined(separator: ", ")
        return "static const std::array<int, \(signedPorts.count)> \(name) = {\(literal)};"
    }

    private func generatedGoodecodePneumaticArray(named name: String, banks: [GoodebotPneumaticPort]) -> String {
        let normalizedBanks = GoodebotPneumaticPort.normalized(banks)
        if normalizedBanks.isEmpty {
            return "static const std::array<char, 0> \(name) = {};"
        }
        let literal = normalizedBanks.map { "'\($0.rawValue)'" }.joined(separator: ", ")
        return "static const std::array<char, \(normalizedBanks.count)> \(name) = {\(literal)};"
    }

    private func generatedGoodecodeDriveControlBlock(for blueprint: GoodebotWorkspaceBlueprint) -> String {
        switch blueprint.driveMode {
        case .tank:
            return """
    int leftPower = master.get_analog(ANALOG_LEFT_Y);
    int rightPower = master.get_analog(ANALOG_RIGHT_Y);
"""
        case .arcade2:
            return """
    const int forwardPower = master.get_analog(ANALOG_LEFT_Y);
    const int turnPower = master.get_analog(ANALOG_RIGHT_X);
    int leftPower = clamp127(forwardPower + turnPower);
    int rightPower = clamp127(forwardPower - turnPower);
"""
        case .dpad:
            return """
    int forwardPower = 0;
    if (master.get_digital(DIGITAL_UP)) {
      forwardPower = 100;
    } else if (master.get_digital(DIGITAL_DOWN)) {
      forwardPower = -100;
    }

    int turnPower = 0;
    if (master.get_digital(DIGITAL_RIGHT)) {
      turnPower = 90;
    } else if (master.get_digital(DIGITAL_LEFT)) {
      turnPower = -90;
    }

    int leftPower = clamp127(forwardPower + turnPower);
    int rightPower = clamp127(forwardPower - turnPower);
"""
        }
    }

    private func generatedGoodecodeDeployMainCpp(
        projectName: String,
        blueprint: GoodebotWorkspaceBlueprint,
        artifact: GoodecodeRuntimeArtifact
    ) -> String {
        let driveLeftPorts = goodecodeDeployPortNumbers(for: .driveLeft, blueprint: blueprint)
        let driveRightPorts = goodecodeDeployPortNumbers(for: .driveRight, blueprint: blueprint)
        let intakePorts = goodecodeDeployPortNumbers(for: .intake, blueprint: blueprint)
        let outtakePorts = goodecodeDeployPortNumbers(for: .outake, blueprint: blueprint)
        let ejectPorts = goodecodeDeployPortNumbers(for: .eject, blueprint: blueprint)
        let pneumaticBanks = GoodebotPneumaticPort.normalized(blueprint.pneumaticBanks)
        let steps = parsedGoodecodeDeployBasicSteps(from: artifact)
        let stepLines = steps.isEmpty
            ? "  {\"WAIT_MS\", 200, 0, 0}"
            : steps.map { step in
                "  {\"\(escapedCppString(step.kind))\", \(step.value1), \(step.value2), \(step.value3)}"
            }.joined(separator: ",\n")
        let driveControlBlock = generatedGoodecodeDriveControlBlock(for: blueprint)
        let intakeIn = goodecodeDeployControllerButtonLiteral(blueprint.controllerMapping[.intakeIn])
        let intakeOut = goodecodeDeployControllerButtonLiteral(blueprint.controllerMapping[.intakeOut])
        let outtakeOut = goodecodeDeployControllerButtonLiteral(blueprint.controllerMapping[.outakeOut])
        let outtakeIn = goodecodeDeployControllerButtonLiteral(blueprint.controllerMapping[.outakeIn])
        let eject = goodecodeDeployControllerButtonLiteral(blueprint.controllerMapping[.ejecting])
        let defaultDriveInverted = blueprint.driveInverted ? "true" : "false"

        return """
#include "main.h"
#include "goodebot_screen_layout.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cctype>
#include <cstdlib>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

namespace {
\(generatedGoodecodePortArray(named: "kDriveLeftPorts", signedPorts: driveLeftPorts))
\(generatedGoodecodePortArray(named: "kDriveRightPorts", signedPorts: driveRightPorts))
\(generatedGoodecodePortArray(named: "kIntakePorts", signedPorts: intakePorts))
\(generatedGoodecodePortArray(named: "kOuttakePorts", signedPorts: outtakePorts))
\(generatedGoodecodePortArray(named: "kEjectPorts", signedPorts: ejectPorts))
\(generatedGoodecodePneumaticArray(named: "kPneumaticBanks", banks: pneumaticBanks))

struct GoodecodeAutonStep {
  const char* kind;
  int value1;
  int value2;
  int value3;
};

struct GoodecodeRuntimeAutonStep {
  char kind[32];
  int value1;
  int value2;
  int value3;
};

static const std::array<GoodecodeAutonStep, \(max(steps.count, 1))> kGoodecodeAutonSteps = {{
\(stepLines)
}};
static constexpr int kGoodecodeCompetitionAutonMaxMs = 15000;
static constexpr int kGoodecodeRuntimeAutonMaxSteps = 96;

enum class GoodecodeControllerButton {
  none,
  l1,
  l2,
  r1,
  r2,
  a,
  b,
  x,
  y,
  up,
  down,
  left,
  right
};

std::vector<int> gDriveLeftPorts(kDriveLeftPorts.begin(), kDriveLeftPorts.end());
std::vector<int> gDriveRightPorts(kDriveRightPorts.begin(), kDriveRightPorts.end());
std::vector<int> gIntakePorts(kIntakePorts.begin(), kIntakePorts.end());
std::vector<int> gOuttakePorts(kOuttakePorts.begin(), kOuttakePorts.end());
std::vector<int> gEjectPorts(kEjectPorts.begin(), kEjectPorts.end());
GoodecodeControllerButton gIntakeInButton = \(intakeIn);
GoodecodeControllerButton gIntakeOutButton = \(intakeOut);
GoodecodeControllerButton gOuttakeOutButton = \(outtakeOut);
GoodecodeControllerButton gOuttakeInButton = \(outtakeIn);
GoodecodeControllerButton gEjectButton = \(eject);
bool gDriveInverted = \(defaultDriveInverted);
int gDriveSpeed = \(clampControllerSpeed(driveSpeed));
int gIntakeSpeed = \(clampControllerSpeed(intakeSpeed));
int gOuttakeSpeed = \(clampControllerSpeed(outakeSpeed));

int clamp127(int value) {
  return std::max(-127, std::min(127, value));
}

std::string goodecode_trim(const char* raw) {
  if (raw == nullptr) {
    return "";
  }
  std::string value(raw);
  const auto start = value.find_first_not_of(" \\t\\r\\n");
  if (start == std::string::npos) {
    return "";
  }
  const auto end = value.find_last_not_of(" \\t\\r\\n");
  return value.substr(start, end - start + 1);
}

std::string goodecode_upper(std::string value) {
  std::transform(value.begin(), value.end(), value.begin(), [](unsigned char ch) {
    return static_cast<char>(std::toupper(ch));
  });
  return value;
}

bool goodecode_truthy(const std::string& value) {
  const std::string upper = goodecode_upper(value);
  return upper == "1" || upper == "TRUE" || upper == "YES" || upper == "ON";
}

int goodecode_parse_int(const std::string& value, int fallback) {
  char* end = nullptr;
  const long parsed = std::strtol(value.c_str(), &end, 10);
  if (end == value.c_str()) {
    return fallback;
  }
  return static_cast<int>(parsed);
}

void goodecode_parse_key_value_line(const char* line, std::string& key, std::string& value) {
  key.clear();
  value.clear();
  if (line == nullptr) {
    return;
  }
  const char* equals = std::strchr(line, '=');
  if (equals == nullptr) {
    return;
  }
  std::string rawKey(line, static_cast<std::size_t>(equals - line));
  key = goodecode_upper(goodecode_trim(rawKey.c_str()));
  value = goodecode_trim(equals + 1);
}

void goodecode_append_unique_port(std::vector<int>& ports, int signedPort) {
  if (signedPort == 0) {
    return;
  }
  const int absPort = std::abs(signedPort);
  const auto existing = std::find_if(ports.begin(), ports.end(), [absPort](int candidate) {
    return std::abs(candidate) == absPort;
  });
  if (existing == ports.end()) {
    ports.push_back(signedPort);
  }
}

GoodecodeControllerButton goodecode_parse_controller_button(const std::string& rawValue, GoodecodeControllerButton fallback) {
  const std::string value = goodecode_upper(rawValue);
  if (value == "L1") { return GoodecodeControllerButton::l1; }
  if (value == "L2") { return GoodecodeControllerButton::l2; }
  if (value == "R1") { return GoodecodeControllerButton::r1; }
  if (value == "R2") { return GoodecodeControllerButton::r2; }
  if (value == "A") { return GoodecodeControllerButton::a; }
  if (value == "B") { return GoodecodeControllerButton::b; }
  if (value == "X") { return GoodecodeControllerButton::x; }
  if (value == "Y") { return GoodecodeControllerButton::y; }
  if (value == "UP") { return GoodecodeControllerButton::up; }
  if (value == "DOWN") { return GoodecodeControllerButton::down; }
  if (value == "LEFT") { return GoodecodeControllerButton::left; }
  if (value == "RIGHT") { return GoodecodeControllerButton::right; }
  if (value == "NONE" || value == "OFF") { return GoodecodeControllerButton::none; }
  return fallback;
}

bool goodecode_controller_button_pressed(pros::Controller& master, GoodecodeControllerButton button) {
  switch (button) {
  case GoodecodeControllerButton::l1:
    return master.get_digital(DIGITAL_L1);
  case GoodecodeControllerButton::l2:
    return master.get_digital(DIGITAL_L2);
  case GoodecodeControllerButton::r1:
    return master.get_digital(DIGITAL_R1);
  case GoodecodeControllerButton::r2:
    return master.get_digital(DIGITAL_R2);
  case GoodecodeControllerButton::a:
    return master.get_digital(DIGITAL_A);
  case GoodecodeControllerButton::b:
    return master.get_digital(DIGITAL_B);
  case GoodecodeControllerButton::x:
    return master.get_digital(DIGITAL_X);
  case GoodecodeControllerButton::y:
    return master.get_digital(DIGITAL_Y);
  case GoodecodeControllerButton::up:
    return master.get_digital(DIGITAL_UP);
  case GoodecodeControllerButton::down:
    return master.get_digital(DIGITAL_DOWN);
  case GoodecodeControllerButton::left:
    return master.get_digital(DIGITAL_LEFT);
  case GoodecodeControllerButton::right:
    return master.get_digital(DIGITAL_RIGHT);
  case GoodecodeControllerButton::none:
    return false;
  }
  return false;
}

void goodecode_reset_sd_configuration_to_defaults() {
  gDriveLeftPorts.assign(kDriveLeftPorts.begin(), kDriveLeftPorts.end());
  gDriveRightPorts.assign(kDriveRightPorts.begin(), kDriveRightPorts.end());
  gIntakePorts.assign(kIntakePorts.begin(), kIntakePorts.end());
  gOuttakePorts.assign(kOuttakePorts.begin(), kOuttakePorts.end());
  gEjectPorts.assign(kEjectPorts.begin(), kEjectPorts.end());
  gIntakeInButton = \(intakeIn);
  gIntakeOutButton = \(intakeOut);
  gOuttakeOutButton = \(outtakeOut);
  gOuttakeInButton = \(outtakeIn);
  gEjectButton = \(eject);
  gDriveInverted = \(defaultDriveInverted);
  gDriveSpeed = \(clampControllerSpeed(driveSpeed));
  gIntakeSpeed = \(clampControllerSpeed(intakeSpeed));
  gOuttakeSpeed = \(clampControllerSpeed(outakeSpeed));
}

void goodecode_load_port_map_from_sd() {
  std::FILE* file = std::fopen("/usd/\(portMapFileName)", "r");
  if (file == nullptr) {
    return;
  }

  std::vector<int> leftPorts;
  std::vector<int> rightPorts;
  std::vector<int> intakePorts;
  std::vector<int> outtakePorts;
  std::vector<int> ejectPorts;
  char line[128] = {};
  while (std::fgets(line, sizeof(line), file) != nullptr) {
    const char* cursor = line;
    while (*cursor == ' ' || *cursor == '\\t') {
      ++cursor;
    }
    if (*cursor == '\\0' || *cursor == '#' || *cursor == '\\n' || *cursor == '\\r') {
      continue;
    }

    std::string key;
    std::string value;
    goodecode_parse_key_value_line(cursor, key, value);
    const int signedPort = goodecode_parse_int(value, 0);
    if (key == "LEFT_OUTER_1" || key == "LEFT_OUTER_2" || key == "LEFT_MIDDLE") {
      goodecode_append_unique_port(leftPorts, signedPort);
    } else if (key == "RIGHT_OUTER_1" || key == "RIGHT_OUTER_2" || key == "RIGHT_MIDDLE") {
      goodecode_append_unique_port(rightPorts, signedPort);
    } else if (key == "INTAKE" || key == "SHARED_INTAKE") {
      goodecode_append_unique_port(intakePorts, signedPort);
    } else if (key == "OUTTAKE" || key == "OUTAKE" || key == "SHARED_OUTTAKE" || key == "SHARED_OUTAKE") {
      goodecode_append_unique_port(outtakePorts, signedPort);
    } else if (key == "EJECT") {
      goodecode_append_unique_port(ejectPorts, signedPort);
    }
  }
  std::fclose(file);

  gDriveLeftPorts = leftPorts;
  gDriveRightPorts = rightPorts;
  gIntakePorts = intakePorts;
  gOuttakePorts = outtakePorts;
  gEjectPorts = ejectPorts;
}

void goodecode_load_controller_mapping_from_sd() {
  std::FILE* file = std::fopen("/usd/\(controllerMappingFileName)", "r");
  if (file == nullptr) {
    return;
  }

  char line[128] = {};
  while (std::fgets(line, sizeof(line), file) != nullptr) {
    const char* cursor = line;
    while (*cursor == ' ' || *cursor == '\\t') {
      ++cursor;
    }
    if (*cursor == '\\0' || *cursor == '#' || *cursor == '\\n' || *cursor == '\\r') {
      continue;
    }

    std::string key;
    std::string value;
    goodecode_parse_key_value_line(cursor, key, value);
    if (key == "DRIVE_INVERT" || key == "DRIVE_INVERTED") {
      gDriveInverted = goodecode_truthy(value);
    } else if (key == "DRIVE_SPEED") {
      gDriveSpeed = clamp127(goodecode_parse_int(value, gDriveSpeed));
    } else if (key == "INTAKE_SPEED") {
      gIntakeSpeed = clamp127(goodecode_parse_int(value, gIntakeSpeed));
    } else if (key == "OUTAKE_SPEED" || key == "OUTTAKE_SPEED") {
      gOuttakeSpeed = clamp127(goodecode_parse_int(value, gOuttakeSpeed));
    } else if (key == "INTAKE_IN") {
      gIntakeInButton = goodecode_parse_controller_button(value, gIntakeInButton);
    } else if (key == "INTAKE_OUT") {
      gIntakeOutButton = goodecode_parse_controller_button(value, gIntakeOutButton);
    } else if (key == "OUTAKE_OUT" || key == "OUTTAKE_OUT") {
      gOuttakeOutButton = goodecode_parse_controller_button(value, gOuttakeOutButton);
    } else if (key == "OUTAKE_IN" || key == "OUTTAKE_IN") {
      gOuttakeInButton = goodecode_parse_controller_button(value, gOuttakeInButton);
    } else if (key == "EJECT" || key == "EJECTING") {
      gEjectButton = goodecode_parse_controller_button(value, gEjectButton);
    }
  }
  std::fclose(file);
}

void goodecode_load_sd_configuration() {
  goodecode_reset_sd_configuration_to_defaults();
  goodecode_load_port_map_from_sd();
  goodecode_load_controller_mapping_from_sd();
}

int goodecode_auton_remaining_ms(int elapsed_ms) {
  return std::max(0, kGoodecodeCompetitionAutonMaxMs - elapsed_ms);
}

bool goodecode_auton_delay(int requested_ms, int& elapsed_ms) {
  const int duration_ms = std::max(0, std::min(requested_ms, goodecode_auton_remaining_ms(elapsed_ms)));
  if (duration_ms <= 0) {
    goodebot_status_line = "Auton time limit";
    return false;
  }

  pros::delay(duration_ms);
  elapsed_ms += duration_ms;
  if (elapsed_ms >= kGoodecodeCompetitionAutonMaxMs) {
    goodebot_status_line = "Auton time limit";
    return false;
  }
  return true;
}

template <std::size_t N>
void apply_port_group(const std::array<int, N>& ports, int power) {
  const int clipped = clamp127(power);
  for (const int signed_port : ports) {
    pros::Motor motor(signed_port);
    motor.move(clipped);
  }
}

void apply_port_group(const std::vector<int>& ports, int power) {
  const int clipped = clamp127(power);
  for (const int signed_port : ports) {
    pros::Motor motor(signed_port);
    motor.move(clipped);
  }
}

void set_drive(int left, int right) {
  apply_port_group(gDriveLeftPorts, left);
  apply_port_group(gDriveRightPorts, right);
}

void set_intake(int power) {
  apply_port_group(gIntakePorts, power);
}

void set_outtake(int power) {
  apply_port_group(gOuttakePorts, power);
}

void set_eject(int power) {
  apply_port_group(gEjectPorts, power);
}

template <std::size_t N>
void apply_pneumatic_group(const std::array<char, N>& banks, bool enabled) {
  for (const char bank : banks) {
    pros::adi::DigitalOut output(bank);
    output.set_value(enabled);
  }
}

void set_pneumatics(bool enabled) {
  apply_pneumatic_group(kPneumaticBanks, enabled);
}

void stop_mechanisms() {
  set_intake(0);
  set_outtake(0);
  set_eject(0);
}

void stop_all_motion() {
  set_drive(0, 0);
  stop_mechanisms();
}

bool goodecode_sd_ready = false;

bool goodecode_required_sd_data_present() {
  if (!pros::usd::is_installed()) {
    goodebot_status_line = "Insert SD card";
    return false;
  }
  if (!goodebot_file_exists_on_sd("/usd/\(personilizationFileName)")) {
    goodebot_status_line = "Missing personilization";
    return false;
  }
  if (!goodebot_file_exists_on_sd("/usd/\(portMapFileName)")) {
    goodebot_status_line = "Missing port map";
    return false;
  }
  if (!goodebot_file_exists_on_sd("/usd/\(controllerMappingFileName)")) {
    goodebot_status_line = "Missing controls map";
    return false;
  }
  if (!goodebot_sd_loader_package_present()
      && !goodebot_sd_loader_legacy_runtime_present()
      && !goodebot_sd_loader_slot_present()) {
    goodebot_status_line = "Missing Goodecode";
    return false;
  }
  goodecode_load_sd_configuration();
  return true;
}

double goodecode_pose_x_in = 72.0;
double goodecode_pose_y_in = 72.0;
double goodecode_pose_heading_deg = 0.0;

void turn_to_heading(int target_heading, int& elapsed_ms);

double goodecode_normalize_heading(double heading) {
  while (heading >= 360.0) {
    heading -= 360.0;
  }
  while (heading < 0.0) {
    heading += 360.0;
  }
  return heading;
}

double goodecode_shortest_heading_delta(double target, double current) {
  double delta = target - current;
  while (delta > 180.0) {
    delta -= 360.0;
  }
  while (delta < -180.0) {
    delta += 360.0;
  }
  return delta;
}

int goodecode_drive_duration_ms(double distance_in) {
  return std::max(120, std::min(4200, static_cast<int>(std::abs(distance_in) * 32.0)));
}

void goodecode_set_pose(int x_in, int y_in, int heading_deg) {
  goodecode_pose_x_in = static_cast<double>(x_in);
  goodecode_pose_y_in = static_cast<double>(y_in);
  goodecode_pose_heading_deg = goodecode_normalize_heading(static_cast<double>(heading_deg));
}

void goodecode_drive_distance(double distance_in, int power, int& elapsed_ms) {
  const int signed_power = distance_in < 0 ? -std::abs(power) : std::abs(power);
  const int duration_ms = goodecode_drive_duration_ms(distance_in);
  set_drive(clamp127(signed_power), clamp127(signed_power));
  const bool completed = goodecode_auton_delay(duration_ms, elapsed_ms);
  set_drive(0, 0);
  if (completed) {
    const double radians = goodecode_pose_heading_deg * 3.14159265358979323846 / 180.0;
    goodecode_pose_x_in += std::cos(radians) * distance_in;
    goodecode_pose_y_in += std::sin(radians) * distance_in;
  }
}

void goodecode_drive_to_point(int x_in, int y_in, int power, int& elapsed_ms) {
  const double dx = static_cast<double>(x_in) - goodecode_pose_x_in;
  const double dy = static_cast<double>(y_in) - goodecode_pose_y_in;
  const double heading = goodecode_normalize_heading(std::atan2(dy, dx) * 180.0 / 3.14159265358979323846);
  const double distance = std::sqrt((dx * dx) + (dy * dy));
  turn_to_heading(static_cast<int>(std::round(heading)), elapsed_ms);
  goodecode_drive_distance(distance, power, elapsed_ms);
  goodecode_pose_x_in = static_cast<double>(x_in);
  goodecode_pose_y_in = static_cast<double>(y_in);
}

void goodecode_arc_drive(int radius_in, int degrees, int power, int& elapsed_ms) {
  const double radius = std::max(4.0, std::abs(static_cast<double>(radius_in)));
  const double arc_length = radius * std::abs(static_cast<double>(degrees)) * 3.14159265358979323846 / 180.0;
  const int duration_ms = goodecode_drive_duration_ms(arc_length);
  const int speed = std::max(25, std::min(127, std::abs(power)));
  const bool clockwise = degrees >= 0;
  const int inside = std::max(10, speed / 2);
  set_drive(clockwise ? inside : speed, clockwise ? speed : inside);
  const bool completed = goodecode_auton_delay(duration_ms, elapsed_ms);
  set_drive(0, 0);
  if (completed) {
    goodecode_pose_heading_deg = goodecode_normalize_heading(goodecode_pose_heading_deg + static_cast<double>(degrees));
  }
}

void turn_to_heading(int target_heading, int& elapsed_ms) {
  int delta = static_cast<int>(std::round(goodecode_shortest_heading_delta(
    static_cast<double>(target_heading),
    goodecode_pose_heading_deg
  )));
  while (delta > 180) {
    delta -= 360;
  }
  while (delta < -180) {
    delta += 360;
  }

  if (delta == 0) {
    return;
  }

  const int turn_power = delta > 0 ? 72 : -72;
  const int duration_ms = std::max(120, std::min(2200, std::abs(delta) * 7));
  set_drive(turn_power, -turn_power);
  const bool completed = goodecode_auton_delay(duration_ms, elapsed_ms);
  set_drive(0, 0);
  if (completed) {
    goodecode_pose_heading_deg = goodecode_normalize_heading(static_cast<double>(target_heading));
  }
}

void goodecode_copy_kind(char* destination, const char* source) {
  if (destination == nullptr) {
    return;
  }
  destination[0] = '\\0';
  if (source == nullptr) {
    return;
  }

  std::size_t start = 0;
  while (source[start] == ' ' || source[start] == '\\t') {
    ++start;
  }

  std::size_t length = 0;
  while (source[start + length] != '\\0' && length < 31) {
    destination[length] = source[start + length];
    ++length;
  }

  while (length > 0) {
    const char ch = destination[length - 1];
    if (ch == ' ' || ch == '\\t' || ch == '\\r' || ch == '\\n') {
      --length;
      continue;
    }
    break;
  }
  destination[length] = '\\0';
}

bool goodecode_parse_basic_line(const char* line, GoodecodeRuntimeAutonStep& step) {
  if (line == nullptr) {
    return false;
  }

  const char* cursor = line;
  while (*cursor == ' ' || *cursor == '\\t') {
    ++cursor;
  }
  if (*cursor == '\\0' || *cursor == '\\n' || *cursor == '\\r' || *cursor == '#' || *cursor == '[') {
    return false;
  }

  char kind[32] = {};
  int value1 = 0;
  int value2 = 0;
  int value3 = 0;
  const int parsed = std::sscanf(cursor, " %31[^,],%d,%d,%d", kind, &value1, &value2, &value3);
  if (parsed < 1) {
    return false;
  }

  goodecode_copy_kind(step.kind, kind);
  if (step.kind[0] == '\\0') {
    return false;
  }

  step.value1 = parsed > 1 ? value1 : 0;
  step.value2 = parsed > 2 ? value2 : 0;
  step.value3 = parsed > 3 ? value3 : 0;
  return true;
}

std::vector<GoodecodeRuntimeAutonStep> goodecode_load_steps_from_file(const char* path, bool requireBasicSection) {
  std::vector<GoodecodeRuntimeAutonStep> steps;
  if (path == nullptr) {
    return steps;
  }

  std::FILE* file = std::fopen(path, "r");
  if (file == nullptr) {
    return steps;
  }

  bool inBasicSection = !requireBasicSection;
  char line[128] = {};
  while (static_cast<int>(steps.size()) < kGoodecodeRuntimeAutonMaxSteps && std::fgets(line, sizeof(line), file) != nullptr) {
    const char* cursor = line;
    while (*cursor == ' ' || *cursor == '\\t') {
      ++cursor;
    }
    if (*cursor == '[') {
      inBasicSection = std::strncmp(cursor, "[BASIC]", 7) == 0;
      continue;
    }
    if (!inBasicSection) {
      continue;
    }

    GoodecodeRuntimeAutonStep step = {};
    if (goodecode_parse_basic_line(line, step)) {
      steps.push_back(step);
    }
  }

  std::fclose(file);
  return steps;
}

std::vector<GoodecodeRuntimeAutonStep> goodecode_load_sd_auton_steps(int slot) {
  std::vector<GoodecodeRuntimeAutonStep> steps;
  if (!pros::usd::is_installed()) {
    return steps;
  }

  steps = goodecode_load_steps_from_file("/usd/goodecode_runtime.gcrun", true);
  if (!steps.empty()) {
    return steps;
  }

  steps = goodecode_load_steps_from_file("/usd/goodebot_runtime.txt", true);
  if (!steps.empty()) {
    return steps;
  }

  const int resolvedSlot = std::max(1, std::min(8, slot));
  char path[48] = {};
  std::snprintf(path, sizeof(path), "/usd/auton_plans_slot%d.txt", resolvedSlot);
  return goodecode_load_steps_from_file(path, false);
}

bool run_goodecode_step(const char* kind, int value1, int value2, int value3, int& elapsed_ms) {
  if (elapsed_ms >= kGoodecodeCompetitionAutonMaxMs) {
    goodebot_status_line = "Auton time limit";
    return false;
  }

  if (std::strcmp(kind, "WAIT_MS") == 0) {
    return goodecode_auton_delay(std::max(20, value1), elapsed_ms);
  }

  if (std::strcmp(kind, "DRIVE_MS") == 0) {
    const int power = clamp127(value1);
    const int duration_ms = std::max(40, value2);
    set_drive(power, power);
    const bool completed = goodecode_auton_delay(duration_ms, elapsed_ms);
    set_drive(0, 0);
    return completed;
  }

  if (std::strcmp(kind, "TURN_HEADING") == 0) {
    turn_to_heading(value1, elapsed_ms);
    return true;
  }

  if (std::strcmp(kind, "SWING_TURN") == 0) {
    const int speed = value2 == 0 ? 70 : std::abs(value2);
    const int duration_ms = std::max(120, std::min(2200, std::abs(value1) * 9));
    if (value1 >= 0) {
      set_drive(speed, 0);
    } else {
      set_drive(0, speed);
    }
    const bool completed = goodecode_auton_delay(duration_ms, elapsed_ms);
    set_drive(0, 0);
    if (completed) {
      goodecode_pose_heading_deg = goodecode_normalize_heading(goodecode_pose_heading_deg + static_cast<double>(value1));
    }
    return completed;
  }

  if (std::strcmp(kind, "SET_POSE") == 0) {
    goodecode_set_pose(value1, value2, value3);
    return true;
  }

  if (std::strcmp(kind, "DRIVE_TO_POINT") == 0) {
    goodecode_drive_to_point(value1, value2, value3 == 0 ? 80 : value3, elapsed_ms);
    return true;
  }

  if (std::strcmp(kind, "TURN_TO_HEADING") == 0) {
    turn_to_heading(value1, elapsed_ms);
    return true;
  }

  if (std::strcmp(kind, "ARC") == 0) {
    goodecode_arc_drive(value1, value2, value3 == 0 ? 70 : value3, elapsed_ms);
    return true;
  }

  if (std::strcmp(kind, "ARC_TO_POINT") == 0) {
    goodecode_drive_to_point(value1, value2, 70, elapsed_ms);
    return true;
  }

  if (std::strcmp(kind, "INTAKE_ON") == 0) {
    set_intake(127);
    return true;
  }
  if (std::strcmp(kind, "INTAKE_OFF") == 0) {
    set_intake(0);
    return true;
  }
  if (std::strcmp(kind, "OUTTAKE_ON") == 0) {
    set_outtake(127);
    return true;
  }
  if (std::strcmp(kind, "OUTTAKE_OFF") == 0) {
    set_outtake(0);
    return true;
  }
  if (std::strcmp(kind, "PNEUMATIC_ON") == 0) {
    set_pneumatics(true);
    return true;
  }
  if (std::strcmp(kind, "PNEUMATIC_OFF") == 0) {
    set_pneumatics(false);
    return true;
  }

  return true;
}

void run_goodecode_autonomous() {
  int elapsed_ms = 0;
  if (!goodecode_required_sd_data_present()) {
    stop_all_motion();
    goodebot_refresh_screen_state();
    return;
  }

  const auto sdSteps = goodecode_load_sd_auton_steps(goodebot_selected_auton_slot);
  if (!sdSteps.empty()) {
    goodebot_status_line = std::string("SD auton slot ") + std::to_string(goodebot_selected_auton_slot);
    goodebot_refresh_screen_state();
    for (const auto& step : sdSteps) {
      if (!run_goodecode_step(step.kind, step.value1, step.value2, step.value3, elapsed_ms)) {
        break;
      }
    }
  } else {
    goodebot_status_line = "No SD auton data";
    goodebot_refresh_screen_state();
  }

  set_drive(0, 0);
  stop_mechanisms();
}
}  // namespace

void initialize() {
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = goodebot_match_control_active;
  goodebot_load_selected_slot_from_sd();
  goodebot_match_started = false;
  goodebot_auton_selection_locked = false;
  goodebot_initialize_runtime();
  goodecode_sd_ready = goodecode_required_sd_data_present();
  if (goodecode_sd_ready) {
    goodebot_status_line = "Goodecode ready";
  } else {
    stop_all_motion();
  }
  goodebot_refresh_screen_state();
}

void disabled() {
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = goodebot_competition_mode || goodebot_match_control_active;
  goodebot_auton_selection_locked = goodebot_match_started;
  goodebot_status_line = "Disabled";
  stop_all_motion();
  goodebot_refresh_screen_state();
}

void competition_initialize() {
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = true;
  goodebot_load_selected_slot_from_sd();
  goodebot_match_started = false;
  goodebot_auton_selection_locked = false;
  goodecode_sd_ready = goodecode_required_sd_data_present();
  if (goodecode_sd_ready) {
    goodebot_status_line = std::string("Ready slot ") + std::to_string(goodebot_selected_auton_slot);
  }
  stop_all_motion();
  goodebot_refresh_screen_state();
}

void autonomous() {
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = goodebot_competition_mode || goodebot_match_control_active;
  goodebot_match_started = true;
  goodebot_auton_selection_locked = true;
  goodecode_sd_ready = goodecode_required_sd_data_present();
  if (!goodecode_sd_ready) {
    stop_all_motion();
    goodebot_refresh_screen_state();
    return;
  }
  goodebot_status_line = std::string("Running slot ") + std::to_string(goodebot_selected_auton_slot);
  goodebot_refresh_screen_state();
  run_goodecode_autonomous();
  stop_all_motion();
}

void opcontrol() {
  pros::Controller master(pros::E_CONTROLLER_MASTER);
  goodebot_match_control_active = pros::competition::is_connected();
  goodebot_competition_mode = goodebot_competition_mode || goodebot_match_control_active;
  goodebot_match_started = true;
  goodebot_auton_selection_locked = true;
  goodecode_sd_ready = goodecode_required_sd_data_present();
  if (goodecode_sd_ready) {
    goodebot_status_line = "Driver control";
  } else {
    stop_all_motion();
  }
  goodebot_refresh_screen_state();
  while (true) {
    goodebot_match_control_active = pros::competition::is_connected();
    goodebot_competition_mode = goodebot_competition_mode || goodebot_match_control_active;

    if (!goodecode_sd_ready || !pros::usd::is_installed()) {
      goodecode_sd_ready = goodecode_required_sd_data_present();
      stop_all_motion();
      goodebot_refresh_screen_state();
      pros::delay(250);
      continue;
    }

    if (pros::competition::is_disabled()) {
      stop_all_motion();
      goodebot_status_line = "Disabled";
      goodebot_handle_controller_input(master);
      pros::delay(20);
      continue;
    }

\(driveControlBlock)    if (gDriveInverted) {
      leftPower = -leftPower;
      rightPower = -rightPower;
    }
    leftPower = clamp127((leftPower * gDriveSpeed) / 127);
    rightPower = clamp127((rightPower * gDriveSpeed) / 127);
    set_drive(leftPower, rightPower);

    int intakePower = 0;
    if (goodecode_controller_button_pressed(master, gIntakeInButton)) {
      intakePower = gIntakeSpeed;
    } else if (goodecode_controller_button_pressed(master, gIntakeOutButton)) {
      intakePower = -gIntakeSpeed;
    }

    int outtakePower = 0;
    if (goodecode_controller_button_pressed(master, gOuttakeOutButton)) {
      outtakePower = gOuttakeSpeed;
    } else if (goodecode_controller_button_pressed(master, gOuttakeInButton)) {
      outtakePower = -gOuttakeSpeed;
    }

    const int ejectPower = goodecode_controller_button_pressed(master, gEjectButton) ? 127 : 0;

    set_intake(intakePower);
    set_outtake(outtakePower);
    set_eject(ejectPower);
    goodebot_handle_controller_input(master);
    pros::delay(20);
  }
}
"""
    }

    private func writeGoodecodeRuntimeSupportFiles(
        at projectURL: URL,
        slot: Int,
        preview: String,
        artifact: GoodecodeRuntimeArtifact
    ) throws {
        let staticURL = projectURL.appendingPathComponent("static", isDirectory: true)
        let runtimeURL = projectURL.appendingPathComponent("runtime", isDirectory: true)
        try FileManager.default.createDirectory(at: staticURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: runtimeURL, withIntermediateDirectories: true)

        let resolvedSlot = max(1, min(8, slot))
        let basicPayload = "[BASIC]\n" + artifact.basicSteps.joined(separator: "\n") + "\n"
        try basicPayload.write(
            to: staticURL.appendingPathComponent("auton_plans_slot\(resolvedSlot).txt"),
            atomically: true,
            encoding: .utf8
        )
        try "\(resolvedSlot)\n".write(
            to: staticURL.appendingPathComponent("auton_slot.txt"),
            atomically: true,
            encoding: .utf8
        )
        try preview.write(
            to: staticURL.appendingPathComponent("goodecode_runtime.gcrun"),
            atomically: true,
            encoding: .utf8
        )
        try preview.write(
            to: runtimeURL.appendingPathComponent("goodebot_runtime.txt"),
            atomically: true,
            encoding: .utf8
        )
        try preview.write(
            to: runtimeURL.appendingPathComponent("goodecode_runtime.gcrun"),
            atomically: true,
            encoding: .utf8
        )
    }

    private func emptyWizardPortMap(imuPort: Int) -> PortMap {
        var map = PortMap()
        map.leftOuter1 = PortValue(value: 0, reversed: false)
        map.leftOuter2 = PortValue(value: 0, reversed: false)
        map.leftMiddle = PortValue(value: 0, reversed: false)
        map.rightOuter1 = PortValue(value: 0, reversed: false)
        map.rightOuter2 = PortValue(value: 0, reversed: false)
        map.rightMiddle = PortValue(value: 0, reversed: false)
        map.intakeLeft = PortValue(value: 0, reversed: false)
        map.intakeRight = PortValue(value: 0, reversed: false)
        map.sharedMotor = PortValue(value: 0, reversed: false)
        map.sharedMotorOutakeReversed = false
        map.eject = PortValue(value: 0, reversed: false)
        map.pneumatic = PortValue(value: 0, reversed: false)
        map.pneumaticBanks = []
        map.imu = imuPort
        return map
    }

    private func wizardPortMap(from blueprint: GoodebotWorkspaceBlueprint) -> PortMap {
        let drive = blueprint.ports
            .filter { $0.deviceType == .motor && $0.group == .drive }
            .sorted { $0.port < $1.port }
        let intake = blueprint.ports
            .filter { $0.deviceType == .motor && $0.group == .intake }
            .sorted { $0.port < $1.port }
        let outake = blueprint.ports
            .filter { $0.deviceType == .motor && $0.group == .outake }
            .sorted { $0.port < $1.port }
        let eject = blueprint.ports
            .filter { $0.deviceType == .motor && $0.group == .eject }
            .sorted { $0.port < $1.port }
        let shared = blueprint.ports
            .filter { $0.deviceType == .motor && $0.group == .shared }
            .sorted { $0.port < $1.port }

        let driveByPort = Dictionary(uniqueKeysWithValues: drive.map { ($0.port, $0) })
        let imu = min(max(blueprint.imuPort, 0), 21)
        var generated = emptyWizardPortMap(imuPort: imu)
        var leftPorts = blueprint.driveLeftPorts
        var rightPorts = blueprint.driveRightPorts

        if (leftPorts.isEmpty || rightPorts.isEmpty) && !drive.isEmpty {
            let reversed = drive.filter { $0.reversed }
            let forward = drive.filter { !$0.reversed }
            if leftPorts.isEmpty && rightPorts.isEmpty && !reversed.isEmpty && !forward.isEmpty {
                leftPorts = reversed.map(\.port)
                rightPorts = forward.map(\.port)
            }
        }

        if leftPorts.isEmpty && rightPorts.isEmpty && !drive.isEmpty {
            let sorted = drive.map(\.port)
            let midpoint = max(1, sorted.count / 2)
            leftPorts = Array(sorted.prefix(midpoint))
            rightPorts = Array(sorted.dropFirst(midpoint))
        }

        let leftConfigs = leftPorts.compactMap { driveByPort[$0] }
        let rightConfigs = rightPorts.compactMap { driveByPort[$0] }

        func applyDrive(_ configs: [GoodebotPortConfig], to slots: [WritableKeyPath<PortMap, PortValue>]) {
            for (index, keyPath) in slots.enumerated() where configs.indices.contains(index) {
                let cfg = configs[index]
                generated[keyPath: keyPath] = PortValue(value: cfg.port, reversed: cfg.reversed)
            }
        }

        if !leftConfigs.isEmpty || !rightConfigs.isEmpty {
            applyDrive(leftConfigs, to: [\PortMap.leftOuter1, \PortMap.leftOuter2, \PortMap.leftMiddle])
            applyDrive(rightConfigs, to: [\PortMap.rightOuter1, \PortMap.rightOuter2, \PortMap.rightMiddle])
        } else if drive.count >= 6 {
            generated.leftOuter1 = PortValue(value: drive[0].port, reversed: drive[0].reversed)
            generated.leftOuter2 = PortValue(value: drive[1].port, reversed: drive[1].reversed)
            generated.leftMiddle = PortValue(value: drive[2].port, reversed: drive[2].reversed)
            generated.rightOuter1 = PortValue(value: drive[3].port, reversed: drive[3].reversed)
            generated.rightOuter2 = PortValue(value: drive[4].port, reversed: drive[4].reversed)
            generated.rightMiddle = PortValue(value: drive[5].port, reversed: drive[5].reversed)
        }
        if let firstIntake = intake.first {
            generated.intakeLeft = PortValue(value: firstIntake.port, reversed: firstIntake.reversed)
        }
        if intake.count > 1 && outake.isEmpty {
            let cfg = intake[1]
            generated.intakeRight = PortValue(value: cfg.port, reversed: cfg.reversed)
        }
        if let firstOutake = outake.first {
            generated.intakeRight = PortValue(value: firstOutake.port, reversed: firstOutake.reversed)
        }
        if let firstEject = eject.first {
            generated.eject = PortValue(value: firstEject.port, reversed: firstEject.reversed)
        }
        if let firstShared = shared.first {
            generated.sharedMotor = PortValue(value: firstShared.port, reversed: firstShared.effectiveSharedIntakeReversed)
            generated.sharedMotorOutakeReversed = firstShared.effectiveSharedOutakeReversed

            let matchingBindings = blueprint.sharedMotorBindings.filter { $0.sharedPort == firstShared.port }
            if let intakeBinding = matchingBindings.first(where: { $0.targetSlot == .intake }) {
                generated.sharedMotor.reversed = intakeBinding.reversed
            }
            if let outtakeBinding = matchingBindings.first(where: { $0.targetSlot == .outake }) {
                generated.sharedMotorOutakeReversed = outtakeBinding.reversed
            }
        }
        generated.pneumaticBanks = GoodebotPneumaticPort.normalized(blueprint.pneumaticBanks)
        generated.pneumatic = PortValue(value: 0, reversed: false)
        return generated
    }

    private func seedWizardPortMaps(_ blueprint: GoodebotWorkspaceBlueprint) {
        guard !projects.isEmpty else {
            portMap = wizardPortMap(from: blueprint)
            portMapStatus = "Port map generated from wizard configuration."
            return
        }

        let generated = wizardPortMap(from: blueprint)
        portMap = generated
        do {
            try writePortMap(generated, to: portMapRepoPath())
        } catch {
            appendLog("Port map save failed (repo seed): \(error.localizedDescription)")
        }

        for project in projects {
            guard let path = portMapRepoPath(for: project) else {
                continue
            }
            do {
                try writePortMap(generated, to: path)
            } catch {
                appendLog("Port map save failed (repo seed \(project.relativePath)): \(error.localizedDescription)")
            }
        }

        portMapStatus = "Port map generated from wizard configuration."
    }

    private func applyWizardPortMap(_ blueprint: GoodebotWorkspaceBlueprint) {
        portMap = wizardPortMap(from: blueprint)
        portMapStatus = "Port map generated from wizard configuration."
    }

    private func appendReleaseLog(_ text: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        DispatchQueue.main.async {
            self.releaseLog.append("[\(timestamp)] \(text)\n")
        }
    }

    private func updateReleaseStatus(success: Bool, message: String) {
        DispatchQueue.main.async {
            self.releaseStatusIsSuccess = success
            self.releaseStatusMessage = message
            self.gitReleaseState = success ? .success : .failed
        }
        appendReleaseLog(message)
    }

    private func setRepoOperationState(
        _ state: RepoOperationState,
        for keyPath: ReferenceWritableKeyPath<TaheraModel, RepoOperationState>
    ) {
        DispatchQueue.main.async {
            self[keyPath: keyPath] = state
        }
    }

    private func firstMeaningfulLine(_ text: String) -> String {
        for line in text.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return trimmed
            }
        }
        return ""
    }

    private func isReleaseNotFoundError(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("release not found") || (lower.contains("not found") && lower.contains("release"))
    }

    private func isReleaseAlreadyExistsError(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("already exists") || lower.contains("already a release")
    }

    private func releaseFailureMessage(defaultMessage: String, output: String) -> String {
        let detail = firstMeaningfulLine(output)
        if detail.isEmpty {
            return defaultMessage
        }
        return "\(defaultMessage) \(detail)"
    }

    private func outputIndicatesNoUpstreamBranch(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("has no upstream branch")
            || (lower.contains("set-upstream") && lower.contains("git push"))
    }

    private func outputIndicatesNonFastForwardPush(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("non-fast-forward")
            || lower.contains("fetch first")
            || lower.contains("tip of your current branch is behind")
            || lower.contains("failed to push some refs")
    }

    private func outputIndicatesRebaseConflict(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("conflict")
            || lower.contains("resolve all conflicts manually")
            || lower.contains("could not apply")
    }

    private func outputIndicatesLocalOverwriteDuringPull(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("local changes to the following files would be overwritten by merge")
            || lower.contains("would be overwritten by merge")
            || lower.contains("would be overwritten by checkout")
            || lower.contains("untracked working tree files would be overwritten")
            || lower.contains("could not execute the todo command")
            || lower.contains("rebasing (")
    }

    private func outputIndicatesAuthFailure(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("authentication failed")
            || lower.contains("could not read username")
            || lower.contains("permission denied")
            || lower.contains("repository not found")
    }

    private func currentBranchName(completion: @escaping (String?) -> Void) {
        runCommandCapture(
            [gitExecutable(), "rev-parse", "--abbrev-ref", "HEAD"],
            cwd: repoPath,
            label: "git rev-parse --abbrev-ref HEAD",
            timeoutSeconds: 20,
            nonInteractive: true
        ) { status, output in
            guard status == 0 else {
                completion(nil)
                return
            }
            let branch = self.firstMeaningfulLine(output)
            guard !branch.isEmpty, branch != "HEAD" else {
                completion(nil)
                return
            }
            completion(branch)
        }
    }

    private var homeDirectoryURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
    }

    private var documentsDirectoryURL: URL {
        if let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            return documents
        }
        return homeDirectoryURL.appendingPathComponent("Documents", isDirectory: true)
    }

    private var defaultWorkspaceRootURL: URL {
        documentsDirectoryURL.appendingPathComponent("GoodebotWorkspaces", isDirectory: true)
    }

    private var defaultWorkspaceProfilesRootURL: URL {
        documentsDirectoryURL.appendingPathComponent("GoodebotProfiles", isDirectory: true)
    }

    @discardableResult
    public func primeDocumentsWorkspaceAccess() -> String? {
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: defaultWorkspaceRootURL, withIntermediateDirectories: true)
            try fm.createDirectory(at: defaultWorkspaceProfilesRootURL, withIntermediateDirectories: true)
            _ = try? fm.contentsOfDirectory(at: documentsDirectoryURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
            appendLog("Prepared Documents workspace folders at: \(documentsDirectoryURL.path)")
            return nil
        } catch {
            appendLog("Documents workspace folder access failed: \(error.localizedDescription)")
            return "Documents workspace folder access failed: \(error.localizedDescription)"
        }
    }

    private var pathSeparatorCharacter: Character {
        #if os(Windows)
        return ";"
        #else
        return ":"
        #endif
    }

    private func isExecutablePath(_ path: String) -> Bool {
        #if os(Windows)
        return FileManager.default.fileExists(atPath: path)
        #else
        return FileManager.default.isExecutableFile(atPath: path)
        #endif
    }

    private func executableCandidates(for name: String) -> [String] {
        #if os(Windows)
        let lower = name.lowercased()
        if lower.hasSuffix(".exe") || lower.hasSuffix(".bat") || lower.hasSuffix(".cmd") {
            return [name]
        }
        return [name + ".exe", name + ".cmd", name + ".bat", name]
        #else
        return [name]
        #endif
    }

    private func resolveExecutable(_ name: String, preferredPaths: [String]) -> String? {
        for path in preferredPaths where isExecutablePath(path) {
            return path
        }
        if let pathEnv = ProcessInfo.processInfo.environment["PATH"] {
            let candidates = executableCandidates(for: name)
            for rawDir in pathEnv.split(separator: pathSeparatorCharacter).map(String.init) {
                let dir = rawDir.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !dir.isEmpty else { continue }
                for candidateName in candidates {
                    let candidate = URL(fileURLWithPath: dir).appendingPathComponent(candidateName).path
                    if isExecutablePath(candidate) {
                        return candidate
                    }
                }
            }
        }
        return nil
    }

    private func ghExecutablePath() -> String? {
        var preferredPaths: [String] = []
        if let resourceURL = Bundle.main.resourceURL {
            preferredPaths.append(resourceURL.appendingPathComponent("bin/gh").path)
        }
        preferredPaths.append(Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/bin/gh").path)
        #if os(Windows)
        let home = homeDirectoryURL
        preferredPaths.append(contentsOf: [
            home.appendingPathComponent("AppData/Local/Programs/GitHub CLI/gh.exe").path,
            "C:\\Program Files\\GitHub CLI\\gh.exe",
            "C:\\Program Files (x86)\\GitHub CLI\\gh.exe"
        ])
        #elseif os(Linux)
        preferredPaths.append(contentsOf: [
            "/usr/local/bin/gh",
            "/usr/bin/gh"
        ])
        #else
        preferredPaths.append(contentsOf: [
            "/opt/homebrew/bin/gh",
            "/usr/local/bin/gh",
            "/usr/bin/gh"
        ])
        #endif
        return resolveExecutable("gh", preferredPaths: preferredPaths)
    }

    private func prosExecutablePath() -> String? {
        let home = homeDirectoryURL
        #if os(Windows)
        return resolveExecutable("pros", preferredPaths: [
            home.appendingPathComponent("AppData/Local/Programs/PROS/pros.exe").path,
            "C:\\Program Files\\PROS\\pros.exe",
            "C:\\Program Files (x86)\\PROS\\pros.exe"
        ])
        #elseif os(Linux)
        return resolveExecutable("pros", preferredPaths: [
            "/usr/local/bin/pros",
            "/usr/bin/pros",
            home.appendingPathComponent(".local/bin/pros").path
        ])
        #else
        return resolveExecutable("pros", preferredPaths: [
            "/opt/homebrew/bin/pros",
            "/usr/local/bin/pros",
            "/opt/local/bin/pros",
            "/Library/Frameworks/Python.framework/Versions/Current/bin/pros",
            home.appendingPathComponent("Library/Python/3.13/bin/pros").path,
            home.appendingPathComponent("Library/Python/3.12/bin/pros").path,
            home.appendingPathComponent("Library/Python/3.11/bin/pros").path,
            home.appendingPathComponent("Library/Python/3.10/bin/pros").path,
            home.appendingPathComponent("Library/Python/3.9/bin/pros").path,
            home.appendingPathComponent(".local/bin/pros").path
        ])
        #endif
    }

    private func gitExecutablePath() -> String? {
        let home = homeDirectoryURL
        #if os(Windows)
        return resolveExecutable("git", preferredPaths: [
            home.appendingPathComponent("AppData/Local/Programs/Git/bin/git.exe").path,
            home.appendingPathComponent("AppData/Local/Programs/Git/cmd/git.exe").path,
            "C:\\Program Files\\Git\\bin\\git.exe",
            "C:\\Program Files\\Git\\cmd\\git.exe",
            "C:\\Program Files (x86)\\Git\\bin\\git.exe",
            "C:\\Program Files (x86)\\Git\\cmd\\git.exe"
        ])
        #elseif os(Linux)
        return resolveExecutable("git", preferredPaths: [
            "/usr/local/bin/git",
            "/usr/bin/git",
            "/bin/git"
        ])
        #else
        return resolveExecutable("git", preferredPaths: [
            "/opt/homebrew/bin/git",
            "/usr/local/bin/git",
            "/usr/bin/git"
        ])
        #endif
    }

    private func gitExecutable() -> String {
        gitExecutablePath() ?? "git"
    }

    private func mergedPath(prepending preferredDirectories: [String]) -> String {
        var entries: [String] = []
        var seen = Set<String>()

        func appendUnique(_ path: String) {
            let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            if seen.insert(trimmed).inserted {
                entries.append(trimmed)
            }
        }

        for directory in preferredDirectories {
            appendUnique(directory)
        }

        if let current = ProcessInfo.processInfo.environment["PATH"] {
            for directory in current.split(separator: pathSeparatorCharacter).map(String.init) {
                appendUnique(directory)
            }
        }

        let defaults: [String]
        #if os(Windows)
        defaults = [
            "C:\\Windows\\System32",
            "C:\\Windows",
            "C:\\Windows\\System32\\WindowsPowerShell\\v1.0",
            "C:\\Program Files\\Git\\bin",
            "C:\\Program Files\\Git\\cmd"
        ]
        #elseif os(Linux)
        defaults = ["/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"]
        #else
        defaults = ["/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin", "/usr/sbin", "/sbin"]
        #endif
        for defaultDirectory in defaults {
            appendUnique(defaultDirectory)
        }

        return entries.joined(separator: String(pathSeparatorCharacter))
    }

    private func githubCLIEnvironment(includeSessionToken: Bool = false) -> [String: String] {
        var preferredDirectories: [String] = []
        if let ghPath = ghExecutablePath() {
            preferredDirectories.append(URL(fileURLWithPath: ghPath).deletingLastPathComponent().path)
        }
        if let gitPath = gitExecutablePath() {
            preferredDirectories.append(URL(fileURLWithPath: gitPath).deletingLastPathComponent().path)
        }

        let home = homeDirectoryURL
        #if os(Windows)
        preferredDirectories.append(contentsOf: [
            home.appendingPathComponent("AppData/Local/Programs/GitHub CLI").path,
            home.appendingPathComponent("AppData/Local/Programs/Git/bin").path,
            home.appendingPathComponent("AppData/Local/Programs/Git/cmd").path
        ])
        #elseif os(Linux)
        preferredDirectories.append(contentsOf: [
            "/usr/local/bin",
            "/usr/bin",
            "/bin",
            home.appendingPathComponent(".local/bin").path,
            home.appendingPathComponent("bin").path
        ])
        #else
        preferredDirectories.append(contentsOf: [
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "/usr/bin",
            "/bin",
            "/usr/sbin",
            "/sbin",
            home.appendingPathComponent(".local/bin").path,
            home.appendingPathComponent("bin").path
        ])
        #endif

        var env: [String: String] = [
            "PATH": mergedPath(prepending: preferredDirectories),
            "GH_NO_UPDATE_NOTIFIER": "1"
        ]
        if includeSessionToken {
            let token = githubToken.trimmingCharacters(in: .whitespacesAndNewlines)
            if !token.isEmpty {
                env["GH_TOKEN"] = token
            }
        }
        return env
    }

    private func discoveredLocalArmToolchainBins() -> [String] {
        let localRoot = homeDirectoryURL.appendingPathComponent(".local")
        guard isDirectory(localRoot.path),
              let entries = try? FileManager.default.contentsOfDirectory(
                  at: localRoot,
                  includingPropertiesForKeys: [.isDirectoryKey],
                  options: [.skipsHiddenFiles]
              ) else {
            return []
        }

        var bins: [String] = []
        for entry in entries {
            let name = entry.lastPathComponent.lowercased()
            guard name.hasPrefix("arm-gnu-toolchain") else { continue }
            let binPath = entry.appendingPathComponent("bin").path
            let compilerPath = URL(fileURLWithPath: binPath).appendingPathComponent("arm-none-eabi-g++").path
            if FileManager.default.isExecutableFile(atPath: compilerPath) {
                bins.append(binPath)
            }
        }
        return bins.sorted(by: >)
    }

    private func prosExecutionEnvironment() -> [String: String] {
        var preferredDirectories = discoveredLocalArmToolchainBins()
        let home = homeDirectoryURL
        #if os(Windows)
        preferredDirectories.append(contentsOf: [
            home.appendingPathComponent("AppData/Local/Programs/PROS/toolchain/bin").path,
            home.appendingPathComponent("AppData/Local/Programs/PROS").path,
            "C:\\Program Files\\PROS\\toolchain\\bin",
            "C:\\Program Files (x86)\\PROS\\toolchain\\bin"
        ])
        #elseif os(Linux)
        preferredDirectories.append(contentsOf: [
            "/usr/local/bin",
            "/usr/bin",
            home.appendingPathComponent(".pros/toolchain/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchain/arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchains/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchains/arm-none-eabi/bin").path,
            home.appendingPathComponent(".local/bin").path
        ])
        #else
        preferredDirectories.append(contentsOf: [
            "/opt/homebrew/bin",
            "/usr/local/bin",
            "/opt/local/bin",
            home.appendingPathComponent(".pros/toolchain/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchain/arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchains/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent(".pros/toolchains/arm-none-eabi/bin").path,
            home.appendingPathComponent("Library/Application Support/pros/toolchain/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent("Library/Application Support/PROS/toolchain/gcc-arm-none-eabi/bin").path,
            home.appendingPathComponent("Library/Python/3.13/bin").path,
            home.appendingPathComponent("Library/Python/3.12/bin").path,
            home.appendingPathComponent("Library/Python/3.11/bin").path,
            home.appendingPathComponent("Library/Python/3.10/bin").path,
            home.appendingPathComponent("Library/Python/3.9/bin").path
        ])
        #endif
        return ["PATH": mergedPath(prepending: preferredDirectories)]
    }

    private func normalizedPath(_ path: String) -> String {
        URL(fileURLWithPath: path).standardizedFileURL.path
    }

    private func isDirectory(_ path: String) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
    }

    private func isProsProjectDirectory(_ path: String) -> Bool {
        let normalized = normalizedPath(path)
        if let cached = prosProjectDirectoryCache[normalized] {
            return cached
        }

        guard isDirectory(normalized) else {
            prosProjectDirectoryCache[normalized] = false
            return false
        }
        let projectURL = URL(fileURLWithPath: normalized)
        let projectFile = projectURL.appendingPathComponent(prosProjectFileName).path
        if FileManager.default.fileExists(atPath: projectFile) {
            prosProjectDirectoryCache[normalized] = true
            return true
        }

        _ = repairLegacyPrivateProsScaffoldIfNeeded(at: projectURL)
        let result = FileManager.default.fileExists(atPath: projectFile)
        prosProjectDirectoryCache[normalized] = result
        return result
    }

    private func isGoodecodeProjectDirectory(_ path: String) -> Bool {
        let normalized = normalizedPath(path)
        guard isDirectory(normalized) else {
            return false
        }

        let rootURL = URL(fileURLWithPath: normalized)
        let manifestPath = rootURL.appendingPathComponent("goodecode.toml").path
        if FileManager.default.fileExists(atPath: manifestPath) {
            return true
        }

        let srcPath = rootURL.appendingPathComponent("src").path
        return FileManager.default.fileExists(atPath: srcPath)
    }

    private func normalizedGoodecodeContainerBaseName(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let sanitized = sanitizeWorkspaceName(trimmed).trimmingCharacters(in: .whitespacesAndNewlines)
        return sanitized.isEmpty ? "Goodecode" : sanitized
    }

    private func preferredGoodecodeContainerName(workspaceName: String? = nil) -> String {
        let fallbackName = projects.first?.name ?? self.workspaceName
        let preferredName: String
        if let workspaceName, !workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            preferredName = workspaceName
        } else {
            preferredName = fallbackName
        }
        return "\(normalizedGoodecodeContainerBaseName(preferredName)).goodecode"
    }

    private func packagedGoodecodeRootURLs(in workspaceRootURL: URL) -> [URL] {
        let preferredName = preferredGoodecodeContainerName(workspaceName: workspaceRootURL.lastPathComponent)
        let children = (try? FileManager.default.contentsOfDirectory(
            at: workspaceRootURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        return children
            .filter {
                $0.pathExtension.caseInsensitiveCompare("goodecode") == .orderedSame &&
                isGoodecodeProjectDirectory($0.path)
            }
            .sorted { lhs, rhs in
                let lhsPreferred = lhs.lastPathComponent.caseInsensitiveCompare(preferredName) == .orderedSame
                let rhsPreferred = rhs.lastPathComponent.caseInsensitiveCompare(preferredName) == .orderedSame
                if lhsPreferred != rhsPreferred {
                    return lhsPreferred
                }
                return lhs.lastPathComponent.localizedCaseInsensitiveCompare(rhs.lastPathComponent) == .orderedAscending
            }
    }

    private func packagedGoodecodeRootURL(in workspaceRootURL: URL) -> URL? {
        packagedGoodecodeRootURLs(in: workspaceRootURL).first
    }

    private func newGoodecodeRootURL(in workspaceRootURL: URL, workspaceName: String? = nil) -> URL {
        workspaceRootURL.appendingPathComponent(
            preferredGoodecodeContainerName(workspaceName: workspaceName),
            isDirectory: true
        )
    }

    @discardableResult
    private func migratedLegacyGoodecodeRootURL(
        in workspaceRootURL: URL,
        preferredWorkspaceName: String? = nil
    ) -> URL? {
        let legacyRootURL = workspaceRootURL.appendingPathComponent("Goodecode", isDirectory: true)
        guard FileManager.default.fileExists(atPath: legacyRootURL.path), isDirectory(legacyRootURL.path) else {
            return nil
        }

        if let packagedRoot = packagedGoodecodeRootURL(in: workspaceRootURL) {
            return packagedRoot
        }

        let baseName = normalizedGoodecodeContainerBaseName(
            preferredWorkspaceName ?? workspaceRootURL.lastPathComponent
        )
        var targetURL = workspaceRootURL.appendingPathComponent("\(baseName).goodecode", isDirectory: true)
        var suffix = 2
        while FileManager.default.fileExists(atPath: targetURL.path) {
            targetURL = workspaceRootURL.appendingPathComponent("\(baseName)_\(suffix).goodecode", isDirectory: true)
            suffix += 1
        }

        do {
            try FileManager.default.moveItem(at: legacyRootURL, to: targetURL)
            appendLog("Migrated legacy Goodecode folder to package: \(targetURL.lastPathComponent)")
            return targetURL
        } catch {
            appendLog("Failed migrating legacy Goodecode folder to package: \(error.localizedDescription)")
            return legacyRootURL
        }
    }

    private func relativeGoodecodePath(from workspaceRootURL: URL, goodecodeRootURL: URL) -> String {
        let workspacePath = workspaceRootURL.standardizedFileURL.path
        let goodecodePath = goodecodeRootURL.standardizedFileURL.path
        if goodecodePath == workspacePath {
            return ""
        }

        let prefix = workspacePath.hasSuffix("/") ? workspacePath : workspacePath + "/"
        if goodecodePath.hasPrefix(prefix) {
            return String(goodecodePath.dropFirst(prefix.count))
        }
        return goodecodeRootURL.lastPathComponent
    }

    private func currentGoodecodeRelativePath() -> String {
        let workspaceRoot = repoPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !workspaceRoot.isEmpty,
              let goodecodeRootURL = resolvedNativeGoodecodeRootURL() else {
            return ""
        }
        return relativeGoodecodePath(
            from: URL(fileURLWithPath: workspaceRoot, isDirectory: true),
            goodecodeRootURL: goodecodeRootURL
        )
    }

    private func primaryGoodecodeProject(
        for blueprint: GoodebotWorkspaceBlueprint,
        workspaceRootURL: URL
    ) -> ProsProject {
        let goodecodeRootURL =
            (isGoodecodeProjectDirectory(workspaceRootURL.path) ? workspaceRootURL : nil)
            ?? packagedGoodecodeRootURL(in: workspaceRootURL)
            ?? migratedLegacyGoodecodeRootURL(
                in: workspaceRootURL,
                preferredWorkspaceName: blueprint.workspaceName
            )
            ?? newGoodecodeRootURL(
                in: workspaceRootURL,
                workspaceName: blueprint.workspaceName
            )
        return ProsProject(
            name: primaryWorkspaceProjectDisplayName(for: blueprint),
            relativePath: relativeGoodecodePath(
                from: workspaceRootURL,
                goodecodeRootURL: goodecodeRootURL
            ),
            slot: 1
        )
    }

    private func hasProsBuildScaffold(at path: String) -> Bool {
        guard isProsProjectDirectory(path) else {
            return false
        }
        let makefilePath = URL(fileURLWithPath: path).appendingPathComponent("Makefile").path
        return FileManager.default.fileExists(atPath: makefilePath)
    }

    @discardableResult
    private func repairProsProjectScaffoldIfNeeded(project: ProsProject, projectPath: String) -> Bool {
        guard !hasProsBuildScaffold(at: projectPath) else {
            return true
        }

        appendLog("Detected incomplete Goodecode scaffold for \(project.name). Rebuilding missing project files.")
        let repaired = installProsProjectScaffold(
            at: URL(fileURLWithPath: projectPath),
            projectName: project.name,
            preserveExistingMainCpp: true,
            replaceProjectFileIfNeeded: true
        )
        if repaired {
            appendLog("Goodecode scaffold repaired for \(project.name).")
        } else {
            appendLog("Goodecode scaffold repair failed for \(project.name).")
        }
        return repaired
    }

    private func repoLooksLikeTahera(_ path: String) -> Bool {
        let normalized = normalizedPath(path)
        guard isDirectory(normalized) else {
            return false
        }

        let rootURL = URL(fileURLWithPath: normalized)
        if FileManager.default.fileExists(atPath: rootURL.appendingPathComponent(personilizationFileName).path)
            || FileManager.default.fileExists(atPath: rootURL.appendingPathComponent(workspaceBlueprintFileName).path) {
            return true
        }

        if !discoverProsProjects(in: normalized).isEmpty {
            return true
        }

        return isDirectory(rootURL.appendingPathComponent("Pros projects").path)
    }

    private func preferredGitHubRoot() -> String {
        documentsDirectoryURL.appendingPathComponent("GitHub").path
    }

    private func uniqueNormalizedPaths(_ candidates: [String]) -> [String] {
        var unique: [String] = []
        var seen = Set<String>()
        for candidate in candidates {
            let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                continue
            }
            let normalized = normalizedPath(trimmed)
            if seen.insert(normalized).inserted {
                unique.append(normalized)
            }
        }
        return unique
    }

    private func resolveInitialRepoPath() -> String {
        guard !Self.forceCreateImportLaunch() else {
            return ""
        }

        if let installed = resolvedInstalledWorkspacePathCandidate() {
            return installed
        }

        guard let restored = Self.updateSnapshotRepoPath(),
              repoLooksLikeTahera(restored) else {
            return ""
        }

        // App updates can replace the bundle while UserDefaults is temporarily
        // unavailable under a changed bundle context. The updater writes this
        // stable Application Support snapshot before replacement, and startup
        // promotes it back into the normal workspace defaults.
        UserDefaults.standard.set(restored, forKey: lastRepoPathDefaultsKey)
        UserDefaults.standard.set(true, forKey: setupSeenDefaultsKey)
        return restored
    }

    private static func updateSnapshotRepoPath() -> String? {
        guard let supportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            return nil
        }
        let snapshotURL = supportURL
            .appendingPathComponent("Goodebot", isDirectory: true)
            .appendingPathComponent("goodebot_personalization.json")
        guard let data = try? Data(contentsOf: snapshotURL),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let repoPath = object["repoPath"] as? String else {
            return nil
        }
        let trimmed = repoPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }
        return URL(fileURLWithPath: trimmed).standardizedFileURL.path
    }

    private func projectAlternativeRelativePaths(for project: ProsProject) -> [String] {
        switch project.relativePath {
        case "Pros projects/Jerkbot_Image_Test":
            return ["Pros projects/Image Selector"]
        case "Pros projects/Image Selector":
            return ["Pros projects/Jerkbot_Image_Test"]
        case "Pros projects/Port_Health_PROS":
            return ["Pros projects/Port_Diagnostics_PROS"]
        case "Pros projects/Port_Diagnostics_PROS":
            return ["Pros projects/Port_Health_PROS"]
        default:
            return []
        }
    }

    private func updateProjectRelativePath(_ relativePath: String, for project: ProsProject) {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else {
            return
        }
        projects[index].relativePath = relativePath
    }

    private func normalizeProjectPathsForCurrentRepo() {
        for project in projects {
            let primary = projectPath(project)
            if isProsProjectDirectory(primary) {
                continue
            }
            for candidate in projectAlternativeRelativePaths(for: project) {
                let absolute = URL(fileURLWithPath: repoPath).appendingPathComponent(candidate).path
                if isProsProjectDirectory(absolute) {
                    updateProjectRelativePath(candidate, for: project)
                    appendLog("Adjusted \(project.name) path to \(candidate)")
                    break
                }
            }
        }
    }

    @discardableResult
    private func autoRepairRepoPathIfNeeded() -> Bool {
        if repoLooksLikeTahera(repoPath) {
            return true
        }
        let resolved = resolveInitialRepoPath()
        guard resolved != repoPath else {
            return repoLooksLikeTahera(repoPath)
        }
        repoPath = resolved
        normalizeProjectPathsForCurrentRepo()
        appendLog("Auto-corrected workspace path to: \(resolved)")
        return repoLooksLikeTahera(repoPath)
    }

    private func beginBusy() {
        busyQueue.async {
            self.busyCount += 1
            let busy = self.busyCount > 0
            DispatchQueue.main.async {
                self.isBusy = busy
            }
        }
    }

    private func endBusy() {
        busyQueue.async {
            self.busyCount = max(0, self.busyCount - 1)
            let busy = self.busyCount > 0
            DispatchQueue.main.async {
                self.isBusy = busy
            }
        }
    }

    private func runCommand(
        _ cmd: [String],
        cwd: String? = nil,
        label: String,
        timeoutSeconds: TimeInterval = 240,
        nonInteractive: Bool = false,
        extraEnv: [String: String] = [:],
        completion: ((Int32) -> Void)? = nil
    ) {
        beginBusy()
        appendLog("$ \(label)")
        appendDeployLog("$ \(label)")

        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                self.endBusy()
            }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: cmd.first ?? "")
            process.arguments = Array(cmd.dropFirst())
            var env = ProcessInfo.processInfo.environment
            if nonInteractive {
                // Fail fast instead of waiting for interactive credentials/prompts.
                env["GIT_TERMINAL_PROMPT"] = "0"
                env["GCM_INTERACTIVE"] = "Never"
                env["GH_PROMPT_DISABLED"] = "1"
                env["CI"] = "1"
            }
            for (key, value) in extraEnv {
                env[key] = value
            }
            process.environment = env
            if let cwd {
                process.currentDirectoryURL = URL(fileURLWithPath: cwd)
            }

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            let inputPipe = Pipe()
            process.standardInput = inputPipe
            inputPipe.fileHandleForWriting.closeFile()

            do {
                try process.run()
            } catch {
                let message = "Failed: \(error.localizedDescription)"
                self.appendLog(message)
                self.appendDeployLog(message)
                completion?(-1)
                return
            }

            let handle = pipe.fileHandleForReading
            handle.readabilityHandler = { fh in
                let data = fh.availableData
                guard !data.isEmpty else { return }
                if let text = String(data: data, encoding: .utf8) {
                    let trimmed = text.trimmingCharacters(in: .newlines)
                    self.appendLog(trimmed)
                    self.appendDeployLog(trimmed)
                }
            }

            let started = Date()
            var didTimeout = false
            while process.isRunning {
                if Date().timeIntervalSince(started) > timeoutSeconds {
                    didTimeout = true
                    process.terminate()
                    let killDeadline = Date().addingTimeInterval(2.0)
                    while process.isRunning && Date() < killDeadline {
                        Thread.sleep(forTimeInterval: 0.05)
                    }
                    if process.isRunning {
                        process.terminate()
                    }
                    break
                }
                Thread.sleep(forTimeInterval: 0.15)
            }
            process.waitUntilExit()
            handle.readabilityHandler = nil
            if didTimeout {
                let message = "Failed: command timed out after \(Int(timeoutSeconds))s"
                self.appendLog(message)
                self.appendDeployLog(message)
            }
            completion?(didTimeout ? -2 : process.terminationStatus)
        }
    }

    private func runCommandCapture(
        _ cmd: [String],
        cwd: String? = nil,
        label: String,
        timeoutSeconds: TimeInterval = 240,
        nonInteractive: Bool = false,
        extraEnv: [String: String] = [:],
        completion: @escaping (Int32, String) -> Void
    ) {
        beginBusy()
        appendLog("$ \(label)")
        appendDeployLog("$ \(label)")

        DispatchQueue.global(qos: .userInitiated).async {
            defer {
                self.endBusy()
            }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: cmd.first ?? "")
            process.arguments = Array(cmd.dropFirst())
            var env = ProcessInfo.processInfo.environment
            if nonInteractive {
                env["GIT_TERMINAL_PROMPT"] = "0"
                env["GCM_INTERACTIVE"] = "Never"
                env["GH_PROMPT_DISABLED"] = "1"
                env["CI"] = "1"
            }
            for (key, value) in extraEnv {
                env[key] = value
            }
            process.environment = env
            if let cwd {
                process.currentDirectoryURL = URL(fileURLWithPath: cwd)
            }

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            let inputPipe = Pipe()
            process.standardInput = inputPipe
            inputPipe.fileHandleForWriting.closeFile()

            let outputLock = NSLock()
            var capturedOutput = ""

            do {
                try process.run()
            } catch {
                let text = "Failed: \(error.localizedDescription)"
                self.appendLog(text)
                self.appendDeployLog(text)
                completion(-1, text)
                return
            }

            let handle = pipe.fileHandleForReading
            handle.readabilityHandler = { fh in
                let data = fh.availableData
                guard !data.isEmpty else { return }
                guard let text = String(data: data, encoding: .utf8), !text.isEmpty else { return }
                outputLock.lock()
                capturedOutput.append(text)
                outputLock.unlock()
                let trimmed = text.trimmingCharacters(in: .newlines)
                self.appendLog(trimmed)
                self.appendDeployLog(trimmed)
            }

            let started = Date()
            var didTimeout = false
            while process.isRunning {
                if Date().timeIntervalSince(started) > timeoutSeconds {
                    didTimeout = true
                    process.terminate()
                    let killDeadline = Date().addingTimeInterval(2.0)
                    while process.isRunning && Date() < killDeadline {
                        Thread.sleep(forTimeInterval: 0.05)
                    }
                    if process.isRunning {
                        process.terminate()
                    }
                    break
                }
                Thread.sleep(forTimeInterval: 0.15)
            }

            process.waitUntilExit()
            handle.readabilityHandler = nil
            if didTimeout {
                let message = "Failed: command timed out after \(Int(timeoutSeconds))s"
                self.appendLog(message)
                self.appendDeployLog(message)
            }

            outputLock.lock()
            let output = capturedOutput
            outputLock.unlock()
            completion(didTimeout ? -2 : process.terminationStatus, output)
        }
    }

    private func projectPath(_ project: ProsProject) -> String {
        guard !project.relativePath.isEmpty else {
            return repoPath
        }
        return URL(fileURLWithPath: repoPath).appendingPathComponent(project.relativePath).path
    }

    private func projectKey(_ project: ProsProject) -> String {
        project.relativePath
    }

    private func setProjectOperationState(_ state: ProjectOperationState, for project: ProsProject) {
        let key = projectKey(project)
        DispatchQueue.main.async {
            self.projectOperationState[key] = state
        }
    }

    private func resolveProjectPath(for project: ProsProject, operation: ProjectOperation) -> String? {
        if workspaceMode == .none {
            _ = autoRepairRepoPathIfNeeded()
        }

        if let generatedGoodecodePath = ensureGoodecodeDeployProject(for: project),
           isProsProjectDirectory(generatedGoodecodePath) {
            return generatedGoodecodePath
        }

        let primary = projectPath(project)
        if isProsProjectDirectory(primary) {
            return primary
        }

        for alternative in projectAlternativeRelativePaths(for: project) {
            let candidate = URL(fileURLWithPath: repoPath).appendingPathComponent(alternative).path
            if isProsProjectDirectory(candidate) {
                updateProjectRelativePath(alternative, for: project)
                appendLog("Adjusted \(project.name) path to \(alternative)")
                return candidate
            }
        }

        appendLog("Failed: Goodecode project not found for \(project.name): \(primary)")
        setProjectOperationState(.failed(operation, -3), for: project)
        return nil
    }

    private func resolveProjectPathForDisplay(_ project: ProsProject) -> String? {
        existingProjectPath(for: project)
    }

    public func extractProsScreenPreview(
        for project: ProsProject,
        completion: @escaping (GoodebotBrainScreenPreview) -> Void
    ) {
        guard let projectRoot = resolveProjectPathForDisplay(project) else {
            DispatchQueue.main.async {
                completion(
                    GoodebotBrainScreenPreview(
                        lines: [],
                        status: "Project path not found for \(project.name)."
                    )
                )
            }
            return
        }

        let srcPath = URL(fileURLWithPath: projectRoot).appendingPathComponent("src").path
        guard FileManager.default.fileExists(atPath: srcPath) else {
            DispatchQueue.main.async {
                completion(
                    GoodebotBrainScreenPreview(
                        lines: [],
                        status: "Missing src folder for \(project.name)."
                    )
                )
            }
            return
        }

        let python = prosPythonExecutablePath() ?? "/usr/bin/python3"
        guard let extractorScriptPath = prosScreenExtractorScriptPath() else {
            DispatchQueue.main.async {
                completion(
                    GoodebotBrainScreenPreview(
                        lines: [],
                        status: "Missing screen parser script in app resources."
                    )
                )
            }
            return
        }

        runCommandCapture(
            [python, extractorScriptPath, "--project-root", projectRoot, "--limit", "12"],
            cwd: repoPath,
            label: "Extract LCD preview (\(project.name))",
            timeoutSeconds: 20
        ) { status, output in
            let data = output.data(using: .utf8) ?? Data()
            var lines: [String] = []
            var sourceFileCount = 0
            var totalLinesFound = 0
            var hasUserUI = false
            var hasExternalUI = false
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let parsed = json["lines"] as? [String] {
                lines = parsed
                sourceFileCount = json["sourceFileCount"] as? Int ?? 0
                totalLinesFound = json["totalLinesFound"] as? Int ?? lines.count
                hasUserUI = json["hasUserUI"] as? Bool ?? !parsed.isEmpty
                hasExternalUI = json["hasExternalUI"] as? Bool ?? false
            }

            DispatchQueue.main.async {
                if status == 0 && !lines.isEmpty {
                    completion(
                        GoodebotBrainScreenPreview(
                            lines: lines,
                            status: "Loaded \(min(lines.count, totalLinesFound)) of \(totalLinesFound) lines from \(sourceFileCount) source files.",
                            hasUserUI: hasUserUI,
                            hasExternalUI: hasExternalUI
                        )
                    )
                } else if !lines.isEmpty {
                    completion(
                        GoodebotBrainScreenPreview(
                            lines: lines,
                            status: "Loaded partial preview from \(project.name).",
                            hasUserUI: hasUserUI,
                            hasExternalUI: hasExternalUI
                        )
                    )
                } else {
                    completion(
                        GoodebotBrainScreenPreview(
                            lines: [],
                            status: "Could not parse LCD preview for \(project.name).",
                            hasUserUI: false,
                            hasExternalUI: false
                        )
                    )
                }
            }
        }
    }

    public func resolvedProjectDisplayPath(for project: ProsProject) -> String? {
        resolveProjectPathForDisplay(project)
    }

    private func resolvedNativeGoodecodeRootURL() -> URL? {
        let root = repoPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !root.isEmpty else {
            return nil
        }

        let workspaceRootURL = URL(fileURLWithPath: root, isDirectory: true)
        if isGoodecodeProjectDirectory(workspaceRootURL.path) {
            return workspaceRootURL
        }

        if let packagedRoot = packagedGoodecodeRootURL(in: workspaceRootURL) {
            return packagedRoot
        }

        if let migratedLegacy = migratedLegacyGoodecodeRootURL(
            in: workspaceRootURL,
            preferredWorkspaceName: workspaceName
        ) {
            return migratedLegacy
        }

        if workspaceMode == .importedGoodecode {
            let rootManifest = workspaceRootURL.appendingPathComponent("goodecode.toml").path
            let rootPythonFiles = discoverReadableGoodecodeFiles(
                in: workspaceRootURL.path,
                preferredRootNames: ["src", "runtime"]
            ).filter(isGoodecodePythonSource)
            if FileManager.default.fileExists(atPath: rootManifest) || !rootPythonFiles.isEmpty {
                return workspaceRootURL
            }

            if let firstProject = projects.first,
               !firstProject.relativePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let importedRoot = workspaceRootURL.appendingPathComponent(firstProject.relativePath, isDirectory: true)
                if FileManager.default.fileExists(atPath: importedRoot.path) {
                    return importedRoot
                }
            }
        }

        return newGoodecodeRootURL(in: workspaceRootURL, workspaceName: workspaceName)
    }

    public func nativeGoodecodeDirectoryPath() -> String? {
        resolvedNativeGoodecodeRootURL()?.path
    }

    public func nativeGoodecodeFiles() -> [GoodebotSourceFileEntry] {
        guard let root = nativeGoodecodeDirectoryPath(),
              FileManager.default.fileExists(atPath: root) else {
            return []
        }
        return discoverReadableGoodecodeFiles(in: root, preferredRootNames: ["src", "runtime"])
    }

    public func nativeGoodecodePrimaryFilePath() -> String? {
        let files = nativeGoodecodeFiles().filter(isGoodecodePythonSource)
        return preferredPrimaryGoodecodeSource(in: files, manifestPath: nativeGoodecodeManifestPath())?.path
    }

    public func nativeGoodecodeScaffoldExists() -> Bool {
        guard let root = nativeGoodecodeDirectoryPath() else {
            return false
        }
        return FileManager.default.fileExists(atPath: root)
    }

    public func nativeTaheraTemplateFilePath() -> String? {
        nativeGoodecodePrimaryFilePath()
    }

    public func nativeGoodecodeRuntimeArtifactPath() -> String? {
        guard let root = nativeGoodecodeDirectoryPath() else {
            return nil
        }
        return goodecodeRuntimeArtifactPath(for: root)
    }

    private func nativeGoodecodeManifestPath() -> String? {
        guard let root = nativeGoodecodeDirectoryPath() else {
            return nil
        }
        let manifestPath = URL(fileURLWithPath: root, isDirectory: true)
            .appendingPathComponent("goodecode.toml")
            .path
        guard FileManager.default.fileExists(atPath: manifestPath) else {
            return nil
        }
        return manifestPath
    }

    private func shouldUseGoodecodeDeployProject(for project: ProsProject) -> Bool {
        switch workspaceMode {
        case .importedGoodecode:
            return true
        case .createdInWizard:
            return projects.first?.id == project.id
        case .importedEZTemplate, .none:
            return false
        }
    }

    private func goodecodeDeployProjectURL(
        for project: ProsProject,
        goodecodeRootPath: String
    ) -> URL {
        let baseURL = URL(fileURLWithPath: goodecodeRootPath, isDirectory: true)
            .appendingPathComponent("runtime", isDirectory: true)
            .appendingPathComponent("deploy_bridge", isDirectory: true)

        let projectComponent = sanitizeWorkspaceName(project.name)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let safeProjectComponent = projectComponent.isEmpty ? "GoodecodeProgram" : projectComponent
        return baseURL.appendingPathComponent(safeProjectComponent, isDirectory: true)
    }

    @discardableResult
    private func ensureGoodecodeDeployProject(for project: ProsProject) -> String? {
        guard shouldUseGoodecodeDeployProject(for: project),
              let goodecodeRootPath = nativeGoodecodeDirectoryPath(),
              !goodecodeRootPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }

        let blueprint = repairedWorkspaceBlueprint(currentWorkspaceBlueprint() ?? inferredWorkspaceBlueprint())
        let projectURL = goodecodeDeployProjectURL(for: project, goodecodeRootPath: goodecodeRootPath)
        let projectRootPath = projectURL.path

        do {
            try FileManager.default.createDirectory(at: projectURL, withIntermediateDirectories: true)
        } catch {
            appendLog("Failed preparing Goodecode deploy project folder for \(project.name): \(error.localizedDescription)")
            return nil
        }

        let runtime: (path: String, preview: String, artifact: GoodecodeRuntimeArtifact)
        do {
            runtime = try writeGoodecodeRuntimeArtifact(
                goodecodeRootPath: goodecodeRootPath,
                manifestPath: nativeGoodecodeManifestPath(),
                workspaceName: workspaceName,
                workspaceModeLabel: workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
            )
        } catch let error as UserFacingError {
            appendLog("Goodecode deploy wrapper refresh failed for \(project.name): \(error.message)")
            return nil
        } catch {
            appendLog("Goodecode deploy wrapper refresh failed for \(project.name): \(error.localizedDescription)")
            return nil
        }

        let scaffoldReady: Bool
        if hasProsBuildScaffold(at: projectRootPath) {
            scaffoldReady = true
        } else {
            scaffoldReady = installProsProjectScaffold(
                at: projectURL,
                projectName: project.name,
                preserveExistingMainCpp: false,
                replaceProjectFileIfNeeded: true
            )
        }
        if !scaffoldReady {
            writeFallbackVEXcodeImportedProject(at: projectURL, projectName: project.name)
        }
        prosProjectDirectoryCache.removeValue(forKey: normalizedPath(projectRootPath))

        do {
            let srcURL = projectURL.appendingPathComponent("src", isDirectory: true)
            try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
            try generatedGoodecodeDeployMainCpp(
                projectName: project.name,
                blueprint: blueprint,
                artifact: runtime.artifact
            )
            .write(to: srcURL.appendingPathComponent("main.cpp"), atomically: true, encoding: .utf8)
            writeGeneratedScreenLayoutArtifacts(
                at: projectURL,
                projectName: project.name,
                blueprint: blueprint,
                languageLabel: "Goodecode",
                prefersMergedGoodecodeHome: true
            )
            try writeGoodecodeRuntimeSupportFiles(
                at: projectURL,
                slot: project.slot,
                preview: runtime.preview,
                artifact: runtime.artifact
            )
            try generatedGoodecodeDeployManifestContents(
                projectName: project.name,
                artifact: runtime.artifact
            )
            .write(to: projectURL.appendingPathComponent("goodecode.toml"), atomically: true, encoding: .utf8)
            updateProsProjectMetadata(at: projectURL, projectName: project.name)
            appendLog("Refreshed Goodecode deploy project for \(project.name) at \(projectRootPath).")
        } catch {
            appendLog("Failed writing Goodecode deploy project for \(project.name): \(error.localizedDescription)")
            return nil
        }

        return projectRootPath
    }

    private func goodecodeManifestValue(at manifestPath: String, section: String, key: String) -> String? {
        guard let contents = try? String(contentsOfFile: manifestPath, encoding: .utf8) else {
            return nil
        }

        let requestedSection = section.trimmingCharacters(in: .whitespacesAndNewlines)
        let requestedKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        var currentSection = ""

        for rawLine in contents.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty, !line.hasPrefix("#") else {
                continue
            }
            if line.hasPrefix("[") && line.hasSuffix("]") {
                currentSection = String(line.dropFirst().dropLast()).trimmingCharacters(in: .whitespacesAndNewlines)
                continue
            }
            guard currentSection.caseInsensitiveCompare(requestedSection) == .orderedSame,
                  let separator = line.firstIndex(of: "=") else {
                continue
            }

            let rawKey = line[..<separator].trimmingCharacters(in: .whitespacesAndNewlines)
            guard rawKey.caseInsensitiveCompare(requestedKey) == .orderedSame else {
                continue
            }

            var rawValue = line[line.index(after: separator)...].trimmingCharacters(in: .whitespacesAndNewlines)
            if let commentIndex = rawValue.firstIndex(of: "#") {
                rawValue = rawValue[..<commentIndex].trimmingCharacters(in: .whitespacesAndNewlines)
            }
            if rawValue.hasPrefix("\""), rawValue.hasSuffix("\""), rawValue.count >= 2 {
                rawValue.removeFirst()
                rawValue.removeLast()
            }
            let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        return nil
    }

    private func nativeGoodecodeManifestValue(section: String, key: String) -> String? {
        guard let manifestPath = nativeGoodecodeManifestPath() else {
            return nil
        }
        return goodecodeManifestValue(at: manifestPath, section: section, key: key)
    }

    private func preferredGoodecodeSlotDisplayName() -> String? {
        let preferred = nativeGoodecodeManifestValue(section: "export", key: "default_slot_name")
            ?? nativeGoodecodeManifestValue(section: "project", key: "name")
        let trimmed = preferred?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }

    @discardableResult
    private func ensureNativeGoodecodeWorkspaceScaffold(
        workspaceName: String,
        overwriteExisting: Bool
    ) throws -> String {
        guard let rootPath = nativeGoodecodeDirectoryPath() else {
            throw UserFacingError("Unable to resolve the Goodecode workspace path.")
        }

        let rootURL = URL(fileURLWithPath: rootPath, isDirectory: true)
        let srcURL = rootURL.appendingPathComponent("src", isDirectory: true)
        let vscodeURL = rootURL.appendingPathComponent(".vscode", isDirectory: true)

        try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: vscodeURL, withIntermediateDirectories: true)

        try writeGoodecodeFile(
            nativeGoodecodeManifestContents(workspaceName: workspaceName),
            to: rootURL.appendingPathComponent("goodecode.toml").path,
            overwriteExisting: overwriteExisting
        )
        try writeGoodecodeFile(
            nativeGoodecodeMainContents(workspaceName: workspaceName),
            to: srcURL.appendingPathComponent("main.goode.py").path,
            overwriteExisting: overwriteExisting
        )
        try writeGoodecodeFile(
            nativeGoodecodeScreenContents(workspaceName: workspaceName),
            to: srcURL.appendingPathComponent("screen.goode.py").path,
            overwriteExisting: overwriteExisting
        )
        try writeGoodecodeFile(
            nativeGoodecodeReadmeContents(workspaceName: workspaceName),
            to: rootURL.appendingPathComponent("README.md").path,
            overwriteExisting: overwriteExisting
        )
        try writeGoodecodeFile("""
{
  "recommendations": [
    "bansextus.goodecode"
  ]
}
""", to: vscodeURL.appendingPathComponent("extensions.json").path, overwriteExisting: overwriteExisting)
        try writeGoodecodeFile("""
{
  "files.associations": {
    "*.goode.py": "goodecode",
    "*.goodecode": "goodecode"
  }
}
""", to: vscodeURL.appendingPathComponent("settings.json").path, overwriteExisting: overwriteExisting)

        return rootURL.path
    }

    public func scaffoldNativeGoodecodeWorkspace() -> String {
        guard workspaceReady, !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before scaffolding Goodecode."
        }
        let resolvedName = workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Goodebot Robot"
            : workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let rootPath = try ensureNativeGoodecodeWorkspaceScaffold(
                workspaceName: resolvedName,
                overwriteExisting: false
            )
            appendLog("Scaffolded native Goodecode workspace at \(rootPath).")
            return "Native Goodecode scaffold ready at \(rootPath)."
        } catch {
            appendLog("Failed to scaffold native Goodecode workspace: \(error.localizedDescription)")
            return "Failed to scaffold Goodecode: \(error.localizedDescription)"
        }
    }

    public func scaffoldNativeGoodecodeSingleFileWorkspace() -> String {
        guard workspaceReady, !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Create or import a workspace before scaffolding one-file Goodecode."
        }

        guard let rootPath = nativeGoodecodeDirectoryPath() else {
            return "Unable to resolve the Goodecode workspace path."
        }

        let resolvedName = workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Goodecode Robot"
            : workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        let rootURL = URL(fileURLWithPath: rootPath, isDirectory: true)
        let vscodeURL = rootURL.appendingPathComponent(".vscode", isDirectory: true)

        do {
            try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: vscodeURL, withIntermediateDirectories: true)

            try writeGoodecodeFile(
                nativeGoodecodeSingleFileContents(workspaceName: resolvedName),
                to: rootURL.appendingPathComponent("robot.goode.py").path,
                overwriteExisting: false
            )
            try writeGoodecodeFile("""
{
  "recommendations": [
    "bansextus.goodecode"
  ]
}
""", to: vscodeURL.appendingPathComponent("extensions.json").path, overwriteExisting: false)
            try writeGoodecodeFile("""
{
  "files.associations": {
    "*.goode.py": "goodecode",
    "*.goodecode": "goodecode"
  }
}
""", to: vscodeURL.appendingPathComponent("settings.json").path, overwriteExisting: false)

            appendLog("Scaffolded one-file Goodecode workspace at \(rootPath).")
            return "One-file Goodecode workspace ready at \(rootPath)."
        } catch {
            appendLog("Failed to scaffold one-file Goodecode workspace: \(error.localizedDescription)")
            return "Failed to scaffold one-file Goodecode: \(error.localizedDescription)"
        }
    }

    private func goodecodeSourceIndexSignature(for projectRootPath: String) -> String {
        let rootURL = URL(fileURLWithPath: projectRootPath)
        let preferredRoots = ["src", "include", "imports"]
            .map { rootURL.appendingPathComponent($0, isDirectory: true).path }
        let signatures = preferredRoots.map { fileModificationSignature(at: $0) }
        return ([normalizedPath(projectRootPath), fileModificationSignature(at: projectRootPath)] + signatures)
            .joined(separator: "|")
    }

    private func prosImportPreviewSignature(for projectRootPath: String) -> String {
        goodecodeSourceIndexSignature(for: projectRootPath)
    }

    private func discoverReadableGoodecodeFiles(
        in rootPath: String,
        preferredRootNames: [String]
    ) -> [GoodebotSourceFileEntry] {
        let rootURL = URL(fileURLWithPath: rootPath)
        let preferredRoots = preferredRootNames
            .map { rootURL.appendingPathComponent($0, isDirectory: true) }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
        var discovered: [GoodebotSourceFileEntry] = []
        var seen = Set<String>()

        func appendFile(_ fileURL: URL) {
            let filename = fileURL.lastPathComponent.lowercased()
            let ext = fileURL.pathExtension.lowercased()
            let isReadableByExtension = goodecodeReadableExtensions.contains(ext)
            let isReadableByFilename = goodecodeReadableFileNames.contains(filename)
            guard isReadableByExtension || isReadableByFilename else {
                return
            }

            var relativePath = fileURL.path
            if relativePath.hasPrefix(rootPath + "/") {
                relativePath = String(relativePath.dropFirst(rootPath.count + 1))
            } else {
                relativePath = fileURL.lastPathComponent
            }

            guard seen.insert(relativePath).inserted else {
                return
            }
            discovered.append(GoodebotSourceFileEntry(path: fileURL.path, relativePath: relativePath))
        }

        func collect(from scanRootURL: URL) {
            recursivelyEnumeratedFiles(in: scanRootURL, skippingDirectories: goodecodeSkippedDirectoryNames)
                .forEach(appendFile)
        }

        if preferredRoots.isEmpty {
            collect(from: rootURL)
        } else {
            if let rootEntryNames = try? FileManager.default.contentsOfDirectory(atPath: rootURL.path) {
                for entryName in rootEntryNames {
                    let entry = rootURL.appendingPathComponent(entryName)
                    var isDirectoryFlag = ObjCBool(false)
                    guard FileManager.default.fileExists(atPath: entry.path, isDirectory: &isDirectoryFlag) else {
                        continue
                    }
                    if !isDirectoryFlag.boolValue {
                        appendFile(entry)
                    }
                }
            }
            preferredRoots.forEach(collect(from:))
        }

        return discovered.sorted { lhs, rhs in
            lhs.relativePath.localizedCaseInsensitiveCompare(rhs.relativePath) == .orderedAscending
        }
    }

    private func discoverGoodecodeFiles(in projectRootPath: String) -> [GoodebotSourceFileEntry] {
        discoverReadableGoodecodeFiles(in: projectRootPath, preferredRootNames: ["src", "runtime", "include", "imports"])
    }

    private func nativeGoodecodeManifestContents(
        workspaceName: String,
        entryPath: String = "src/main.goode.py",
        brainIcon: String = "power"
    ) -> String {
        """
[project]
name = "\(workspaceName)"
language = "python"
entry = "\(entryPath)"

[brain]
icon = "\(brainIcon)"
credits = "Goodecode by BanSextus"

[editor]
extension = "bansextus.goodecode"
install_from = "visual-studio-marketplace"

[export]
target = "goodebot-runtime"
compatibility = "goodebot-digital-brain"
default_slot_name = "\(workspaceName)"
runtime_artifact = "runtime/goodebot_runtime.txt"
"""
    }

    private func escapedTOMLString(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
    }

    private func generatedGoodecodeDeployManifestContents(
        projectName: String,
        artifact: GoodecodeRuntimeArtifact
    ) -> String {
        """
[project]
name = "\(escapedTOMLString(projectName))"
language = "goodecode-deploy-bridge"
entry = "src/main.cpp"

[brain]
icon = "\(escapedTOMLString(artifact.brainIcon))"
credits = "Goodecode by BanSextus"

[export]
target = "v5"
source = "goodecode"
runtime_artifact = "runtime/goodebot_runtime.txt"
default_slot_name = "\(escapedTOMLString(artifact.slotName))"
"""
    }

    private func nativeGoodecodeMainContents(workspaceName: String) -> String {
        """
# Goodecode is the Python-first native workflow for Goodebot.
# This starter is the default authoring shape for created workspaces.

from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title("\(workspaceName)")
    ctx.status("Goodecode starter ready")
    ctx.use_brain_icon("power")


def autonomous(ctx: Any) -> None:
    ctx.status("Autonomous placeholder")


def opcontrol(ctx: Any) -> None:
    ctx.status("Driver control placeholder")
    while ctx.enabled():
        ctx.sleep_ms(20)
"""
    }

    private func nativeGoodecodeScreenContents(workspaceName: String) -> String {
        """
# Goodecode default Brain UI
# Pages: Home, Auton, Controls, Status.
# Touch targets are sized for the V5 Brain screen, not desktop precision.

def build_info_screen(ctx):
    ctx.title("\(workspaceName)")
    ctx.info("Home: project launch and quick state")
    ctx.info("Auton: choose and save slots")
    ctx.info("Controls: run project actions")
    ctx.info("Status: touch and hardware info")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
    ctx.screen_button(title="Auton", x=0.18, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Controls", x=0.50, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Status", x=0.82, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Save Slot", x=0.31, y=0.70, w=0.42, h=0.18, action="Save Selected Slot")
    ctx.screen_button(title="Run Selected", x=0.76, y=0.70, w=0.38, h=0.18, action="Run Selected Slot")
"""
    }

    private func nativeGoodecodeSingleFileContents(workspaceName: String) -> String {
        """
# Goodecode one-file mode
# Robot logic, setup, and brain UI live in this file.
# @goodecode.name: \(workspaceName)
# @goodecode.icon: power
# @goodecode.slot: \(workspaceName)

from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title("\(workspaceName)")
    ctx.status("Goodecode one-file ready")
    ctx.use_brain_icon("power")
    configure_robot(ctx)


def configure_robot(ctx: Any) -> None:
    left_drive = ctx.motor_group(ports=[-1, -2], name="Left Drive")
    right_drive = ctx.motor_group(ports=[3, 4], name="Right Drive")
    intake = ctx.motor(port=5, name="Intake")
    outake = ctx.motor(port=-6, name="Outake")
    _ = (left_drive, right_drive, intake, outake)


def autonomous(ctx: Any) -> None:
    ctx.status("Autonomous ready")
    ctx.drive_for(24, units="in", speed=70)
    ctx.turn_to(90, units="deg", speed=60)
    ctx.wait_ms(250)


def opcontrol(ctx: Any) -> None:
    ctx.status("Driver control ready")
    while ctx.enabled():
        ctx.sleep_ms(20)


def build_info_screen(ctx: Any) -> None:
    ctx.title("\(workspaceName)")
    ctx.info("Home: project launch and quick state")
    ctx.info("Auton: choose and save slots")
    ctx.info("Controls: run project actions")
    ctx.info("Status: touch and hardware info")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
    ctx.screen_button(title="Auton", x=0.18, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Controls", x=0.50, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Status", x=0.82, y=0.38, w=0.28, h=0.18, action="Open Page")
    ctx.screen_button(title="Save Slot", x=0.31, y=0.70, w=0.42, h=0.18, action="Save Selected Slot")
    ctx.screen_button(title="Run Selected", x=0.76, y=0.70, w=0.38, h=0.18, action="Run Selected Slot")
"""
    }

    private func goodecodeInlineMetadataValue(key: String, in source: String) -> String? {
        let escapedKey = NSRegularExpression.escapedPattern(for: key)
        let patterns = [
            "(?m)^#\\s*@goodecode\\." + escapedKey + "\\s*[:=]\\s*[\"']?([^\"'\\n]+)[\"']?\\s*$",
            "(?m)^#\\s*goodecode\\." + escapedKey + "\\s*[:=]\\s*[\"']?([^\"'\\n]+)[\"']?\\s*$"
        ]

        for pattern in patterns {
            if let value = goodecodeCapturedGroups(pattern: pattern, in: source).first {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    return trimmed
                }
            }
        }

        return nil
    }

    private func goodecodeSourceProjectName(in source: String) -> String? {
        goodecodeInlineMetadataValue(key: "name", in: source)
            ?? goodecodeCapturedGroups(pattern: #"ctx\.project_title\(\s*["']([^"']+)["']"#, in: source).first
            ?? goodecodeCapturedGroups(pattern: #"ctx\.title\(\s*["']([^"']+)["']"#, in: source).first
    }

    private func goodecodeSourceSlotName(in source: String) -> String? {
        goodecodeInlineMetadataValue(key: "slot", in: source)
    }

    private func goodecodeSourceBrainIcon(in source: String) -> String? {
        goodecodeInlineMetadataValue(key: "icon", in: source)
            ?? goodecodeCapturedGroups(pattern: #"ctx\.use_brain_icon\(\s*["']([^"']+)["']"#, in: source).first
    }

    private func resolvedGoodecodeWorkspaceName(
        goodecodeRootPath: String,
        manifestPath: String?,
        fallbackName: String
    ) -> String {
        let manifestName = manifestPath.flatMap { path in
            goodecodeManifestValue(at: path, section: "project", key: "name")
        }?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let manifestName, !manifestName.isEmpty {
            return manifestName
        }

        let pythonFiles = discoverReadableGoodecodeFiles(
            in: goodecodeRootPath,
            preferredRootNames: ["src", "runtime"]
        ).filter(isGoodecodePythonSource)
        let primaryEntry = preferredPrimaryGoodecodeSource(in: pythonFiles, manifestPath: manifestPath)
        let orderedFiles = (primaryEntry.map { [$0] } ?? []) + pythonFiles.filter { $0.path != primaryEntry?.path }
        for entry in orderedFiles {
            guard let source = try? String(contentsOfFile: entry.path, encoding: .utf8),
                  let name = goodecodeSourceProjectName(in: source)?
                    .trimmingCharacters(in: .whitespacesAndNewlines),
                  !name.isEmpty else {
                continue
            }
            return name
        }

        let trimmedFallback = fallbackName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedFallback.isEmpty {
            return trimmedFallback
        }
        if let primaryEntry {
            return URL(fileURLWithPath: primaryEntry.path).deletingPathExtension().lastPathComponent
        }
        return "Goodecode Workspace"
    }

    private func resolvedGoodecodeBrainIcon(
        manifestPath: String?,
        sources: [String]
    ) -> String {
        if let manifestIcon = manifestPath.flatMap({
            goodecodeManifestValue(at: $0, section: "brain", key: "icon")
        })?.trimmingCharacters(in: .whitespacesAndNewlines),
           !manifestIcon.isEmpty {
            return manifestIcon
        }

        for source in sources {
            if let icon = goodecodeSourceBrainIcon(in: source)?
                .trimmingCharacters(in: .whitespacesAndNewlines),
               !icon.isEmpty {
                return icon
            }
        }

        return "power"
    }

    private func resolvedGoodecodeSlotName(
        manifestPath: String?,
        sources: [String],
        fallbackName: String
    ) -> String {
        if let manifestSlot = manifestPath.flatMap({
            goodecodeManifestValue(at: $0, section: "export", key: "default_slot_name")
                ?? goodecodeManifestValue(at: $0, section: "project", key: "name")
        })?.trimmingCharacters(in: .whitespacesAndNewlines),
           !manifestSlot.isEmpty {
            return manifestSlot
        }

        for source in sources {
            if let slot = goodecodeSourceSlotName(in: source)?
                .trimmingCharacters(in: .whitespacesAndNewlines),
               !slot.isEmpty {
                return slot
            }
        }

        return fallbackName
    }

    private func nativeTaheraTemplateContents(workspaceName: String) -> String {
        """
# Goodecode starter
# Open this file when you want a reference beside your project code.

from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title("\(workspaceName)")
    ctx.status("Goodecode starter reference")
    ctx.use_brain_icon("power")


def configure_robot(ctx: Any) -> None:
    # Example syntax ideas for Goodecode:
    # left_drive = ctx.motor(1, name="Left Drive")
    # right_drive = ctx.motor(2, reversed=True, name="Right Drive")
    # intake = ctx.motor_group([3, 4], name="Intake")
    # inertial = ctx.sensor(5, kind="imu", name="IMU")
    pass


def autonomous(ctx: Any) -> None:
    # Example autonomous helpers:
    # ctx.drive_for(24, units="in", speed=80)
    # ctx.turn_to(90, units="deg", speed=65)
    # ctx.wait_ms(250)
    pass


def opcontrol(ctx: Any) -> None:
    # Example driver helpers:
    # ctx.tank_drive(left_axis="left_y", right_axis="right_y")
    # ctx.bind_hold("L1", "intake_forward")
    # ctx.bind_hold("L2", "intake_reverse")
    while ctx.enabled():
        ctx.sleep_ms(20)


def build_info_screen(ctx: Any) -> None:
    ctx.title("\(workspaceName)")
    ctx.info("Goodecode starter")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
"""
    }

    private func nativeGoodecodeReadmeContents(workspaceName: String) -> String {
        """
# \(workspaceName) Goodecode

This package is the native Goodecode workspace inside Goodebot.

- `src/main.goode.py` is the main Python-first robot entrypoint.
- `src/screen.goode.py` is the native brain info and UI definition surface.
- The Goodecode starter lives directly in `src/main.goode.py` so the visual editor and source stay in one place.
- `runtime/goodebot_runtime.txt` is the Goodebot-readable export created from the Python source.
- `goodecode.toml` keeps Goodecode metadata, export intent, and Goodebot brain icon branding.
- `.vscode/extensions.json` recommends the Goodecode by BanSextus companion extension.
- `.vscode/settings.json` automatically maps Goodecode file types in VS Code.

Use the Build For Goodebot action to refresh the runtime file, then load it into the Goodebot Digital Brain directly.
"""
    }

    private func pythonStringLiteral(_ value: String) -> String {
        if let data = try? JSONEncoder().encode(value),
           let literal = String(data: data, encoding: .utf8) {
            return literal
        }
        return "\"\(value.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\""))\""
    }

    private func goodecodeIdentifier(_ raw: String, fallback: String) -> String {
        sanitizedPythonIdentifier(raw, fallback: fallback)
    }

    private func goodecodeSignedPortLiteral(_ config: GoodebotPortConfig) -> String {
        config.reversed ? "-\(config.port)" : "\(config.port)"
    }

    private func goodecodeStudioPortDeclarations(for blueprint: GoodebotWorkspaceBlueprint) -> [String] {
        let mechanismLabels = blueprint.mechanismLabels.sanitized()
        let motors = blueprint.ports
            .filter { $0.deviceType == .motor && (1...21).contains($0.port) }
            .sorted { $0.port < $1.port }
        let detectedNameByPort = deduplicatedDetectedMotors(projects.flatMap { detectedMotorsByProject[$0.relativePath] ?? [] })
            .reduce(into: [Int: String]()) { partial, motor in
                guard (1...21).contains(motor.portValue.value),
                      partial[motor.portValue.value] == nil else {
                    return
                }
                partial[motor.portValue.value] = cleanedMechanismLabel(from: motor.name) ?? motor.name
            }
        var lines: [String] = []

        func appendMotorGroup(identifier: String, title: String, ports: [GoodebotPortConfig]) {
            let uniquePorts = ports.sorted { $0.port < $1.port }
            guard !uniquePorts.isEmpty else { return }
            let nameLiteral = pythonStringLiteral(title)
            if uniquePorts.count == 1, let first = uniquePorts.first {
                lines.append("    \(identifier) = ctx.motor(port=\(goodecodeSignedPortLiteral(first)), name=\(nameLiteral))")
            } else {
                let signedPorts = uniquePorts.map(goodecodeSignedPortLiteral(_:)).joined(separator: ", ")
                lines.append("    \(identifier) = ctx.motor_group(ports=[\(signedPorts)], name=\(nameLiteral))")
            }
        }

        let leftDrivePorts = Set(blueprint.driveLeftPorts)
        let rightDrivePorts = Set(blueprint.driveRightPorts)
        let driveMotors = motors.filter { $0.group == .drive }
        appendMotorGroup(
            identifier: "left_drive",
            title: "Left Drive",
            ports: driveMotors.filter { leftDrivePorts.contains($0.port) }
        )
        appendMotorGroup(
            identifier: "right_drive",
            title: "Right Drive",
            ports: driveMotors.filter { rightDrivePorts.contains($0.port) }
        )
        if leftDrivePorts.isEmpty && rightDrivePorts.isEmpty {
            appendMotorGroup(identifier: "drive", title: "Drive", ports: driveMotors)
        }

        appendMotorGroup(identifier: "intake", title: mechanismLabels.intake, ports: motors.filter { $0.group == .intake })
        appendMotorGroup(identifier: "outake", title: mechanismLabels.outake, ports: motors.filter { $0.group == .outake })
        appendMotorGroup(identifier: "eject", title: mechanismLabels.eject, ports: motors.filter { $0.group == .eject })

        for config in motors.filter({ $0.group == .shared }) {
            let title = "Shared Motor P\(config.port)"
            lines.append("    \(goodecodeIdentifier(title, fallback: "shared_motor")) = ctx.motor(port=\(goodecodeSignedPortLiteral(config)), name=\(pythonStringLiteral(title)))")
        }

        for config in motors.filter({ $0.group == .other }) {
            let title = detectedNameByPort[config.port] ?? "Motor P\(config.port)"
            lines.append("    \(goodecodeIdentifier(title, fallback: "motor")) = ctx.motor(port=\(goodecodeSignedPortLiteral(config)), name=\(pythonStringLiteral(title)))")
        }

        if lines.isEmpty {
            lines.append("    # Add motors in Goodecode Studio; they will appear here automatically.")
        }

        for binding in blueprint.sharedMotorBindings {
            lines.append("    # Shared P\(binding.sharedPort) joins \(binding.targetGroupTitle) (\(binding.reversed ? "reversed" : "forward"))")
        }

        if !blueprint.pneumaticBanks.isEmpty {
            lines.append("    # Pneumatic banks: \(blueprint.pneumaticBanks.map(\.rawValue).sorted().joined(separator: ", "))")
        }

        return lines
    }

    private func goodecodeStudioAutonLine(for step: GoodebotBlueprintAutonStep) -> String {
        let speed = max(1, min(127, abs(step.motorSpeed)))
        switch step.action {
        case .driveForward:
            return "    ctx.drive_for(\(String(format: "%.1f", abs(step.driveDistanceInches))), units=\"in\", speed=\(speed))"
        case .driveBackward:
            return "    ctx.drive_for(-\(String(format: "%.1f", abs(step.driveDistanceInches))), units=\"in\", speed=\(speed))"
        case .turnLeft:
            return "    ctx.turn_for(-\(String(format: "%.1f", abs(step.turnDegrees))), units=\"deg\", speed=\(speed))"
        case .turnRight:
            return "    ctx.turn_for(\(String(format: "%.1f", abs(step.turnDegrees))), units=\"deg\", speed=\(speed))"
        case .swingLeft:
            return "    ctx.pid_swing_set(side=\"left\", degrees=\(String(format: "%.1f", abs(step.turnDegrees))), speed=\(speed))"
        case .swingRight:
            return "    ctx.pid_swing_set(side=\"right\", degrees=\(String(format: "%.1f", abs(step.turnDegrees))), speed=\(speed))"
        case .setPose:
            return "    ctx.set_pose(x=\(String(format: "%.1f", step.targetXInches)), y=\(String(format: "%.1f", step.targetYInches)), heading=\(String(format: "%.1f", step.targetHeadingDegrees)))"
        case .driveToPoint:
            return "    ctx.drive_to_point(x=\(String(format: "%.1f", step.targetXInches)), y=\(String(format: "%.1f", step.targetYInches)), speed=\(speed))"
        case .turnToHeading:
            return "    ctx.turn_to_heading(\(String(format: "%.1f", step.targetHeadingDegrees)), speed=\(speed))"
        case .arc:
            let direction = step.arcClockwise ? "right" : "left"
            return "    ctx.arc(radius_in=\(String(format: "%.1f", step.arcRadiusInches)), degrees=\(String(format: "%.1f", step.arcDegrees)), direction=\"\(direction)\", speed=\(speed))"
        case .arcToPoint:
            let direction = step.arcClockwise ? "right" : "left"
            return "    ctx.arc_to_point(x=\(String(format: "%.1f", step.targetXInches)), y=\(String(format: "%.1f", step.targetYInches)), radius_in=\(String(format: "%.1f", step.arcRadiusInches)), direction=\"\(direction)\", speed=\(speed))"
        case .intakeIn:
            return "    ctx.intake_on(direction=\"forward\", duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .intakeOut:
            return "    ctx.intake_on(direction=\"reverse\", duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .outakeOut:
            return "    ctx.outtake_on(direction=\"forward\", duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .outakeIn:
            return "    ctx.outtake_on(direction=\"reverse\", duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .ejecting:
            return "    ctx.eject(duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .pneumaticOn:
            return "    ctx.pneumatic_on(duration_ms=\(max(20, step.mechanismDurationMs)))"
        case .pneumaticOff:
            return "    ctx.pneumatic_off()"
        case .wait:
            return "    ctx.wait_ms(\(max(20, step.waitDurationMs)))"
        }
    }

    private func goodecodeStudioMotionSetupLines(for tuning: GoodebotAutonTuningProfile) -> [String] {
        let clean = tuning.sanitized()
        return [
            "    ctx.robot_profile(weight_lb=\(String(format: "%.1f", clean.robotWeightPounds)), wheel_diameter_in=\(String(format: "%.2f", clean.wheelDiameterInches)), drive_gear_ratio=\(String(format: "%.3f", clean.driveGearRatio)), track_width_in=\(String(format: "%.2f", clean.trackWidthInches)))",
            "    ctx.auton_tuning(drive_distance_scale=\(String(format: "%.3f", clean.driveDistanceScale)), turn_scale=\(String(format: "%.3f", clean.turnScale)), max_accel=\(String(format: "%.3f", clean.maxAccel)), brake_strength=\(String(format: "%.3f", clean.brakeStrength)), heading_hold_kp=\(String(format: "%.3f", clean.headingHoldKP)), drift_correction=\(String(format: "%.3f", clean.driftCorrection)), left_drive_bias=\(String(format: "%.3f", clean.leftDriveBias)), right_drive_bias=\(String(format: "%.3f", clean.rightDriveBias)))",
            "    ctx.pid_drive_constants_set(kp=\(String(format: "%.3f", clean.driveKP)), ki=\(String(format: "%.3f", clean.driveKI)), kd=\(String(format: "%.3f", clean.driveKD)))",
            "    ctx.pid_turn_constants_set(kp=\(String(format: "%.3f", clean.turnKP)), ki=\(String(format: "%.3f", clean.turnKI)), kd=\(String(format: "%.3f", clean.turnKD)))",
            "    ctx.pid_drive_exit_condition_set(error=\(String(format: "%.2f", clean.settleErrorInches)), settle_ms=\(clean.settleTimeMs), timeout_ms=\(clean.timeoutMs))",
            "    ctx.pid_turn_exit_condition_set(error=\(String(format: "%.2f", clean.settleErrorDegrees)), settle_ms=\(clean.settleTimeMs), timeout_ms=\(clean.timeoutMs))",
            "    ctx.slew_drive_constants_set(rate=\(String(format: "%.3f", clean.slewRate)))",
            "    ctx.set_drive_curve(drive=\(String(format: "%.3f", clean.driveCurve)), turn=\(String(format: "%.3f", clean.turnCurve)))",
            "    ctx.odometry(enabled=\(clean.enableOdometry ? "True" : "False"), lookahead_in=\(String(format: "%.2f", clean.odomLookaheadInches)), boomerang_dlead=\(String(format: "%.3f", clean.odomBoomerangDLead)))"
        ]
    }

    private func goodecodeStudioScreenButtonLines(for blueprint: GoodebotWorkspaceBlueprint) -> [String] {
        guard !blueprint.operatorButtons.isEmpty else {
            return [
                "    ctx.screen_button(title=\"Auton\", x=0.18, y=0.38, w=0.28, h=0.18, action=\"Open Page\")",
                "    ctx.screen_button(title=\"Controls\", x=0.50, y=0.38, w=0.28, h=0.18, action=\"Open Page\")",
                "    ctx.screen_button(title=\"Status\", x=0.82, y=0.38, w=0.28, h=0.18, action=\"Open Page\")",
                "    ctx.screen_button(title=\"Save Slot\", x=0.31, y=0.70, w=0.42, h=0.18, action=\"Save Selected Slot\")",
                "    ctx.screen_button(title=\"Run Selected\", x=0.76, y=0.70, w=0.38, h=0.18, action=\"Run Selected Slot\")"
            ]
        }

        return blueprint.operatorButtons.enumerated().map { index, button in
            let title = button.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Button \(index + 1)" : button.title
            let action = button.blocks.first?.kind.rawValue ?? button.actionKind.rawValue
            return "    ctx.screen_button(title=\(pythonStringLiteral(title)), x=\(String(format: "%.2f", button.positionX)), y=\(String(format: "%.2f", button.positionY)), w=\(String(format: "%.2f", button.width)), h=\(String(format: "%.2f", button.height)), action=\(pythonStringLiteral(action)))"
        }
    }

    private func goodecodeStudioMainContents(for blueprint: GoodebotWorkspaceBlueprint) -> String {
        let normalized = normalizedWorkspaceBlueprint(blueprint)
        let title = normalized.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Goodebot Robot"
            : normalized.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        let autonLines = normalized.autonSequence.map(goodecodeStudioAutonLine(for:))
        let slots = normalized.effectiveAutonSlots
            .map { "# @goodecode.auton_slot: \($0.number), \($0.name), enabled=\($0.isEnabled)" }
            .joined(separator: "\n")
        let folders = normalized.effectiveAutonFolders
            .map { "# @goodecode.auton_folder: \($0.id.uuidString), \($0.name), enabled=\($0.isEnabled)" }
            .joined(separator: "\n")
        let tuning = normalized.autonTuning.sanitized()
        let declarations = goodecodeStudioPortDeclarations(for: normalized).joined(separator: "\n")
        let motionSetup = goodecodeStudioMotionSetupLines(for: tuning).joined(separator: "\n")
        let screenButtons = goodecodeStudioScreenButtonLines(for: normalized).joined(separator: "\n")
        let robotBuilderLines = goodecodeRobotBuilderMetadataLines(for: normalized.robotBuilder).joined(separator: "\n")
        let driveMode = normalized.driveMode.displayName

        return """
# @goodebot-studio-managed
# This file is generated from Goodecode Studio.
# Edit ports, shared motors, auton blocks, and screen buttons in Goodebot to keep source and UI in sync.
# @goodecode.name: \(title)
# @goodecode.icon: power
# @goodecode.slot: \(title)
# @goodecode.drive_mode: \(driveMode)
# @goodecode.drive_inverted: \(normalized.driveInverted)
# @goodecode.robot_weight_lb: \(String(format: "%.1f", tuning.robotWeightPounds))
# @goodecode.wheel_diameter_in: \(String(format: "%.2f", tuning.wheelDiameterInches))
# @goodecode.track_width_in: \(String(format: "%.2f", tuning.trackWidthInches))
# @goodecode.drive_distance_scale: \(String(format: "%.3f", tuning.driveDistanceScale))
# @goodecode.turn_scale: \(String(format: "%.3f", tuning.turnScale))
# @goodecode.drive_pid: kp=\(String(format: "%.3f", tuning.driveKP)), ki=\(String(format: "%.3f", tuning.driveKI)), kd=\(String(format: "%.3f", tuning.driveKD))
# @goodecode.turn_pid: kp=\(String(format: "%.3f", tuning.turnKP)), ki=\(String(format: "%.3f", tuning.turnKI)), kd=\(String(format: "%.3f", tuning.turnKD))
# @goodecode.drift: heading_hold=\(String(format: "%.3f", tuning.headingHoldKP)), correction=\(String(format: "%.3f", tuning.driftCorrection)), left_bias=\(String(format: "%.3f", tuning.leftDriveBias)), right_bias=\(String(format: "%.3f", tuning.rightDriveBias))
# @goodecode.odometry: enabled=\(tuning.enableOdometry), lookahead=\(String(format: "%.2f", tuning.odomLookaheadInches)), boomerang_dlead=\(String(format: "%.3f", tuning.odomBoomerangDLead))
\(robotBuilderLines)
\(slots)
\(folders)

from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title(\(pythonStringLiteral(title)))
    ctx.status("Goodecode Studio ready")
    ctx.use_brain_icon("power")
    configure_robot(ctx)


def configure_robot(ctx: Any) -> None:
\(declarations)
\(motionSetup)
    ctx.drive_mode(\(pythonStringLiteral(normalized.driveMode.rawValue)), inverted=\(normalized.driveInverted ? "True" : "False"))


def autonomous(ctx: Any) -> None:
    ctx.status("Autonomous running")
\(autonLines.isEmpty ? "    ctx.wait_ms(20)" : autonLines.joined(separator: "\n"))


def opcontrol(ctx: Any) -> None:
    ctx.status("Driver control ready")
    while ctx.enabled():
        ctx.sleep_ms(20)


def build_info_screen(ctx: Any) -> None:
    ctx.title(\(pythonStringLiteral(title)))
    ctx.info("Goodecode by BanSextus")
    ctx.status("Studio UI: \(normalized.operatorButtons.count) button(s)")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
\(screenButtons)
"""
    }

    private func goodecodeRobotBuilderMetadataLines(for builder: GoodebotRobotBuilderModel) -> [String] {
        var lines = [
            "# @goodebot.robot_builder_schema: \(builder.schemaVersion)",
            "# @goodebot.deploy: program=\(builder.deploy.programName), slot=\(builder.deploy.slot), sd_required=\(builder.deploy.requiresSDCard)",
            "# @goodebot.drivetrain: wheel=\(String(format: "%.2f", builder.drivetrain.wheelDiameterInches)), ratio=\(String(format: "%.2f", builder.drivetrain.externalGearRatio)), track=\(String(format: "%.2f", builder.drivetrain.trackWidthInches))",
            "# @goodebot.controller: mode=\(builder.controller.driveMode.rawValue), deadband=\(builder.controller.deadband), drive_curve=\(String(format: "%.2f", builder.controller.driveCurve)), turn_curve=\(String(format: "%.2f", builder.controller.turnCurve)), partner=\(builder.controller.partnerControllerEnabled)"
        ]
        lines.append(contentsOf: builder.motors.map { motor in
            "# @goodebot.motor_group: \(motor.name), role=\(motor.role), ports=\(motor.ports.map(String.init).joined(separator: ",")), gearset=\(motor.gearset.rawValue), brake=\(motor.brakeMode.rawValue), encoder=\(motor.encoderUnits.rawValue)"
        })
        lines.append(contentsOf: builder.sensors.map { sensor in
            let port = sensor.kind.isSmartPortDevice ? "P\(sensor.smartPort)" : "ADI \(sensor.adiPort?.rawValue ?? "?")"
            return "# @goodebot.device: \(sensor.name), kind=\(sensor.kind.rawValue), port=\(port), reversed=\(sensor.reversed)"
        })
        lines.append(contentsOf: builder.pneumatics.map { pneumatic in
            "# @goodebot.pneumatic: \(pneumatic.name), bank=\(pneumatic.bank.rawValue), default_on=\(pneumatic.defaultExtended), toggle=\(pneumatic.toggleMode)"
        })
        if !builder.importReport.isEmpty {
            lines.append(contentsOf: builder.importReport.map { item in
                "# @goodebot.import_\(item.severity.rawValue.lowercased()): \(item.title) \(item.note)"
            })
        }
        return lines
    }

    private func goodecodeStudioScreenContents(for blueprint: GoodebotWorkspaceBlueprint) -> String {
        let title = blueprint.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Goodebot Robot"
            : blueprint.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        let screenButtons = goodecodeStudioScreenButtonLines(for: blueprint).joined(separator: "\n")
        return """
# @goodebot-studio-managed
# Screen mirror generated from Goodecode Studio.
# The canonical Goodecode starter and robot code live in src/main.goode.py.

from typing import Any


def build_info_screen(ctx: Any) -> None:
    ctx.title(\(pythonStringLiteral(title)))
    ctx.info("Home: project launch and quick state")
    ctx.info("Auton: choose and save slots")
    ctx.info("Controls: run project actions")
    ctx.info("Status: touch and hardware info")
    ctx.hardware_status()
    ctx.allow_project_ui_switch(True)
\(screenButtons)
"""
    }

    private func backupManualGoodecodeMainIfNeeded(at mainURL: URL, rootURL: URL) throws {
        guard FileManager.default.fileExists(atPath: mainURL.path),
              let existing = try? String(contentsOf: mainURL, encoding: .utf8),
              !existing.contains("# @goodebot-studio-managed") else {
            return
        }

        let backupURL = rootURL
            .appendingPathComponent("imports", isDirectory: true)
            .appendingPathComponent("original", isDirectory: true)
            .appendingPathComponent("main-before-studio-sync.goode.py")
        if FileManager.default.fileExists(atPath: backupURL.path) {
            return
        }

        try FileManager.default.createDirectory(at: backupURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: mainURL, to: backupURL)
    }

    private func syncNativeGoodecodeSourceFromBlueprint(_ blueprint: GoodebotWorkspaceBlueprint, sourceName: String) {
        guard let rootPath = nativeGoodecodeDirectoryPath() else {
            appendLog("Goodecode source sync skipped during \(sourceName): workspace path missing.")
            return
        }

        let rootURL = URL(fileURLWithPath: rootPath, isDirectory: true)
        let srcURL = rootURL.appendingPathComponent("src", isDirectory: true)
        let mainURL = srcURL.appendingPathComponent("main.goode.py")
        let screenURL = srcURL.appendingPathComponent("screen.goode.py")

        do {
            try FileManager.default.createDirectory(at: srcURL, withIntermediateDirectories: true)
            try backupManualGoodecodeMainIfNeeded(at: mainURL, rootURL: rootURL)
            try writeGoodecodeFile(
                nativeGoodecodeManifestContents(workspaceName: blueprint.workspaceName),
                to: rootURL.appendingPathComponent("goodecode.toml").path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                goodecodeStudioMainContents(for: blueprint),
                to: mainURL.path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                goodecodeStudioScreenContents(for: blueprint),
                to: screenURL.path,
                overwriteExisting: true
            )
            try writeGoodecodeFile(
                nativeGoodecodeReadmeContents(workspaceName: blueprint.workspaceName),
                to: rootURL.appendingPathComponent("README.md").path,
                overwriteExisting: true
            )
            invalidatePerformanceCaches([.goodecodeIndex, .brainPreview, .autonIndex])
            appendLog("Synced Goodecode source from Studio during \(sourceName).")
        } catch {
            appendLog("Goodecode source sync failed during \(sourceName): \(error.localizedDescription)")
        }
    }

    private func goodecodeRuntimeArtifactPath(for goodecodeRootPath: String) -> String {
        URL(fileURLWithPath: goodecodeRootPath, isDirectory: true)
            .appendingPathComponent("runtime", isDirectory: true)
            .appendingPathComponent("goodebot_runtime.txt")
            .path
    }

    private func isGoodecodePythonSource(_ entry: GoodebotSourceFileEntry) -> Bool {
        let lower = entry.relativePath.lowercased()
        guard lower.hasSuffix(".py") else { return false }
        return !lower.hasSuffix("goodebot_runtime.txt")
    }

    private func preferredPrimaryGoodecodeSource(
        in files: [GoodebotSourceFileEntry],
        manifestPath: String? = nil
    ) -> GoodebotSourceFileEntry? {
        let candidates = files.filter(isGoodecodePythonSource)
        if let manifestPath,
           let entryPath = goodecodeManifestValue(at: manifestPath, section: "project", key: "entry")?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased(),
           !entryPath.isEmpty,
           let manifestEntry = candidates.first(where: {
               $0.relativePath.lowercased() == entryPath || $0.relativePath.lowercased().hasSuffix(entryPath)
           }) {
            return manifestEntry
        }

        return candidates.first(where: { $0.relativePath.lowercased().hasSuffix("robot.goode.py") })
            ?? candidates.first(where: { $0.relativePath.lowercased().hasSuffix("src/main.goode.py") })
            ?? candidates.first(where: { $0.relativePath.lowercased().hasSuffix("main.goode.py") })
            ?? candidates.first(where: {
                let lower = $0.relativePath.lowercased()
                return lower.hasSuffix(".py") && !lower.contains("screen") && !lower.contains("tahera_template")
            })
            ?? candidates.first
    }

    private func goodecodeFunctionBody(named functionName: String, in source: String) -> String? {
        let lines = source.components(separatedBy: .newlines)
        var body: [String] = []
        var capturing = false
        var definitionIndent = 0

        for rawLine in lines {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            let indent = rawLine.prefix { $0 == " " || $0 == "\t" }.count

            if !capturing {
                if trimmed.hasPrefix("def \(functionName)(") {
                    capturing = true
                    definitionIndent = indent
                }
                continue
            }

            if !trimmed.isEmpty, indent <= definitionIndent, !trimmed.hasPrefix("#") {
                break
            }

            body.append(trimmed)
        }

        let joined = body.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        return joined.isEmpty ? nil : joined
    }

    private func goodecodeCapturedGroups(pattern: String, in source: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return []
        }

        let nsRange = NSRange(source.startIndex..<source.endIndex, in: source)
        return regex.matches(in: source, options: [], range: nsRange).compactMap { match in
            guard match.numberOfRanges > 1,
                  let range = Range(match.range(at: 1), in: source) else {
                return nil
            }
            let value = source[range].trimmingCharacters(in: .whitespacesAndNewlines)
            return value.isEmpty ? nil : value
        }
    }

    private func goodecodeFirstInt(pattern: String, in source: String) -> Int? {
        goodecodeCapturedGroups(pattern: pattern, in: source).compactMap(Int.init).first
    }

    private func goodecodeDetectedCallbacks(in sources: [String]) -> [String] {
        let callbackOrder = [
            "initialize",
            "configure_robot",
            "autonomous",
            "opcontrol",
            "when_started",
            "pre_auton",
            "vexcode_auton_function",
            "vexcode_driver_function",
            "build_info_screen"
        ]

        return callbackOrder.filter { callback in
            sources.contains(where: { $0.contains("def \(callback)(") })
        }
    }

    private func goodecodeDetectedAPIFeatures(in sources: [String]) -> [String] {
        let joined = sources.joined(separator: "\n")
        let features: [(label: String, needles: [String])] = [
            ("motors", ["ctx.motor(", "ctx.motor_group("]),
            ("chassis", ["ctx.chassis(", "ctx.drive_mode(", "ctx.robot_profile("]),
            ("driver curves", ["ctx.set_drive_curve(", "ctx.set_drive_deadzone(", "ctx.set_drive_speed_limit("]),
            ("PID", ["ctx.pid_drive_constants_set(", "ctx.pid_turn_constants_set(", "ctx.pid_drive_set(", "ctx.pid_turn_set("]),
            ("settle", ["ctx.pid_drive_exit_condition_set(", "ctx.pid_turn_exit_condition_set("]),
            ("slew", ["ctx.slew_drive_constants_set(", "ctx.slew_turn_constants_set("]),
            ("drift correction", ["heading_hold_kp", "drift_correction", "left_drive_bias", "right_drive_bias"]),
            ("odometry", ["ctx.odometry(", "ctx.odom_xyt_set(", "ctx.set_pose(", "ctx.pure_pursuit("]),
            ("screen UI", ["ctx.screen_button(", "def build_info_screen("])
        ]

        return features.compactMap { feature in
            feature.needles.contains { joined.contains($0) } ? feature.label : nil
        }
    }

    private func goodecodeScreenPreviewLines(
        workspaceName: String,
        primaryScriptRelativePath: String,
        runtimeRelativePath: String,
        fileCount: Int,
        sources: [String]
    ) -> [String] {
        var lines: [String] = []

        for source in sources {
            lines.append(contentsOf: goodecodeCapturedGroups(pattern: #"ctx\.(?:title|project_title|info|status)\(\s*["']([^"']+)["']"#, in: source))
        }

        if lines.isEmpty {
            lines = [
                workspaceName,
                "Goodecode Runtime Ready",
                "Primary: \(primaryScriptRelativePath)",
                "Artifact: \(runtimeRelativePath)",
                "Files: \(fileCount)"
            ]
        }

        var seen = Set<String>()
        return lines.compactMap { line -> String? in
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return nil }
            let key = trimmed.lowercased()
            guard seen.insert(key).inserted else { return nil }
            return trimmed
        }
    }

    private func goodecodeRelevantRuntimeSource(from source: String) -> String {
        let sections = [
            goodecodeFunctionBody(named: "initialize", in: source),
            goodecodeFunctionBody(named: "pre_auton", in: source),
            goodecodeFunctionBody(named: "when_started", in: source),
            goodecodeFunctionBody(named: "autonomous", in: source),
            goodecodeFunctionBody(named: "vexcode_auton_function", in: source)
        ].compactMap { $0 }

        let combined = sections.joined(separator: "\n")
        return combined.isEmpty ? source : combined
    }

    private func goodecodeBasicSteps(from sources: [String]) -> [String] {
        var steps: [String] = []

        for source in sources {
            let relevant = goodecodeRelevantRuntimeSource(from: source)
            for rawLine in relevant.components(separatedBy: .newlines) {
                let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !line.isEmpty, !line.hasPrefix("#") else {
                    continue
                }

                if line.contains("ctx.wait_ms(") || line.contains("ctx.sleep_ms(") {
                    let wait = goodecodeFirstInt(pattern: #"(?:wait_ms|sleep_ms)\(\s*(-?\d+)"#, in: line) ?? 120
                    steps.append("WAIT_MS,\(max(20, abs(wait))),0,0")
                    continue
                }

                if line.contains("ctx.set_pose(") {
                    let x = goodecodeCapturedGroups(pattern: #"x\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let y = goodecodeCapturedGroups(pattern: #"y\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let heading = goodecodeCapturedGroups(pattern: #"heading\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 0
                    steps.append("SET_POSE,\(Int(x.rounded())),\(Int(y.rounded())),\(Int(heading.rounded()))")
                    continue
                }

                if line.contains("ctx.drive_to_point(") || line.contains("ctx.drive_to(") {
                    let x = goodecodeCapturedGroups(pattern: #"x\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let y = goodecodeCapturedGroups(pattern: #"y\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let speed = goodecodeFirstInt(pattern: #"speed\s*=\s*(-?\d+)"#, in: line) ?? 70
                    steps.append("DRIVE_TO_POINT,\(Int(x.rounded())),\(Int(y.rounded())),\(max(20, min(127, abs(speed))))")
                    continue
                }

                if line.contains("ctx.turn_to_heading(") {
                    let heading = goodecodeCapturedGroups(pattern: #"turn_to_heading\(\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init)
                        ?? goodecodeCapturedGroups(pattern: #"heading\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init)
                        ?? 0
                    steps.append("TURN_TO_HEADING,\(Int(heading.rounded())),0,0")
                    continue
                }

                if line.contains("ctx.pid_swing_set(") || line.contains("ctx.swing_turn(") {
                    let degrees = goodecodeCapturedGroups(pattern: #"degrees\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init)
                        ?? goodecodeCapturedGroups(pattern: #"(?:pid_swing_set|swing_turn)\(\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init)
                        ?? 45
                    let speed = goodecodeFirstInt(pattern: #"speed\s*=\s*(-?\d+)"#, in: line) ?? 70
                    let signedDegrees = line.contains("side=\"left\"") || line.contains("side='left'") ? -abs(degrees) : abs(degrees)
                    steps.append("SWING_TURN,\(Int(signedDegrees.rounded())),\(max(20, min(127, abs(speed)))),0")
                    continue
                }

                if line.contains("ctx.arc_to_point(") || line.contains("ctx.arc_to(") {
                    let x = goodecodeCapturedGroups(pattern: #"x\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let y = goodecodeCapturedGroups(pattern: #"y\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 36
                    let radius = goodecodeCapturedGroups(pattern: #"radius_in\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 18
                    let signedRadius = line.contains("direction=\"left\"") || line.contains("direction='left'") ? -abs(radius) : abs(radius)
                    steps.append("ARC_TO_POINT,\(Int(x.rounded())),\(Int(y.rounded())),\(Int(signedRadius.rounded()))")
                    continue
                }

                if line.contains("ctx.arc(") {
                    let radius = goodecodeCapturedGroups(pattern: #"radius_in\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 18
                    let degrees = goodecodeCapturedGroups(pattern: #"degrees\s*=\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 90
                    let speed = goodecodeFirstInt(pattern: #"speed\s*=\s*(-?\d+)"#, in: line) ?? 70
                    let signedDegrees = line.contains("direction=\"left\"") || line.contains("direction='left'") ? -abs(degrees) : abs(degrees)
                    steps.append("ARC,\(Int(abs(radius).rounded())),\(Int(signedDegrees.rounded())),\(max(20, min(127, abs(speed))))")
                    continue
                }

                if line.contains("ctx.drive_for(") || line.contains("ctx.drive_inches(") || line.contains("ctx.pid_drive_set(") {
                    let distance = goodecodeCapturedGroups(pattern: #"(?:drive_for|drive_inches|pid_drive_set)\(\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 12
                    let speed = goodecodeFirstInt(pattern: #"speed\s*=\s*(-?\d+)"#, in: line) ?? 70
                    let duration = max(250, min(2600, Int(abs(distance) * 32.0)))
                    steps.append("DRIVE_MS,\(max(20, min(127, abs(speed)))),\(duration),0")
                    continue
                }

                if line.contains("ctx.drive_ms(") {
                    let duration = goodecodeFirstInt(pattern: #"drive_ms\(\s*(-?\d+)"#, in: line) ?? 500
                    let power = goodecodeFirstInt(pattern: #"power\s*=\s*(-?\d+)"#, in: line) ?? 70
                    steps.append("DRIVE_MS,\(max(-127, min(127, power))),\(max(20, abs(duration))),0")
                    continue
                }

                if line.contains("ctx.turn_to(") || line.contains("ctx.turn_for(") || line.contains("ctx.turn_degrees(") || line.contains("ctx.pid_turn_set(") {
                    let heading = goodecodeCapturedGroups(pattern: #"(?:turn_to|turn_for|turn_degrees|pid_turn_set)\(\s*(-?\d+(?:\.\d+)?)"#, in: line).first.flatMap(Double.init) ?? 45
                    steps.append("TURN_HEADING,\(Int(heading.rounded())),0,0")
                    continue
                }

                if line.contains("ctx.intake_on(") || line.contains("ctx.intake_on()") {
                    steps.append("INTAKE_ON,0,0,0")
                    continue
                }
                if line.contains("ctx.intake_off(") || line.contains("ctx.intake_off()") {
                    steps.append("INTAKE_OFF,0,0,0")
                    continue
                }
                if line.contains("ctx.outtake_on(") || line.contains("ctx.outtake_on()") {
                    steps.append("OUTTAKE_ON,0,0,0")
                    continue
                }
                if line.contains("ctx.outtake_off(") || line.contains("ctx.outtake_off()") {
                    steps.append("OUTTAKE_OFF,0,0,0")
                    continue
                }
                if line.contains("ctx.pneumatic_on(") || line.contains("ctx.pneumatic_on()") {
                    steps.append("PNEUMATIC_ON,0,0,0")
                    continue
                }
                if line.contains("ctx.pneumatic_off(") || line.contains("ctx.pneumatic_off()") {
                    steps.append("PNEUMATIC_OFF,0,0,0")
                    continue
                }
            }
        }

        if steps.isEmpty {
            steps = [
                "WAIT_MS,200,0,0",
                "DRIVE_MS,60,650,0",
                "WAIT_MS,120,0,0"
            ]
        }

        return steps
    }

    private func buildGoodecodeRuntimeArtifact(
        goodecodeRootPath: String,
        manifestPath: String?,
        workspaceName: String,
        workspaceModeLabel: String
    ) -> Result<GoodecodeRuntimeArtifact, UserFacingError> {
        let discovered = discoverReadableGoodecodeFiles(in: goodecodeRootPath, preferredRootNames: ["src", "runtime"])
        let pythonFiles = discovered.filter(isGoodecodePythonSource)

        guard !pythonFiles.isEmpty else {
            return .failure(UserFacingError("No Goodecode Python files were found in this workspace."))
        }

        let resolvedManifestPath = manifestPath ?? URL(fileURLWithPath: goodecodeRootPath).appendingPathComponent("goodecode.toml").path
        let primaryEntry = preferredPrimaryGoodecodeSource(in: pythonFiles, manifestPath: resolvedManifestPath) ?? pythonFiles[0]
        var sources: [(GoodebotSourceFileEntry, String)] = []
        for entry in pythonFiles {
            guard let contents = try? String(contentsOfFile: entry.path, encoding: .utf8) else {
                continue
            }
            sources.append((entry, contents))
        }

        guard !sources.isEmpty else {
            return .failure(UserFacingError("Goodecode Python files exist, but Goodebot could not read them."))
        }

        let sourceTexts = sources.map(\.1)
        let callbacks = goodecodeDetectedCallbacks(in: sourceTexts)
        let apiFeatures = goodecodeDetectedAPIFeatures(in: sourceTexts)
        let resolvedWorkspaceName = resolvedGoodecodeWorkspaceName(
            goodecodeRootPath: goodecodeRootPath,
            manifestPath: manifestPath,
            fallbackName: workspaceName
        )
        let brainIcon = resolvedGoodecodeBrainIcon(manifestPath: manifestPath, sources: sourceTexts)
        let slotName = resolvedGoodecodeSlotName(
            manifestPath: manifestPath,
            sources: sourceTexts,
            fallbackName: resolvedWorkspaceName
        )
        var summaryLines = [
            "Runtime artifact generated from Goodecode Python.",
            "Goodebot can load this file directly into the Digital Brain.",
            "Primary script: \(primaryEntry.relativePath)",
            "Python files: \(sources.count)"
        ]
        if !callbacks.isEmpty {
            summaryLines.append("Callbacks detected: \(callbacks.joined(separator: ", "))")
        }
        if !apiFeatures.isEmpty {
            summaryLines.append("Goodecode APIs detected: \(apiFeatures.joined(separator: ", "))")
        }

        let runtimeRelativePath = "runtime/goodebot_runtime.txt"

        return .success(
            GoodecodeRuntimeArtifact(
                workspaceName: resolvedWorkspaceName,
                workspaceMode: workspaceModeLabel,
                generatedAtISO8601: ISO8601DateFormatter().string(from: Date()),
                primaryScriptRelativePath: primaryEntry.relativePath,
                brainIcon: brainIcon,
                slotName: slotName,
                pythonFiles: sources.map { $0.0.relativePath },
                screenLines: goodecodeScreenPreviewLines(
                    workspaceName: resolvedWorkspaceName,
                    primaryScriptRelativePath: primaryEntry.relativePath,
                    runtimeRelativePath: runtimeRelativePath,
                    fileCount: sources.count,
                    sources: sourceTexts
                ),
                summaryLines: summaryLines,
                basicSteps: goodecodeBasicSteps(from: sourceTexts)
            )
        )
    }

    private func renderGoodecodeRuntimeArtifact(_ artifact: GoodecodeRuntimeArtifact) -> String {
        var lines: [String] = [
            "# Goodebot Goodecode Runtime v1",
            "",
            "[METADATA]",
            "Workspace: \(artifact.workspaceName)",
            "Workspace Mode: \(artifact.workspaceMode)",
            "Generated At: \(artifact.generatedAtISO8601)",
            "Primary Script: \(artifact.primaryScriptRelativePath)",
            "Brain Icon: \(artifact.brainIcon)",
            "Slot Name: \(artifact.slotName)",
            "",
            "[PYTHON FILES]"
        ]

        lines.append(contentsOf: artifact.pythonFiles)
        lines.append("")
        lines.append("[SCREEN]")
        lines.append(contentsOf: artifact.screenLines)
        lines.append("")
        lines.append("[SUMMARY]")
        lines.append(contentsOf: artifact.summaryLines)
        lines.append("")
        lines.append("[BASIC]")
        lines.append(contentsOf: artifact.basicSteps)
        lines.append("")

        return lines.joined(separator: "\n")
    }

    @discardableResult
    private func writeGoodecodeRuntimeArtifact(
        goodecodeRootPath: String,
        manifestPath: String?,
        workspaceName: String,
        workspaceModeLabel: String
    ) throws -> (path: String, preview: String, artifact: GoodecodeRuntimeArtifact) {
        let artifact: GoodecodeRuntimeArtifact
        switch buildGoodecodeRuntimeArtifact(
            goodecodeRootPath: goodecodeRootPath,
            manifestPath: manifestPath,
            workspaceName: workspaceName,
            workspaceModeLabel: workspaceModeLabel
        ) {
        case .failure(let error):
            throw error
        case .success(let built):
            artifact = built
        }

        let runtimePath = goodecodeRuntimeArtifactPath(for: goodecodeRootPath)
        let runtimeURL = URL(fileURLWithPath: runtimePath)
        try FileManager.default.createDirectory(at: runtimeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let preview = renderGoodecodeRuntimeArtifact(artifact)
        try preview.write(to: runtimeURL, atomically: true, encoding: .utf8)
        return (runtimePath, preview, artifact)
    }

    private func writeGoodecodeRuntimeDeploymentFiles(
        to rootURL: URL,
        slot: Int,
        preview: String,
        artifact: GoodecodeRuntimeArtifact
    ) throws {
        let resolvedSlot = max(1, min(4, slot))
        let slotURL = rootURL.appendingPathComponent("auton_plans_slot\(resolvedSlot).txt")
        let activeSlotURL = rootURL.appendingPathComponent("auton_slot.txt")
        let modeURL = rootURL.appendingPathComponent("competition_mode.txt")
        let singleRuntimeURL = rootURL.appendingPathComponent("goodecode_runtime.gcrun")
        let runtimeURL = rootURL.appendingPathComponent("goodebot_runtime.txt")
        let manifestURL = rootURL.appendingPathComponent("goodecode_manifest.json")
        let projectJSONURL = rootURL.appendingPathComponent("goodebot_project.json")
        let portMapURL = rootURL.appendingPathComponent(portMapFileName)
        let controllerMappingURL = rootURL.appendingPathComponent(controllerMappingFileName)
        let plannerControllerMappingURL = rootURL.appendingPathComponent("controller_mapping_auton_planner.txt")
        let personilizationURL = rootURL.appendingPathComponent(personilizationFileName)
        let goodecodeURL = rootURL.appendingPathComponent("goodecode", isDirectory: true)
        let goodecodeRuntimeURL = goodecodeURL.appendingPathComponent("runtime", isDirectory: true)
        let goodecodeAutonURL = goodecodeURL.appendingPathComponent("auton", isDirectory: true)
        let payload = "[BASIC]\n" + artifact.basicSteps.joined(separator: "\n") + "\n"

        try FileManager.default.createDirectory(at: rootURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: goodecodeRuntimeURL, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: goodecodeAutonURL, withIntermediateDirectories: true)
        try payload.write(to: slotURL, atomically: true, encoding: .utf8)
        try "\(resolvedSlot)\n".write(to: activeSlotURL, atomically: true, encoding: .utf8)
        try preview.write(to: singleRuntimeURL, atomically: true, encoding: .utf8)
        try preview.write(to: runtimeURL, atomically: true, encoding: .utf8)
        try payload.write(
            to: goodecodeAutonURL.appendingPathComponent("slot\(resolvedSlot).basic"),
            atomically: true,
            encoding: .utf8
        )
        try preview.write(
            to: goodecodeRuntimeURL.appendingPathComponent("goodecode_runtime.gcrun"),
            atomically: true,
            encoding: .utf8
        )
        try preview.write(
            to: goodecodeRuntimeURL.appendingPathComponent("goodebot_runtime.txt"),
            atomically: true,
            encoding: .utf8
        )
        try writePortMap(portMap, to: portMapURL.path)
        try writePlainTextFile(serializeControllerMapping(), to: controllerMappingURL.path)
        try writePlainTextFile(serializePlannerControllerMapping(), to: plannerControllerMappingURL.path)
        let stabilizedPersonilization = stabilizedWorkspacePersonilization(currentWorkspacePersonalization())
        try writeEncodedTextFile(stabilizedPersonilization, to: personilizationURL.path)
        if let blueprint = currentWorkspaceBlueprint() {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let projectData = try encoder.encode(GoodebotWorkspaceBlueprintDocument(blueprint: blueprint))
            try projectData.write(to: projectJSONURL, options: .atomic)
        }

        let manifest: [String: Any] = [
            "format": "goodecode-sd-runtime-v1",
            "workspaceName": artifact.workspaceName,
            "workspaceMode": artifact.workspaceMode,
            "generatedAt": artifact.generatedAtISO8601,
            "activeSlot": resolvedSlot,
            "slotName": artifact.slotName,
            "primaryScript": artifact.primaryScriptRelativePath,
            "pythonFiles": artifact.pythonFiles,
            "brainIcon": artifact.brainIcon,
            "loader": [
                "mode": "fixed-goodecode-loader",
                "goodecodeRuntimeFile": "goodecode_runtime.gcrun",
                "autonFile": "auton_plans_slot\(resolvedSlot).txt",
                "runtimeFile": "goodebot_runtime.txt",
                "activeSlotFile": "auton_slot.txt"
            ],
            "requiredFiles": [
                personilizationFileName,
                "goodebot_project.json",
                portMapFileName,
                controllerMappingFileName,
                "controller_mapping_auton_planner.txt",
                "goodecode_runtime.gcrun",
                "auton_plans_slot\(resolvedSlot).txt",
                "auton_slot.txt"
            ],
            "namespacedFiles": [
                "goodecode/manifest.json",
                "goodecode/auton/slot\(resolvedSlot).basic",
                "goodecode/runtime/goodecode_runtime.gcrun",
                "goodecode/runtime/goodebot_runtime.txt"
            ]
        ]
        let manifestData = try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys])
        try manifestData.write(to: manifestURL, options: .atomic)
        try manifestData.write(to: goodecodeURL.appendingPathComponent("manifest.json"), options: .atomic)

        if !FileManager.default.fileExists(atPath: modeURL.path) {
            try "Normal mode\nMODE=NORMAL\nCOMPETITION=0\n".write(to: modeURL, atomically: true, encoding: .utf8)
        }
    }

    @discardableResult
    private func writeRequiredGoodecodeSDData(slot: Int) throws -> [String] {
        guard let goodecodeRootPath = nativeGoodecodeDirectoryPath() else {
            throw UserFacingError("Create or import a Goodecode workspace first.")
        }

        refreshSDStatus()
        guard sdMounted, !sdPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw UserFacingError("Mount the V5 SD card before building or uploading Goodecode.")
        }

        let resolvedSlot = max(1, min(4, slot))
        let runtime = try writeGoodecodeRuntimeArtifact(
            goodecodeRootPath: goodecodeRootPath,
            manifestPath: nativeGoodecodeManifestPath(),
            workspaceName: workspaceName,
            workspaceModeLabel: workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
        )
        let rootURL = URL(fileURLWithPath: sdPath, isDirectory: true)
        try writeGoodecodeRuntimeDeploymentFiles(
            to: rootURL,
            slot: resolvedSlot,
            preview: runtime.preview,
            artifact: runtime.artifact
        )
        return [
            personilizationFileName,
            "goodebot_project.json",
            portMapFileName,
            controllerMappingFileName,
            "controller_mapping_auton_planner.txt",
            "goodecode_runtime.gcrun",
            "goodebot_runtime.txt",
            "auton_plans_slot\(resolvedSlot).txt",
            "auton_slot.txt",
            "goodecode_manifest.json"
        ]
    }

    private func prepareRequiredGoodecodeSDDataForDeploy(project: ProsProject, operation: ProjectOperation) -> Bool {
        guard shouldUseGoodecodeDeployProject(for: project) else {
            return true
        }

        do {
            let writtenFiles = try writeRequiredGoodecodeSDData(slot: project.slot)
            appendDeployLog("Required Goodecode SD data written before \(operation.rawValue.lowercased()): \(writtenFiles.joined(separator: ", "))")
            appendLog("Goodecode SD data is ready for \(project.name) at \(sdPath).")
            return true
        } catch let error as UserFacingError {
            setProjectOperationState(.failed(operation, -10), for: project)
            appendDeployLog("Goodecode SD data required before \(operation.rawValue.lowercased()): \(error.message)")
            appendLog("Goodecode SD data check failed for \(project.name): \(error.message)")
            return false
        } catch {
            setProjectOperationState(.failed(operation, -10), for: project)
            appendDeployLog("Goodecode SD data write failed before \(operation.rawValue.lowercased()): \(error.localizedDescription)")
            appendLog("Goodecode SD data write failed for \(project.name): \(error.localizedDescription)")
            return false
        }
    }

    public func prepareGoodecodeImportPlan(
        from selectionPath: String,
        completion: @escaping (Result<GoodecodeImportPlan, UserFacingError>) -> Void
    ) {
        let resolvedSelection: ResolvedGoodecodeImportSelection
        switch resolvedGoodecodeImportSelection(from: selectionPath) {
        case .failure(let error):
            DispatchQueue.main.async {
                completion(.failure(error))
            }
            return
        case .success(let resolved):
            resolvedSelection = resolved
        }

        contentLoadQueue.async {
            let discovered = self.discoverReadableGoodecodeFiles(
                in: resolvedSelection.goodecodeRootPath,
                preferredRootNames: ["src", "runtime"]
            )
            let pythonFiles = discovered.filter(self.isGoodecodePythonSource)
            let detectedMotorPreview = self.scanDetectedMotors(projectPath: resolvedSelection.goodecodeRootPath)

            do {
                let runtime = try self.writeGoodecodeRuntimeArtifact(
                    goodecodeRootPath: resolvedSelection.goodecodeRootPath,
                    manifestPath: resolvedSelection.manifestPath,
                    workspaceName: resolvedSelection.workspaceName,
                    workspaceModeLabel: "imported-goodecode"
                )

                let plan = GoodecodeImportPlan(
                    id: UUID().uuidString,
                    selectionRootPath: selectionPath,
                    workspaceRootPath: resolvedSelection.workspaceRootPath,
                    goodecodeRootPath: resolvedSelection.goodecodeRootPath,
                    workspaceName: resolvedSelection.workspaceName,
                    manifestPath: resolvedSelection.manifestPath,
                    pythonFiles: pythonFiles,
                    detectedMotors: detectedMotorPreview.motors,
                    detectedMotorStatus: detectedMotorPreview.status,
                    runtimeArtifactPath: runtime.path,
                    runtimeStatus: "Runtime file generated and ready for Goodebot import.",
                    runtimePreview: runtime.preview
                )

                DispatchQueue.main.async {
                    completion(.success(plan))
                }
            } catch let error as UserFacingError {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(UserFacingError("Could not generate a Goodebot runtime file from the selected Goodecode workspace.")))
                }
            }
        }
    }

    public func importGoodecodeImportPlan(_ plan: GoodecodeImportPlan) -> String? {
        importGoodecodeWorkspace(from: plan.selectionRootPath, preparedPlan: plan)
    }

    public func generateNativeGoodecodeRuntimeArtifact() -> String {
        guard let goodecodeRootPath = nativeGoodecodeDirectoryPath() else {
            return "Create or import a Goodecode workspace first."
        }

        do {
            let runtime = try writeGoodecodeRuntimeArtifact(
                goodecodeRootPath: goodecodeRootPath,
                manifestPath: nativeGoodecodeManifestPath(),
                workspaceName: workspaceName,
                workspaceModeLabel: workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
            )
            appendLog("Generated Goodecode runtime artifact at \(runtime.path).")
            invalidatePerformanceCaches([.brainPreview, .goodecodeIndex])
            return "Goodebot runtime file refreshed at \(runtime.path)."
        } catch let error as UserFacingError {
            appendLog("Goodecode runtime generation failed: \(error.message)")
            return error.message
        } catch {
            appendLog("Goodecode runtime generation failed: \(error.localizedDescription)")
            return "Could not generate the Goodebot runtime file."
        }
    }

    public func loadNativeGoodecodeRuntimeIntoDigitalBrain(slot: Int = 1) -> String {
        guard let goodecodeRootPath = nativeGoodecodeDirectoryPath() else {
            return "Create or import a Goodecode workspace first."
        }

        let resolvedSlot = max(1, min(4, slot))

        do {
            let runtime = try writeGoodecodeRuntimeArtifact(
                goodecodeRootPath: goodecodeRootPath,
                manifestPath: nativeGoodecodeManifestPath(),
                workspaceName: workspaceName,
                workspaceModeLabel: workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
            )

            guard virtualBrain.ensureVirtualSDReady() else {
                return "Set the Virtual SD path first so Goodebot can load the runtime."
            }

            let rootURL = URL(fileURLWithPath: virtualBrain.virtualSDPath, isDirectory: true)
            try writeGoodecodeRuntimeDeploymentFiles(
                to: rootURL,
                slot: resolvedSlot,
                preview: runtime.preview,
                artifact: runtime.artifact
            )

            virtualBrain.loadActiveSlotFromVirtualSD()
            currentSection = .digitalTwin
            appendLog("Loaded Goodecode runtime into Digital Brain slot \(resolvedSlot) from \(runtime.path).")
            return "Loaded Goodecode runtime into the Digital Brain on slot \(resolvedSlot)."
        } catch let error as UserFacingError {
            appendLog("Digital Brain runtime load failed: \(error.message)")
            return error.message
        } catch {
            appendLog("Digital Brain runtime load failed: \(error.localizedDescription)")
            return "Could not load the Goodecode runtime into the Digital Brain."
        }
    }

    public func saveNativeGoodecodeRuntimeToMountedSD(slot: Int = 1) -> String {
        guard let goodecodeRootPath = nativeGoodecodeDirectoryPath() else {
            return "Create or import a Goodecode workspace first."
        }

        refreshSDStatus()
        guard sdMounted else {
            return "Mount the V5 SD card first so Goodebot can save the runtime files."
        }

        let resolvedSlot = max(1, min(4, slot))

        do {
            let runtime = try writeGoodecodeRuntimeArtifact(
                goodecodeRootPath: goodecodeRootPath,
                manifestPath: nativeGoodecodeManifestPath(),
                workspaceName: workspaceName,
                workspaceModeLabel: workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
            )

            let rootURL = URL(fileURLWithPath: sdPath, isDirectory: true)
            try writeGoodecodeRuntimeDeploymentFiles(
                to: rootURL,
                slot: resolvedSlot,
                preview: runtime.preview,
                artifact: runtime.artifact
            )

            appendLog("Updated Goodecode SD runtime bundle for slot \(resolvedSlot) at \(sdPath).")
            return "Updated the mounted SD card for slot \(resolvedSlot). If the Goodecode loader is already installed on the brain, this changes the next run without another upload."
        } catch let error as UserFacingError {
            appendLog("Mounted SD runtime save failed: \(error.message)")
            return error.message
        } catch {
            appendLog("Mounted SD runtime save failed: \(error.localizedDescription)")
            return "Could not save the Goodecode runtime files to the mounted SD card."
        }
    }

    public func loadGoodecodeScreenPreview(
        for project: ProsProject,
        force: Bool = false,
        completion: @escaping (GoodebotBrainScreenPreview) -> Void
    ) {
        let cacheKey = project.relativePath
        let cacheSignature = brainScreenPreviewSignature(for: project)
        if !force,
           let cached = cachedBrainScreenPreviewsByProject[cacheKey],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.preview)
            }
            return
        }

        guard let projectRoot = resolvedProjectDisplayPath(for: project) else {
            DispatchQueue.main.async {
                completion(GoodebotBrainScreenPreview(lines: [], status: "Project path not found for \(project.name)."))
            }
            return
        }

        contentLoadQueue.async {
            do {
                let runtime = try self.writeGoodecodeRuntimeArtifact(
                    goodecodeRootPath: projectRoot,
                    manifestPath: URL(fileURLWithPath: projectRoot).appendingPathComponent("goodecode.toml").path,
                    workspaceName: project.name,
                    workspaceModeLabel: self.workspaceMode == .importedGoodecode ? "imported-goodecode" : "created-in-goodecode"
                )
                let preview = GoodebotBrainScreenPreview(
                    lines: runtime.artifact.screenLines,
                    status: "Loaded Goodecode screen preview from \(runtime.artifact.primaryScriptRelativePath).",
                    hasUserUI: true,
                    hasExternalUI: false
                )
                DispatchQueue.main.async {
                    self.cachedBrainScreenPreviewsByProject[cacheKey] = CachedBrainScreenPreview(signature: cacheSignature, preview: preview)
                    completion(preview)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(
                        GoodebotBrainScreenPreview(
                            lines: [],
                            status: "Could not generate a Goodecode runtime preview for \(project.name)."
                        )
                    )
                }
            }
        }
    }

    public func loadProjectBrainScreenPreview(
        for project: ProsProject,
        force: Bool = false,
        completion: @escaping (GoodebotBrainScreenPreview) -> Void
    ) {
        switch projectSourceKind(for: project) {
        case "goodecode-created", "goodecode-imported":
            loadGoodecodeScreenPreview(for: project, force: force, completion: completion)
        default:
            loadProsScreenPreview(for: project, force: force, completion: completion)
        }
    }

    public func loadGoodecodeSourceIndex(
        for project: ProsProject,
        force: Bool = false,
        completion: @escaping ([GoodebotSourceFileEntry], String) -> Void
    ) {
        guard let projectRootPath = resolvedProjectDisplayPath(for: project) else {
            DispatchQueue.main.async {
                completion([], "Project path not found: \(project.relativePath)")
            }
            return
        }

        let cacheKey = normalizedPath(projectRootPath)
        let cacheSignature = goodecodeSourceIndexSignature(for: projectRootPath)
        if !force,
           let cached = cachedSourceIndicesByProject[cacheKey],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.files, "Loaded \(cached.files.count) files from \(project.name).")
            }
            return
        }

        let started = Date()
        contentLoadQueue.async {
            let discovered = self.discoverGoodecodeFiles(in: projectRootPath)
            let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
            DispatchQueue.main.async {
                self.cachedSourceIndicesByProject[cacheKey] = CachedSourceIndex(signature: cacheSignature, files: discovered)
                self.noteGoodecodeFileListLatency(elapsedMs)
                completion(discovered, discovered.isEmpty ? "No readable files found in \(project.name)." : "Loaded \(discovered.count) files from \(project.name).")
            }
        }
    }

    public func loadGoodecodeFilePreview(
        at filePath: String,
        completion: @escaping (GoodebotSourceFilePreview?, String?) -> Void
    ) {
        let fileURL = URL(fileURLWithPath: filePath)
        let fileAttributes = try? FileManager.default.attributesOfItem(atPath: filePath)
        let modificationDate = fileAttributes?[.modificationDate] as? Date
        let fileSize = (fileAttributes?[.size] as? NSNumber)?.int64Value ?? 0
        let modificationTimeInterval = modificationDate?.timeIntervalSince1970 ?? 0
        let cacheSignature = "\(modificationTimeInterval)|\(fileSize)"

        if let cached = cachedSourcePreviewsByPath[filePath],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.preview, nil)
            }
            return
        }

        let started = Date()
        contentLoadQueue.async {
            do {
                let handle = try FileHandle(forReadingFrom: fileURL)
                defer { try? handle.close() }

                let rawData = try handle.read(upToCount: self.goodecodeMaxPreviewBytes + 1) ?? Data()
                let isTruncated = rawData.count > self.goodecodeMaxPreviewBytes
                let displayData = isTruncated ? rawData.prefix(self.goodecodeMaxPreviewBytes) : rawData[...]
                var text = String(data: displayData, encoding: .utf8) ?? String(decoding: displayData, as: UTF8.self)
                if isTruncated {
                    text += "\n\n// Preview truncated at \(self.goodecodeMaxPreviewBytes) bytes."
                }
                let lineCount = text.components(separatedBy: .newlines).count
                let preview = GoodebotSourceFilePreview(
                    path: filePath,
                    contents: text,
                    fileSize: fileSize,
                    modificationTimeInterval: modificationTimeInterval,
                    usePlainRendering: displayData.count > self.goodecodeSyntaxHighlightingByteThreshold || lineCount > self.goodecodeSyntaxHighlightingLineThreshold
                )
                let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
                DispatchQueue.main.async {
                    self.cachedSourcePreviewsByPath[filePath] = CachedSourcePreview(signature: cacheSignature, preview: preview)
                    self.noteGoodecodeFilePreviewLatency(elapsedMs)
                    completion(preview, nil)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil, "Failed to read file: \(error.localizedDescription)")
                }
            }
        }
    }

    private func brainScreenPreviewSignature(for project: ProsProject) -> String {
        guard let projectRoot = resolvedProjectDisplayPath(for: project) else {
            return "missing"
        }
        return [
            normalizedPath(projectRoot),
            fileModificationSignature(at: URL(fileURLWithPath: projectRoot).appendingPathComponent("src").path),
            fileModificationSignature(at: URL(fileURLWithPath: projectRoot).appendingPathComponent("include").path)
        ].joined(separator: "|")
    }

    public func loadProsScreenPreview(
        for project: ProsProject,
        force: Bool = false,
        completion: @escaping (GoodebotBrainScreenPreview) -> Void
    ) {
        let cacheKey = project.relativePath
        let cacheSignature = brainScreenPreviewSignature(for: project)
        if !force,
           let cached = cachedBrainScreenPreviewsByProject[cacheKey],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.preview)
            }
            return
        }

        let started = Date()
        extractProsScreenPreview(for: project) { preview in
            let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
            self.cachedBrainScreenPreviewsByProject[cacheKey] = CachedBrainScreenPreview(signature: cacheSignature, preview: preview)
            self.noteBrainPreviewLatency(elapsedMs)
            completion(preview)
        }
    }

    private func workspaceAutonMenuCacheKey() -> String {
        [
            normalizedPath(repoPath),
            sdMounted ? normalizedPath(sdPath) : "sd-unmounted",
            workspaceMode.rawValue
        ].joined(separator: "|")
    }

    private func workspaceAutonMenuSignature() -> String {
        let repoRoot = repoPath.trimmingCharacters(in: .whitespacesAndNewlines)
        let virtualRoot = repoRoot.isEmpty ? "" : URL(fileURLWithPath: repoRoot, isDirectory: true)
            .appendingPathComponent("Developer Extras")
            .appendingPathComponent("VirtualBrainSD")
            .path
        let sdRoot = sdMounted ? normalizedPath(sdPath) : ""
        return [
            normalizedPath(repoRoot),
            fileModificationSignature(at: virtualRoot),
            fileModificationSignature(at: virtualRoot.isEmpty ? "" : URL(fileURLWithPath: virtualRoot).appendingPathComponent("auton_slot.txt").path),
            fileModificationSignature(at: sdRoot),
            fileModificationSignature(at: sdRoot.isEmpty ? "" : URL(fileURLWithPath: sdRoot).appendingPathComponent("auton_slot.txt").path)
        ].joined(separator: "|")
    }

    private func collectAutonMenuEntries(from root: URL, source: GoodebotAutonMenuSource) -> [GoodebotAutonMenuEntry] {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: root.path) else { return [] }

        var entries: [GoodebotAutonMenuEntry] = []
        if let enumerator = fileManager.enumerator(at: root, includingPropertiesForKeys: nil) {
            for case let url as URL in enumerator {
                guard url.pathExtension == "txt" else { continue }
                guard let slot = slotNumber(from: url.lastPathComponent), (1...4).contains(slot) else { continue }
                let relative = url.path.replacingOccurrences(of: root.path, with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                entries.append(
                    GoodebotAutonMenuEntry(
                        id: "\(source.rawValue)::\(relative)",
                        title: "Slot \(slot)",
                        detail: "\(source.label) · \(relative)",
                        path: url.path,
                        source: source,
                        slot: slot
                    )
                )
            }
        }
        return entries
    }

    private func readAutonSlotValue(from root: URL) -> Int? {
        let slotURL = root.appendingPathComponent("auton_slot.txt")
        guard let text = try? String(contentsOf: slotURL, encoding: .utf8) else { return nil }
        guard let slot = Int(text.trimmingCharacters(in: .whitespacesAndNewlines)),
              (1...4).contains(slot) else {
            return nil
        }
        return slot
    }

    private func slotNumber(from fileName: String) -> Int? {
        let lower = fileName.lowercased()
        guard lower.hasPrefix("auton_plans_slot") else { return nil }
        let digits = lower
            .replacingOccurrences(of: "auton_plans_slot", with: "")
            .replacingOccurrences(of: ".txt", with: "")
        return Int(digits)
    }

    public func loadAutonMenuPayload(
        completion: @escaping ([GoodebotAutonMenuEntry], Int, Int, String) -> Void
    ) {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            DispatchQueue.main.async {
                completion([], 1, 1, "Select a repository to load Virtual SD autons.")
            }
            return
        }

        let cacheKey = workspaceAutonMenuCacheKey()
        let cacheSignature = workspaceAutonMenuSignature()
        if let cached = cachedAutonMenuPayloadsByWorkspace[cacheKey],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.entries, cached.virtualDefaultSlot, cached.sdDefaultSlot, cached.status)
            }
            return
        }

        let repoRoot = URL(fileURLWithPath: repoPath, isDirectory: true)
        let virtualRoot = repoRoot
            .appendingPathComponent("Developer Extras")
            .appendingPathComponent("VirtualBrainSD")
        let started = Date()

        contentLoadQueue.async {
            var entries: [GoodebotAutonMenuEntry] = []
            entries.append(contentsOf: self.collectAutonMenuEntries(from: virtualRoot, source: .virtualSD))
            let virtualDefaultSlot = self.readAutonSlotValue(from: virtualRoot) ?? 1

            var sdDefaultSlot = 1
            if self.sdMounted {
                let sdRoot = URL(fileURLWithPath: self.sdPath, isDirectory: true)
                entries.append(contentsOf: self.collectAutonMenuEntries(from: sdRoot, source: .computerSD))
                sdDefaultSlot = self.readAutonSlotValue(from: sdRoot) ?? 1
            }

            if self.workspaceMode == .createdInWizard {
                entries = entries.map { entry in
                    guard entry.source == .virtualSD, entry.slot == 1 else { return entry }
                    return GoodebotAutonMenuEntry(
                        id: entry.id,
                        title: "Create Auton (Slot 1)",
                        detail: entry.detail,
                        path: entry.path,
                        source: entry.source,
                        slot: entry.slot
                    )
                }
            }

            let sorted = entries.sorted { lhs, rhs in
                if lhs.source != rhs.source {
                    return lhs.source == .virtualSD
                }
                if let lSlot = lhs.slot, let rSlot = rhs.slot, lSlot != rSlot {
                    return lSlot < rSlot
                }
                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            }
            let status = sorted.isEmpty ? "No auton plans found on Virtual SD or SD card." : "Auton menu ready."
            let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
            let payload = CachedAutonMenuPayload(
                signature: cacheSignature,
                entries: sorted,
                virtualDefaultSlot: virtualDefaultSlot,
                sdDefaultSlot: sdDefaultSlot,
                status: status
            )
            DispatchQueue.main.async {
                self.cachedAutonMenuPayloadsByWorkspace[cacheKey] = payload
                self.noteAutonMenuLatency(elapsedMs)
                completion(sorted, virtualDefaultSlot, sdDefaultSlot, status)
            }
        }
    }

    public func loadAutonPreview(
        for entry: GoodebotAutonMenuEntry,
        maxSpeedInPerS: Double,
        startX: Double,
        startY: Double,
        completion: @escaping (GoodebotAutonPreviewSnapshot) -> Void
    ) {
        let cacheSignature = [
            fileModificationSignature(at: entry.path),
            "\(maxSpeedInPerS)",
            "\(startX)",
            "\(startY)"
        ].joined(separator: "|")

        if let cached = cachedAutonPreviewsByPath[entry.path],
           cached.signature == cacheSignature {
            DispatchQueue.main.async {
                completion(cached.preview)
            }
            return
        }

        let started = Date()
        contentLoadQueue.async {
            do {
                let text = try String(contentsOfFile: entry.path, encoding: .utf8)
                let lines = text
                    .components(separatedBy: .newlines)
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty && !$0.hasPrefix("#") && !$0.hasPrefix("[") }

                var x = startX
                var y = startY
                var heading = 0.0
                var waypoints: [GoodebotAutonPreviewWaypoint] = [
                    GoodebotAutonPreviewWaypoint(x: x, y: y, headingDeg: heading)
                ]

                for line in lines {
                    let parts = line.split(separator: ",")
                    guard let raw = parts.first else { continue }
                    let command = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

                    switch command {
                    case "TURN_HEADING":
                        if parts.count > 1, let deg = Double(parts[1].trimmingCharacters(in: .whitespaces)) {
                            heading = deg
                        }
                    case "DRIVE_MS":
                        let speed = parts.count > 1 ? (Double(parts[1].trimmingCharacters(in: .whitespaces)) ?? 0) : 0
                        let duration = parts.count > 2 ? (Double(parts[2].trimmingCharacters(in: .whitespaces)) ?? 0) : 0
                        let distance = maxSpeedInPerS * (abs(min(max(speed, -127), 127)) / 127.0) * (duration / 1000.0)
                        let radians = heading * .pi / 180.0
                        x = min(max(x + cos(radians) * (speed < 0 ? -distance : distance), 0), 144)
                        y = min(max(y + sin(radians) * (speed < 0 ? -distance : distance), 0), 144)
                        waypoints.append(GoodebotAutonPreviewWaypoint(x: x, y: y, headingDeg: heading))
                    case "TANK_MS":
                        let left = parts.count > 1 ? (Double(parts[1].trimmingCharacters(in: .whitespaces)) ?? 0) : 0
                        let right = parts.count > 2 ? (Double(parts[2].trimmingCharacters(in: .whitespaces)) ?? 0) : 0
                        let duration = parts.count > 3 ? (Double(parts[3].trimmingCharacters(in: .whitespaces)) ?? 0) : 0
                        let speed = (left + right) / 2.0
                        let distance = maxSpeedInPerS * (abs(min(max(speed, -127), 127)) / 127.0) * (duration / 1000.0)
                        let radians = heading * .pi / 180.0
                        x = min(max(x + cos(radians) * (speed < 0 ? -distance : distance), 0), 144)
                        y = min(max(y + sin(radians) * (speed < 0 ? -distance : distance), 0), 144)
                        waypoints.append(GoodebotAutonPreviewWaypoint(x: x, y: y, headingDeg: heading))
                    default:
                        continue
                    }
                }

                let status = waypoints.count < 2
                    ? "Loaded \(entry.title) but found fewer than 2 drive segments."
                    : "Previewing \(entry.title) (\(waypoints.count) points)."
                let preview = GoodebotAutonPreviewSnapshot(
                    fileName: entry.title,
                    sourceLabel: entry.detail,
                    waypoints: waypoints,
                    status: status
                )
                let elapsedMs = Int(Date().timeIntervalSince(started) * 1000)
                DispatchQueue.main.async {
                    self.cachedAutonPreviewsByPath[entry.path] = CachedAutonPreviewPayload(signature: cacheSignature, preview: preview)
                    self.noteAutonPreviewLatency(elapsedMs)
                    completion(preview)
                }
            } catch {
                let preview = GoodebotAutonPreviewSnapshot(
                    fileName: entry.title,
                    sourceLabel: entry.detail,
                    waypoints: [],
                    status: "Preview load failed: \(error.localizedDescription)"
                )
                DispatchQueue.main.async {
                    completion(preview)
                }
            }
        }
    }

    public func runSourceSyntaxCheck(
        for project: ProsProject,
        completion: @escaping (SourceSyntaxCheckResult) -> Void
    ) {
        guard let projectPath = resolveProjectPathForDisplay(project) else {
            DispatchQueue.main.async {
                completion(
                    SourceSyntaxCheckResult(
                        success: false,
                        exitCode: -3,
                        summary: "Project path not found for \(project.name).",
                        details: "Goodebot could not resolve the selected imported project on disk."
                    )
                )
            }
            return
        }

        _ = repairProsProjectScaffoldIfNeeded(project: project, projectPath: projectPath)
        _ = patchUnsupportedLinkerFlagsIfNeeded(projectPath: projectPath)

        guard let prosPath = prosExecutablePath() else {
            DispatchQueue.main.async {
                completion(
                    SourceSyntaxCheckResult(
                        success: false,
                        exitCode: -4,
                        summary: "Goodecode project tool is not available for syntax checks.",
                        details: "The Goodecode project tool was not found in PATH. Install the deploy toolchain and restart Goodebot so imported-project syntax checks can run."
                    )
                )
            }
            return
        }

        let buildAttempts: [([String], String, String)] = [
            ([prosPath, "make", "--project", projectPath], repoPath, "pros make --project \(projectPath)"),
            ([prosPath, "make", "--project", projectPath, "all"], repoPath, "pros make --project \(projectPath) all"),
            ([prosPath, "make"], projectPath, "pros make (cwd project)"),
            ([prosPath, "make", "all"], projectPath, "pros make all (cwd project)")
        ]
        let prosEnv = prosExecutionEnvironment()

        func finish(status: Int32, output: String) {
            let result = syntaxCheckResult(for: project, status: status, output: output)
            DispatchQueue.main.async {
                completion(result)
            }
        }

        func runAttempt(_ index: Int, lastStatus: Int32 = 1, lastOutput: String = "") {
            guard index < buildAttempts.count else {
                finish(status: lastStatus, output: lastOutput)
                return
            }

            let (command, cwd, label) = buildAttempts[index]
            runCommandCapture(
                command,
                cwd: cwd,
                label: "\(label) (\(project.name)) [syntax check \(index + 1)/\(buildAttempts.count)]",
                timeoutSeconds: min(buildTimeoutSeconds, 90),
                extraEnv: prosEnv
            ) { status, output in
                if status == 0 {
                    finish(status: 0, output: output)
                    return
                }

                if self.outputIndicatesMissingArmToolchain(output) {
                    finish(status: -7, output: output + "\n" + self.armToolchainHint())
                    return
                }

                if self.outputIndicatesIncompatibleArmToolchain(output) {
                    finish(status: -8, output: output + "\n" + self.armToolchainCompatibilityHint())
                    return
                }

                if index + 1 < buildAttempts.count {
                    self.appendLog("Syntax check retry for \(project.name): attempting fallback command...")
                    runAttempt(index + 1, lastStatus: status, lastOutput: output)
                    return
                }

                finish(status: status, output: output)
            }
        }

        runAttempt(0)
    }

    private func validateCompetitionAutonomous(
        for project: ProsProject,
        projectPath: String,
        operation: ProjectOperation
    ) -> Bool {
        let mainPath = URL(fileURLWithPath: projectPath).appendingPathComponent("src/main.cpp").path
        guard FileManager.default.fileExists(atPath: mainPath) else {
            appendLog("Failed: missing src/main.cpp for \(project.name)")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        guard let source = try? String(contentsOfFile: mainPath, encoding: .utf8) else {
            appendLog("Failed: could not read autonomous source for \(project.name)")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        guard source.contains("void autonomous(") else {
            appendLog("Failed: \(project.name) is missing void autonomous(), required for competition legality.")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        guard source.contains("void opcontrol(") else {
            appendLog("Failed: \(project.name) is missing void opcontrol(), required for competition legality.")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        if source.contains(#"#include "goodebot_screen_layout.h""#)
            && !source.contains("kGoodecodeCompetitionAutonMaxMs") {
            appendLog("Failed: \(project.name) is missing the Goodecode 15s autonomous competition guard. Rebuild the Goodecode deploy wrapper.")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        if projectRole(for: project) == .autonPlanner && !source.contains("kCompetitionAutonMaxMs") {
            appendLog("Failed: \(project.name) is missing the 15s autonomous competition guard.")
            setProjectOperationState(.failed(operation, -6), for: project)
            return false
        }
        return true
    }

    private func outputIndicatesPortFailure(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("no v5 ports were found")
            || lower.contains("no port provided or located")
            || lower.contains("specify --target if needed")
            || lower.contains("port not found")
            || lower.contains("could not open port")
            || lower.contains("unable to open port")
            || lower.contains("port is unavailable")
            || lower.contains("failed to connect")
            || lower.contains("resource busy")
            || lower.contains("access is denied")
            || lower.contains("permission denied")
            || lower.contains("operation not permitted")
            || lower.contains("input/output error")
            || lower.contains("device not configured")
            || lower.contains("serialexception")
            || (lower.contains("invalid value for '[path]'") && lower.contains("/dev/"))
            || (lower.contains("no such file or directory") && lower.contains("/dev/"))
    }

    private func outputIndicatesPortBusy(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("resource busy")
            || lower.contains("port is busy")
            || lower.contains("device or resource busy")
            || (lower.contains("could not open port") && lower.contains("busy"))
    }

    private func syntaxCheckResult(for project: ProsProject, status: Int32, output: String) -> SourceSyntaxCheckResult {
        if status == 0 {
            let trimmed = trimmedSyntaxCheckOutput(output)
            return SourceSyntaxCheckResult(
                success: true,
                exitCode: 0,
                summary: "No syntax/build errors detected in \(project.name).",
                details: trimmed.isEmpty ? "Goodecode completed the selected project check successfully." : trimmed
            )
        }

        let summary: String
        switch status {
        case -2:
            summary = "Syntax check timed out for \(project.name)."
        case -4:
            summary = "Goodecode project tool is not available for \(project.name)."
        case -7:
            summary = "The Goodecode ARM toolchain is missing for \(project.name)."
        case -8:
            summary = "The detected Goodecode ARM toolchain is incompatible for \(project.name)."
        default:
            summary = "Syntax check failed for \(project.name) (code \(status))."
        }

        let details = trimmedSyntaxCheckOutput(output)
        return SourceSyntaxCheckResult(
            success: false,
            exitCode: status,
            summary: summary,
            details: details.isEmpty ? "Goodecode reported a failure without additional compiler output." : details
        )
    }

    private func trimmedSyntaxCheckOutput(_ output: String) -> String {
        let lines = output
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !lines.isEmpty else {
            return ""
        }

        let relevantFragments = [
            "error:",
            "fatal error",
            "undefined reference",
            "no rule to make target",
            "missing separator",
            "ld:",
            "collect2:",
            "warning:"
        ]

        let highlighted = lines.filter { line in
            relevantFragments.contains { fragment in
                line.localizedCaseInsensitiveContains(fragment)
            }
        }

        let selectedLines = highlighted.isEmpty ? Array(lines.suffix(12)) : Array(highlighted.prefix(12))
        return selectedLines.joined(separator: "\n")
    }

    private func statusLikelyPortFailure(status: Int32, output: String) -> Bool {
        guard status == 5 || status == 2 || status == 1 else {
            return false
        }
        let lower = output.lowercased()
        let mentionsSerialTarget =
            lower.contains("/dev/")
            || lower.contains("serial")
            || lower.contains("usbmodem")
            || lower.contains("usbserial")
            || lower.contains(" port ")
        let mentionsFailure =
            lower.contains("failed")
            || lower.contains("error")
            || lower.contains("not found")
            || lower.contains("could not")
            || lower.contains("unable")
            || lower.contains("denied")
            || lower.contains("busy")
        return mentionsSerialTarget && mentionsFailure
    }

    private func outputIndicatesMissingBuildArtifact(_ output: String) -> Bool {
        let lower = output.lowercased()
        return (lower.contains("no such file or directory")
                && (lower.contains("hot.package")
                    || lower.contains("cold.package")
                    || lower.contains("/bin/")))
            || lower.contains("no output files were found")
            || lower.contains("project has not been built")
            || lower.contains("build the project first")
            || lower.contains("could not find binary")
    }

    private func outputIndicatesMissingArmToolchain(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("arm-none-eabi-g++: command not found")
            || lower.contains("arm-none-eabi-gcc: command not found")
            || lower.contains("arm-none-eabi-ld: command not found")
            || (lower.contains("no such file or directory") && lower.contains("arm-none-eabi-g++"))
            || (lower.contains("no such file or directory") && lower.contains("arm-none-eabi-gcc"))
    }

    private func outputIndicatesIncompatibleArmToolchain(_ output: String) -> Bool {
        let lower = output.lowercased()
        return lower.contains("undefined reference to `std::__throw_bad_array_new_length()'")
            || lower.contains("undefined reference to `std::__cxx11::basic_string")
            || lower.contains("cannot find -lstdc++")
            || (lower.contains("undefined reference") && lower.contains("arm-none-eabi"))
    }

    private func armToolchainHint() -> String {
        let localCandidates = discoveredLocalArmToolchainBins().map { "\($0)/arm-none-eabi-g++" }
        let home = homeDirectoryURL
        let standardCandidates: [String]
        #if os(Windows)
        standardCandidates = [
            home.appendingPathComponent("AppData/Local/Programs/PROS/toolchain/bin/arm-none-eabi-g++").path,
            "C:\\Program Files\\PROS\\toolchain\\bin\\arm-none-eabi-g++",
            "C:\\Program Files (x86)\\PROS\\toolchain\\bin\\arm-none-eabi-g++"
        ]
        #elseif os(Linux)
        standardCandidates = [
            "/usr/local/bin/arm-none-eabi-g++",
            "/usr/bin/arm-none-eabi-g++",
            home.appendingPathComponent(".pros/toolchain/gcc-arm-none-eabi/bin/arm-none-eabi-g++").path,
            home.appendingPathComponent(".pros/toolchain/arm-none-eabi/bin/arm-none-eabi-g++").path,
            home.appendingPathComponent(".pros/toolchains/gcc-arm-none-eabi/bin/arm-none-eabi-g++").path,
            home.appendingPathComponent(".pros/toolchains/arm-none-eabi/bin/arm-none-eabi-g++").path
        ]
        #else
        standardCandidates = [
            "/opt/homebrew/bin/arm-none-eabi-g++",
            "/usr/local/bin/arm-none-eabi-g++",
            home.appendingPathComponent(".pros/toolchain/gcc-arm-none-eabi/bin/arm-none-eabi-g++").path,
            home.appendingPathComponent(".pros/toolchain/arm-none-eabi/bin/arm-none-eabi-g++").path
        ]
        #endif
        if let compiler = resolveExecutable("arm-none-eabi-g++", preferredPaths: localCandidates + standardCandidates) {
            return "Detected compiler at \(compiler). Retry build after restarting Goodebot so the updated PATH is applied."
        }
        return "Install the Goodecode ARM toolchain, then retry."
    }

    private func armToolchainCompatibilityHint() -> String {
        "Detected an incompatible ARM toolchain in PATH. Install/use the Goodecode ARM toolchain (GCC Arm 13+) and ensure it appears before Homebrew's old toolchain, then retry."
    }

    private func hasUploadArtifact(projectPath: String) -> Bool {
        compiledUploadArtifactPath(projectPath: projectPath) != nil
    }

    private func compiledUploadArtifactPath(projectPath: String) -> String? {
        let candidates = [
            "bin/hot.package.bin",
            "bin/monolith.bin"
        ]
        for relative in candidates {
            let full = URL(fileURLWithPath: projectPath).appendingPathComponent(relative).path
            if FileManager.default.fileExists(atPath: full) {
                return full
            }
        }
        return nil
    }

    private func releasesRootURL() -> URL {
        if (workspaceMode == .createdInWizard || workspaceMode == .importedGoodecode),
           let goodecodeRoot = nativeGoodecodeDirectoryPath() {
            return URL(fileURLWithPath: goodecodeRoot, isDirectory: true)
                .appendingPathComponent("runtime", isDirectory: true)
                .appendingPathComponent("releases", isDirectory: true)
        }

        return URL(fileURLWithPath: repoPath)
            .appendingPathComponent("Goodebot Output", isDirectory: true)
            .appendingPathComponent("Releases", isDirectory: true)
    }

    private func releaseProjectFolderName(for project: ProsProject) -> String {
        let raw = project.name.isEmpty ? project.relativePath : project.name
        return raw
            .replacingOccurrences(of: "[^A-Za-z0-9._-]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    }

    private func releaseProjectRootURL(for project: ProsProject) -> URL {
        releasesRootURL().appendingPathComponent(releaseProjectFolderName(for: project))
    }

    private func currentBuildBinaryURL(for project: ProsProject, flavor: GoodebotBuildFlavor) -> URL {
        releaseProjectRootURL(for: project).appendingPathComponent("current_\(flavor.filePrefix).bin")
    }

    private func currentBuildInfoURL(for project: ProsProject, flavor: GoodebotBuildFlavor) -> URL {
        releaseProjectRootURL(for: project).appendingPathComponent("current_\(flavor.filePrefix).txt")
    }

    private func buildArchiveDirectoryURL(for project: ProsProject, flavor: GoodebotBuildFlavor) -> URL {
        let folderName = flavor == .release ? "log" : "developer_log"
        return releaseProjectRootURL(for: project).appendingPathComponent(folderName)
    }

    private func releaseTimestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter.string(from: Date())
    }

    private func ensureReleaseFolders(for project: ProsProject) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: releaseProjectRootURL(for: project), withIntermediateDirectories: true)
        try fm.createDirectory(at: buildArchiveDirectoryURL(for: project, flavor: .release), withIntermediateDirectories: true)
        try fm.createDirectory(at: buildArchiveDirectoryURL(for: project, flavor: .developer), withIntermediateDirectories: true)
    }

    private func publishCompiledBuild(for project: ProsProject, projectPath: String, flavor: GoodebotBuildFlavor) {
        guard let artifact = compiledUploadArtifactPath(projectPath: projectPath) else {
            appendLog("\(flavor.rawValue) build publish skipped for \(project.name): no build artifact found.")
            return
        }

        do {
            try ensureReleaseFolders(for: project)
            let currentBinary = currentBuildBinaryURL(for: project, flavor: flavor)
            let currentInfo = currentBuildInfoURL(for: project, flavor: flavor)
            let fm = FileManager.default

            if fm.fileExists(atPath: currentBinary.path) {
                try fm.removeItem(at: currentBinary)
            }
            try fm.copyItem(atPath: artifact, toPath: currentBinary.path)

            let info = [
                "project=\(project.name)",
                "flavor=\(flavor.rawValue)",
                "source=\(artifact)",
                "published=\(ISO8601DateFormatter().string(from: Date()))"
            ].joined(separator: "\n") + "\n"
            try info.write(to: currentInfo, atomically: true, encoding: .utf8)
            appendLog("\(flavor.rawValue) build published: \(currentBinary.path)")
        } catch {
            appendLog("\(flavor.rawValue) publish failed for \(project.name): \(error.localizedDescription)")
        }
    }

    public func currentReleaseDescription(for project: ProsProject) -> String {
        currentBuildDescription(for: project, flavor: .release)
    }

    public func currentDeveloperDescription(for project: ProsProject) -> String {
        currentBuildDescription(for: project, flavor: .developer)
    }

    public func currentBuildDescription(for project: ProsProject, flavor: GoodebotBuildFlavor) -> String {
        let bin = currentBuildBinaryURL(for: project, flavor: flavor)
        let info = currentBuildInfoURL(for: project, flavor: flavor)
        guard FileManager.default.fileExists(atPath: bin.path) else {
            return "Current \(flavor.filePrefix) build: none"
        }
        if let text = try? String(contentsOf: info, encoding: .utf8) {
            let lines = text.split(separator: "\n").map(String.init)
            if let published = lines.first(where: { $0.hasPrefix("published=") }) {
                return "Current \(flavor.filePrefix) build: \(published.replacingOccurrences(of: "published=", with: ""))"
            }
        }
        return "Current \(flavor.filePrefix) build: available"
    }

    public func releaseLogCount(for project: ProsProject) -> Int {
        let root = buildArchiveDirectoryURL(for: project, flavor: .release)
        let entries = (try? FileManager.default.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )) ?? []
        return entries.filter { $0.pathExtension.lowercased() == "bin" }.count
    }

    public func releaseLogDirectoryPath(for project: ProsProject) -> String {
        buildArchiveDirectoryURL(for: project, flavor: .release).path
    }

    public func buildArchiveDirectoryPath(for project: ProsProject, flavor: GoodebotBuildFlavor) -> String {
        buildArchiveDirectoryURL(for: project, flavor: flavor).path
    }

    public func buildArchiveEntries(for project: ProsProject, flavor: GoodebotBuildFlavor) -> [GoodebotBuildArchiveEntry] {
        let root = buildArchiveDirectoryURL(for: project, flavor: flavor)
        let fm = FileManager.default
        let entries = (try? fm.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: [.contentModificationDateKey, .isRegularFileKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        return entries
            .filter { $0.pathExtension.lowercased() == "bin" }
            .sorted {
                let lhs = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
                let rhs = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
                return lhs > rhs
            }
            .map {
                let modified = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
                return GoodebotBuildArchiveEntry(
                    id: $0.path,
                    fileName: $0.lastPathComponent,
                    path: $0.path,
                    modifiedText: buildArchiveDateString(modified)
                )
            }
    }

    public func archiveCurrentReleaseBuild(for project: ProsProject) {
        archiveCurrentBuild(for: project, flavor: .release)
    }

    public func archiveCurrentDeveloperBuild(for project: ProsProject) {
        archiveCurrentBuild(for: project, flavor: .developer)
    }

    public func archiveCurrentBuild(for project: ProsProject, flavor: GoodebotBuildFlavor) {
        do {
            try ensureReleaseFolders(for: project)
            let currentBinary = currentBuildBinaryURL(for: project, flavor: flavor)
            let currentInfo = currentBuildInfoURL(for: project, flavor: flavor)
            let fm = FileManager.default

            guard fm.fileExists(atPath: currentBinary.path) else {
                appendLog("Archive skipped for \(project.name): no current \(flavor.filePrefix) build.")
                return
            }

            let stamp = releaseTimestamp()
            let archiveBinary = buildArchiveDirectoryURL(for: project, flavor: flavor).appendingPathComponent("\(flavor.filePrefix)_\(stamp).bin")
            try fm.moveItem(at: currentBinary, to: archiveBinary)

            if fm.fileExists(atPath: currentInfo.path) {
                let archiveInfo = buildArchiveDirectoryURL(for: project, flavor: flavor).appendingPathComponent("\(flavor.filePrefix)_\(stamp).txt")
                try? fm.moveItem(at: currentInfo, to: archiveInfo)
            }

            appendLog("Archived \(flavor.filePrefix) build for \(project.name): \(archiveBinary.lastPathComponent)")
        } catch {
            appendLog("Archive failed for \(project.name) (\(flavor.filePrefix)): \(error.localizedDescription)")
        }
    }

    private func buildArchiveDateString(_ date: Date) -> String {
        guard date != .distantPast else {
            return "Unknown date"
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    @discardableResult
    private func patchUnsupportedLinkerFlagsIfNeeded(projectPath: String) -> Bool {
        let commonMkPath = URL(fileURLWithPath: projectPath).appendingPathComponent("common.mk").path
        guard FileManager.default.fileExists(atPath: commonMkPath) else {
            return false
        }
        guard let contents = try? String(contentsOfFile: commonMkPath, encoding: .utf8),
              contents.contains("--no-warn-rwx-segments") else {
            return false
        }

        var updated = contents
            .replacingOccurrences(of: " --no-warn-rwx-segments", with: "")
            .replacingOccurrences(of: "--no-warn-rwx-segments ", with: "")
            .replacingOccurrences(of: "--no-warn-rwx-segments", with: "")

        // Prevent empty linker args from wlprefix when repeated spaces are present.
        let lines = updated.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        updated = lines.map { line in
            guard line.hasPrefix("LNK_FLAGS=") else {
                return line
            }
            return line.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        }.joined(separator: "\n")

        if contents.hasSuffix("\n") && !updated.hasSuffix("\n") {
            updated.append("\n")
        }

        guard updated != contents else {
            return false
        }

        do {
            try updated.write(toFile: commonMkPath, atomically: true, encoding: .utf8)
            appendLog("Patched \(commonMkPath): removed unsupported linker flag --no-warn-rwx-segments.")
            return true
        } catch {
            appendLog("Failed to patch unsupported linker flag in \(commonMkPath): \(error.localizedDescription)")
            return false
        }
    }

    private func brainProgramIcon(for project: ProsProject) -> String {
        _ = project
        return "power"
    }

    private func brainProgramDisplayName(for project: ProsProject) -> String {
        var trimmed = project.name
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmed.lowercased().hasSuffix(".pros") {
            trimmed = URL(fileURLWithPath: trimmed).deletingPathExtension().lastPathComponent
        }
        if trimmed.uppercased().hasSuffix(" PROS") {
            trimmed.removeLast(5)
            trimmed = trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if trimmed.lowercased() == "sequence" || trimmed.lowercased() == "sequence_pros" {
            if let projectRoot = resolvedProjectDisplayPath(for: project),
               let stored = storedProsProjectDisplayName(at: URL(fileURLWithPath: projectRoot)),
               !stored.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                trimmed = stored
            }
        }

        let lowered = trimmed.lowercased()
        if let goodecodeName = preferredGoodecodeSlotDisplayName(),
           lowered.isEmpty
           || lowered == "goodebot project"
           || lowered == "sequence"
           || lowered == "sequence_pros" {
            trimmed = goodecodeName
        }

        let fallback = trimmed.isEmpty ? "Goodebot" : trimmed
        return String(fallback.prefix(24))
    }

    private func brainProgramDescription(for project: ProsProject) -> String {
        let base = "Goodebot by Bansextus(343B)"
        let projectName = brainProgramDisplayName(for: project)
        if projectName.caseInsensitiveCompare("Goodebot") == .orderedSame {
            return base
        }
        return String("\(projectName) - \(base)".prefix(64))
    }

    private func bundledBrainIconResourcePath(named iconName: String) -> String? {
        let normalized = iconName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let resolved = normalized.isEmpty ? "goodebot" : normalized
        let bundled = [
            Bundle.main.url(forResource: "\(resolved)_brain_icon", withExtension: "bmp"),
            Bundle.main.resourceURL?.appendingPathComponent("\(resolved)_brain_icon.bmp"),
            Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/\(resolved)_brain_icon.bmp")
        ].compactMap { $0 }

        for url in bundled where FileManager.default.fileExists(atPath: url.path) {
            return url.path
        }

        let fallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Sources/GoodebotMacUI/Resources/\(resolved)_brain_icon.bmp")
            .path
        if FileManager.default.fileExists(atPath: fallback) {
            return fallback
        }

        return nil
    }

    private func preferredBrainPorts(maxCount: Int = 4) -> [String] {
        refreshBrainStatus()
        var explicitPorts: [String] = []
        if brainDetected && !brainPort.isEmpty {
            explicitPorts.append(brainPort)
        }
        for detected in detectedBrainPorts() where !explicitPorts.contains(detected) {
            explicitPorts.append(detected)
        }
        return Array(explicitPorts.prefix(max(1, maxCount)))
    }

    private func prosPythonExecutablePath() -> String? {
        let directCandidates: [String]
        #if os(Windows)
        let home = homeDirectoryURL
        directCandidates = [
            home.appendingPathComponent("AppData/Local/Programs/Python/Python313/python.exe").path,
            home.appendingPathComponent("AppData/Local/Programs/Python/Python312/python.exe").path,
            home.appendingPathComponent("AppData/Local/Programs/Python/Python311/python.exe").path,
            "C:\\Python313\\python.exe",
            "C:\\Python312\\python.exe",
            "C:\\Python311\\python.exe"
        ]
        if let direct = resolveExecutable("python", preferredPaths: directCandidates)
            ?? resolveExecutable("python3", preferredPaths: directCandidates) {
            return direct
        }
        #elseif os(Linux)
        directCandidates = [
            "/usr/bin/python3",
            "/usr/local/bin/python3",
            "/bin/python3"
        ]
        if let direct = resolveExecutable("python3", preferredPaths: directCandidates) {
            return direct
        }
        #else
        directCandidates = [
            "/Library/Developer/CommandLineTools/usr/bin/python3",
            "/usr/bin/python3",
            "/opt/homebrew/bin/python3",
            "/usr/local/bin/python3"
        ]
        if let direct = resolveExecutable("python3", preferredPaths: directCandidates) {
            return direct
        }
        #endif

        guard let prosPath = prosExecutablePath(),
              let shebang = try? String(contentsOfFile: prosPath, encoding: .utf8).components(separatedBy: .newlines).first,
              shebang.hasPrefix("#!")
        else {
            return nil
        }

        let interpreter = String(shebang.dropFirst(2)).trimmingCharacters(in: .whitespacesAndNewlines)
        if !interpreter.isEmpty && isExecutablePath(interpreter) {
            return interpreter
        }
        return nil
    }

    private func prosScreenExtractorScriptPath() -> String? {
        let bundled = [
            Bundle.main.url(forResource: "extract_pros_screen", withExtension: "py"),
            Bundle.main.resourceURL?.appendingPathComponent("extract_pros_screen.py"),
            Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/extract_pros_screen.py")
        ].compactMap { $0 }

        for url in bundled where FileManager.default.fileExists(atPath: url.path) {
            return url.path
        }

        let fallback = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Sources/GoodebotMacUI/Resources/extract_pros_screen.py")
            .path
        if FileManager.default.fileExists(atPath: fallback) {
            return fallback
        }
        return nil
    }

    private func experimentalCustomIconConfig(
        for project: ProsProject,
        projectPath: String
    ) -> (localPath: String, remoteName: String)? {
        let manifestPath = URL(fileURLWithPath: projectPath).appendingPathComponent("goodecode.toml").path
        let pythonFiles = discoverReadableGoodecodeFiles(
            in: projectPath,
            preferredRootNames: ["src", "runtime"]
        ).filter(isGoodecodePythonSource)
        let sources = pythonFiles.compactMap { try? String(contentsOfFile: $0.path, encoding: .utf8) }
        let iconName = resolvedGoodecodeBrainIcon(
            manifestPath: FileManager.default.fileExists(atPath: manifestPath) ? manifestPath : nil,
            sources: sources
        )
        let normalizedIconName = iconName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if normalizedIconName == "power" || normalizedIconName == "robot" {
            return nil
        }
        guard let local = bundledBrainIconResourcePath(named: iconName) else {
            appendLog("Custom icon patch skipped for \(project.name): missing bundled \(iconName) brain icon.")
            return nil
        }
        let remoteName = "\(iconName.uppercased()).bmp"
        return (local, remoteName)
    }

    private func applyExperimentalCustomBrainIcon(
        for project: ProsProject,
        projectPath: String,
        completion: @escaping () -> Void
    ) {
        guard let config = experimentalCustomIconConfig(for: project, projectPath: projectPath) else {
            completion()
            return
        }
        guard let pythonPath = prosPythonExecutablePath() else {
            appendLog("Custom icon patch skipped for \(project.name): python3 not found.")
            completion()
            return
        }

        let ports = preferredBrainPorts()
        guard !ports.isEmpty else {
            appendLog("Custom icon patch skipped for \(project.name): no Brain port detected.")
            completion()
            return
        }

        let script = """
import argparse
import configparser
import io
import os
import sys

from pros.serial.ports import DirectPort
from pros.serial.devices.vex import V5Device

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", required=True)
    parser.add_argument("--icon-local", required=True)
    parser.add_argument("--icon-remote", required=True)
    parser.add_argument("--slot", required=True, type=int)
    args = parser.parse_args()

    if not os.path.exists(args.icon_local):
        raise FileNotFoundError(args.icon_local)

    remote_icon = args.icon_remote[:24]
    slot_name = f"slot_{args.slot}.ini"

    serial = DirectPort(args.port)
    device = V5Device(serial)

    with open(args.icon_local, "rb") as icon_file:
        device.write_file(icon_file, remote_icon, vid="user", type="bmp", compress=False)

    ini = device.read_ini(slot_name)
    if ini is None:
        ini = configparser.ConfigParser()
    if "project" not in ini:
        ini["project"] = {}
    if "program" not in ini:
        ini["program"] = {}

    ini["program"]["icon"] = remote_icon

    ini_buf = io.StringIO()
    ini.write(ini_buf)
    ini_bytes = ini_buf.getvalue().encode("ascii", errors="ignore")
    device.write_file(io.BytesIO(ini_bytes), slot_name, vid="user", type="ini", compress=False)
    print(f"patched icon {remote_icon} on slot {args.slot}")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"custom icon patch failed: {exc}")
        sys.exit(1)
"""

        func tryPort(_ index: Int) {
            if index >= ports.count {
                appendLog("Custom icon patch failed for \(project.name) on all detected ports.")
                completion()
                return
            }

            let port = ports[index]
            let command = [
                pythonPath,
                "-c", script,
                "--port", port,
                "--icon-local", config.localPath,
                "--icon-remote", config.remoteName,
                "--slot", String(project.slot)
            ]

            runCommandCapture(
                command,
                cwd: repoPath,
                label: "Custom icon patch (\(project.name)) on \(port)",
                timeoutSeconds: 90
            ) { status, _ in
                if status == 0 {
                    self.appendLog("Custom icon patch applied for \(project.name) (\(config.remoteName)).")
                    completion()
                    return
                }
                self.appendLog("Custom icon patch retry for \(project.name) on next detected port...")
                tryPort(index + 1)
            }
        }

        tryPort(0)
    }

    private func patchGoodecodeBrainSlotMetadata(
        for project: ProsProject,
        completion: @escaping () -> Void
    ) {
        guard workspaceMode == .createdInWizard || workspaceMode == .importedGoodecode else {
            completion()
            return
        }
        guard let pythonPath = prosPythonExecutablePath() else {
            appendLog("Goodecode Brain metadata patch skipped for \(project.name): python3 not found.")
            completion()
            return
        }

        let ports = preferredBrainPorts()
        guard !ports.isEmpty else {
            appendLog("Goodecode Brain metadata patch skipped for \(project.name): no Brain port detected.")
            completion()
            return
        }

        let script = """
import argparse
import configparser
import io
import sys

from pros.serial.ports import DirectPort
from pros.serial.devices.vex import V5Device

def ascii_clean(value, limit):
    return value.encode("ascii", errors="ignore").decode("ascii")[:limit]

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", required=True)
    parser.add_argument("--slot", required=True, type=int)
    parser.add_argument("--name", required=True)
    parser.add_argument("--description", required=True)
    args = parser.parse_args()

    slot_name = f"slot_{args.slot}.ini"
    device = V5Device(DirectPort(args.port))
    ini = device.read_ini(slot_name)
    if ini is None:
        ini = configparser.ConfigParser()
    if "project" not in ini:
        ini["project"] = {}
    if "program" not in ini:
        ini["program"] = {}

    ini["project"]["ide"] = "Goodecode"
    ini["program"]["name"] = ascii_clean(args.name, 24)
    ini["program"]["description"] = ascii_clean(args.description, 64)

    ini_buf = io.StringIO()
    ini.write(ini_buf)
    ini_bytes = ini_buf.getvalue().encode("ascii", errors="ignore")
    device.write_file(io.BytesIO(ini_bytes), slot_name, vid="user", type="ini", compress=False)
    print(f"patched Goodecode metadata in {slot_name}")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"Goodecode metadata patch failed: {exc}")
        sys.exit(1)
"""

        let displayName = brainProgramDisplayName(for: project)
        let description = brainProgramDescription(for: project)

        func tryPort(_ index: Int) {
            if index >= ports.count {
                appendLog("Goodecode Brain metadata patch failed for \(project.name) on all detected ports.")
                completion()
                return
            }

            let port = ports[index]
            let command = [
                pythonPath,
                "-c", script,
                "--port", port,
                "--slot", String(project.slot),
                "--name", displayName,
                "--description", description
            ]

            runCommandCapture(
                command,
                cwd: repoPath,
                label: "Goodecode Brain metadata patch (\(project.name)) on \(port)",
                timeoutSeconds: 90
            ) { status, _ in
                if status == 0 {
                    self.appendLog("Goodecode Brain metadata patched for \(project.name).")
                    completion()
                    return
                }
                self.appendLog("Goodecode Brain metadata patch retry for \(project.name) on next detected port...")
                tryPort(index + 1)
            }
        }

        tryPort(0)
    }

    private func uploadCommandAttempts(
        project: ProsProject,
        projectPath: String,
        operation: ProjectOperation
    ) -> [[String]]? {
        guard let prosPath = prosExecutablePath() else {
            appendLog("Failed: Goodecode upload tool not found. Install the deploy toolchain and ensure it is in PATH.")
            setProjectOperationState(.failed(operation, -4), for: project)
            return nil
        }

        refreshBrainStatus()
        let icon = brainProgramIcon(for: project)
        let commonFlags = [
            "--target", "v5",
            "--slot", String(project.slot),
            "--icon", icon,
            "--name", brainProgramDisplayName(for: project),
            "--description", brainProgramDescription(for: project)
        ]

        let base = [prosPath, "upload"] + commonFlags
        let artifactPath = compiledUploadArtifactPath(projectPath: projectPath)
        var attempts: [[String]] = []
        for port in preferredBrainPorts() {
            attempts.append(base + ["--project", projectPath, port])
            attempts.append(base + [projectPath, port])
            if let artifactPath {
                attempts.append(base + [artifactPath, port])
            }
        }
        attempts.append(base + ["--project", projectPath])
        attempts.append(base + [projectPath])
        if let artifactPath {
            attempts.append(base + [artifactPath])
        }
        attempts.append(base)

        var unique: [[String]] = []
        var seen = Set<String>()
        for command in attempts {
            let key = command.joined(separator: "\u{1F}")
            if seen.insert(key).inserted {
                unique.append(command)
            }
        }
        return unique
    }

    private func uploadAttemptSummary(_ command: [String]) -> String {
        let arguments = Array(command.dropFirst(2))
        if let projectIndex = arguments.firstIndex(of: "--project"),
           projectIndex + 1 < arguments.count {
            let port = arguments.dropFirst(projectIndex + 2).first(where: { $0.hasPrefix("/dev/") || $0.uppercased().hasPrefix("COM") })
            return "--project \(URL(fileURLWithPath: arguments[projectIndex + 1]).lastPathComponent)"
                + (port.map { " \($0)" } ?? "")
        }
        if let firstPath = arguments.first(where: { $0.hasPrefix("/") || $0.contains(".bin") }) {
            let port = arguments.drop(while: { $0 != firstPath }).dropFirst().first(where: { $0.hasPrefix("/dev/") || $0.uppercased().hasPrefix("COM") })
            return "\(URL(fileURLWithPath: firstPath).lastPathComponent)" + (port.map { " \($0)" } ?? "")
        }
        return arguments.joined(separator: " ")
    }

    private func runUploadWithRetry(
        project: ProsProject,
        projectPath: String,
        operation: ProjectOperation,
        allowBuildRecovery: Bool = true,
        completion: @escaping (Int32) -> Void
    ) {
        guard let attempts = uploadCommandAttempts(project: project, projectPath: projectPath, operation: operation),
              !attempts.isEmpty else {
            return
        }

        var sawPortFailure = false
        var sawMissingBuildArtifact = false
        let prosEnv = prosExecutionEnvironment()

        func runAttempt(_ index: Int) {
            let command = attempts[index]
            let attemptLabel = "goodecode upload \(uploadAttemptSummary(command)) [slot \(project.slot), attempt \(index + 1)/\(attempts.count)]"
            runCommandCapture(
                command,
                cwd: projectPath,
                label: attemptLabel,
                timeoutSeconds: uploadTimeoutSeconds,
                extraEnv: prosEnv
            ) { status, output in
                sawPortFailure = sawPortFailure || self.outputIndicatesPortFailure(output)
                sawMissingBuildArtifact = sawMissingBuildArtifact || self.outputIndicatesMissingBuildArtifact(output)

                if status == 0 {
                    self.patchGoodecodeBrainSlotMetadata(for: project) {
                        self.applyExperimentalCustomBrainIcon(for: project, projectPath: projectPath) {
                            completion(0)
                        }
                    }
                    return
                }
                if index + 1 < attempts.count {
                    self.appendLog("Retrying upload for \(project.name)...")
                    runAttempt(index + 1)
                    return
                }
                if self.outputIndicatesPortBusy(output) {
                    let portList = self.preferredBrainPorts().joined(separator: ", ")
                    self.appendLog("Failed: V5 Brain detected\(portList.isEmpty ? "" : " at \(portList)"), but its USB port is busy. Close any other VEX utility using the Brain, then retry.")
                    completion(-6)
                    return
                }
                if sawPortFailure || self.statusLikelyPortFailure(status: status, output: output) {
                    let detectedPorts = self.preferredBrainPorts()
                    if detectedPorts.isEmpty {
                        self.appendLog("Failed: V5 Brain not detected. Connect the Brain by USB, power it on, then retry.")
                        completion(-5)
                    } else {
                        self.appendLog("Failed: V5 Brain is detected at \(detectedPorts.joined(separator: ", ")), but the upload did not complete. Check the Deploy Log above for the exact Goodecode error.")
                        completion(-9)
                    }
                    return
                }
                let shouldAttemptBuildRecovery =
                    allowBuildRecovery
                    && !sawPortFailure
                    && (sawMissingBuildArtifact || status == 1)
                if shouldAttemptBuildRecovery {
                    if sawMissingBuildArtifact {
                        self.appendLog("Upload failed because the compiled binary is missing. Running a build and retrying upload once.")
                    } else {
                        self.appendLog("Upload failed with code 1. Running a clean rebuild and retrying upload once.")
                    }
                    self.runBuildWithRecovery(project: project, projectPath: projectPath, operation: operation) { buildStatus in
                        guard buildStatus == 0 else {
                            completion(buildStatus)
                            return
                        }
                        self.runUploadWithRetry(
                            project: project,
                            projectPath: projectPath,
                            operation: operation,
                            allowBuildRecovery: false,
                            completion: completion
                        )
                    }
                    return
                }
                completion(status)
            }
        }

        runAttempt(0)
    }

    private func prosCommand(
        _ args: [String],
        for project: ProsProject,
        operation: ProjectOperation
    ) -> [String]? {
        guard let prosPath = prosExecutablePath() else {
            appendLog("Failed: Goodecode project tool not found. Install the deploy toolchain and ensure it is in PATH.")
            setProjectOperationState(.failed(operation, -4), for: project)
            return nil
        }
        return [prosPath] + args
    }

    private func runBuildWithRecovery(
        project: ProsProject,
        projectPath: String,
        operation: ProjectOperation,
        buildFlavor: GoodebotBuildFlavor = .developer,
        allowCleanRecovery: Bool = true,
        completion: @escaping (Int32) -> Void
    ) {
        _ = repairProsProjectScaffoldIfNeeded(project: project, projectPath: projectPath)
        _ = patchUnsupportedLinkerFlagsIfNeeded(projectPath: projectPath)

        guard let prosPath = prosExecutablePath() else {
            appendLog("Failed: Goodecode project tool not found. Install the deploy toolchain and ensure it is in PATH.")
            setProjectOperationState(.failed(operation, -4), for: project)
            completion(-4)
            return
        }

        let buildAttempts: [([String], String, String)] = [
            ([prosPath, "make", "--project", projectPath], repoPath, "pros make --project \(projectPath)"),
            ([prosPath, "make", "--project", projectPath, "all"], repoPath, "pros make --project \(projectPath) all"),
            ([prosPath, "make"], projectPath, "pros make (cwd project)"),
            ([prosPath, "make", "all"], projectPath, "pros make all (cwd project)")
        ]
        let prosEnv = prosExecutionEnvironment()

        func runBuildAttempt(_ index: Int, completion: @escaping (Int32) -> Void) {
            guard index < buildAttempts.count else {
                completion(1)
                return
            }

            let (command, cwd, label) = buildAttempts[index]
            runCommandCapture(
                command,
                cwd: cwd,
                label: "\(label) (\(project.name)) [attempt \(index + 1)/\(buildAttempts.count)]",
                timeoutSeconds: buildTimeoutSeconds,
                extraEnv: prosEnv
            ) { status, output in
                if status == 0 {
                    self.publishCompiledBuild(for: project, projectPath: projectPath, flavor: buildFlavor)
                    completion(0)
                    return
                }

                if self.outputIndicatesMissingArmToolchain(output) {
                    self.appendLog("Failed: Goodecode ARM toolchain is missing (arm-none-eabi-g++ not found).")
                    self.appendLog(self.armToolchainHint())
                    completion(-7)
                    return
                }

                if self.outputIndicatesIncompatibleArmToolchain(output) {
                    self.appendLog("Failed: build is using an incompatible ARM toolchain.")
                    self.appendLog(self.armToolchainCompatibilityHint())
                    completion(-8)
                    return
                }

                if index + 1 < buildAttempts.count {
                    self.appendLog("Build retry for \(project.name): attempting fallback command...")
                    runBuildAttempt(index + 1, completion: completion)
                    return
                }

                if self.outputIndicatesPortFailure(output) {
                    let detectedPorts = self.preferredBrainPorts()
                    if detectedPorts.isEmpty {
                        self.appendDeployLog("Build failed with a port-style error and no V5 Brain ports were detected.")
                        completion(-5)
                    } else {
                        self.appendDeployLog("Build failed with a port-style error, but V5 Brain ports are visible: \(detectedPorts.joined(separator: ", ")).")
                        completion(-9)
                    }
                    return
                }

                completion(status)
            }
        }

        runBuildAttempt(0) { status in
            if status == 0 {
                completion(0)
                return
            }

            if status == -7 || status == -8 {
                completion(status)
                return
            }

            guard allowCleanRecovery else {
                completion(status)
                return
            }

            self.appendLog("Build failed for \(project.name) (code \(status)). Running clean rebuild once.")
            let cleanAttempts: [([String], String, String)] = [
                ([prosPath, "make", "--project", projectPath, "clean"], self.repoPath, "pros make --project \(projectPath) clean"),
                ([prosPath, "make", "clean"], projectPath, "pros make clean (cwd project)")
            ]

            func runClean(_ index: Int, completion: @escaping () -> Void) {
                guard index < cleanAttempts.count else {
                    completion()
                    return
                }

                let (command, cwd, label) = cleanAttempts[index]
                self.runCommandCapture(
                    command,
                    cwd: cwd,
                    label: "\(label) (\(project.name)) [recovery]",
                    timeoutSeconds: self.buildTimeoutSeconds,
                    extraEnv: prosEnv
                ) { _, _ in
                    runClean(index + 1, completion: completion)
                }
            }

            runClean(0) {
                self.runBuildWithRecovery(
                    project: project,
                    projectPath: projectPath,
                    operation: operation,
                    buildFlavor: buildFlavor,
                    allowCleanRecovery: false,
                    completion: completion
                )
            }
        }
    }

    public func operationState(for project: ProsProject) -> ProjectOperationState {
        projectOperationState[projectKey(project)] ?? .idle
    }

    public func errorInfo(for operation: ProjectOperation, code: Int32) -> OperationErrorInfo {
        switch code {
        case -2:
            return OperationErrorInfo(
                title: "\(operation.rawValue) timed out",
                message: "The \(operation.rawValue.lowercased()) command exceeded the time limit. Check the output log and retry."
            )
        case -4:
            return OperationErrorInfo(
                title: "Goodecode project tool not found",
                message: "Goodebot could not locate the Goodecode project tool. Install the deploy toolchain and ensure it is available in PATH."
            )
        case -5:
            return OperationErrorInfo(
                title: "Brain not detected",
                message: "V5 Brain connection failed. Connect the Brain by USB, power it on, then retry."
            )
        case -6:
            return OperationErrorInfo(
                title: "Brain port busy or validation failed",
                message: "Goodebot reached the deploy step but could not use the project or Brain port. Close any other VEX utility, then review the Deploy Log for the exact failed check."
            )
        case -7:
            return OperationErrorInfo(
                title: "ARM toolchain missing",
                message: armToolchainHint()
            )
        case -8:
            return OperationErrorInfo(
                title: "ARM toolchain incompatible",
                message: armToolchainCompatibilityHint()
            )
        case -9:
            return OperationErrorInfo(
                title: "Brain detected, upload failed",
                message: "Goodebot can see the V5 Brain, but Goodecode did not finish the upload. Review the Deploy Log; it now shows the exact command and output that caused the failure."
            )
        case -10:
            return OperationErrorInfo(
                title: "SD card data required",
                message: "Goodecode deploys now require a mounted V5 SD card. Goodebot must write the runtime, port map, controller mapping, and personalization data to the SD card before it will build or upload."
            )
        default:
            return OperationErrorInfo(
                title: "\(operation.rawValue) failed",
                message: "The deploy command exited with code \(code). Review the Deploy Log for the exact failing command output."
            )
        }
    }

    private func isProjectOperationRunning(for project: ProsProject) -> Bool {
        if case .running = operationState(for: project) {
            return true
        }
        return false
    }

    public var isBulkOperationRunning: Bool {
        buildAllInProgress || uploadAllInProgress || buildUploadAllInProgress
    }

    public func build(project: ProsProject) {
        build(project: project, as: .developer)
    }

    public func build(project: ProsProject, as flavor: GoodebotBuildFlavor) {
        guard !isProjectOperationRunning(for: project) else {
            appendLog("Skipping \(project.name): another operation is already running.")
            return
        }

        beginDeployLogSession("\(flavor.rawValue) build for \(project.name)")
        setProjectOperationState(.running(.build), for: project)
        guard let path = resolveProjectPath(for: project, operation: .build),
              validateCompetitionAutonomous(for: project, projectPath: path, operation: .build) else {
            appendDeployLog("Build stopped before command execution. Check the error shown for this project.")
            return
        }
        guard prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .build) else {
            return
        }

        appendLog("Starting \(flavor.rawValue.lowercased()) build for \(project.name).")
        appendDeployLog("Starting \(flavor.rawValue.lowercased()) build for \(project.name).")
        runBuildWithRecovery(project: project, projectPath: path, operation: .build, buildFlavor: flavor) { status in
            if status == 0 {
                self.setProjectOperationState(.success(.build), for: project)
            } else {
                self.setProjectOperationState(.failed(.build, status), for: project)
            }
        }
    }

    public func buildAllProjects() {
        buildAllProjects(as: .developer)
    }

    public func buildAllProjects(as flavor: GoodebotBuildFlavor) {
        guard !buildAllInProgress else {
            appendLog("Skipping Build All: already running.")
            return
        }

        let queue = projects
        guard !queue.isEmpty else {
            appendLog("Build All skipped: no projects configured.")
            return
        }

        DispatchQueue.main.async {
            self.buildAllInProgress = true
            self.bulkOperationStatus = "Build All (\(flavor.rawValue)): starting \(queue.count) projects..."
        }
        appendLog("Build All (\(flavor.rawValue)) started (\(queue.count) projects).")

        var completed = 0
        var succeeded = 0

        func finish() {
            DispatchQueue.main.async {
                self.buildAllInProgress = false
                self.bulkOperationStatus = "Build All (\(flavor.rawValue)) finished: \(succeeded)/\(completed) succeeded."
            }
            self.appendLog("Build All (\(flavor.rawValue)) finished: \(succeeded)/\(completed) succeeded.")
        }

        func buildNext(_ index: Int) {
            if index >= queue.count {
                finish()
                return
            }

            let project = queue[index]
            DispatchQueue.main.async {
                self.bulkOperationStatus = "Build All (\(flavor.rawValue)): \(project.name) (\(index + 1)/\(queue.count))"
            }
            self.setProjectOperationState(.running(.build), for: project)
            guard let path = self.resolveProjectPath(for: project, operation: .build),
                  self.validateCompetitionAutonomous(for: project, projectPath: path, operation: .build) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Build All (\(flavor.rawValue)): failed to resolve \(project.name) (\(completed)/\(queue.count))"
                }
                buildNext(index + 1)
                return
            }
            guard self.prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .build) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Build All (\(flavor.rawValue)): SD data missing for \(project.name) (\(completed)/\(queue.count))"
                }
                buildNext(index + 1)
                return
            }

            self.runBuildWithRecovery(project: project, projectPath: path, operation: .build, buildFlavor: flavor) { status in
                completed += 1
                if status == 0 {
                    succeeded += 1
                    self.setProjectOperationState(.success(.build), for: project)
                } else {
                    self.setProjectOperationState(.failed(.build, status), for: project)
                }
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Build All (\(flavor.rawValue)): \(completed)/\(queue.count) complete"
                }
                buildNext(index + 1)
            }
        }

        buildNext(0)
    }

    public func uploadAllProjects() {
        guard !uploadAllInProgress else {
            appendLog("Skipping Upload All: already running.")
            return
        }

        let queue = projects
        guard !queue.isEmpty else {
            appendLog("Upload All skipped: no projects configured.")
            return
        }

        DispatchQueue.main.async {
            self.uploadAllInProgress = true
            self.bulkOperationStatus = "Upload All: starting \(queue.count) projects..."
        }
        appendLog("Upload All started (\(queue.count) projects).")

        var completed = 0
        var succeeded = 0

        func finish() {
            DispatchQueue.main.async {
                self.uploadAllInProgress = false
                self.bulkOperationStatus = "Upload All finished: \(succeeded)/\(completed) succeeded."
            }
            self.appendLog("Upload All finished: \(succeeded)/\(completed) succeeded.")
        }

        func uploadResolved(_ project: ProsProject, projectPath: String, index: Int) {
            self.setProjectOperationState(.running(.upload), for: project)

            let runUpload = {
                self.runUploadWithRetry(project: project, projectPath: projectPath, operation: .upload) { status in
                    completed += 1
                    if status == 0 {
                        succeeded += 1
                        self.setProjectOperationState(.success(.upload), for: project)
                    } else {
                        self.setProjectOperationState(.failed(.upload, status), for: project)
                    }
                    DispatchQueue.main.async {
                        self.bulkOperationStatus = "Upload All: \(completed)/\(queue.count) complete"
                    }
                    uploadNext(index + 1)
                }
            }

            if self.hasUploadArtifact(projectPath: projectPath) {
                runUpload()
                return
            }

            self.appendLog("No compiled upload artifact found for \(project.name). Building before upload.")
            self.runBuildWithRecovery(project: project, projectPath: projectPath, operation: .upload) { buildStatus in
                guard buildStatus == 0 else {
                    completed += 1
                    self.setProjectOperationState(.failed(.upload, buildStatus), for: project)
                    DispatchQueue.main.async {
                        self.bulkOperationStatus = "Upload All: build failed for \(project.name) (\(completed)/\(queue.count))"
                    }
                    uploadNext(index + 1)
                    return
                }
                runUpload()
            }
        }

        func uploadNext(_ index: Int) {
            if index >= queue.count {
                finish()
                return
            }

            let project = queue[index]
            DispatchQueue.main.async {
                self.bulkOperationStatus = "Upload All: \(project.name) (\(index + 1)/\(queue.count))"
            }

            guard let path = self.resolveProjectPath(for: project, operation: .upload),
                  self.validateCompetitionAutonomous(for: project, projectPath: path, operation: .upload) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Upload All: failed to resolve \(project.name) (\(completed)/\(queue.count))"
                }
                uploadNext(index + 1)
                return
            }
            guard self.prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .upload) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Upload All: SD data missing for \(project.name) (\(completed)/\(queue.count))"
                }
                uploadNext(index + 1)
                return
            }

            uploadResolved(project, projectPath: path, index: index)
        }

        uploadNext(0)
    }

    public func buildAndUploadAllProjects() {
        buildAndUploadAllProjects(as: .developer)
    }

    public func buildAndUploadAllProjects(as flavor: GoodebotBuildFlavor) {
        guard !buildUploadAllInProgress else {
            appendLog("Skipping Build + Upload All: already running.")
            return
        }

        let queue = projects
        guard !queue.isEmpty else {
            appendLog("Build + Upload All skipped: no projects configured.")
            return
        }

        DispatchQueue.main.async {
            self.buildUploadAllInProgress = true
            self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): starting \(queue.count) projects..."
        }
        appendLog("Build + Upload All (\(flavor.rawValue)) started (\(queue.count) projects).")

        var completed = 0
        var succeeded = 0

        func finish() {
            DispatchQueue.main.async {
                self.buildUploadAllInProgress = false
                self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)) finished: \(succeeded)/\(completed) succeeded."
            }
            self.appendLog("Build + Upload All (\(flavor.rawValue)) finished: \(succeeded)/\(completed) succeeded.")
        }

        func runNext(_ index: Int) {
            if index >= queue.count {
                finish()
                return
            }

            let project = queue[index]
            DispatchQueue.main.async {
                self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): \(project.name) (\(index + 1)/\(queue.count))"
            }
            self.setProjectOperationState(.running(.buildUpload), for: project)

            guard let path = self.resolveProjectPath(for: project, operation: .buildUpload),
                  self.validateCompetitionAutonomous(for: project, projectPath: path, operation: .buildUpload) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): failed to resolve \(project.name) (\(completed)/\(queue.count))"
                }
                runNext(index + 1)
                return
            }
            guard self.prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .buildUpload) else {
                completed += 1
                DispatchQueue.main.async {
                    self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): SD data missing for \(project.name) (\(completed)/\(queue.count))"
                }
                runNext(index + 1)
                return
            }

            self.runBuildWithRecovery(project: project, projectPath: path, operation: .buildUpload, buildFlavor: flavor) { buildStatus in
                guard buildStatus == 0 else {
                    completed += 1
                    self.setProjectOperationState(.failed(.buildUpload, buildStatus), for: project)
                    DispatchQueue.main.async {
                        self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): build failed for \(project.name) (\(completed)/\(queue.count))"
                    }
                    runNext(index + 1)
                    return
                }

                self.setProjectOperationState(.running(.buildUpload), for: project)
                self.runUploadWithRetry(project: project, projectPath: path, operation: .buildUpload) { uploadStatus in
                    completed += 1
                    if uploadStatus == 0 {
                        succeeded += 1
                        self.setProjectOperationState(.success(.buildUpload), for: project)
                    } else {
                        self.setProjectOperationState(.failed(.buildUpload, uploadStatus), for: project)
                    }
                    DispatchQueue.main.async {
                        self.bulkOperationStatus = "Build + Upload All (\(flavor.rawValue)): \(completed)/\(queue.count) complete"
                    }
                    runNext(index + 1)
                }
            }
        }

        runNext(0)
    }

    public func upload(project: ProsProject) {
        guard !isProjectOperationRunning(for: project) else {
            appendLog("Skipping \(project.name): another operation is already running.")
            return
        }

        beginDeployLogSession("Upload for \(project.name)")
        setProjectOperationState(.running(.upload), for: project)
        guard let path = resolveProjectPath(for: project, operation: .upload),
              validateCompetitionAutonomous(for: project, projectPath: path, operation: .upload) else {
            appendDeployLog("Upload stopped before command execution. Check the error shown for this project.")
            return
        }
        guard prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .upload) else {
            return
        }

        if !hasUploadArtifact(projectPath: path) {
            appendLog("No compiled upload artifact found for \(project.name). Building before upload.")
            appendDeployLog("No compiled upload artifact found for \(project.name). Building before upload.")
            runBuildWithRecovery(project: project, projectPath: path, operation: .upload, buildFlavor: .developer) { buildStatus in
                guard buildStatus == 0 else {
                    self.setProjectOperationState(.failed(.upload, buildStatus), for: project)
                    return
                }
                self.setProjectOperationState(.running(.upload), for: project)
                self.runUploadWithRetry(project: project, projectPath: path, operation: .upload) { status in
                    if status == 0 {
                        self.setProjectOperationState(.success(.upload), for: project)
                    } else {
                        self.setProjectOperationState(.failed(.upload, status), for: project)
                    }
                }
            }
            return
        }

        runUploadWithRetry(project: project, projectPath: path, operation: .upload) { status in
            if status == 0 {
                self.setProjectOperationState(.success(.upload), for: project)
            } else {
                self.setProjectOperationState(.failed(.upload, status), for: project)
            }
        }
    }

    public func buildAndUpload(project: ProsProject) {
        buildAndUpload(project: project, as: .developer)
    }

    public func buildAndUpload(project: ProsProject, as flavor: GoodebotBuildFlavor) {
        guard !isProjectOperationRunning(for: project) else {
            appendLog("Skipping \(project.name): another operation is already running.")
            return
        }

        beginDeployLogSession("\(flavor.rawValue) build + upload for \(project.name)")
        setProjectOperationState(.running(.buildUpload), for: project)
        guard let path = resolveProjectPath(for: project, operation: .buildUpload),
              validateCompetitionAutonomous(for: project, projectPath: path, operation: .buildUpload) else {
            appendDeployLog("Build + upload stopped before command execution. Check the error shown for this project.")
            return
        }
        guard prepareRequiredGoodecodeSDDataForDeploy(project: project, operation: .buildUpload) else {
            return
        }

        appendLog("Starting \(flavor.rawValue.lowercased()) build + upload for \(project.name).")
        appendDeployLog("Starting \(flavor.rawValue.lowercased()) build + upload for \(project.name).")
        runBuildWithRecovery(project: project, projectPath: path, operation: .buildUpload, buildFlavor: flavor) { status in
            if status == 0 {
                self.setProjectOperationState(.running(.buildUpload), for: project)
                self.runUploadWithRetry(project: project, projectPath: path, operation: .buildUpload) { uploadStatus in
                    if uploadStatus == 0 {
                        self.setProjectOperationState(.success(.buildUpload), for: project)
                    } else {
                        self.setProjectOperationState(.failed(.buildUpload, uploadStatus), for: project)
                    }
                }
            } else {
                self.setProjectOperationState(.failed(.buildUpload, status), for: project)
            }
        }
    }

    public func prosExecutableLocation() -> String? {
        prosExecutablePath()
    }

    public func workspaceProgramsRootPath() -> String {
        currentWorkspaceProsRootURL()?.path ?? repoPath
    }

    public func clean(project: ProsProject, completion: ((Int32, String) -> Void)? = nil) {
        guard let projectPath = resolveProjectPathForDisplay(project) else {
            let message = "Project path not found for \(project.name)."
            appendLog(message)
            completion?(-3, message)
            return
        }

        guard let prosPath = prosExecutablePath() else {
            let message = "Goodecode project tool not found. Install the deploy toolchain and ensure it is available in PATH."
            appendLog(message)
            completion?(-4, message)
            return
        }

        let attempts: [([String], String, String)] = [
            ([prosPath, "make", "--project", projectPath, "clean"], repoPath, "pros make --project \(projectPath) clean"),
            ([prosPath, "make", "clean"], projectPath, "pros make clean (cwd project)")
        ]
        let prosEnv = prosExecutionEnvironment()

        func runAttempt(_ index: Int) {
            guard index < attempts.count else {
                completion?(1, "Clean failed for \(project.name).")
                return
            }

            let (command, cwd, label) = attempts[index]
            runCommandCapture(
                command,
                cwd: cwd,
                label: "\(label) (\(project.name))",
                timeoutSeconds: buildTimeoutSeconds,
                extraEnv: prosEnv
            ) { status, output in
                if status == 0 {
                    self.appendLog("Clean completed for \(project.name).")
                    completion?(0, output)
                    return
                }
                if index + 1 < attempts.count {
                    self.appendLog("Clean retry for \(project.name): attempting fallback command...")
                    runAttempt(index + 1)
                } else {
                    completion?(status, output)
                }
            }
        }

        runAttempt(0)
    }

    private func runV5CommandWithRetry(
        arguments: [String],
        label: String,
        timeoutSeconds: TimeInterval = 90,
        completion: @escaping (Int32, String) -> Void
    ) {
        guard let prosPath = prosExecutablePath() else {
            let message = "Goodecode project tool not found. Install the deploy toolchain and ensure it is available in PATH."
            appendLog(message)
            completion(-4, message)
            return
        }

        refreshBrainStatus()
        let attempts = preferredBrainPorts().map { [prosPath] + arguments + [$0] } + [[prosPath] + arguments]

        func runAttempt(_ index: Int) {
            guard index < attempts.count else {
                completion(1, "Command failed: \(label)")
                return
            }

            runCommandCapture(
                attempts[index],
                cwd: repoPath,
                label: "\(label) [attempt \(index + 1)/\(attempts.count)]",
                timeoutSeconds: timeoutSeconds,
                extraEnv: prosExecutionEnvironment()
            ) { status, output in
                if status == 0 || index + 1 >= attempts.count {
                    completion(status, output)
                } else {
                    runAttempt(index + 1)
                }
            }
        }

        runAttempt(0)
    }

    public func run(projectOnBrain project: ProsProject, completion: ((Int32, String) -> Void)? = nil) {
        runV5CommandWithRetry(arguments: ["v5", "run", String(project.slot)], label: "pros v5 run slot \(project.slot) (\(project.name))") { status, output in
            completion?(status, output)
        }
    }

    public func stopRunningBrainProgram(completion: ((Int32, String) -> Void)? = nil) {
        runV5CommandWithRetry(arguments: ["v5", "stop"], label: "pros v5 stop") { status, output in
            completion?(status, output)
        }
    }

    public func captureBrainScreen(for project: ProsProject?, completion: ((Int32, String, String?) -> Void)? = nil) {
        let captureRoot = URL(fileURLWithPath: repoPath.isEmpty ? FileManager.default.temporaryDirectory.path : repoPath)
            .appendingPathComponent("Goodebot Output", isDirectory: true)
            .appendingPathComponent("Brain Captures", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: captureRoot, withIntermediateDirectories: true)
        } catch {
            let message = "Failed preparing the brain capture folder: \(error.localizedDescription)"
            appendLog(message)
            completion?(-1, message, nil)
            return
        }

        let baseName = sanitizeWorkspaceName(project?.name ?? workspaceName)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let fileURL = captureRoot.appendingPathComponent("\(baseName)-\(formatter.string(from: Date())).png")

        runV5CommandWithRetry(arguments: ["v5", "capture", fileURL.path], label: "pros v5 capture \(fileURL.lastPathComponent)") { status, output in
            completion?(status, output, status == 0 ? fileURL.path : nil)
        }
    }

    public func setBrainTeamNumber(_ value: String, completion: ((Int32, String) -> Void)? = nil) {
        runV5CommandWithRetry(arguments: ["v5", "set-variable", "teamnumber", value], label: "pros v5 set-variable teamnumber \(value)") { status, output in
            completion?(status, output)
        }
    }

    public func setBrainRobotName(_ value: String, completion: ((Int32, String) -> Void)? = nil) {
        runV5CommandWithRetry(arguments: ["v5", "set-variable", "robotname", value], label: "pros v5 set-variable robotname \(value)") { status, output in
            completion?(status, output)
        }
    }

    public func queryBrainStatus(completion: ((Int32, String) -> Void)? = nil) {
        runV5CommandWithRetry(arguments: ["v5", "status"], label: "pros v5 status") { status, output in
            completion?(status, output)
        }
    }

    public func runConductorInfo(for project: ProsProject, completion: ((Int32, String) -> Void)? = nil) {
        guard let projectPath = resolveProjectPathForDisplay(project) else {
            let message = "Project path not found for \(project.name)."
            appendLog(message)
            completion?(-3, message)
            return
        }
        guard let command = prosCommand(["conduct", "info-project", "--project", projectPath], for: project, operation: .build) else {
            completion?(-4, "Goodecode project tool not found.")
            return
        }

        runCommandCapture(
            command,
            cwd: repoPath,
            label: "pros conduct info-project --project \(projectPath)",
            timeoutSeconds: 90,
            extraEnv: prosExecutionEnvironment()
        ) { status, output in
            completion?(status, output)
        }
    }

    public func runConductorUpgrade(for project: ProsProject, completion: ((Int32, String) -> Void)? = nil) {
        guard let projectPath = resolveProjectPathForDisplay(project) else {
            let message = "Project path not found for \(project.name)."
            appendLog(message)
            completion?(-3, message)
            return
        }
        guard let command = prosCommand(["conduct", "upgrade", "--project", projectPath], for: project, operation: .build) else {
            completion?(-4, "Goodecode project tool not found.")
            return
        }

        runCommandCapture(
            command,
            cwd: repoPath,
            label: "pros conduct upgrade --project \(projectPath)",
            timeoutSeconds: buildTimeoutSeconds,
            extraEnv: prosExecutionEnvironment()
        ) { status, output in
            completion?(status, output)
        }
    }

    public func resetConductor(completion: ((Int32, String) -> Void)? = nil) {
        guard let prosPath = prosExecutablePath() else {
            let message = "Goodecode project tool not found. Install the deploy toolchain and ensure it is available in PATH."
            appendLog(message)
            completion?(-4, message)
            return
        }

        runCommandCapture(
            [prosPath, "conduct", "reset", "--force"],
            cwd: repoPath,
            label: "pros conduct reset --force",
            timeoutSeconds: 90,
            extraEnv: prosExecutionEnvironment()
        ) { status, output in
            completion?(status, output)
        }
    }

    public func checkPROSInstallations(completion: ((Int32, String) -> Void)? = nil) {
        guard let prosPath = prosExecutablePath() else {
            let message = "Goodecode project tool not found. Install the deploy toolchain and ensure it is available in PATH."
            appendLog(message)
            completion?(-4, message)
            return
        }

        runCommandCapture(
            [prosPath, "upgrade", "--no-install"],
            cwd: repoPath,
            label: "pros upgrade --no-install",
            timeoutSeconds: 90,
            extraEnv: prosExecutionEnvironment()
        ) { status, output in
            completion?(status, output)
        }
    }

    public func refreshSDStatus() {
        let fm = FileManager.default
        if fm.fileExists(atPath: sdPath) {
            sdMounted = true
            return
        }

        if let detectedPath = autoDetectedMountedSDPath() {
            sdPath = detectedPath
            sdMounted = true
            return
        }

        sdMounted = false
    }

    public func refreshBrainStatus() {
        let candidates = detectedBrainPorts()
        if let first = candidates.first {
            brainDetected = true
            brainPort = first
        } else {
            brainDetected = false
            brainPort = ""
        }
    }

    private func detectedBrainPorts() -> [String] {
        var candidates = prosDetectedBrainPorts()
        #if os(Windows)
        candidates.append(contentsOf: windowsSerialBrainPorts())
        #else
        let devs = (try? FileManager.default.contentsOfDirectory(atPath: "/dev")) ?? []
        let deviceCandidates = devs
            .filter(isLikelyBrainPortName)
            .sorted()
            .map { "/dev/" + $0 }
        candidates.append(contentsOf: deviceCandidates)
        #endif
        return uniqueSerialPorts(candidates)
    }

    private func prosDetectedBrainPorts() -> [String] {
        guard let prosPath = prosExecutablePath() else {
            return []
        }
        let (_, output) = runCommandCaptureSync(
            [prosPath, "v5", "status", "--debug"],
            cwd: repoPath,
            timeoutSeconds: 6,
            nonInteractive: true,
            extraEnv: prosExecutionEnvironment()
        )
        return serialPorts(in: output)
            .filter { isLikelyBrainPortName(URL(fileURLWithPath: $0).lastPathComponent) }
    }

    private func serialPorts(in output: String) -> [String] {
        #if os(Windows)
        let pattern = #"COM[0-9]+"#
        #else
        let pattern = #"/dev/[A-Za-z0-9_.-]+"#
        #endif
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return []
        }
        let range = NSRange(output.startIndex..<output.endIndex, in: output)
        return regex.matches(in: output, range: range).compactMap { match in
            guard let matchRange = Range(match.range, in: output) else {
                return nil
            }
            return String(output[matchRange])
        }
    }

    private func isLikelyBrainPortName(_ name: String) -> Bool {
        let lower = name.lowercased()
        if lower.contains("bluetooth")
            || lower.contains("debug-console")
            || lower.contains("incoming-port") {
            return false
        }
        return lower.hasPrefix("cu.usbmodem")
            || lower.hasPrefix("tty.usbmodem")
            || lower.hasPrefix("cu.usbserial")
            || lower.hasPrefix("tty.usbserial")
            || lower.hasPrefix("ttyacm")
            || lower.hasPrefix("ttyusb")
            || lower.hasPrefix("com")
            || lower.contains("vex")
            || lower.contains("v5")
    }

    private func uniqueSerialPorts(_ ports: [String]) -> [String] {
        var unique: [String] = []
        var seen = Set<String>()
        for port in ports {
            let trimmed = port.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let key = trimmed.lowercased()
            if seen.insert(key).inserted {
                unique.append(trimmed)
            }
        }
        return unique
    }

    private func windowsSerialBrainPorts() -> [String] {
        #if os(Windows)
        return serialPorts(in: "")
        #else
        return []
        #endif
    }

    private func autoDetectedMountedSDPath() -> String? {
        #if os(Windows)
        return nil
        #else
        let volumesRoot = URL(fileURLWithPath: "/Volumes", isDirectory: true)
        let resourceKeys: Set<URLResourceKey> = [
            .isDirectoryKey,
            .volumeIsBrowsableKey,
            .volumeIsInternalKey,
            .volumeIsReadOnlyKey,
            .nameKey
        ]

        guard let volumes = try? FileManager.default.contentsOfDirectory(
            at: volumesRoot,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsHiddenFiles]
        ) else {
            return nil
        }

        struct Candidate {
            let path: String
            let name: String
            let score: Int
        }

        let preferredTokens = [
            "MICROBONK",
            "GOODEBOT",
            "GOODECODE",
            "V5",
            "VEX",
            "SD",
            "NO NAME",
            "UNTITLED"
        ]

        let candidates = volumes.compactMap { url -> Candidate? in
            let values = try? url.resourceValues(forKeys: resourceKeys)
            guard values?.isDirectory == true else { return nil }
            guard values?.volumeIsBrowsable != false else { return nil }
            guard values?.volumeIsInternal != true else { return nil }
            guard values?.volumeIsReadOnly != true else { return nil }

            let name = (values?.name ?? url.lastPathComponent).uppercased()
            let score = preferredTokens.enumerated().reduce(into: 0) { running, item in
                let (index, token) = item
                if name.contains(token) {
                    running += max(1, preferredTokens.count - index)
                }
            }

            return Candidate(path: url.path, name: name, score: score)
        }

        if let preferred = candidates
            .filter({ $0.score > 0 })
            .sorted(by: {
                if $0.score == $1.score {
                    return $0.name < $1.name
                }
                return $0.score > $1.score
            })
            .first {
            return preferred.path
        }

        if candidates.count == 1 {
            return candidates[0].path
        }

        return nil
        #endif
    }

    public func gitCommit() {
        guard repoSettingsUnlocked else { return }
        let path = repoPath
        let msg = gitCommitMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !msg.isEmpty else {
            appendLog("Commit aborted: commit message is empty.")
            setRepoOperationState(.failed, for: \.gitCommitState)
            return
        }
        setRepoOperationState(.running, for: \.gitCommitState)
        runCommand([gitExecutable(), "add", "-A"], cwd: path, label: "git add -A", timeoutSeconds: 60, nonInteractive: true) { addStatus in
            guard addStatus == 0 else {
                self.setRepoOperationState(.failed, for: \.gitCommitState)
                return
            }
            self.runCommand([self.gitExecutable(), "commit", "-m", msg], cwd: path, label: "git commit", timeoutSeconds: 90, nonInteractive: true) { commitStatus in
                if commitStatus == 0 {
                    self.setRepoOperationState(.success, for: \.gitCommitState)
                } else {
                    self.setRepoOperationState(.failed, for: \.gitCommitState)
                }
            }
        }
    }

    public func gitPush() {
        guard repoSettingsUnlocked else { return }
        let path = repoPath
        setRepoOperationState(.running, for: \.gitPushState)

        func attemptSetUpstreamPush() {
            self.currentBranchName { branch in
                guard let branch else {
                    self.appendLog("Push failed: could not determine current branch for upstream setup.")
                    self.setRepoOperationState(.failed, for: \.gitPushState)
                    return
                }
                self.runCommandCapture(
                    [self.gitExecutable(), "push", "--set-upstream", "origin", branch],
                    cwd: path,
                    label: "git push --set-upstream origin \(branch)",
                    timeoutSeconds: 90,
                    nonInteractive: true
                ) { upstreamStatus, upstreamOutput in
                    if upstreamStatus == 0 {
                        self.setRepoOperationState(.success, for: \.gitPushState)
                        return
                    }
                    let detail = self.firstMeaningfulLine(upstreamOutput)
                    if !detail.isEmpty {
                        self.appendLog("Push failed after upstream setup: \(detail)")
                    }
                    if self.outputIndicatesAuthFailure(upstreamOutput) {
                        self.appendLog("Authentication failed. In Repository Settings, ensure your GitHub login/token is configured in Git/Keychain, then retry.")
                    }
                    self.setRepoOperationState(.failed, for: \.gitPushState)
                }
            }
        }

        func attemptForceWithLeasePush() {
            self.runCommandCapture(
                [self.gitExecutable(), "push", "--force-with-lease"],
                cwd: path,
                label: "git push --force-with-lease",
                timeoutSeconds: 90,
                nonInteractive: true
            ) { forceStatus, forceOutput in
                if forceStatus == 0 {
                    self.appendLog("Push completed with --force-with-lease.")
                    self.setRepoOperationState(.success, for: \.gitPushState)
                } else {
                    if self.outputIndicatesNoUpstreamBranch(forceOutput) {
                        self.appendLog("Force-with-lease push failed: no upstream branch. Attempting upstream setup.")
                        attemptSetUpstreamPush()
                        return
                    }
                    let detail = self.firstMeaningfulLine(forceOutput)
                    if !detail.isEmpty {
                        self.appendLog("Force-with-lease push failed: \(detail)")
                    }
                    if self.outputIndicatesAuthFailure(forceOutput) {
                        self.appendLog("Authentication failed. In Repository Settings, ensure your GitHub login/token is configured in Git/Keychain, then retry.")
                    }
                    self.setRepoOperationState(.failed, for: \.gitPushState)
                }
            }
        }

        func runPrimaryPushFlow() {
            self.runCommandCapture(
                [self.gitExecutable(), "push"],
                cwd: path,
                label: "git push",
                timeoutSeconds: 90,
                nonInteractive: true
            ) { pushStatus, pushOutput in
                if pushStatus == 0 {
                    self.setRepoOperationState(.success, for: \.gitPushState)
                    return
                }

                if self.outputIndicatesNoUpstreamBranch(pushOutput) {
                    self.appendLog("Push failed: no upstream branch. Attempting to set upstream to origin.")
                    attemptSetUpstreamPush()
                    return
                }

                if self.outputIndicatesNonFastForwardPush(pushOutput) {
                    self.appendLog("Push rejected: remote has newer commits. Attempting rebase sync and retry.")
                    self.currentBranchName { branch in
                        guard let branch else {
                            self.appendLog("Push failed: could not determine current branch for rebase sync.")
                            self.setRepoOperationState(.failed, for: \.gitPushState)
                            return
                        }
                        self.runCommandCapture(
                            [self.gitExecutable(), "-c", "submodule.recurse=false", "pull", "--rebase", "--autostash", "origin", branch],
                            cwd: path,
                            label: "git -c submodule.recurse=false pull --rebase --autostash origin \(branch)",
                            timeoutSeconds: 120,
                            nonInteractive: true
                        ) { pullStatus, pullOutput in
                            guard pullStatus == 0 else {
                                if self.outputIndicatesRebaseConflict(pullOutput) || self.outputIndicatesLocalOverwriteDuringPull(pullOutput) {
                                    self.appendLog("Rebase sync failed due local workspace conflicts. Aborting rebase and trying --force-with-lease.")
                                } else {
                                    let detail = self.firstMeaningfulLine(pullOutput)
                                    if !detail.isEmpty {
                                        self.appendLog("Rebase sync failed: \(detail)")
                                    }
                                    self.appendLog("Falling back to --force-with-lease push.")
                                }
                                self.runCommandCapture(
                                    [self.gitExecutable(), "rebase", "--abort"],
                                    cwd: path,
                                    label: "git rebase --abort",
                                    timeoutSeconds: 30,
                                    nonInteractive: true
                                ) { _, _ in
                                    attemptForceWithLeasePush()
                                }
                                return
                            }

                            self.runCommandCapture(
                                [self.gitExecutable(), "push"],
                                cwd: path,
                                label: "git push (retry)",
                                timeoutSeconds: 90,
                                nonInteractive: true
                            ) { retryStatus, retryOutput in
                                if retryStatus == 0 {
                                    self.setRepoOperationState(.success, for: \.gitPushState)
                                } else {
                                    let detail = self.firstMeaningfulLine(retryOutput)
                                    if !detail.isEmpty {
                                        self.appendLog("Push retry failed: \(detail)")
                                    }
                                    if self.outputIndicatesAuthFailure(retryOutput) {
                                        self.appendLog("Authentication failed. In Repository Settings, ensure your GitHub login/token is configured in Git/Keychain, then retry.")
                                    }
                                    self.setRepoOperationState(.failed, for: \.gitPushState)
                                }
                            }
                        }
                    }
                    return
                }

                if self.outputIndicatesAuthFailure(pushOutput) {
                    self.appendLog("Push failed: authentication problem. In Repository Settings, ensure your GitHub login/token is configured in Git/Keychain, then retry.")
                } else {
                    let detail = self.firstMeaningfulLine(pushOutput)
                    if !detail.isEmpty {
                        self.appendLog("Push failed: \(detail)")
                    }
                }
                self.setRepoOperationState(.failed, for: \.gitPushState)
            }
        }

        // If a previous automatic rebase attempt got interrupted, clear it before trying again.
        runCommandCapture(
            [gitExecutable(), "rebase", "--abort"],
            cwd: path,
            label: "git rebase --abort (cleanup)",
            timeoutSeconds: 30,
            nonInteractive: true
        ) { _, _ in
            runPrimaryPushFlow()
        }
    }

    public func gitTagAndPush() {
        guard repoSettingsUnlocked else { return }
        let t = gitTag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else {
            appendLog("Tag aborted: tag field is empty.")
            setRepoOperationState(.failed, for: \.gitTagState)
            return
        }
        setRepoOperationState(.running, for: \.gitTagState)
        setRepoOperationState(.idle, for: \.gitTagPushState)
        let msg = gitTagMessage.isEmpty ? t : gitTagMessage
        runCommand([gitExecutable(), "tag", "-a", t, "-m", msg], cwd: repoPath, label: "git tag", timeoutSeconds: 60, nonInteractive: true) { tagStatus in
            guard tagStatus == 0 else {
                self.setRepoOperationState(.failed, for: \.gitTagState)
                return
            }
            self.setRepoOperationState(.success, for: \.gitTagState)
            self.setRepoOperationState(.running, for: \.gitTagPushState)
            self.runCommand([self.gitExecutable(), "push", "--tags"], cwd: self.repoPath, label: "git push --tags", timeoutSeconds: 90, nonInteractive: true) { pushStatus in
                if pushStatus == 0 {
                    self.setRepoOperationState(.success, for: \.gitTagPushState)
                } else {
                    self.setRepoOperationState(.failed, for: \.gitTagPushState)
                }
            }
        }
    }

    public func githubRelease() {
        guard repoSettingsUnlocked else { return }
        let t = gitTag.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else {
            appendLog("Release aborted: tag field is empty.")
            setRepoOperationState(.failed, for: \.gitReleaseState)
            return
        }
        let title = gitReleaseTitle.isEmpty ? t : gitReleaseTitle
        let notes = gitReleaseNotes
        setRepoOperationState(.running, for: \.gitReleaseState)
        DispatchQueue.main.async {
            self.releaseStatusIsSuccess = false
            self.releaseStatusMessage = "Starting release for tag \(t)..."
        }
        appendReleaseLog("Starting release flow for tag \(t).")
        guard let ghPath = ghExecutablePath() else {
            updateReleaseStatus(
                success: false,
                message: "Release failed: GitHub CLI (gh) was not found. Install GitHub CLI and restart Goodebot."
            )
            return
        }
        let token = githubToken.trimmingCharacters(in: .whitespacesAndNewlines)
        let ghEnv = githubCLIEnvironment(includeSessionToken: !token.isEmpty)
        if !token.isEmpty {
            appendReleaseLog("Using provided GitHub token for release authentication.")
        }

        func lookupReleaseURL(attemptsRemaining: Int, completion: @escaping (String?) -> Void) {
            self.runCommandCapture(
                [ghPath, "release", "view", t, "--json", "url", "--jq", ".url"],
                cwd: self.repoPath,
                label: "gh release url \(t)",
                timeoutSeconds: 30,
                nonInteractive: true,
                extraEnv: ghEnv
            ) { status, output in
                let url = self.firstMeaningfulLine(output)
                if status == 0 && !url.isEmpty {
                    completion(url)
                    return
                }
                if attemptsRemaining > 1 {
                    DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 1.0) {
                        lookupReleaseURL(attemptsRemaining: attemptsRemaining - 1, completion: completion)
                    }
                } else {
                    completion(nil)
                }
            }
        }

        func finalizeReleaseSuccess() {
            self.appendReleaseLog("Release command completed.")
            lookupReleaseURL(attemptsRemaining: 3) { url in
                if let url, !url.isEmpty {
                    self.updateReleaseStatus(success: true, message: "Release succeeded: \(url)")
                } else {
                    self.updateReleaseStatus(success: true, message: "Release succeeded for tag \(t), but URL lookup failed.")
                }
            }
        }

        func runReleaseCreateOrEdit(exists: Bool) {
            let primaryCmd: [String]
            let primaryLabel: String
            let fallbackCmd: [String]
            let fallbackLabel: String

            if exists {
                primaryCmd = [ghPath, "release", "edit", t, "--title", title, "--notes", notes]
                primaryLabel = "gh release edit \(t)"
                fallbackCmd = [ghPath, "release", "create", t, "--title", title, "--notes", notes]
                fallbackLabel = "gh release create \(t)"
            } else {
                primaryCmd = [ghPath, "release", "create", t, "--title", title, "--notes", notes]
                primaryLabel = "gh release create \(t)"
                fallbackCmd = [ghPath, "release", "edit", t, "--title", title, "--notes", notes]
                fallbackLabel = "gh release edit \(t)"
            }

            self.runCommandCapture(primaryCmd, cwd: self.repoPath, label: primaryLabel, timeoutSeconds: 120, nonInteractive: true, extraEnv: ghEnv) { status, output in
                if status == 0 {
                    finalizeReleaseSuccess()
                    return
                }

                let shouldFallback: Bool
                if exists {
                    shouldFallback = self.isReleaseNotFoundError(output)
                    if shouldFallback {
                        self.appendReleaseLog("Edit reported release missing. Retrying create.")
                    }
                } else {
                    shouldFallback = self.isReleaseAlreadyExistsError(output)
                    if shouldFallback {
                        self.appendReleaseLog("Create reported existing release. Retrying edit.")
                    }
                }

                guard shouldFallback else {
                    self.updateReleaseStatus(
                        success: false,
                        message: self.releaseFailureMessage(defaultMessage: "Release failed during \(primaryLabel).", output: output)
                    )
                    return
                }

                self.runCommandCapture(fallbackCmd, cwd: self.repoPath, label: fallbackLabel, timeoutSeconds: 120, nonInteractive: true, extraEnv: ghEnv) { fallbackStatus, fallbackOutput in
                    guard fallbackStatus == 0 else {
                        self.updateReleaseStatus(
                            success: false,
                            message: self.releaseFailureMessage(defaultMessage: "Release failed during \(fallbackLabel).", output: fallbackOutput)
                        )
                        return
                    }
                    finalizeReleaseSuccess()
                }
            }
        }

        // Keep tags in sync on origin so GitHub.com reflects the release state.
        setRepoOperationState(.running, for: \.gitTagPushState)
        runCommandCapture([gitExecutable(), "push", "--tags"], cwd: repoPath, label: "git push --tags", timeoutSeconds: 90, nonInteractive: true) { pushStatus, pushOutput in
            guard pushStatus == 0 else {
                self.setRepoOperationState(.failed, for: \.gitTagPushState)
                self.appendLog("Release aborted: unable to push tags to origin.")
                self.updateReleaseStatus(
                    success: false,
                    message: self.releaseFailureMessage(defaultMessage: "Release failed: unable to push tags to origin.", output: pushOutput)
                )
                return
            }
            self.setRepoOperationState(.success, for: \.gitTagPushState)
            self.appendReleaseLog("Tags pushed to origin.")

            let continueWithReleaseCheck: () -> Void = {
                self.runCommandCapture(
                    [ghPath, "release", "view", t, "--json", "id", "--jq", ".id"],
                    cwd: self.repoPath,
                    label: "gh release view \(t) --json id",
                    timeoutSeconds: 45,
                    nonInteractive: true,
                    extraEnv: ghEnv
                ) { viewStatus, viewOutput in
                    if viewStatus == 0 {
                        self.appendReleaseLog("Existing release detected. Editing release.")
                        runReleaseCreateOrEdit(exists: true)
                        return
                    }
                    if self.isReleaseNotFoundError(viewOutput) {
                        self.appendReleaseLog("No release detected. Creating release.")
                        runReleaseCreateOrEdit(exists: false)
                        return
                    }

                    self.updateReleaseStatus(
                        success: false,
                        message: self.releaseFailureMessage(defaultMessage: "Release failed while checking whether the release exists.", output: viewOutput)
                    )
                }
            }

            if !token.isEmpty {
                continueWithReleaseCheck()
                return
            }

            self.runCommandCapture(
                [ghPath, "auth", "status", "--hostname", "github.com"],
                cwd: self.repoPath,
                label: "gh auth status",
                timeoutSeconds: 30,
                nonInteractive: true,
                extraEnv: ghEnv
            ) { authStatus, authOutput in
                guard authStatus == 0 else {
                    let detail = self.firstMeaningfulLine(authOutput)
                    let extra = detail.isEmpty ? "" : " (\(detail))"
                    self.updateReleaseStatus(
                        success: false,
                        message: "Release failed: GitHub CLI is not authenticated. Run gh auth login or paste a token in Goodebot and retry.\(extra)"
                    )
                    return
                }
                continueWithReleaseCheck()
            }
        }
    }

    private func defaultReadmeContents() -> String {
        let title = workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Goodebot Workspace" : workspaceName
        return """
# \(title)

## Overview

- Created in Goodebot
- Goodecode projects generated fresh from the workspace blueprint
- README preview matches GitHub-style Markdown rendering in the app

## Workspace

- Repository root: `\(title)`
- Runtime: `\(currentWorkspaceBlueprint()?.runtime.displayName ?? "Goodebot")`
- Build flow: `Create -> Tune -> Deploy`

## Next Steps

1. Open the Blueprint view and tune the screen layout.
2. Check the Port Map and Controls screens.
3. Build the generated Goodecode projects.
"""
    }

    public func readmeFilePath() -> String {
        URL(fileURLWithPath: repoPath).appendingPathComponent("README.md").path
    }

    public func ensureReadmeExists() -> String? {
        guard readmeFeatureEnabled else {
            return nil
        }
        guard !repoPath.isEmpty else {
            return "Open or create a workspace before editing README.md."
        }

        let readmePath = readmeFilePath()
        if FileManager.default.fileExists(atPath: readmePath) {
            return nil
        }

        do {
            try fileSystem.writeTextFile(atPath: readmePath, contents: defaultReadmeContents())
            appendLog("README created: \(readmePath)")
            return nil
        } catch {
            appendLog("README create failed: \(error.localizedDescription)")
            return "README.md could not be created:\n\(readmePath)\n\n\(error.localizedDescription)"
        }
    }

    public func loadReadme() {
        guard readmeFeatureEnabled else {
            DispatchQueue.main.async {
                self.readmeContent = "README view removed from the Goodebot workflow."
            }
            return
        }
        contentLoadQueue.async {
            let readmePath = self.readmeFilePath()
            if let createError = self.ensureReadmeExists() {
                DispatchQueue.main.async {
                    self.readmeContent = createError
                }
                return
            }
            do {
                let contents = try self.fileSystem.readTextFile(atPath: readmePath)
                DispatchQueue.main.async {
                    self.readmeContent = contents
                }
            } catch {
                DispatchQueue.main.async {
                    self.readmeContent = "README.md could not be loaded from:\n\(readmePath)\n\n\(error.localizedDescription)"
                }
            }
        }
    }

    public func saveReadme(_ contents: String) -> String? {
        guard readmeFeatureEnabled else {
            return "README editing is not part of the active Goodebot workflow."
        }
        guard !repoPath.isEmpty else {
            return "Open or create a workspace before editing README.md."
        }

        let readmePath = readmeFilePath()
        do {
            try fileSystem.writeTextFile(atPath: readmePath, contents: contents)
            DispatchQueue.main.async {
                self.readmeContent = contents
            }
            appendLog("README saved: \(readmePath)")
            return nil
        } catch {
            appendLog("README save failed: \(error.localizedDescription)")
            return "README.md could not be saved:\n\(readmePath)\n\n\(error.localizedDescription)"
        }
    }

    public func loadManual() {
        let repoSnapshot = repoPath
        contentLoadQueue.async {
            let manualPath = URL(fileURLWithPath: repoSnapshot).appendingPathComponent("MANUAL.md").path
            do {
                let contents = try self.fileSystem.readTextFile(atPath: manualPath)
                DispatchQueue.main.async {
                    guard self.repoPath == repoSnapshot else { return }
                    self.manualContent = contents
                }
            } catch {
                DispatchQueue.main.async {
                    guard self.repoPath == repoSnapshot else { return }
                    self.manualContent = "MANUAL.md could not be loaded from:\n\(manualPath)\n\n\(error.localizedDescription)"
                }
            }
        }
    }

    private func controllerMappingRepoPath() -> String {
        let baseURL = URL(fileURLWithPath: repoPath)
        let relative = portMapProjectRelativePath.isEmpty
            ? (projects.first?.relativePath ?? "Pros projects/Sequence_PROS")
            : portMapProjectRelativePath
        return baseURL
            .appendingPathComponent(relative)
            .appendingPathComponent(controllerMappingFileName)
            .path
    }

    private func isMultiBrainWorkspace() -> Bool {
        false
    }

    private func plannerControllerMappingRepoPath() -> String {
        let relative = preferredProject(for: .autonPlanner)?.relativePath
            ?? projects.first?.relativePath
            ?? "Pros projects/Sequence_PROS"
        return URL(fileURLWithPath: repoPath)
            .appendingPathComponent(relative)
            .appendingPathComponent("controller_mapping_auton_planner.txt")
            .path
    }

    private func controllerMappingSDPath() -> String {
        URL(fileURLWithPath: sdPath)
            .appendingPathComponent(controllerMappingFileName)
            .path
    }

    private func plannerControllerMappingSDPath() -> String {
        URL(fileURLWithPath: sdPath)
            .appendingPathComponent("controller_mapping_auton_planner.txt")
            .path
    }

    private func portMapRepoPath() -> String {
        let relative = portMapProjectRelativePath.isEmpty
            ? (projects.first?.relativePath ?? "Pros projects/Sequence_PROS")
            : portMapProjectRelativePath
        return portMapRepoPath(forRelativePath: relative)
    }

    private func portMapRepoPath(for project: ProsProject?) -> String? {
        guard let project else { return nil }
        return portMapRepoPath(forRelativePath: project.relativePath)
    }

    private func portMapRepoPath(forRelativePath relative: String) -> String {
        URL(fileURLWithPath: repoPath)
            .appendingPathComponent(relative)
            .appendingPathComponent(portMapFileName)
            .path
    }

    private func portMapSDPath() -> String {
        URL(fileURLWithPath: sdPath)
            .appendingPathComponent(portMapFileName)
            .path
    }

    private func workspacePersonilizationRepoPath() -> String {
        URL(fileURLWithPath: repoPath)
            .appendingPathComponent(personilizationFileName)
            .path
    }

    private func projectPersonilizationRepoPath(for project: ProsProject?) -> String? {
        guard let project else { return nil }
        return URL(fileURLWithPath: repoPath)
            .appendingPathComponent(project.relativePath)
            .appendingPathComponent(personilizationFileName)
            .path
    }

    private func workspacePersonilizationSDPath() -> String {
        URL(fileURLWithPath: sdPath)
            .appendingPathComponent(personilizationFileName)
            .path
    }

    private func writeEncodedTextFile<T: Encodable>(_ value: T, to path: String) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(value)
        let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
        if !FileManager.default.fileExists(atPath: parent) {
            try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
        }
        try data.write(to: URL(fileURLWithPath: path), options: .atomic)
    }

    @discardableResult
    private func writeEncodedTextFileIfChanged<T: Encodable>(_ value: T, to path: String) throws -> Bool {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(value)
        let url = URL(fileURLWithPath: path)
        let parent = url.deletingLastPathComponent().path
        if !FileManager.default.fileExists(atPath: parent) {
            try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
        }
        if let existing = try? Data(contentsOf: url), existing == data {
            return false
        }
        try data.write(to: url, options: .atomic)
        return true
    }

    private func loadWorkspacePersonilizationSnapshot(from path: String) -> GoodebotWorkspacePersonalization? {
        guard FileManager.default.fileExists(atPath: path),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return try? JSONDecoder().decode(GoodebotWorkspacePersonalization.self, from: data)
    }

    private func loadProjectPersonilizationSnapshot(from path: String) -> GoodebotProjectPersonalization? {
        guard FileManager.default.fileExists(atPath: path),
              let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return try? JSONDecoder().decode(GoodebotProjectPersonalization.self, from: data)
    }

    private func personilizationProjectPathsMatch(_ snapshot: GoodebotWorkspacePersonalization) -> Bool {
        Set(snapshot.projects.map(\.relativePath)) == Set(projects.map(\.relativePath))
    }

    private func adoptWorkspaceIdentity(from snapshot: GoodebotWorkspacePersonalization) {
        if !snapshot.workspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            workspaceName = snapshot.workspaceName
        }
        workspaceMode = snapshot.workspaceMode
    }

    private func normalizedWorkspacePersonilizationForComparison(
        _ profile: GoodebotWorkspacePersonalization
    ) -> GoodebotWorkspacePersonalization {
        var normalized = profile
        normalized.updatedAtISO8601 = ""
        return normalized
    }

    private func stabilizedWorkspacePersonilization(
        _ profile: GoodebotWorkspacePersonalization
    ) -> GoodebotWorkspacePersonalization {
        let normalized = normalizedWorkspacePersonilizationForComparison(profile)
        let normalizedSignature = stableJSONString(normalized)
        let candidatePaths = [
            workspacePersonilizationRepoPath(),
            sdMounted ? workspacePersonilizationSDPath() : ""
        ]
        .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        for path in candidatePaths {
            guard let existing = loadWorkspacePersonilizationSnapshot(from: path) else {
                continue
            }
            if stableJSONString(normalizedWorkspacePersonilizationForComparison(existing)) == normalizedSignature {
                var stabilized = profile
                stabilized.updatedAtISO8601 = existing.updatedAtISO8601
                return stabilized
            }
        }

        return profile
    }

    private func applyRepoPersonilizationSnapshotIfCompatible(sourceName: String) {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let snapshot = loadWorkspacePersonilizationSnapshot(from: workspacePersonilizationRepoPath()),
              personilizationProjectPathsMatch(snapshot) else {
            return
        }

        adoptWorkspaceIdentity(from: snapshot)
        appendLog("Loaded repo personalization snapshot during \(sourceName).")
    }

    private func compatibleWorkspacePersonilizationSnapshotForFastLoad() -> GoodebotWorkspacePersonalization? {
        guard !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        if let repoSnapshot = loadWorkspacePersonilizationSnapshot(from: workspacePersonilizationRepoPath()),
           personilizationProjectPathsMatch(repoSnapshot) {
            return repoSnapshot
        }
        if sdMounted,
           let sdSnapshot = loadWorkspacePersonilizationSnapshot(from: workspacePersonilizationSDPath()),
           personilizationProjectPathsMatch(sdSnapshot) {
            return sdSnapshot
        }
        return nil
    }

    @discardableResult
    private func restorePersonilizationMirrorsFromSDIfCompatible(sourceName: String) -> Bool {
        guard sdMounted,
              !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let snapshot = loadWorkspacePersonilizationSnapshot(from: workspacePersonilizationSDPath()) else {
            return false
        }

        guard personilizationProjectPathsMatch(snapshot) else {
            return false
        }

        do {
            adoptWorkspaceIdentity(from: snapshot)
            try writeEncodedTextFile(snapshot, to: workspacePersonilizationRepoPath())
            for projectProfile in snapshot.projects {
                guard let project = projects.first(where: { $0.relativePath == projectProfile.relativePath }),
                      let projectPath = projectPersonilizationRepoPath(for: project) else {
                    continue
                }
                try writeEncodedTextFile(projectProfile, to: projectPath)
            }
            appendLog("Personalization restored from SD snapshot during \(sourceName).")
            return true
        } catch {
            appendLog("SD personalization restore failed during \(sourceName): \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    private func refreshPersonilizationFromLiveOrSD(sourceName: String) -> String {
        if restorePersonilizationMirrorsFromSDIfCompatible(sourceName: sourceName) {
            publishWorkspaceSnapshots(sourceName: sourceName)
            let status = "Personalization restored from SD for \(sourceName)."
            appendLog(status)
            return status
        }
        return refreshPersonilizationMirrors(sourceName: sourceName)
    }

    @discardableResult
    public func refreshPersonilizationMirrors(sourceName: String = "workspace state") -> String {
        let profile = stabilizedWorkspacePersonilization(currentWorkspacePersonalization())
        let blueprintForSnapshots = workspaceBlueprintSnapshot
            ?? (workspaceMode == .createdInWizard ? currentWorkspaceBlueprint() : loadWorkspaceBlueprintDocument())
        publishWorkspaceSnapshots(
            sourceName: sourceName,
            blueprint: blueprintForSnapshots,
            personilization: profile
        )
        var destinations: [String] = []

        if !repoPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let workspacePath = workspacePersonilizationRepoPath()
            do {
                _ = try writeEncodedTextFileIfChanged(profile, to: workspacePath)
                destinations.append("repo")
            } catch {
                appendLog("Workspace personalization save failed (repo root): \(error.localizedDescription)")
            }

            for project in projects {
                guard let projectProfile = projectPersonalization(for: project),
                      let projectPath = projectPersonilizationRepoPath(for: project) else {
                    continue
                }

                do {
                    _ = try writeEncodedTextFileIfChanged(projectProfile, to: projectPath)
                } catch {
                    appendLog("Workspace personalization save failed (\(project.relativePath)): \(error.localizedDescription)")
                }
            }
        }

        if sdMounted {
            let sdPath = workspacePersonilizationSDPath()
            do {
                _ = try writeEncodedTextFileIfChanged(profile, to: sdPath)
                destinations.append("SD")
            } catch {
                appendLog("Workspace personalization save failed (SD): \(error.localizedDescription)")
            }
        }

        let status: String
        if destinations.isEmpty {
            status = "Personalization refreshed from \(sourceName) (repo/SD not writable)."
        } else {
            status = "Personalization refreshed from \(sourceName) to \(destinations.joined(separator: " + "))."
        }
        appendLog(status)
        return status
    }

    private func clampPortNumber(_ value: Int) -> Int {
        min(max(value, 1), 21)
    }

    private func serializePortMap() -> String {
        serializePortMap(portMap)
    }

    private func serializePortMap(_ map: PortMap) -> String {
        let pneumaticBanks = map.resolvedPneumaticBanks.map(\.rawValue).joined(separator: ",")
        var lines: [String] = [
            "# Goodebot port map",
            "# Signed motor ports: negative means reversed.",
            "LEFT_OUTER_1=\(map.leftOuter1.signed())",
            "LEFT_OUTER_2=\(map.leftOuter2.signed())",
            "LEFT_MIDDLE=\(map.leftMiddle.signed())",
            "RIGHT_OUTER_1=\(map.rightOuter1.signed())",
            "RIGHT_OUTER_2=\(map.rightOuter2.signed())",
            "RIGHT_MIDDLE=\(map.rightMiddle.signed())",
            "INTAKE=\(map.intakeLeft.signed())",
            "OUTTAKE=\(map.intakeRight.signed())",
            "SHARED_INTAKE=\(map.sharedMotor.signed())",
            "SHARED_OUTTAKE=\(map.sharedMotorOuttake.signed())",
            "PNEUMATIC_BANKS=\(pneumaticBanks)",
            "PNEUMATIC=\(map.pneumatic.signed())",
            "IMU=\(max(0, min(map.imu, 21)))"
        ]
        if !map.resolvedADILinks.isEmpty {
            lines.append("# Project-declared ADI brain links.")
            lines.append("# Format: ADI_A=target_project_relative_path:B")
            for link in map.resolvedADILinks {
                lines.append("ADI_\(link.sourcePort.rawValue)=\(link.targetProjectRelativePath):\(link.targetPort.rawValue)")
            }
        }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    private func parseSignedPort(_ value: String, fallback: PortValue) -> PortValue {
        guard let parsed = Int(value), parsed != 0 else {
            return fallback
        }
        let magnitude = clampPortNumber(abs(parsed))
        return PortValue(value: magnitude, reversed: parsed < 0)
    }

    private func parseUnsignedPort(_ value: String, fallback: Int) -> Int {
        guard let parsed = Int(value) else {
            return fallback
        }
        if parsed <= 0 {
            return 0
        }
        return clampPortNumber(parsed)
    }

    private func parsePneumaticBanks(_ value: String) -> [GoodebotPneumaticPort] {
        GoodebotPneumaticPort.normalized(
            value
                .split(whereSeparator: { $0 == "," || $0 == " " || $0 == "\n" || $0 == "\t" })
                .compactMap { GoodebotPneumaticPort.from(string: String($0)) }
        )
    }

    private func parseADILinkComponents(_ rawValues: [Int: [String: String]]) -> [GoodebotADILink] {
        rawValues.keys.sorted().compactMap { index in
            guard let localRaw = rawValues[index]?["LOCAL_PORT"],
                  let targetProject = rawValues[index]?["TARGET_PROJECT"],
                  let targetPortRaw = rawValues[index]?["TARGET_PORT"],
                  let localPort = GoodebotADIPort.from(string: localRaw),
                  let targetPort = GoodebotADIPort.from(string: targetPortRaw) else {
                return nil
            }
            return GoodebotADILink(
                sourcePort: localPort,
                targetProjectRelativePath: targetProject.trimmingCharacters(in: .whitespacesAndNewlines),
                targetPort: targetPort
            )
        }
    }

    private func parseSimpleADILink(key: String, value: String) -> GoodebotADILink? {
        guard key.hasPrefix("ADI_") else { return nil }
        let localRaw = String(key.dropFirst(4))
        guard let localPort = GoodebotADIPort.from(string: localRaw) else { return nil }

        let parts = value
            .split(separator: ":", maxSplits: 1)
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
        guard parts.count == 2,
              let targetPort = GoodebotADIPort.from(string: parts[1]) else {
            return nil
        }

        let targetProject = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !targetProject.isEmpty else { return nil }

        return GoodebotADILink(
            sourcePort: localPort,
            targetProjectRelativePath: targetProject,
            targetPort: targetPort
        )
    }

    private func parsePortMap(_ contents: String) -> PortMap {
        var parsed = PortMap()
        var rawADILinks: [Int: [String: String]] = [:]
        var simpleADILinks: [GoodebotADILink] = []
        var parsedSharedOuttake: PortValue?
        for rawLine in contents.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") {
                continue
            }

            let parts = line
                .split(separator: "=", maxSplits: 1)
                .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            if parts.count != 2 {
                continue
            }

            let key = parts[0].uppercased()
            let value = parts[1]

            if let simpleLink = parseSimpleADILink(key: key, value: value) {
                simpleADILinks.append(simpleLink)
                continue
            }

            if key.hasPrefix("ADI_LINK_") {
                let components = key.split(separator: "_")
                if components.count >= 5,
                   let index = Int(components[2]) {
                    let suffix = components.suffix(from: 3).joined(separator: "_")
                    var bucket = rawADILinks[index] ?? [:]
                    bucket[String(suffix)] = value
                    rawADILinks[index] = bucket
                }
                continue
            }

            switch key {
            case "LEFT_OUTER_1", "LEFT_OUTER1":
                parsed.leftOuter1 = parseSignedPort(value, fallback: parsed.leftOuter1)
            case "LEFT_OUTER_2", "LEFT_OUTER2":
                parsed.leftOuter2 = parseSignedPort(value, fallback: parsed.leftOuter2)
            case "LEFT_MIDDLE", "LEFT_MIDDLE_DRIVE":
                parsed.leftMiddle = parseSignedPort(value, fallback: parsed.leftMiddle)
            case "RIGHT_OUTER_1", "RIGHT_OUTER1":
                parsed.rightOuter1 = parseSignedPort(value, fallback: parsed.rightOuter1)
            case "RIGHT_OUTER_2", "RIGHT_OUTER2":
                parsed.rightOuter2 = parseSignedPort(value, fallback: parsed.rightOuter2)
            case "RIGHT_MIDDLE", "RIGHT_MIDDLE_DRIVE":
                parsed.rightMiddle = parseSignedPort(value, fallback: parsed.rightMiddle)
            case "INTAKE", "INTAKE_LEFT":
                parsed.intakeLeft = parseSignedPort(value, fallback: parsed.intakeLeft)
            case "OUTTAKE", "OUTAKE", "INTAKE_RIGHT":
                parsed.intakeRight = parseSignedPort(value, fallback: parsed.intakeRight)
            case "SHARED_INTAKE", "SHARED", "SHARED_MOTOR":
                parsed.sharedMotor = parseSignedPort(value, fallback: parsed.sharedMotor)
            case "SHARED_OUTTAKE":
                parsedSharedOuttake = parseSignedPort(value, fallback: parsed.sharedMotorOuttake)
            case "PNEUMATIC_BANKS", "PNEUMATIC_PORTS", "AIR_BANKS":
                parsed.pneumaticBanks = parsePneumaticBanks(value)
            case "PNEUMATIC", "PNEUMATIC_1", "PNEUMATICS":
                parsed.pneumatic = parseSignedPort(value, fallback: parsed.pneumatic)
            case "IMU":
                parsed.imu = parseUnsignedPort(value, fallback: parsed.imu)
            default:
                continue
            }
        }
        if parsed.pneumaticBanks.isEmpty, parsed.pneumatic.value > 0 {
            parsed.pneumaticBanks = [.a]
        }
        if let parsedSharedOuttake {
            if parsed.sharedMotor.value == 0, parsedSharedOuttake.value > 0 {
                parsed.sharedMotor = PortValue(value: parsedSharedOuttake.value, reversed: parsed.sharedMotor.reversed)
            }
            if parsedSharedOuttake.value > 0 {
                parsed.sharedMotorOutakeReversed = parsedSharedOuttake.reversed
            }
        }
        let legacyLinks = parseADILinkComponents(rawADILinks)
        parsed.adiLinks = GoodebotADILink.normalized(simpleADILinks + legacyLinks)
        return parsed
    }

    private func loadPortMapSnapshot(from path: String) -> PortMap? {
        guard FileManager.default.fileExists(atPath: path) else {
            return nil
        }
        guard let text = try? String(contentsOfFile: path, encoding: .utf8) else {
            return nil
        }
        return parsePortMap(text)
    }

    private func loadPortMap(from path: String, sourceName: String) {
        do {
            let text = try String(contentsOfFile: path, encoding: .utf8)
            let parsed = parsePortMap(text)
            let selectedProject = currentPortMapProject()
            DispatchQueue.main.async {
                var resolved = parsed
                if let selectedProject {
                    resolved.adiLinks = self.resolvedADILinks(for: selectedProject, using: parsed)
                }
                self.portMap = resolved
                self.portMapStatus = "Loaded from \(sourceName)"
            }
            appendLog("Port map loaded from \(sourceName): \(path)")
            invalidatePerformanceCaches([.portMap, .personilization, .brainPreview, .autonIndex])
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "port map load")
        } catch {
            DispatchQueue.main.async {
                self.portMapStatus = "Could not load from \(sourceName)"
            }
            appendLog("Port map load failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    private func writePortMap(_ map: PortMap, to path: String) throws {
        let payload = serializePortMap(map)
        try writePlainTextFile(payload, to: path)
    }

    private func writePlainTextFile(_ payload: String, to path: String) throws {
        let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
        if !FileManager.default.fileExists(atPath: parent) {
            try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
        }
        try payload.write(toFile: path, atomically: true, encoding: .utf8)
    }

    private func writeGoodecodeFile(
        _ payload: String,
        to path: String,
        overwriteExisting: Bool
    ) throws {
        if !overwriteExisting, FileManager.default.fileExists(atPath: path) {
            return
        }
        try writePlainTextFile(payload, to: path)
    }

    private func savePortMap(to path: String, sourceName: String) {
        do {
            try writePortMap(portMap, to: path)
            invalidatePerformanceCaches([.portMap, .personilization, .brainPreview, .autonIndex])
            DispatchQueue.main.async {
                self.portMapStatus = "Saved to \(sourceName)"
            }
            appendLog("Port map saved to \(sourceName): \(path)")
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "port map save")
            if sourceName == "repo" {
                clearWorkspaceDirty(reason: "portMap", statusText: workspaceDirtyReasons.isEmpty ? "All changes saved." : nil)
            }
        } catch {
            DispatchQueue.main.async {
                self.portMapStatus = "Save failed for \(sourceName)"
            }
            appendLog("Port map save failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    private func loadPortMapFromRepoIfAvailable() {
        let path = portMapRepoPath()
        guard FileManager.default.fileExists(atPath: path) else {
            refreshAutoProfiledPortMapForCurrentSelection(sourceName: "project profile")
            return
        }
        loadPortMap(from: path, sourceName: "repo")
    }

    public func resetPortMapDefaults() {
        DispatchQueue.main.async {
            self.portMap = PortMap()
            self.portMapStatus = "Reset to defaults"
            self.markWorkspaceDirty(reason: "portMap")
        }
    }

    public func loadPortMapFromRepo() {
        loadPortMap(from: portMapRepoPath(), sourceName: "repo")
    }

    public func savePortMapToRepo() {
        savePortMap(to: portMapRepoPath(), sourceName: "repo")
    }

    public func currentPortMapProject() -> ProsProject? {
        if let match = projects.first(where: { $0.relativePath == portMapProjectRelativePath }) {
            return match
        }
        return projects.first
    }

    public func selectPortMapProject(relativePath: String) {
        guard !relativePath.isEmpty else { return }
        portMapProjectRelativePath = relativePath
        loadPortMapFromRepoIfAvailable()
    }

    public func ensurePortMapProjectSelection() {
        refreshPortMapSelection()
        loadPortMapFromRepoIfAvailable()
    }

    public func loadPortMapFromSD() {
        loadPortMap(from: portMapSDPath(), sourceName: "SD")
    }

    public func savePortMapToSD() {
        savePortMap(to: portMapSDPath(), sourceName: "SD")
    }

    private func clampControllerSpeed(_ value: Int) -> Int {
        min(max(value, 1), 127)
    }

    private func parseControllerMapping(_ contents: String) -> (
        mode: DriveControlMode,
        inverted: Bool,
        driveSpeed: Int,
        intakeSpeed: Int,
        outakeSpeed: Int,
        mapping: [ControllerAction: ControllerButton]
    ) {
        var mode: DriveControlMode = .tank
        var inverted = true
        var driveSpeed = 127
        var intakeSpeed = 127
        var outakeSpeed = 127
        var mapping: [ControllerAction: ControllerButton] = [:]
        for rawLine in contents.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") {
                continue
            }
            let parts = line.split(separator: "=", maxSplits: 1).map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            if parts.count != 2 {
                continue
            }
            let key = parts[0].uppercased()
            let value = parts[1].uppercased()

            if key == "DRIVE_MODE", let parsedMode = DriveControlMode(rawValue: value) {
                mode = parsedMode
                continue
            }
            if key == "DRIVE_INVERT" || key == "DRIVE_INVERTED" {
                inverted = ["1", "TRUE", "YES", "ON"].contains(value)
                continue
            }
            if key == "DRIVE_SPEED", let parsed = Int(value) {
                driveSpeed = clampControllerSpeed(parsed)
                continue
            }
            if key == "INTAKE_SPEED", let parsed = Int(value) {
                intakeSpeed = clampControllerSpeed(parsed)
                continue
            }
            if (key == "OUTAKE_SPEED" || key == "OUTTAKE_SPEED"), let parsed = Int(value) {
                outakeSpeed = clampControllerSpeed(parsed)
                continue
            }

            guard let action = ControllerAction(rawValue: key),
                  let button = ControllerButton(rawValue: value) else {
                continue
            }
            mapping[action] = button
        }
        return (mode, inverted, driveSpeed, intakeSpeed, outakeSpeed, mapping)
    }

    private func parsePlannerControllerMapping(_ contents: String) -> (
        mode: DriveControlMode,
        inverted: Bool,
        driveSpeed: Int,
        intakeSpeed: Int,
        outakeSpeed: Int,
        mapping: [PlannerControllerAction: ControllerButton]
    ) {
        var mode: DriveControlMode = .arcade2
        var inverted = true
        var driveSpeed = 127
        var intakeSpeed = 127
        var outakeSpeed = 127
        var mapping = Dictionary(uniqueKeysWithValues: PlannerControllerAction.allCases.map { ($0, $0.defaultButton) })
        for rawLine in contents.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty || line.hasPrefix("#") {
                continue
            }
            let parts = line.split(separator: "=", maxSplits: 1).map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            if parts.count != 2 {
                continue
            }
            let key = parts[0].uppercased()
            let value = parts[1].uppercased()

            if key == "DRIVE_MODE", let parsedMode = DriveControlMode(rawValue: value) {
                mode = parsedMode
                continue
            }
            if key == "DRIVE_INVERT" || key == "DRIVE_INVERTED" {
                inverted = ["1", "TRUE", "YES", "ON"].contains(value)
                continue
            }
            if key == "DRIVE_SPEED", let parsed = Int(value) {
                driveSpeed = clampControllerSpeed(parsed)
                continue
            }
            if key == "INTAKE_SPEED", let parsed = Int(value) {
                intakeSpeed = clampControllerSpeed(parsed)
                continue
            }
            if (key == "OUTAKE_SPEED" || key == "OUTTAKE_SPEED"), let parsed = Int(value) {
                outakeSpeed = clampControllerSpeed(parsed)
                continue
            }

            guard let button = ControllerButton(rawValue: value) else {
                continue
            }
            if let action = PlannerControllerAction(rawValue: key) {
                mapping[action] = button
                continue
            }
            if key == "OUTTAKE_OUT" {
                mapping[.outakeOut] = button
                continue
            }
            if key == "OUTTAKE_IN" {
                mapping[.outakeIn] = button
                continue
            }
            if key == "REC_START" || key == "RECORD_START" {
                mapping[.recordStart] = button
                continue
            }
            if key == "REC_SAVE" || key == "RECORD_SAVE" {
                mapping[.recordSave] = button
                continue
            }
            if key == "SLOT_SAVE" {
                mapping[.saveSlot] = button
                continue
            }
            if key == "COMPETITION_TOGGLE" || key == "COMP_MODE_TOGGLE" || key == "COMP_TOGGLE" {
                mapping[.compToggle] = button
                continue
            }
            if key == "SLOT_CLEAR" || key == "CLEAR_SELECTED_SLOT" || key == "CLEAR_SLOT" {
                mapping[.clearSlot] = button
                continue
            }
        }
        return (mode, inverted, driveSpeed, intakeSpeed, outakeSpeed, mapping)
    }

    private func serializeControllerMapping() -> String {
        let actions = availableControllerActions()
        var lines: [String] = [
            "# Goodebot controller mapping",
            "# Edit in Goodebot or manually. Only project-declared actions are written here.",
            "DRIVE_MODE=\(driveControlMode.rawValue)",
            "DRIVE_INVERT=\(driveInverted ? "ON" : "OFF")",
            "DRIVE_SPEED=\(clampControllerSpeed(driveSpeed))",
            "INTAKE_SPEED=\(clampControllerSpeed(intakeSpeed))",
            "OUTAKE_SPEED=\(clampControllerSpeed(outakeSpeed))",
        ]
        for action in actions {
            let button = controllerMapping[action] ?? action.defaultButton
            lines.append("\(action.rawValue)=\(button.rawValue)")
        }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    private func serializePlannerControllerMapping() -> String {
        var lines: [String] = [
            "# Auton Planner controller mapping",
            "# Format: ACTION=BUTTON (+ DRIVE_MODE + DRIVE_INVERT + speed limits)",
            "DRIVE_MODE=\(plannerDriveControlMode.rawValue)",
            "DRIVE_INVERT=\(plannerDriveInverted ? "ON" : "OFF")",
            "DRIVE_SPEED=\(clampControllerSpeed(plannerDriveSpeed))",
            "INTAKE_SPEED=\(clampControllerSpeed(plannerIntakeSpeed))",
            "OUTAKE_SPEED=\(clampControllerSpeed(plannerOutakeSpeed))",
            "# Actions: INTAKE_IN, INTAKE_OUT, OUTAKE_OUT, OUTAKE_IN, RECORD_START, RECORD_SAVE, SAVE_SLOT, COMP_TOGGLE, CLEAR_SLOT, PLAY_SLOT, NEXT_SLOT"
        ]
        for action in PlannerControllerAction.allCases {
            let button = plannerControllerMapping[action] ?? action.defaultButton
            lines.append("\(action.rawValue)=\(button.rawValue)")
        }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    private func loadControllerMapping(from path: String, sourceName: String) {
        do {
            let text = try String(contentsOfFile: path, encoding: .utf8)
            let parsed = parseControllerMapping(text)
            let mapping = prunedControllerMapping(parsed.mapping)
            DispatchQueue.main.async {
                self.driveControlMode = parsed.mode
                self.driveInverted = parsed.inverted
                self.driveSpeed = parsed.driveSpeed
                self.intakeSpeed = parsed.intakeSpeed
                self.outakeSpeed = parsed.outakeSpeed
                self.controllerMapping = mapping
                self.controllerMappingStatus = "Loaded from \(sourceName)"
            }
            appendLog("Controller mapping loaded from \(sourceName): \(path)")
            invalidatePerformanceCaches([.controllerMapping, .personilization])
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "controller mapping load")
        } catch {
            DispatchQueue.main.async {
                self.controllerMappingStatus = "Could not load from \(sourceName)"
            }
            appendLog("Controller mapping load failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    private func saveControllerMapping(to path: String, sourceName: String) {
        let payload = serializeControllerMapping()
        do {
            let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
            if !FileManager.default.fileExists(atPath: parent) {
                try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
            }
            try payload.write(toFile: path, atomically: true, encoding: .utf8)
            invalidatePerformanceCaches([.controllerMapping, .personilization])
            DispatchQueue.main.async {
                self.controllerMappingStatus = "Saved to \(sourceName)"
            }
            appendLog("Controller mapping saved to \(sourceName): \(path)")
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "controller mapping save")
            if sourceName == "repo" {
                clearWorkspaceDirty(reason: "controllerMapping", statusText: workspaceDirtyReasons.isEmpty ? "All changes saved." : nil)
            }
        } catch {
            DispatchQueue.main.async {
                self.controllerMappingStatus = "Save failed for \(sourceName)"
            }
            appendLog("Controller mapping save failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    private func loadPlannerControllerMapping(from path: String, sourceName: String) {
        do {
            let text = try String(contentsOfFile: path, encoding: .utf8)
            let parsed = parsePlannerControllerMapping(text)
            DispatchQueue.main.async {
                self.plannerDriveControlMode = parsed.mode
                self.plannerDriveInverted = parsed.inverted
                self.plannerDriveSpeed = parsed.driveSpeed
                self.plannerIntakeSpeed = parsed.intakeSpeed
                self.plannerOutakeSpeed = parsed.outakeSpeed
                self.plannerControllerMapping = parsed.mapping
                self.plannerControllerMappingStatus = "Loaded from \(sourceName)"
            }
            appendLog("Planner controller mapping loaded from \(sourceName): \(path)")
            invalidatePerformanceCaches([.plannerMapping, .personilization])
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "planner mapping load")
        } catch {
            DispatchQueue.main.async {
                self.plannerControllerMappingStatus = "Could not load from \(sourceName)"
            }
            appendLog("Planner controller mapping load failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    private func savePlannerControllerMapping(to path: String, sourceName: String) {
        let payload = serializePlannerControllerMapping()
        do {
            let parent = URL(fileURLWithPath: path).deletingLastPathComponent().path
            if !FileManager.default.fileExists(atPath: parent) {
                try FileManager.default.createDirectory(atPath: parent, withIntermediateDirectories: true)
            }
            try payload.write(toFile: path, atomically: true, encoding: .utf8)
            invalidatePerformanceCaches([.plannerMapping, .personilization])
            DispatchQueue.main.async {
                self.plannerControllerMappingStatus = "Saved to \(sourceName)"
            }
            appendLog("Planner controller mapping saved to \(sourceName): \(path)")
            ensureValidControllerMappingProgram()
            requestWorkspaceRefresh(sourceName: "planner mapping save")
            if sourceName == "repo" {
                clearWorkspaceDirty(reason: "plannerMapping", statusText: workspaceDirtyReasons.isEmpty ? "All changes saved." : nil)
            }
        } catch {
            DispatchQueue.main.async {
                self.plannerControllerMappingStatus = "Save failed for \(sourceName)"
            }
            appendLog("Planner controller mapping save failed (\(sourceName)): \(error.localizedDescription)")
        }
    }

    public func resetControllerMappingDefaults() {
        DispatchQueue.main.async {
            if self.controllerMappingProgram == .autonPlanner {
                self.plannerDriveControlMode = .arcade2
                self.plannerDriveInverted = true
                self.plannerDriveSpeed = 127
                self.plannerIntakeSpeed = 127
                self.plannerOutakeSpeed = 127
                self.plannerControllerMapping = Dictionary(
                    uniqueKeysWithValues: PlannerControllerAction.allCases.map { ($0, $0.defaultButton) }
                )
                self.plannerControllerMappingStatus = "Reset to defaults"
                self.markWorkspaceDirty(reason: "plannerMapping")
                return
            }

            self.driveControlMode = .tank
            self.driveInverted = true
            self.driveSpeed = 127
            self.intakeSpeed = 127
            self.outakeSpeed = 127
            self.controllerMapping = self.defaultControllerMappingForCurrentWorkspace()
            self.controllerMappingStatus = "Reset to defaults"
            self.markWorkspaceDirty(reason: "controllerMapping")
        }
    }

    public func resetGoodebotDefaults() {
        DispatchQueue.main.async {
            self.invalidatePerformanceCaches()
            self.portMap = PortMap()
            self.portMapStatus = "Reset to defaults"

            self.controllerMappingProgram = .goodebotSequence
            self.driveControlMode = .tank
            self.driveInverted = true
            self.driveSpeed = 127
            self.intakeSpeed = 127
            self.outakeSpeed = 127
            self.controllerMapping = [:]
            self.controllerMappingStatus = "Reset to defaults"

            self.plannerDriveControlMode = .arcade2
            self.plannerDriveInverted = true
            self.plannerDriveSpeed = 127
            self.plannerIntakeSpeed = 127
            self.plannerOutakeSpeed = 127
            self.plannerControllerMapping = Dictionary(
                uniqueKeysWithValues: PlannerControllerAction.allCases.map { ($0, $0.defaultButton) }
            )
            self.plannerControllerMappingStatus = "Reset to defaults"

            self.bulkOperationStatus = "Idle"
            self.gitCommitMessage = ""
            self.gitTag = ""
            self.gitTagMessage = ""
            self.gitReleaseTitle = ""
            self.gitReleaseNotes = ""
            self.releaseStatusMessage = ""
            self.releaseStatusIsSuccess = false
            self.releaseLog = ""
            self.gitCommitState = .idle
            self.gitPushState = .idle
            self.gitTagState = .idle
            self.gitTagPushState = .idle
            self.gitReleaseState = .idle
            self.projectOperationState = [:]
            self.repositorySelectionStatus = ""

            self.workspaceReady = false
            self.workspaceMode = .none
            self.workspaceName = "Goodebot"
            self.currentSection = .home
            self.projects = Self.defaultProjects()
            self.detectedMotorsByProject = [:]
            self.detectedADIEndpointsByProject = [:]
            self.detectedMotorStatusByProject = [:]

            self.repoPath = ""
            self.repoPath = self.resolveInitialRepoPath()
            if !self.repoPath.isEmpty {
                self.normalizeProjectPathsForCurrentRepo()
                self.virtualBrain.setDefaultVirtualSDPath(for: self.repoPath)
                self.loadReadme()
                self.loadManual()
            } else {
                self.readmeContent = "Open or create a workspace to load README.md."
                self.manualContent = "Open or create a workspace to load MANUAL.md."
            }

            UserDefaults.standard.removeObject(forKey: self.repoSettingsPasswordDefaultsKey)
            self.repoSettingsUnlocked = true
            self.repoSettingsPasswordConfigured = false
            self.repoSettingsPasswordInput = ""
            self.repoSettingsNewPassword = ""
            self.repoSettingsNewPasswordConfirm = ""
            self.repoSettingsAuthError = ""
            self.clearPersistedRepoPath()
            UserDefaults.standard.set(false, forKey: self.setupSeenDefaultsKey)
            self.pendingWorkspaceBlueprintDraft = nil
            self.cachedCurrentWorkspaceBlueprint = nil
            self.cachedCurrentWorkspaceBlueprintSignature = ""
            self.cachedCurrentWorkspacePersonalization = nil
            self.cachedCurrentWorkspacePersonalizationSignature = ""
            self.workspaceDirtyReasons.removeAll()
            self.workspaceHasUnsavedChanges = false
            self.workspaceSaveStatus = "All changes saved."
            self.workspacePerformanceStatus = "Responsive"
            self.workspaceAnalysisStatus = "Idle"
            self.workspaceVisibleSections = AppSection.flowOrder
            self.workspaceBlueprintSnapshot = nil
            self.workspacePersonilizationSnapshot = Self.emptyWorkspacePersonilization()
            self.deferLiveWorkspaceDerivation = false
        }
        appendLog("Reset Goodebot settings to defaults.")
    }

    public func loadControllerMappingFromRepo() {
        if controllerMappingProgram == .autonPlanner {
            loadPlannerControllerMapping(from: plannerControllerMappingRepoPath(), sourceName: "repo")
            return
        }
        let primaryPath = controllerMappingRepoPath()
        if isMultiBrainWorkspace(), !FileManager.default.fileExists(atPath: primaryPath) {
            let legacyRelative = portMapProjectRelativePath.isEmpty ? projects.first?.relativePath : portMapProjectRelativePath
            if let legacyRelative {
                let legacyPath = URL(fileURLWithPath: repoPath)
                    .appendingPathComponent(legacyRelative)
                    .appendingPathComponent(controllerMappingFileName)
                    .path
                if FileManager.default.fileExists(atPath: legacyPath) {
                    loadControllerMapping(from: legacyPath, sourceName: "repo (legacy)")
                    return
                }
            }
        }
        loadControllerMapping(from: primaryPath, sourceName: "repo")
    }

    public func saveControllerMappingToRepo() {
        if controllerMappingProgram == .autonPlanner {
            savePlannerControllerMapping(to: plannerControllerMappingRepoPath(), sourceName: "repo")
            return
        }
        saveControllerMapping(to: controllerMappingRepoPath(), sourceName: "repo")
    }

    public func loadControllerMappingFromSD() {
        if controllerMappingProgram == .autonPlanner {
            loadPlannerControllerMapping(from: plannerControllerMappingSDPath(), sourceName: "SD")
            return
        }
        loadControllerMapping(from: controllerMappingSDPath(), sourceName: "SD")
    }

    public func saveControllerMappingToSD() {
        if controllerMappingProgram == .autonPlanner {
            savePlannerControllerMapping(to: plannerControllerMappingSDPath(), sourceName: "SD")
            return
        }
        saveControllerMapping(to: controllerMappingSDPath(), sourceName: "SD")
    }

    public func controllerMappingConflicts() -> [(ControllerButton, [ControllerAction])] {
        guard controllerMappingProgram != .autonPlanner else {
            return []
        }
        var grouped: [ControllerButton: [ControllerAction]] = [:]
        for action in availableControllerActions() {
            let button = controllerMapping[action] ?? action.defaultButton
            grouped[button, default: []].append(action)
        }
        return grouped
            .filter { $0.value.count > 1 }
            .sorted { $0.key.rawValue < $1.key.rawValue }
    }

    public func setControllerButton(_ button: ControllerButton, for action: ControllerAction) {
        var next = controllerMapping
        next[action] = button
        controllerMapping = next
    }

    public func plannerControllerMappingConflicts() -> [(ControllerButton, [PlannerControllerAction])] {
        var grouped: [ControllerButton: [PlannerControllerAction]] = [:]
        for action in availablePlannerControllerActions() {
            let button = plannerControllerMapping[action] ?? action.defaultButton
            grouped[button, default: []].append(action)
        }
        return grouped
            .filter { $0.value.count > 1 }
            .sorted { $0.key.rawValue < $1.key.rawValue }
    }

    public func setPlannerControllerButton(_ button: ControllerButton, for action: PlannerControllerAction) {
        var next = plannerControllerMapping
        next[action] = button
        plannerControllerMapping = next
    }

    public func supportsControllerMappingEditor(_ program: ControllerMappingProgram) -> Bool {
        guard availableControllerMappingPrograms().contains(program) else {
            return false
        }
        switch program {
        case .goodebotSequence, .autonPlanner:
            return true
        case .basicBonkers, .imageSelector, .portHealth:
            return false
        }
    }
}
