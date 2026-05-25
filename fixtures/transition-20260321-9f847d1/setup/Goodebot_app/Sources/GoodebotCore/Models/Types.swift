import Foundation

public enum GoodebotDefaults {
    public static let ejectDurationMs: Int = 500
}
 
public enum AppSection: String, CaseIterable, Identifiable {
    case home = "Home"
    case buildUpload = "Build & Upload"
    case digitalTwin = "Digital Twin"
    case sdCard = "SD Card"
    case portMap = "Port Map"
    case diagnostics = "Diagnostics"
    case controllerMapping = "Controller Mapping"
    case blueprintCoder = "Project Blueprint"
    case repository = "Repository Settings"
    case settings = "Settings"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .home:
            return "house.fill"
        case .buildUpload:
            return "hammer.fill"
        case .digitalTwin:
            return "display.2"
        case .sdCard:
            return "sdcard.fill"
        case .portMap:
            return "slider.horizontal.3"
        case .diagnostics:
            return "stethoscope"
        case .controllerMapping:
            return "gamecontroller.fill"
        case .blueprintCoder:
            return "curlybraces.square.fill"
        case .repository:
            return "lock.shield.fill"
        case .settings:
            return "gearshape.fill"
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
            return "4. Controller"
        case .blueprintCoder:
            return "5. Blueprint"
        case .digitalTwin:
            return "6. Digital Twin"
        case .sdCard:
            return "7. SD Card"
        case .buildUpload:
            return "8. Build & Upload"
        case .diagnostics:
            return "9. Diagnostics"
        case .settings:
            return "10. Settings"
        }
    }

    public var shortTitle: String {
        switch self {
        case .home:
            return "Home"
        case .repository:
            return "Repository"
        case .portMap:
            return "Port Map"
        case .controllerMapping:
            return "Controller"
        case .blueprintCoder:
            return "Blueprint"
        case .digitalTwin:
            return "Digital Twin"
        case .sdCard:
            return "SD Card"
        case .buildUpload:
            return "Build & Upload"
        case .diagnostics:
            return "Diagnostics"
        case .settings:
            return "Settings"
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
        case .sdCard:
            return 7
        case .buildUpload:
            return 8
        case .diagnostics:
            return 9
        case .settings:
            return 10
        }
    }

    public var detail: String {
        switch self {
        case .home:
            return "Project status and summary."
        case .repository:
            return "Pick or import the PROS workspace."
        case .portMap:
            return "Assign ports and motor roles."
        case .controllerMapping:
            return "Bind controls to buttons."
        case .blueprintCoder:
            return "Edit the full workspace as Scratch-style blocks."
        case .digitalTwin:
            return "Simulate and inspect motors."
        case .sdCard:
            return "Sync SD card assets."
        case .buildUpload:
            return "Build, upload, and run."
        case .diagnostics:
            return "Health checks and logs."
        case .settings:
            return "Theme, preferences, tooling."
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
            .sdCard,
            .buildUpload,
            .diagnostics,
            .settings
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
    public var includeAutonPlanner: Bool = true
    public var includeImageSelector: Bool = true
    public var includePortDiagnostics: Bool = true

    public init(
        includeAutonPlanner: Bool = true,
        includeImageSelector: Bool = true,
        includePortDiagnostics: Bool = true
    ) {
        self.includeAutonPlanner = includeAutonPlanner
        self.includeImageSelector = includeImageSelector
        self.includePortDiagnostics = includePortDiagnostics
    }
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

public struct GoodebotWorkspaceBlueprint {
    public var workspaceName: String
    public var ports: [GoodebotPortConfig]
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

    public init(
        workspaceName: String,
        ports: [GoodebotPortConfig],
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
        autonSequence: [GoodebotBlueprintAutonStep]
    ) {
        self.workspaceName = workspaceName
        self.ports = ports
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
    public var imu = 11

    public init() {}

    public var effectiveEject: PortValue {
        eject.value == 0 ? intakeRight : eject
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
