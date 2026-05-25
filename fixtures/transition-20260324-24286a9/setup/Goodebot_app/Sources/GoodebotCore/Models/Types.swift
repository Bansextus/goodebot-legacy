import Foundation

public enum GoodebotDefaults {
    public static let ejectDurationMs: Int = 500
}
 
public enum AppSection: String, CaseIterable, Identifiable {
    case home = "Home"
    case repository = "Workspace"
    case portMap = "Hardware"
    case controllerMapping = "Controls"
    case blueprintCoder = "Blueprint"
    case digitalTwin = "Simulate"
    case buildUpload = "Deploy"
    case diagnostics = "Diagnostics"
    case settings = "Settings"
    case autonField = "Auton Slots"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .home:
            return "house.fill"
        case .repository:
            return "folder.badge.gearshape"
        case .portMap:
            return "cpu.fill"
        case .controllerMapping:
            return "gamecontroller.fill"
        case .blueprintCoder:
            return "square.stack.3d.up.fill"
        case .digitalTwin:
            return "display.2"
        case .buildUpload:
            return "arrow.up.circle.fill"
        case .diagnostics:
            return "stethoscope"
        case .settings:
            return "gearshape.fill"
        case .autonField:
            return "map.fill"
        }
    }

    public var flowTitle: String {
        switch self {
        case .home:
            return "1. Home"
        case .repository:
            return "2. Repository"
        case .portMap:
            return "3. Port Map"
        case .controllerMapping:
            return "4. Controls"
        case .blueprintCoder:
            return "5. Blueprint"
        case .digitalTwin:
            return "6. Simulate"
        case .buildUpload:
            return "7. Deploy"
        case .diagnostics:
            return "8. Diagnostics"
        case .settings:
            return "9. Settings"
        case .autonField:
            return "10. Auton Slots"
        }
    }

    public var shortTitle: String {
        switch self {
        case .home:
            return "Home"
        case .repository:
            return "Workspace"
        case .portMap:
            return "Hardware"
        case .controllerMapping:
            return "Controls"
        case .blueprintCoder:
            return "Blueprint"
        case .digitalTwin:
            return "Simulate"
        case .buildUpload:
            return "Deploy"
        case .diagnostics:
            return "Diagnostics"
        case .settings:
            return "Settings"
        case .autonField:
            return "Auton Slots"
        }
    }

    public var stepNumber: Int {
        switch self {
        case .home:
            return 1
        case .repository:
            return 2
        case .portMap:
            return 3
        case .controllerMapping:
            return 4
        case .blueprintCoder:
            return 5
        case .digitalTwin:
            return 6
        case .buildUpload:
            return 7
        case .diagnostics:
            return 8
        case .settings:
            return 9
        case .autonField:
            return 10
        }
    }

    public var detail: String {
        switch self {
        case .home:
            return "Project status and summary."
        case .repository:
            return "Create, import, and manage the workspace."
        case .portMap:
            return "Assign ports, brains, and device roles."
        case .controllerMapping:
            return "Tune drive profiles and button bindings."
        case .blueprintCoder:
            return "Edit the workspace as visual blueprint blocks and screen layouts."
        case .digitalTwin:
            return "Simulate hardware and inspect behavior."
        case .buildUpload:
            return "Build, archive, upload, and inspect deploy output."
        case .diagnostics:
            return "Advanced checks, raw logs, and recovery tools."
        case .settings:
            return "Theme, preferences, tooling."
        case .autonField:
            return "Preview and manage the four PROS-aligned auton slots on the full field."
        }
    }

    public static var flowOrder: [AppSection] {
        [
            .home,
            .repository,
            .portMap,
            .controllerMapping,
            .blueprintCoder,
            .digitalTwin,
            .buildUpload,
            .diagnostics,
            .settings,
            .autonField
        ]
    }
}

public struct ProsProject: Identifiable {
    public var id: String { relativePath }
    public var name: String
    public var relativePath: String
    public var slot: Int
}

public enum ProsDetectedMotorRole: String {
    case driveLeft = "Drive Left"
    case driveRight = "Drive Right"
    case drive = "Drive"
    case intake = "Intake"
    case outake = "Outtake"
    case other = "Other"
}

public struct ProsDetectedMotor: Identifiable {
    public var id: String {
        "\(sourcePath):\(line):\(name):\(portValue.signed())"
    }

    public var name: String
    public var portValue: PortValue
    public var role: ProsDetectedMotorRole
    public var sourcePath: String
    public var line: Int
}

public enum GoodebotWorkspaceMode: String {
    case none
    case importedEZTemplate
    case createdInWizard
}

public enum GoodebotDeviceType: String, CaseIterable, Identifiable {
    case none = "None"
    case motor = "Motor"
    case sensor = "Sensor"
    case pneumatic = "Pneumatic"

    public var id: String { rawValue }

    public static var smartPortCases: [GoodebotDeviceType] {
        [.none, .motor, .sensor]
    }
}

public enum GoodebotPneumaticPort: String, CaseIterable, Identifiable {
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"
    case e = "E"
    case f = "F"
    case g = "G"
    case h = "H"

    public var id: String { rawValue }

    public static func normalized(_ ports: [GoodebotPneumaticPort]) -> [GoodebotPneumaticPort] {
        var seen = Set<GoodebotPneumaticPort>()
        return ports.filter { seen.insert($0).inserted }.prefix(allCases.count).map { $0 }
    }

    public static func from(string: String) -> GoodebotPneumaticPort? {
        GoodebotPneumaticPort(rawValue: string.trimmingCharacters(in: .whitespacesAndNewlines).uppercased())
    }
}

public enum GoodebotMotorGroup: String, CaseIterable, Identifiable {
    case drive = "Drive"
    case intake = "Intake"
    case outake = "Outake"
    case eject = "Eject"
    case other = "Other"

    public var id: String { rawValue }
}

public struct GoodebotPortConfig: Identifiable, Hashable {
    public var port: Int
    public var deviceType: GoodebotDeviceType
    public var reversed: Bool
    public var power: Int
    public var group: GoodebotMotorGroup

    public var id: Int { port }

    public static func defaults(port: Int) -> GoodebotPortConfig {
        let defaultGroup: GoodebotMotorGroup = (port <= 10) ? .drive : .other
        return GoodebotPortConfig(
            port: port,
            deviceType: .none,
            reversed: false,
            power: 100,
            group: defaultGroup
        )
    }
}

public struct GoodebotModuleSelection {
    public var includeAutonPlanner: Bool = false
    public var includeImageSelector: Bool = false
    public var includePortDiagnostics: Bool = false

    public init(
        includeAutonPlanner: Bool = false,
        includeImageSelector: Bool = false,
        includePortDiagnostics: Bool = false
    ) {
        self.includeAutonPlanner = includeAutonPlanner
        self.includeImageSelector = includeImageSelector
        self.includePortDiagnostics = includePortDiagnostics
    }
}

public enum GoodebotScreenButtonActionKind: String, CaseIterable, Identifiable {
    case runBlueprintAction = "Run Action"
    case runAutonSlot = "Run Auton Slot"
    case selectAutonSlot = "Select Auton Slot"
    case saveSelectedSlot = "Save Selected Slot"
    case clearSelectedSlot = "Clear Selected Slot"
    case showImage = "Show Image"
    case setSplashImage = "Set Splash Image"
    case setAutonImage = "Set Auton Image"
    case setDriverImage = "Set Driver Image"
    case openPage = "Open Page"
    case toggleCompetition = "Toggle Competition"
    case toggleRecording = "Toggle Recording"
    case customFunction = "Custom Function"

    public var id: String { rawValue }
}

public enum GoodebotScreenCodeBlockKind: String, CaseIterable, Identifiable {
    case runBlueprintAction = "Run Action"
    case runAutonSlot = "Run Auton Slot"
    case runSelectedAutonSlot = "Run Selected Slot"
    case selectAutonSlot = "Select Auton Slot"
    case saveSelectedSlot = "Save Selected Slot"
    case clearSelectedSlot = "Clear Selected Slot"
    case showImage = "Show Image"
    case setSplashImage = "Set Splash Image"
    case setAutonImage = "Set Auton Image"
    case setDriverImage = "Set Driver Image"
    case openPage = "Open Page"
    case setStatusLine = "Set Status Line"
    case setLcdLine = "Set LCD Line"
    case waitMilliseconds = "Wait"
    case toggleCompetition = "Toggle Competition"
    case toggleRecording = "Toggle Recording"
    case startRecording = "Start Recording"
    case stopRecording = "Stop Recording"
    case customFunction = "Custom Function"
    case rawCpp = "Custom C++"

    public var id: String { rawValue }
}

public enum GoodebotScreenPage: String, CaseIterable, Identifiable {
    case home = "Home"
    case autonSelector = "Auton Selector"
    case autonPlanner = "Auton Planner"
    case imageSelector = "Image Selector"
    case portDiagnostics = "Port Diagnostics"

    public var id: String { rawValue }
}

public enum GoodebotSetupMode: String, CaseIterable, Identifiable {
    case standard = "Standard"
    case multiBrain = "Multi-Brain"

    public var id: String { rawValue }
}

public enum GoodebotRuntime: String, CaseIterable, Identifiable {
    case goodebot = "Goodebot"
    case ezTemplate = "EZ-Template"

    public var id: String { rawValue }
}

public enum GoodebotBuildFlavor: String, CaseIterable, Identifiable {
    case developer = "Developer"
    case release = "Release"

    public var id: String { rawValue }

    public var filePrefix: String {
        switch self {
        case .developer:
            return "developer"
        case .release:
            return "release"
        }
    }

    public var displayDescription: String {
        switch self {
        case .developer:
            return "Fast iteration build for testing and tuning."
        case .release:
            return "Promoted build for archiving, sharing, and deployment history."
        }
    }
}

public struct GoodebotBuildArchiveEntry: Identifiable {
    public let id: String
    public let fileName: String
    public let path: String
    public let modifiedText: String

    public init(id: String, fileName: String, path: String, modifiedText: String) {
        self.id = id
        self.fileName = fileName
        self.path = path
        self.modifiedText = modifiedText
    }
}

public struct GoodebotOperatorButtonBlueprint: Identifiable {
    public var id: UUID
    public var title: String
    public var actionKind: GoodebotScreenButtonActionKind
    public var action: GoodebotBlueprintAutonAction
    public var value: Double
    public var argument: String
    public var positionX: Double
    public var positionY: Double
    public var width: Double
    public var height: Double
    public var tintHex: String
    public var blocks: [GoodebotScreenCodeBlock]

    public init(
        id: UUID = UUID(),
        title: String,
        actionKind: GoodebotScreenButtonActionKind = .runBlueprintAction,
        action: GoodebotBlueprintAutonAction,
        value: Double,
        argument: String = "",
        positionX: Double = 0.20,
        positionY: Double = 0.20,
        width: Double = 0.26,
        height: Double = 0.16,
        tintHex: String = "",
        blocks: [GoodebotScreenCodeBlock] = []
    ) {
        self.id = id
        self.title = title
        self.actionKind = actionKind
        self.action = action
        self.value = value
        self.argument = argument
        self.positionX = positionX
        self.positionY = positionY
        self.width = width
        self.height = height
        self.tintHex = tintHex
        self.blocks = blocks
    }
}

public struct GoodebotScreenCodeBlock: Identifiable {
    public var id: UUID
    public var kind: GoodebotScreenCodeBlockKind
    public var action: GoodebotBlueprintAutonAction
    public var value: Double
    public var argument: String

    public init(
        id: UUID = UUID(),
        kind: GoodebotScreenCodeBlockKind,
        action: GoodebotBlueprintAutonAction = .wait,
        value: Double = 0,
        argument: String = ""
    ) {
        self.id = id
        self.kind = kind
        self.action = action
        self.value = value
        self.argument = argument
    }
}

public struct GoodebotWorkspaceBlueprint {
    public var workspaceName: String
    public var ports: [GoodebotPortConfig]
    public var pneumaticBanks: [GoodebotPneumaticPort]
    public var modules: GoodebotModuleSelection
    public var setupMode: GoodebotSetupMode
    public var multiBrainCount: Int
    public var runtime: GoodebotRuntime
    public var imuPort: Int
    public var driveMode: DriveControlMode
    public var driveInverted: Bool
    public var driveLeftPorts: [Int]
    public var driveRightPorts: [Int]
    public var controllerMapping: [ControllerAction: ControllerButton]
    public var autonSequence: [GoodebotBlueprintAutonStep]
    public var operatorButtons: [GoodebotOperatorButtonBlueprint]

    public init(
        workspaceName: String,
        ports: [GoodebotPortConfig],
        pneumaticBanks: [GoodebotPneumaticPort] = [],
        modules: GoodebotModuleSelection,
        setupMode: GoodebotSetupMode,
        multiBrainCount: Int,
        runtime: GoodebotRuntime,
        imuPort: Int,
        driveMode: DriveControlMode,
        driveInverted: Bool,
        driveLeftPorts: [Int] = [],
        driveRightPorts: [Int] = [],
        controllerMapping: [ControllerAction: ControllerButton],
        autonSequence: [GoodebotBlueprintAutonStep],
        operatorButtons: [GoodebotOperatorButtonBlueprint] = []
    ) {
        self.workspaceName = workspaceName
        self.ports = ports
        self.pneumaticBanks = GoodebotPneumaticPort.normalized(pneumaticBanks)
        self.modules = modules
        self.setupMode = setupMode
        self.multiBrainCount = multiBrainCount
        self.runtime = runtime
        self.imuPort = imuPort
        self.driveMode = driveMode
        self.driveInverted = driveInverted
        self.driveLeftPorts = driveLeftPorts
        self.driveRightPorts = driveRightPorts
        self.controllerMapping = controllerMapping
        self.autonSequence = autonSequence
        self.operatorButtons = operatorButtons
    }
}

public struct GoodebotBlueprintAutonStep: Identifiable {
    public let id: UUID
    public var action: GoodebotBlueprintAutonAction
    public var driveDistanceInches: Double
    public var motorSpeed: Int
    public var turnDegrees: Double
    public var mechanismDurationMs: Int
    public var waitDurationMs: Int

    public init(
        id: UUID = UUID(),
        action: GoodebotBlueprintAutonAction,
        driveDistanceInches: Double = 24,
        motorSpeed: Int = 90,
        turnDegrees: Double = 90,
        mechanismDurationMs: Int = 320,
        waitDurationMs: Int = 350
    ) {
        self.id = id
        self.action = action
        self.driveDistanceInches = driveDistanceInches
        self.motorSpeed = motorSpeed
        self.turnDegrees = turnDegrees
        self.mechanismDurationMs = mechanismDurationMs
        self.waitDurationMs = waitDurationMs
    }
}

public struct PortValue {
    public var value: Int
    public var reversed: Bool

    public func signed() -> Int {
        reversed ? -abs(value) : abs(value)
    }
}

public struct PortMap {
    public var leftOuter1 = PortValue(value: 6, reversed: true)
    public var leftOuter2 = PortValue(value: 1, reversed: true)
    public var leftMiddle = PortValue(value: 2, reversed: true)
    public var rightOuter1 = PortValue(value: 9, reversed: false)
    public var rightOuter2 = PortValue(value: 8, reversed: false)
    public var rightMiddle = PortValue(value: 5, reversed: false)
    public var intakeLeft = PortValue(value: 13, reversed: false)
    public var intakeRight = PortValue(value: 12, reversed: false)
    public var eject = PortValue(value: 0, reversed: false)
    public var pneumatic = PortValue(value: 0, reversed: false)
    public var pneumaticBanks: [GoodebotPneumaticPort] = []
    public var imu = 11

    public init() {}

    public var effectiveEject: PortValue {
        eject.value == 0 ? intakeRight : eject
    }

    public var resolvedPneumaticBanks: [GoodebotPneumaticPort] {
        let normalizedBanks = GoodebotPneumaticPort.normalized(pneumaticBanks)
        if !normalizedBanks.isEmpty {
            return normalizedBanks
        }
        if pneumatic.value > 0 {
            return [.a]
        }
        return []
    }
}

public enum ControllerButton: String, CaseIterable, Identifiable {
    case l1 = "L1"
    case l2 = "L2"
    case r1 = "R1"
    case r2 = "R2"
    case a = "A"
    case b = "B"
    case x = "X"
    case y = "Y"
    case up = "UP"
    case down = "DOWN"
    case left = "LEFT"
    case right = "RIGHT"

    public var id: String { rawValue }
}

public enum DriveControlMode: String, CaseIterable, Identifiable {
    case tank = "TANK"
    case arcade2 = "ARCADE_2_STICK"
    case dpad = "DPAD"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .tank:
            return "Tank Drive"
        case .arcade2:
            return "2 Stick Arcade"
        case .dpad:
            return "D-Pad"
        }
    }
}

public enum ControllerAction: String, CaseIterable, Identifiable {
    case intakeIn = "INTAKE_IN"
    case intakeOut = "INTAKE_OUT"
    case outakeOut = "OUTAKE_OUT"
    case outakeIn = "OUTAKE_IN"
    case ejecting = "EJECTING"
    case sixWheelOn = "SIX_WHEEL_ON"
    case sixWheelOff = "SIX_WHEEL_OFF"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .intakeIn:
            return "Intake In"
        case .intakeOut:
            return "Intake Out"
        case .outakeOut:
            return "Outtake Out"
        case .outakeIn:
            return "Outtake In"
        case .ejecting:
            return "Ejecting (Timed)"
        case .sixWheelOn:
            return "6 Wheel Drive On"
        case .sixWheelOff:
            return "6 Wheel Drive Off"
        }
    }

    public var defaultButton: ControllerButton {
        switch self {
        case .intakeIn:
            return .l1
        case .intakeOut:
            return .l2
        case .outakeOut:
            return .r1
        case .outakeIn:
            return .r2
        case .ejecting:
            return .b
        case .sixWheelOn:
            return .y
        case .sixWheelOff:
            return .x
        }
    }
}

public enum ControllerMappingProgram: String, CaseIterable, Identifiable {
    case goodebotSequence = "Goodebot Sequence"
    case autonPlanner = "Auton Planner"
    case basicBonkers = "Basic Bonkers"
    case imageSelector = "Image Selector"
    case portHealth = "Port Health"

    public var id: String { rawValue }
}

public enum GoodebotBlueprintAutonAction: String, CaseIterable, Identifiable {
    case driveForward = "DRIVE_FORWARD"
    case driveBackward = "DRIVE_BACKWARD"
    case turnLeft = "TURN_LEFT"
    case turnRight = "TURN_RIGHT"
    case intakeIn = "INTAKE_IN"
    case intakeOut = "INTAKE_OUT"
    case outakeOut = "OUTAKE_OUT"
    case outakeIn = "OUTAKE_IN"
    case ejecting = "EJECTING"
    case pneumaticOn = "PNEUMATIC_ON"
    case pneumaticOff = "PNEUMATIC_OFF"
    case wait = "WAIT"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .driveForward:
            return "Drive Forward"
        case .driveBackward:
            return "Drive Backward"
        case .turnLeft:
            return "Turn Left"
        case .turnRight:
            return "Turn Right"
        case .intakeIn:
            return "Intake In"
        case .intakeOut:
            return "Intake Out"
        case .outakeOut:
            return "Outtake Out"
        case .outakeIn:
            return "Outtake In"
        case .ejecting:
            return "Ejecting (Timed)"
        case .pneumaticOn:
            return "Pneumatic On"
        case .pneumaticOff:
            return "Pneumatic Off"
        case .wait:
            return "Wait"
        }
    }
}

public enum PlannerControllerAction: String, CaseIterable, Identifiable {
    case intakeIn = "INTAKE_IN"
    case intakeOut = "INTAKE_OUT"
    case outakeOut = "OUTAKE_OUT"
    case outakeIn = "OUTAKE_IN"
    case recordStart = "RECORD_START"
    case recordSave = "RECORD_SAVE"
    case saveSlot = "SAVE_SLOT"
    case compToggle = "COMP_TOGGLE"
    case clearSlot = "CLEAR_SLOT"
    case playSlot = "PLAY_SLOT"
    case nextSlot = "NEXT_SLOT"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .intakeIn:
            return "Intake In"
        case .intakeOut:
            return "Intake Out"
        case .outakeOut:
            return "Outtake Out"
        case .outakeIn:
            return "Outtake In"
        case .recordStart:
            return "Record (Toggle)"
        case .recordSave:
            return "Save Recording"
        case .saveSlot:
            return "Save Selected Slot"
        case .compToggle:
            return "Toggle Competition Mode"
        case .clearSlot:
            return "Clear Selected Slot"
        case .playSlot:
            return "Play Selected Slot"
        case .nextSlot:
            return "Next Save Slot"
        }
    }

    public var defaultButton: ControllerButton {
        switch self {
        case .intakeIn:
            return .l1
        case .intakeOut:
            return .l2
        case .outakeOut:
            return .r1
        case .outakeIn:
            return .r2
        case .recordStart:
            return .a
        case .recordSave:
            return .b
        case .saveSlot:
            return .up
        case .compToggle:
            return .down
        case .clearSlot:
            return .right
        case .playSlot:
            return .x
        case .nextSlot:
            return .y
        }
    }
}
