import Foundation

public enum GoodebotDefaults {
    public static let ejectDurationMs: Int = 500
}
 
public enum AppSection: String, CaseIterable, Identifiable, Codable {
    case home = "Home"
    case personalization = "Personalization"
    case repository = "Workspace"
    case portMap = "Hardware"
    case controllerMapping = "Controls"
    case goodecode = "Goodecode Studio"
    case digitalTwin = "Simulate"
    case buildUpload = "Deploy"
    case settings = "Settings"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .home:
            return "house.fill"
        case .personalization:
            return "slider.horizontal.3"
        case .repository:
            return "folder.badge.gearshape"
        case .portMap:
            return "cpu.fill"
        case .controllerMapping:
            return "gamecontroller.fill"
        case .goodecode:
            return "terminal.fill"
        case .digitalTwin:
            return "location.viewfinder"
        case .buildUpload:
            return "arrow.up.circle.fill"
        case .settings:
            return "gearshape.fill"
        }
    }

    public var flowTitle: String {
        "\(stepNumber). \(shortTitle)"
    }

    public var shortTitle: String {
        switch self {
        case .home:
            return "Home"
        case .personalization:
            return "Personalization"
        case .repository:
            return "Workspace"
        case .portMap:
            return "Hardware"
        case .controllerMapping:
            return "Controls"
        case .goodecode:
            return "Goodecode"
        case .digitalTwin:
            return "Field"
        case .buildUpload:
            return "Deploy"
        case .settings:
            return "Settings"
        }
    }

    public var stepNumber: Int {
        (AppSection.flowOrder.firstIndex(of: self) ?? 0) + 1
    }

    public var detail: String {
        switch self {
        case .home:
            return "Project status and summary."
        case .personalization:
            return "Review exactly what Goodebot inferred, stored, and syncs to SD."
        case .repository:
            return "Create, import, and manage the workspace."
        case .portMap:
            return "Assign ports, brains, and device roles."
        case .controllerMapping:
            return "Tune drive profiles and button bindings."
        case .goodecode:
            return "Author Python-first Goodecode files natively in Goodebot, with built-in guidance and brain-ready export managed from the same workspace."
        case .digitalTwin:
            return "Preview auton paths or test driver controls on a low-lag field."
        case .buildUpload:
            return "Build, archive, upload, and inspect deploy output."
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
            .goodecode,
            .personalization,
            .digitalTwin,
            .buildUpload,
            .settings
        ]
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let storedValue = try container.decode(String.self)
        let normalized = storedValue.trimmingCharacters(in: .whitespacesAndNewlines)

        if normalized.caseInsensitiveCompare("Diagnostics") == .orderedSame
            || normalized.caseInsensitiveCompare("Auton Slots") == .orderedSame {
            self = .digitalTwin
            return
        }

        if let resolved = AppSection(rawValue: normalized) {
            self = resolved
            return
        }

        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Invalid AppSection value: \(storedValue)"
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct ProsProject: Identifiable, Codable, Hashable {
    public var id: String { relativePath }
    public var name: String
    public var relativePath: String
    public var slot: Int

    public init(name: String, relativePath: String, slot: Int) {
        self.name = name
        self.relativePath = relativePath
        self.slot = slot
    }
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

    public init(
        name: String,
        portValue: PortValue,
        role: ProsDetectedMotorRole,
        sourcePath: String,
        line: Int
    ) {
        self.name = name
        self.portValue = portValue
        self.role = role
        self.sourcePath = sourcePath
        self.line = line
    }
}

public struct ProsDetectedPneumatic: Identifiable {
    public var id: String {
        "\(sourcePath):\(line):\(name):\(bank.rawValue)"
    }

    public var name: String
    public var bank: GoodebotPneumaticPort
    public var sourcePath: String
    public var line: Int

    public init(
        name: String,
        bank: GoodebotPneumaticPort,
        sourcePath: String,
        line: Int
    ) {
        self.name = name
        self.bank = bank
        self.sourcePath = sourcePath
        self.line = line
    }
}

public enum GoodebotWorkspaceMode: String, Codable {
    case none
    case importedEZTemplate
    case importedGoodecode
    case createdInWizard

    public var displayName: String {
        switch self {
        case .none:
            return "No Workspace"
        case .importedEZTemplate:
            return "Imported Goodecode"
        case .importedGoodecode:
            return "Imported Goodecode"
        case .createdInWizard:
            return "Created in Goodecode"
        }
    }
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

public enum GoodebotPneumaticPort: String, CaseIterable, Identifiable, Codable {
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

public enum GoodebotADIPort: String, CaseIterable, Identifiable, Hashable, Codable {
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"
    case e = "E"
    case f = "F"
    case g = "G"
    case h = "H"

    public var id: String { rawValue }

    public static func from(string: String) -> GoodebotADIPort? {
        GoodebotADIPort(rawValue: string.trimmingCharacters(in: .whitespacesAndNewlines).uppercased())
    }
}

public struct GoodebotADILink: Identifiable, Hashable, Codable {
    public var sourcePort: GoodebotADIPort
    public var targetProjectRelativePath: String
    public var targetPort: GoodebotADIPort

    public var id: String {
        "\(sourcePort.rawValue)->\(targetProjectRelativePath)->\(targetPort.rawValue)"
    }

    public init(sourcePort: GoodebotADIPort, targetProjectRelativePath: String, targetPort: GoodebotADIPort) {
        self.sourcePort = sourcePort
        self.targetProjectRelativePath = targetProjectRelativePath
        self.targetPort = targetPort
    }

    public static func normalized(_ links: [GoodebotADILink]) -> [GoodebotADILink] {
        var seen = Set<String>()
        return links
            .filter { !$0.targetProjectRelativePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .filter { seen.insert($0.id).inserted }
            .sorted { lhs, rhs in
                if lhs.sourcePort.rawValue != rhs.sourcePort.rawValue {
                    return lhs.sourcePort.rawValue < rhs.sourcePort.rawValue
                }
                if lhs.targetProjectRelativePath != rhs.targetProjectRelativePath {
                    return lhs.targetProjectRelativePath.localizedCaseInsensitiveCompare(rhs.targetProjectRelativePath) == .orderedAscending
                }
                return lhs.targetPort.rawValue < rhs.targetPort.rawValue
            }
    }
}

public enum GoodebotMotorGroup: String, CaseIterable, Identifiable {
    case drive = "Drive"
    case intake = "Intake"
    case outake = "Outake"
    case shared = "Shared Motor"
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
    public var sharedIntakeReversed: Bool
    public var sharedOutakeReversed: Bool

    public var id: Int { port }

    public var effectiveSharedIntakeReversed: Bool {
        group == .shared ? sharedIntakeReversed : reversed
    }

    public var effectiveSharedOutakeReversed: Bool {
        group == .shared ? sharedOutakeReversed : reversed
    }

    public static func defaults(port: Int) -> GoodebotPortConfig {
        let defaultGroup: GoodebotMotorGroup = (port <= 10) ? .drive : .other
        return GoodebotPortConfig(
            port: port,
            deviceType: .none,
            reversed: false,
            power: 100,
            group: defaultGroup,
            sharedIntakeReversed: false,
            sharedOutakeReversed: false
        )
    }
}

public struct GoodebotMotorPowerBudget: Identifiable {
    public var group: GoodebotMotorGroup
    public var ports: [Int]
    public var wattsPerMotor: Double
    public var limitWatts: Double?

    public var id: String { group.rawValue }

    public var motorCount: Int {
        ports.count
    }

    public var usedWatts: Double {
        Double(motorCount) * wattsPerMotor
    }

    public var isOverLimit: Bool {
        guard let limitWatts else { return false }
        return usedWatts > limitWatts + 0.001
    }

    public var statusText: String {
        if let limitWatts {
            return "\(Self.formatWatts(usedWatts)) / \(Self.formatWatts(limitWatts))"
        }
        return Self.formatWatts(usedWatts)
    }

    public var portSummary: String {
        ports.isEmpty ? "No motors" : ports.map { "P\($0)" }.joined(separator: ", ")
    }

    public init(
        group: GoodebotMotorGroup,
        ports: [Int],
        wattsPerMotor: Double = 11.0,
        limitWatts: Double? = nil
    ) {
        self.group = group
        self.ports = Array(Set(ports)).sorted()
        self.wattsPerMotor = wattsPerMotor
        self.limitWatts = limitWatts
    }

    public static func formatWatts(_ watts: Double) -> String {
        if watts.rounded() == watts {
            return "\(Int(watts)) W"
        }
        return String(format: "%.1f W", watts)
    }
}

public enum GoodebotSharedMotorBindingSlot: String, Codable, CaseIterable, Identifiable {
    case intake = "Intake"
    case outake = "Outtake"
    case eject = "Eject"
    case driveLeft = "Drive Left"
    case driveRight = "Drive Right"
    case custom = "Custom Group"

    public var id: String { rawValue }
}

public struct GoodebotSharedMotorBinding: Identifiable, Codable, Hashable {
    public var sharedPort: Int
    public var targetGroupID: String
    public var targetGroupTitle: String
    public var targetSlot: GoodebotSharedMotorBindingSlot
    public var reversed: Bool

    public var id: String {
        "\(sharedPort)|\(targetGroupID)"
    }

    public init(
        sharedPort: Int,
        targetGroupID: String,
        targetGroupTitle: String,
        targetSlot: GoodebotSharedMotorBindingSlot = .custom,
        reversed: Bool = false
    ) {
        self.sharedPort = sharedPort
        self.targetGroupID = targetGroupID
        self.targetGroupTitle = targetGroupTitle
        self.targetSlot = targetSlot
        self.reversed = reversed
    }

    public func sanitized() -> GoodebotSharedMotorBinding? {
        guard (1...21).contains(sharedPort) else {
            return nil
        }

        let trimmedGroupID = targetGroupID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedGroupID.isEmpty else {
            return nil
        }

        let trimmedTitle = targetGroupTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        return GoodebotSharedMotorBinding(
            sharedPort: sharedPort,
            targetGroupID: trimmedGroupID,
            targetGroupTitle: trimmedTitle.isEmpty ? targetSlot.rawValue : trimmedTitle,
            targetSlot: targetSlot,
            reversed: reversed
        )
    }

    public static func normalized(_ bindings: [GoodebotSharedMotorBinding]) -> [GoodebotSharedMotorBinding] {
        var seen = Set<String>()
        return bindings
            .compactMap { $0.sanitized() }
            .filter { seen.insert($0.id).inserted }
            .sorted { lhs, rhs in
                if lhs.sharedPort != rhs.sharedPort {
                    return lhs.sharedPort < rhs.sharedPort
                }
                return lhs.targetGroupTitle.localizedCaseInsensitiveCompare(rhs.targetGroupTitle) == .orderedAscending
            }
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

public enum GoodebotMotorGearset: String, CaseIterable, Identifiable, Codable {
    case red = "Red 36:1 / 100 RPM"
    case green = "Green 18:1 / 200 RPM"
    case blue = "Blue 6:1 / 600 RPM"

    public var id: String { rawValue }
}

public enum GoodebotEncoderUnits: String, CaseIterable, Identifiable, Codable {
    case degrees = "Degrees"
    case rotations = "Rotations"
    case counts = "Counts"

    public var id: String { rawValue }
}

public enum GoodebotBrakeMode: String, CaseIterable, Identifiable, Codable {
    case coast = "Coast"
    case brake = "Brake"
    case hold = "Hold"

    public var id: String { rawValue }
}

public enum GoodebotRobotDeviceKind: String, CaseIterable, Identifiable, Codable {
    case motor = "Motor"
    case motorGroup = "Motor Group"
    case inertial = "IMU"
    case rotation = "Rotation"
    case distance = "Distance"
    case optical = "Optical"
    case gps = "GPS"
    case vision = "Vision"
    case adiDigitalIn = "ADI Digital In"
    case adiDigitalOut = "ADI Digital Out"
    case adiAnalogIn = "ADI Analog In"
    case adiAnalogOut = "ADI Analog Out"
    case adiEncoder = "ADI Encoder"
    case adiUltrasonic = "ADI Ultrasonic"
    case adiGyro = "ADI Gyro"
    case adiLineSensor = "ADI Line Sensor"
    case pneumatic = "Pneumatic"
    case controller = "Controller"
    case vexLink = "VEX Link"

    public var id: String { rawValue }

    public var isSmartPortDevice: Bool {
        switch self {
        case .motor, .motorGroup, .inertial, .rotation, .distance, .optical, .gps, .vision, .vexLink:
            return true
        case .adiDigitalIn, .adiDigitalOut, .adiAnalogIn, .adiAnalogOut, .adiEncoder, .adiUltrasonic, .adiGyro, .adiLineSensor, .pneumatic, .controller:
            return false
        }
    }
}

public enum GoodebotImportReportSeverity: String, CaseIterable, Identifiable, Codable {
    case mapped = "Mapped"
    case warning = "Warning"
    case unsupported = "Unsupported"

    public var id: String { rawValue }
}

public struct GoodebotRobotMotorSpec: Identifiable, Codable, Hashable {
    public var id: UUID
    public var name: String
    public var ports: [Int]
    public var role: String
    public var gearset: GoodebotMotorGearset
    public var encoderUnits: GoodebotEncoderUnits
    public var brakeMode: GoodebotBrakeMode
    public var currentLimitMilliamp: Int
    public var voltageLimitMillivolt: Int

    public init(
        id: UUID = UUID(),
        name: String,
        ports: [Int],
        role: String,
        gearset: GoodebotMotorGearset = .green,
        encoderUnits: GoodebotEncoderUnits = .degrees,
        brakeMode: GoodebotBrakeMode = .brake,
        currentLimitMilliamp: Int = 2500,
        voltageLimitMillivolt: Int = 12000
    ) {
        self.id = id
        self.name = name
        self.ports = ports.filter { (1...21).contains(abs($0)) }
        self.role = role
        self.gearset = gearset
        self.encoderUnits = encoderUnits
        self.brakeMode = brakeMode
        self.currentLimitMilliamp = min(2500, max(0, currentLimitMilliamp))
        self.voltageLimitMillivolt = min(12000, max(0, voltageLimitMillivolt))
    }
}

public struct GoodebotRobotSensorSpec: Identifiable, Codable, Hashable {
    public var id: UUID
    public var name: String
    public var kind: GoodebotRobotDeviceKind
    public var smartPort: Int
    public var adiPort: GoodebotADIPort?
    public var reversed: Bool
    public var offsetXInches: Double
    public var offsetYInches: Double

    public init(
        id: UUID = UUID(),
        name: String,
        kind: GoodebotRobotDeviceKind,
        smartPort: Int = 0,
        adiPort: GoodebotADIPort? = nil,
        reversed: Bool = false,
        offsetXInches: Double = 0,
        offsetYInches: Double = 0
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.smartPort = (1...21).contains(smartPort) ? smartPort : 0
        self.adiPort = adiPort
        self.reversed = reversed
        self.offsetXInches = offsetXInches
        self.offsetYInches = offsetYInches
    }
}

public struct GoodebotRobotPneumaticSpec: Identifiable, Codable, Hashable {
    public var id: UUID
    public var name: String
    public var bank: GoodebotPneumaticPort
    public var defaultExtended: Bool
    public var toggleMode: Bool

    public init(id: UUID = UUID(), name: String, bank: GoodebotPneumaticPort, defaultExtended: Bool = false, toggleMode: Bool = true) {
        self.id = id
        self.name = name
        self.bank = bank
        self.defaultExtended = defaultExtended
        self.toggleMode = toggleMode
    }
}

public struct GoodebotControllerProfileSpec: Codable, Hashable {
    public var driveMode: DriveControlMode
    public var deadband: Int
    public var driveCurve: Double
    public var turnCurve: Double
    public var partnerControllerEnabled: Bool
    public var practiceModeEnabled: Bool

    public init(
        driveMode: DriveControlMode = .tank,
        deadband: Int = 5,
        driveCurve: Double = 1.0,
        turnCurve: Double = 1.0,
        partnerControllerEnabled: Bool = false,
        practiceModeEnabled: Bool = true
    ) {
        self.driveMode = driveMode
        self.deadband = min(30, max(0, deadband))
        self.driveCurve = min(5.0, max(0.1, driveCurve))
        self.turnCurve = min(5.0, max(0.1, turnCurve))
        self.partnerControllerEnabled = partnerControllerEnabled
        self.practiceModeEnabled = practiceModeEnabled
    }
}

public struct GoodebotDrivetrainSpec: Codable, Hashable {
    public var wheelDiameterInches: Double
    public var externalGearRatio: Double
    public var trackWidthInches: Double
    public var leftTrackingWheelPort: Int
    public var rightTrackingWheelPort: Int
    public var perpendicularTrackingWheelPort: Int
    public var trackingWheelDiameterInches: Double

    public init(
        wheelDiameterInches: Double = 3.25,
        externalGearRatio: Double = 1.0,
        trackWidthInches: Double = 12.5,
        leftTrackingWheelPort: Int = 0,
        rightTrackingWheelPort: Int = 0,
        perpendicularTrackingWheelPort: Int = 0,
        trackingWheelDiameterInches: Double = 2.75
    ) {
        self.wheelDiameterInches = min(6.0, max(1.0, wheelDiameterInches))
        self.externalGearRatio = min(5.0, max(0.1, externalGearRatio))
        self.trackWidthInches = min(24.0, max(4.0, trackWidthInches))
        self.leftTrackingWheelPort = (1...21).contains(leftTrackingWheelPort) ? leftTrackingWheelPort : 0
        self.rightTrackingWheelPort = (1...21).contains(rightTrackingWheelPort) ? rightTrackingWheelPort : 0
        self.perpendicularTrackingWheelPort = (1...21).contains(perpendicularTrackingWheelPort) ? perpendicularTrackingWheelPort : 0
        self.trackingWheelDiameterInches = min(6.0, max(1.0, trackingWheelDiameterInches))
    }
}

public struct GoodebotDeploySpec: Codable, Hashable {
    public var requiresSDCard: Bool
    public var programName: String
    public var slot: Int
    public var uploadAfterBuild: Bool

    public init(requiresSDCard: Bool = true, programName: String = "Goodecode", slot: Int = 1, uploadAfterBuild: Bool = true) {
        self.requiresSDCard = requiresSDCard
        self.programName = programName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Goodecode" : programName
        self.slot = min(8, max(1, slot))
        self.uploadAfterBuild = uploadAfterBuild
    }
}

public struct GoodebotImportReportItem: Identifiable, Codable, Hashable {
    public var id: UUID
    public var severity: GoodebotImportReportSeverity
    public var title: String
    public var sourcePath: String
    public var line: Int
    public var sourceText: String
    public var mappedFeature: String
    public var note: String

    public init(
        id: UUID = UUID(),
        severity: GoodebotImportReportSeverity,
        title: String,
        sourcePath: String = "",
        line: Int = 0,
        sourceText: String = "",
        mappedFeature: String = "",
        note: String = ""
    ) {
        self.id = id
        self.severity = severity
        self.title = title
        self.sourcePath = sourcePath
        self.line = line
        self.sourceText = sourceText
        self.mappedFeature = mappedFeature
        self.note = note
    }
}

public struct GoodebotRobotBuilderModel: Codable, Hashable {
    public var schemaVersion: Int
    public var drivetrain: GoodebotDrivetrainSpec
    public var motors: [GoodebotRobotMotorSpec]
    public var sensors: [GoodebotRobotSensorSpec]
    public var pneumatics: [GoodebotRobotPneumaticSpec]
    public var controller: GoodebotControllerProfileSpec
    public var deploy: GoodebotDeploySpec
    public var importReport: [GoodebotImportReportItem]

    public init(
        schemaVersion: Int = 1,
        drivetrain: GoodebotDrivetrainSpec = GoodebotDrivetrainSpec(),
        motors: [GoodebotRobotMotorSpec] = [],
        sensors: [GoodebotRobotSensorSpec] = [],
        pneumatics: [GoodebotRobotPneumaticSpec] = [],
        controller: GoodebotControllerProfileSpec = GoodebotControllerProfileSpec(),
        deploy: GoodebotDeploySpec = GoodebotDeploySpec(),
        importReport: [GoodebotImportReportItem] = []
    ) {
        self.schemaVersion = schemaVersion
        self.drivetrain = drivetrain
        self.motors = motors
        self.sensors = sensors
        self.pneumatics = pneumatics
        self.controller = controller
        self.deploy = deploy
        self.importReport = importReport
    }

    public static func legacy(
        workspaceName: String,
        ports: [GoodebotPortConfig],
        pneumaticBanks: [GoodebotPneumaticPort],
        mechanismLabels: GoodebotMechanismLabels,
        imuPort: Int,
        driveMode: DriveControlMode,
        autonTuning: GoodebotAutonTuningProfile
    ) -> GoodebotRobotBuilderModel {
        let motorConfigs = ports
            .filter { $0.deviceType == .motor }
            .sorted { $0.port < $1.port }

        var grouped: [GoodebotMotorGroup: [GoodebotPortConfig]] = [:]
        for config in motorConfigs {
            grouped[config.group, default: []].append(config)
        }

        let motors = grouped.map { group, configs -> GoodebotRobotMotorSpec in
            let name: String
            switch group {
            case .drive:
                name = "Drivetrain"
            case .intake:
                name = mechanismLabels.intake
            case .outake:
                name = mechanismLabels.outake
            case .shared:
                name = "Shared Motors"
            case .eject:
                name = mechanismLabels.eject
            case .other:
                name = "Other Motors"
            }
            let signedPorts = configs.map { $0.reversed ? -$0.port : $0.port }.sorted { abs($0) < abs($1) }
            return GoodebotRobotMotorSpec(name: name, ports: signedPorts, role: group.rawValue)
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        var sensors: [GoodebotRobotSensorSpec] = []
        if (1...21).contains(imuPort) {
            sensors.append(GoodebotRobotSensorSpec(name: "IMU", kind: .inertial, smartPort: imuPort))
        }

        let pneumaticSpecs = GoodebotPneumaticPort.normalized(pneumaticBanks).map {
            GoodebotRobotPneumaticSpec(name: "Pneumatic \($0.rawValue)", bank: $0)
        }

        return GoodebotRobotBuilderModel(
            drivetrain: GoodebotDrivetrainSpec(
                wheelDiameterInches: autonTuning.wheelDiameterInches,
                externalGearRatio: autonTuning.driveGearRatio,
                trackWidthInches: autonTuning.trackWidthInches
            ),
            motors: motors,
            sensors: sensors,
            pneumatics: pneumaticSpecs,
            controller: GoodebotControllerProfileSpec(
                driveMode: driveMode,
                driveCurve: autonTuning.driveCurve,
                turnCurve: autonTuning.turnCurve
            ),
            deploy: GoodebotDeploySpec(programName: workspaceName),
            importReport: []
        )
    }
}

public struct GoodebotMechanismLabels: Codable, Equatable {
    public var intake: String
    public var outake: String
    public var eject: String

    public init(
        intake: String = "Mechanism Group A",
        outake: String = "Mechanism Group B",
        eject: String = "Pulse Group"
    ) {
        self.intake = intake
        self.outake = outake
        self.eject = eject
    }

    public static let defaults = GoodebotMechanismLabels()

    public func label(for group: GoodebotMotorGroup) -> String? {
        switch group {
        case .intake:
            return intake
        case .outake:
            return outake
        case .eject:
            return eject
        case .drive, .shared, .other:
            return nil
        }
    }

    public func sanitized() -> GoodebotMechanismLabels {
        let defaults = GoodebotMechanismLabels.defaults

        func clean(_ raw: String, fallback: String) -> String {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? fallback : trimmed
        }

        return GoodebotMechanismLabels(
            intake: clean(intake, fallback: defaults.intake),
            outake: clean(outake, fallback: defaults.outake),
            eject: clean(eject, fallback: defaults.eject)
        )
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

public enum GoodebotScreenPage: String, CaseIterable, Identifiable, Codable {
    case home = "Home"
    case autonSelector = "Auton Selector"
    case autonPlanner = "Auton Planner"
    case imageSelector = "Image Selector"
    case portDiagnostics = "Port Diagnostics"

    public var id: String { rawValue }
}

public enum GoodebotProjectRole: String, Codable, CaseIterable, Identifiable {
    case primaryRuntime = "Primary Runtime"
    case leftDrive = "Left Drive"
    case rightDrive = "Right Drive"
    case eject = "Eject"
    case autonPlanner = "Auton Planner"
    case imageSelector = "Image Selector"
    case portDiagnostics = "Port Diagnostics"
    case utility = "Utility"

    public var id: String { rawValue }

    public var detail: String {
        switch self {
        case .primaryRuntime:
            return "Main driver-control project."
        case .leftDrive:
            return "Legacy drive project."
        case .rightDrive:
            return "Legacy drive project."
        case .eject:
            return "Legacy mechanism project."
        case .autonPlanner:
            return "Autonomous planning utility project."
        case .imageSelector:
            return "Image-selection utility project."
        case .portDiagnostics:
            return "Port-diagnostics utility project."
        case .utility:
            return "General imported or support project."
        }
    }
}

public struct GoodebotProjectPersonalization: Identifiable, Codable {
    public var relativePath: String
    public var displayName: String
    public var slot: Int
    public var role: GoodebotProjectRole
    public var capabilities: GoodebotWorkspaceCapabilities
    public var supportedControllerPrograms: [ControllerMappingProgram]
    public var supportedScreenPages: [GoodebotScreenPage]
    public var supportsBlueprintEditing: Bool
    public var supportsAutonSlots: Bool
    public var preferredAutonStorage: Bool
    public var sourceKind: String

    public var id: String { relativePath }

    public init(
        relativePath: String,
        displayName: String,
        slot: Int,
        role: GoodebotProjectRole,
        capabilities: GoodebotWorkspaceCapabilities,
        supportedControllerPrograms: [ControllerMappingProgram],
        supportedScreenPages: [GoodebotScreenPage],
        supportsBlueprintEditing: Bool,
        supportsAutonSlots: Bool,
        preferredAutonStorage: Bool,
        sourceKind: String
    ) {
        self.relativePath = relativePath
        self.displayName = displayName
        self.slot = slot
        self.role = role
        self.capabilities = capabilities
        self.supportedControllerPrograms = supportedControllerPrograms
        self.supportedScreenPages = supportedScreenPages
        self.supportsBlueprintEditing = supportsBlueprintEditing
        self.supportsAutonSlots = supportsAutonSlots
        self.preferredAutonStorage = preferredAutonStorage
        self.sourceKind = sourceKind
    }
}

public struct GoodebotWorkspacePersonalization: Codable {
    public var workspaceName: String
    public var workspaceMode: GoodebotWorkspaceMode
    public var gameProfile: GoodebotWorkspaceGameProfile
    public var updatedAtISO8601: String
    public var visibleSections: [AppSection]
    public var availableControllerPrograms: [ControllerMappingProgram]
    public var projects: [GoodebotProjectPersonalization]

    public init(
        workspaceName: String,
        workspaceMode: GoodebotWorkspaceMode,
        gameProfile: GoodebotWorkspaceGameProfile,
        updatedAtISO8601: String,
        visibleSections: [AppSection],
        availableControllerPrograms: [ControllerMappingProgram],
        projects: [GoodebotProjectPersonalization]
    ) {
        self.workspaceName = workspaceName
        self.workspaceMode = workspaceMode
        self.gameProfile = gameProfile
        self.updatedAtISO8601 = updatedAtISO8601
        self.visibleSections = visibleSections
        self.availableControllerPrograms = availableControllerPrograms
        self.projects = projects
    }

    private enum CodingKeys: String, CodingKey {
        case workspaceName
        case workspaceMode
        case gameProfile
        case updatedAtISO8601
        case visibleSections
        case availableControllerPrograms
        case projects
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        workspaceName = try container.decode(String.self, forKey: .workspaceName)
        workspaceMode = try container.decode(GoodebotWorkspaceMode.self, forKey: .workspaceMode)
        gameProfile = try container.decodeIfPresent(GoodebotWorkspaceGameProfile.self, forKey: .gameProfile) ?? .genericV5
        updatedAtISO8601 = try container.decode(String.self, forKey: .updatedAtISO8601)
        visibleSections = try container.decode([AppSection].self, forKey: .visibleSections)
        availableControllerPrograms = try container.decode([ControllerMappingProgram].self, forKey: .availableControllerPrograms)
        projects = try container.decode([GoodebotProjectPersonalization].self, forKey: .projects)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(workspaceName, forKey: .workspaceName)
        try container.encode(workspaceMode, forKey: .workspaceMode)
        try container.encode(gameProfile, forKey: .gameProfile)
        try container.encode(updatedAtISO8601, forKey: .updatedAtISO8601)
        try container.encode(visibleSections, forKey: .visibleSections)
        try container.encode(availableControllerPrograms, forKey: .availableControllerPrograms)
        try container.encode(projects, forKey: .projects)
    }
}

public enum GoodebotWorkspaceLoadPhase: String, Codable {
    case idle
    case discovering
    case interactive
    case warming
    case ready
    case degraded

    public var displayName: String {
        switch self {
        case .idle:
            return "Idle"
        case .discovering:
            return "Discovering"
        case .interactive:
            return "Interactive"
        case .warming:
            return "Warming"
        case .ready:
            return "Ready"
        case .degraded:
            return "Degraded"
        }
    }
}

public struct GoodebotWorkspacePerformanceSnapshot: Codable {
    public var blockingOpenMs: Int
    public var interactiveOpenMs: Int
    public var lastTabSectionRawValue: String
    public var lastTabSwitchMs: Int
    public var lastGoodecodeFileListMs: Int
    public var lastGoodecodeFilePreviewMs: Int
    public var lastBrainPreviewMs: Int
    public var lastAutonMenuLoadMs: Int
    public var lastAutonPreviewMs: Int
    public var lastMainThreadStallMs: Int
    public var stallCountOver100Ms: Int
    public var stallCountOver250Ms: Int

    public init(
        blockingOpenMs: Int = 0,
        interactiveOpenMs: Int = 0,
        lastTabSectionRawValue: String = "",
        lastTabSwitchMs: Int = 0,
        lastGoodecodeFileListMs: Int = 0,
        lastGoodecodeFilePreviewMs: Int = 0,
        lastBrainPreviewMs: Int = 0,
        lastAutonMenuLoadMs: Int = 0,
        lastAutonPreviewMs: Int = 0,
        lastMainThreadStallMs: Int = 0,
        stallCountOver100Ms: Int = 0,
        stallCountOver250Ms: Int = 0
    ) {
        self.blockingOpenMs = blockingOpenMs
        self.interactiveOpenMs = interactiveOpenMs
        self.lastTabSectionRawValue = lastTabSectionRawValue
        self.lastTabSwitchMs = lastTabSwitchMs
        self.lastGoodecodeFileListMs = lastGoodecodeFileListMs
        self.lastGoodecodeFilePreviewMs = lastGoodecodeFilePreviewMs
        self.lastBrainPreviewMs = lastBrainPreviewMs
        self.lastAutonMenuLoadMs = lastAutonMenuLoadMs
        self.lastAutonPreviewMs = lastAutonPreviewMs
        self.lastMainThreadStallMs = lastMainThreadStallMs
        self.stallCountOver100Ms = stallCountOver100Ms
        self.stallCountOver250Ms = stallCountOver250Ms
    }
}

public struct GoodebotSourceFileEntry: Identifiable, Hashable {
    public let path: String
    public let relativePath: String

    public var id: String { path }

    public init(path: String, relativePath: String) {
        self.path = path
        self.relativePath = relativePath
    }
}

public struct GoodebotSourceFilePreview {
    public let path: String
    public let contents: String
    public let fileSize: Int64
    public let modificationTimeInterval: TimeInterval
    public let usePlainRendering: Bool

    public init(
        path: String,
        contents: String,
        fileSize: Int64,
        modificationTimeInterval: TimeInterval,
        usePlainRendering: Bool
    ) {
        self.path = path
        self.contents = contents
        self.fileSize = fileSize
        self.modificationTimeInterval = modificationTimeInterval
        self.usePlainRendering = usePlainRendering
    }
}

public struct GoodebotBrainScreenPreview {
    public let lines: [String]
    public let status: String
    public let hasUserUI: Bool
    public let hasExternalUI: Bool

    public init(
        lines: [String],
        status: String,
        hasUserUI: Bool = false,
        hasExternalUI: Bool = false
    ) {
        self.lines = lines
        self.status = status
        self.hasUserUI = hasUserUI
        self.hasExternalUI = hasExternalUI
    }
}

public enum GoodebotAutonMenuSource: String, Codable {
    case virtualSD = "Virtual SD"
    case computerSD = "Computer SD"

    public var label: String { rawValue }
}

public struct GoodebotAutonMenuEntry: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let detail: String
    public let path: String
    public let source: GoodebotAutonMenuSource
    public let slot: Int?

    public init(
        id: String,
        title: String,
        detail: String,
        path: String,
        source: GoodebotAutonMenuSource,
        slot: Int?
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.path = path
        self.source = source
        self.slot = slot
    }
}

public struct GoodebotAutonPreviewWaypoint: Identifiable, Hashable {
    public let id: UUID
    public let x: Double
    public let y: Double
    public let headingDeg: Double

    public init(id: UUID = UUID(), x: Double, y: Double, headingDeg: Double) {
        self.id = id
        self.x = x
        self.y = y
        self.headingDeg = headingDeg
    }
}

public struct GoodebotAutonPreviewSnapshot {
    public let fileName: String
    public let sourceLabel: String
    public let waypoints: [GoodebotAutonPreviewWaypoint]
    public let status: String

    public init(
        fileName: String,
        sourceLabel: String,
        waypoints: [GoodebotAutonPreviewWaypoint],
        status: String
    ) {
        self.fileName = fileName
        self.sourceLabel = sourceLabel
        self.waypoints = waypoints
        self.status = status
    }
}

public struct GoodebotWorkspaceGameProfile: Codable, Equatable {
    public var id: String
    public var displayName: String
    public var fieldPresetID: String

    public init(id: String, displayName: String, fieldPresetID: String) {
        self.id = id
        self.displayName = displayName
        self.fieldPresetID = fieldPresetID
    }

    public static let genericV5 = GoodebotWorkspaceGameProfile(
        id: "vex-v5-current",
        displayName: "Current VEX V5 Game",
        fieldPresetID: "vex-v5-current"
    )

    public var smartMotorWatts: Double {
        11.0
    }

    public var drivetrainWattLimit: Double? {
        55.0
    }

    public var motorGroupWattLimit: Double? {
        55.0
    }
}

public enum GoodebotSetupMode: String, CaseIterable, Identifiable {
    case standard = "Standard"

    public var id: String { rawValue }
}

public enum GoodebotRuntime: String, CaseIterable, Identifiable {
    case goodebot = "Tahera Template"
    case ezTemplate = "EZ-Template"

    public static var allCases: [GoodebotRuntime] { [.goodebot] }

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .goodebot, .ezTemplate:
            return "Goodecode"
        }
    }

    public init?(storedValue: String) {
        let normalized = storedValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch normalized {
        case "goodebot", "tahera runtime", "tahera template":
            self = .goodebot
        case "ez-template", "eztemplate":
            self = .ezTemplate
        default:
            return nil
        }
    }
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

public struct GoodebotAutonTuningProfile: Codable, Hashable {
    public static let defaults = GoodebotAutonTuningProfile()

    public var robotWeightPounds: Double
    public var wheelDiameterInches: Double
    public var driveGearRatio: Double
    public var trackWidthInches: Double
    public var driveDistanceScale: Double
    public var turnScale: Double
    public var maxAccel: Double
    public var brakeStrength: Double
    public var driveKP: Double
    public var driveKI: Double
    public var driveKD: Double
    public var turnKP: Double
    public var turnKI: Double
    public var turnKD: Double
    public var headingHoldKP: Double
    public var driftCorrection: Double
    public var leftDriveBias: Double
    public var rightDriveBias: Double
    public var settleErrorInches: Double
    public var settleErrorDegrees: Double
    public var settleTimeMs: Int
    public var timeoutMs: Int
    public var slewRate: Double
    public var driveCurve: Double
    public var turnCurve: Double
    public var enableOdometry: Bool
    public var odomLookaheadInches: Double
    public var odomBoomerangDLead: Double

    public init(
        robotWeightPounds: Double = 18.0,
        wheelDiameterInches: Double = 3.25,
        driveGearRatio: Double = 1.0,
        trackWidthInches: Double = 12.5,
        driveDistanceScale: Double = 1.0,
        turnScale: Double = 1.0,
        maxAccel: Double = 0.65,
        brakeStrength: Double = 0.42,
        driveKP: Double = 0.45,
        driveKI: Double = 0.0,
        driveKD: Double = 1.8,
        turnKP: Double = 1.15,
        turnKI: Double = 0.0,
        turnKD: Double = 4.2,
        headingHoldKP: Double = 0.35,
        driftCorrection: Double = 1.0,
        leftDriveBias: Double = 1.0,
        rightDriveBias: Double = 1.0,
        settleErrorInches: Double = 0.75,
        settleErrorDegrees: Double = 1.5,
        settleTimeMs: Int = 180,
        timeoutMs: Int = 2500,
        slewRate: Double = 0.62,
        driveCurve: Double = 1.35,
        turnCurve: Double = 1.15,
        enableOdometry: Bool = false,
        odomLookaheadInches: Double = 7.5,
        odomBoomerangDLead: Double = 0.60
    ) {
        self.robotWeightPounds = robotWeightPounds
        self.wheelDiameterInches = wheelDiameterInches
        self.driveGearRatio = driveGearRatio
        self.trackWidthInches = trackWidthInches
        self.driveDistanceScale = driveDistanceScale
        self.turnScale = turnScale
        self.maxAccel = maxAccel
        self.brakeStrength = brakeStrength
        self.driveKP = driveKP
        self.driveKI = driveKI
        self.driveKD = driveKD
        self.turnKP = turnKP
        self.turnKI = turnKI
        self.turnKD = turnKD
        self.headingHoldKP = headingHoldKP
        self.driftCorrection = driftCorrection
        self.leftDriveBias = leftDriveBias
        self.rightDriveBias = rightDriveBias
        self.settleErrorInches = settleErrorInches
        self.settleErrorDegrees = settleErrorDegrees
        self.settleTimeMs = settleTimeMs
        self.timeoutMs = timeoutMs
        self.slewRate = slewRate
        self.driveCurve = driveCurve
        self.turnCurve = turnCurve
        self.enableOdometry = enableOdometry
        self.odomLookaheadInches = odomLookaheadInches
        self.odomBoomerangDLead = odomBoomerangDLead
    }

    public func sanitized() -> GoodebotAutonTuningProfile {
        GoodebotAutonTuningProfile(
            robotWeightPounds: min(40, max(5, robotWeightPounds)),
            wheelDiameterInches: min(5.0, max(2.0, wheelDiameterInches)),
            driveGearRatio: min(3.0, max(0.25, driveGearRatio)),
            trackWidthInches: min(24.0, max(6.0, trackWidthInches)),
            driveDistanceScale: min(1.4, max(0.7, driveDistanceScale)),
            turnScale: min(1.4, max(0.7, turnScale)),
            maxAccel: min(1.0, max(0.15, maxAccel)),
            brakeStrength: min(1.0, max(0.0, brakeStrength)),
            driveKP: min(5.0, max(0.0, driveKP)),
            driveKI: min(2.0, max(0.0, driveKI)),
            driveKD: min(20.0, max(0.0, driveKD)),
            turnKP: min(8.0, max(0.0, turnKP)),
            turnKI: min(2.0, max(0.0, turnKI)),
            turnKD: min(35.0, max(0.0, turnKD)),
            headingHoldKP: min(3.0, max(0.0, headingHoldKP)),
            driftCorrection: min(1.5, max(0.5, driftCorrection)),
            leftDriveBias: min(1.25, max(0.75, leftDriveBias)),
            rightDriveBias: min(1.25, max(0.75, rightDriveBias)),
            settleErrorInches: min(6.0, max(0.1, settleErrorInches)),
            settleErrorDegrees: min(12.0, max(0.1, settleErrorDegrees)),
            settleTimeMs: min(1500, max(20, settleTimeMs)),
            timeoutMs: min(15000, max(250, timeoutMs)),
            slewRate: min(1.0, max(0.05, slewRate)),
            driveCurve: min(3.5, max(0.5, driveCurve)),
            turnCurve: min(3.5, max(0.5, turnCurve)),
            enableOdometry: enableOdometry,
            odomLookaheadInches: min(36.0, max(1.0, odomLookaheadInches)),
            odomBoomerangDLead: min(2.5, max(0.0, odomBoomerangDLead))
        )
    }

    private enum CodingKeys: String, CodingKey {
        case robotWeightPounds
        case wheelDiameterInches
        case driveGearRatio
        case trackWidthInches
        case driveDistanceScale
        case turnScale
        case maxAccel
        case brakeStrength
        case driveKP
        case driveKI
        case driveKD
        case turnKP
        case turnKI
        case turnKD
        case headingHoldKP
        case driftCorrection
        case leftDriveBias
        case rightDriveBias
        case settleErrorInches
        case settleErrorDegrees
        case settleTimeMs
        case timeoutMs
        case slewRate
        case driveCurve
        case turnCurve
        case enableOdometry
        case odomLookaheadInches
        case odomBoomerangDLead
    }

    public init(from decoder: Decoder) throws {
        let defaults = GoodebotAutonTuningProfile.defaults
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            robotWeightPounds: try container.decodeIfPresent(Double.self, forKey: .robotWeightPounds) ?? defaults.robotWeightPounds,
            wheelDiameterInches: try container.decodeIfPresent(Double.self, forKey: .wheelDiameterInches) ?? defaults.wheelDiameterInches,
            driveGearRatio: try container.decodeIfPresent(Double.self, forKey: .driveGearRatio) ?? defaults.driveGearRatio,
            trackWidthInches: try container.decodeIfPresent(Double.self, forKey: .trackWidthInches) ?? defaults.trackWidthInches,
            driveDistanceScale: try container.decodeIfPresent(Double.self, forKey: .driveDistanceScale) ?? defaults.driveDistanceScale,
            turnScale: try container.decodeIfPresent(Double.self, forKey: .turnScale) ?? defaults.turnScale,
            maxAccel: try container.decodeIfPresent(Double.self, forKey: .maxAccel) ?? defaults.maxAccel,
            brakeStrength: try container.decodeIfPresent(Double.self, forKey: .brakeStrength) ?? defaults.brakeStrength,
            driveKP: try container.decodeIfPresent(Double.self, forKey: .driveKP) ?? defaults.driveKP,
            driveKI: try container.decodeIfPresent(Double.self, forKey: .driveKI) ?? defaults.driveKI,
            driveKD: try container.decodeIfPresent(Double.self, forKey: .driveKD) ?? defaults.driveKD,
            turnKP: try container.decodeIfPresent(Double.self, forKey: .turnKP) ?? defaults.turnKP,
            turnKI: try container.decodeIfPresent(Double.self, forKey: .turnKI) ?? defaults.turnKI,
            turnKD: try container.decodeIfPresent(Double.self, forKey: .turnKD) ?? defaults.turnKD,
            headingHoldKP: try container.decodeIfPresent(Double.self, forKey: .headingHoldKP) ?? defaults.headingHoldKP,
            driftCorrection: try container.decodeIfPresent(Double.self, forKey: .driftCorrection) ?? defaults.driftCorrection,
            leftDriveBias: try container.decodeIfPresent(Double.self, forKey: .leftDriveBias) ?? defaults.leftDriveBias,
            rightDriveBias: try container.decodeIfPresent(Double.self, forKey: .rightDriveBias) ?? defaults.rightDriveBias,
            settleErrorInches: try container.decodeIfPresent(Double.self, forKey: .settleErrorInches) ?? defaults.settleErrorInches,
            settleErrorDegrees: try container.decodeIfPresent(Double.self, forKey: .settleErrorDegrees) ?? defaults.settleErrorDegrees,
            settleTimeMs: try container.decodeIfPresent(Int.self, forKey: .settleTimeMs) ?? defaults.settleTimeMs,
            timeoutMs: try container.decodeIfPresent(Int.self, forKey: .timeoutMs) ?? defaults.timeoutMs,
            slewRate: try container.decodeIfPresent(Double.self, forKey: .slewRate) ?? defaults.slewRate,
            driveCurve: try container.decodeIfPresent(Double.self, forKey: .driveCurve) ?? defaults.driveCurve,
            turnCurve: try container.decodeIfPresent(Double.self, forKey: .turnCurve) ?? defaults.turnCurve,
            enableOdometry: try container.decodeIfPresent(Bool.self, forKey: .enableOdometry) ?? defaults.enableOdometry,
            odomLookaheadInches: try container.decodeIfPresent(Double.self, forKey: .odomLookaheadInches) ?? defaults.odomLookaheadInches,
            odomBoomerangDLead: try container.decodeIfPresent(Double.self, forKey: .odomBoomerangDLead) ?? defaults.odomBoomerangDLead
        )
    }

    public var weightClass: String {
        if robotWeightPounds < 14 {
            return "Light"
        }
        if robotWeightPounds > 22 {
            return "Heavy"
        }
        return "Standard"
    }

    public var weightTimeScale: Double {
        let normalized = (sanitized().robotWeightPounds - 18.0) / 20.0
        return min(1.25, max(0.88, 1.0 + normalized * 0.28))
    }

    public var effectiveDriveScale: Double {
        sanitized().driveDistanceScale * weightTimeScale
    }

    public var effectiveTurnScale: Double {
        sanitized().turnScale * (1.0 + ((weightTimeScale - 1.0) * 0.75))
    }

    public var tuningSummary: String {
        let clean = sanitized()
        return "PID \(String(format: "%.2f", clean.driveKP))/\(String(format: "%.2f", clean.turnKP)) • Slew \(String(format: "%.2f", clean.slewRate)) • Drift \(String(format: "%.2f", clean.driftCorrection))"
    }
}

public struct GoodebotAutonFolder: Identifiable, Codable, Hashable {
    public let id: UUID
    public var name: String
    public var isEnabled: Bool

    public init(
        id: UUID = UUID(),
        name: String = "Main Auton",
        isEnabled: Bool = true
    ) {
        self.id = id
        self.name = name
        self.isEnabled = isEnabled
    }

    public func sanitized(index: Int) -> GoodebotAutonFolder {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return GoodebotAutonFolder(
            id: id,
            name: trimmedName.isEmpty ? (index == 0 ? "Main Auton" : "Sequence \(index + 1)") : trimmedName,
            isEnabled: isEnabled
        )
    }
}

public struct GoodebotAutonSlot: Identifiable, Codable, Hashable {
    public var id: Int { number }
    public var number: Int
    public var name: String
    public var isEnabled: Bool

    public init(
        number: Int = 1,
        name: String = "Main Auton",
        isEnabled: Bool = true
    ) {
        self.number = number
        self.name = name
        self.isEnabled = isEnabled
    }

    public func sanitized(index: Int) -> GoodebotAutonSlot {
        let fallbackNumber = index + 1
        let resolvedNumber = min(4, max(1, number == 0 ? fallbackNumber : number))
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return GoodebotAutonSlot(
            number: resolvedNumber,
            name: trimmedName.isEmpty ? "Auton \(resolvedNumber)" : trimmedName,
            isEnabled: isEnabled
        )
    }

    public static var defaults: [GoodebotAutonSlot] {
        [
            GoodebotAutonSlot(number: 1, name: "Main Auton", isEnabled: true),
            GoodebotAutonSlot(number: 2, name: "Skills", isEnabled: true),
            GoodebotAutonSlot(number: 3, name: "Red Side", isEnabled: true),
            GoodebotAutonSlot(number: 4, name: "Blue Side", isEnabled: true)
        ]
    }

    public static func normalized(_ slots: [GoodebotAutonSlot]) -> [GoodebotAutonSlot] {
        var slotsByNumber: [Int: GoodebotAutonSlot] = [:]
        for (index, slot) in slots.enumerated() {
            let sanitized = slot.sanitized(index: index)
            slotsByNumber[sanitized.number] = sanitized
        }

        return defaults.map { defaultSlot in
            slotsByNumber[defaultSlot.number] ?? defaultSlot
        }
    }
}

public struct GoodebotWorkspaceBlueprint {
    public var workspaceName: String
    public var gameProfile: GoodebotWorkspaceGameProfile
    public var ports: [GoodebotPortConfig]
    public var pneumaticBanks: [GoodebotPneumaticPort]
    public var mechanismLabels: GoodebotMechanismLabels
    public var sharedMotorBindings: [GoodebotSharedMotorBinding]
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
    public var autonSlots: [GoodebotAutonSlot]
    public var autonFolders: [GoodebotAutonFolder]
    public var autonSequence: [GoodebotBlueprintAutonStep]
    public var autonTuning: GoodebotAutonTuningProfile
    public var operatorButtons: [GoodebotOperatorButtonBlueprint]
    public var robotBuilder: GoodebotRobotBuilderModel

    public init(
        workspaceName: String,
        gameProfile: GoodebotWorkspaceGameProfile = .genericV5,
        ports: [GoodebotPortConfig],
        pneumaticBanks: [GoodebotPneumaticPort] = [],
        mechanismLabels: GoodebotMechanismLabels = .defaults,
        sharedMotorBindings: [GoodebotSharedMotorBinding] = [],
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
        autonSlots: [GoodebotAutonSlot] = [],
        autonFolders: [GoodebotAutonFolder] = [],
        autonSequence: [GoodebotBlueprintAutonStep],
        autonTuning: GoodebotAutonTuningProfile = .defaults,
        operatorButtons: [GoodebotOperatorButtonBlueprint] = [],
        robotBuilder: GoodebotRobotBuilderModel? = nil
    ) {
        self.workspaceName = workspaceName
        self.gameProfile = gameProfile
        self.ports = ports
        self.pneumaticBanks = GoodebotPneumaticPort.normalized(pneumaticBanks)
        self.mechanismLabels = mechanismLabels.sanitized()
        self.sharedMotorBindings = GoodebotSharedMotorBinding.normalized(sharedMotorBindings)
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
        self.autonSlots = GoodebotAutonSlot.normalized(autonSlots)
        let normalizedFolders = autonFolders.isEmpty
            ? [GoodebotAutonFolder()]
            : autonFolders.enumerated().map { index, folder in
                folder.sanitized(index: index)
            }
        let normalizedFolderIDs = Set(normalizedFolders.map(\.id))
        let defaultFolderID = normalizedFolders.first?.id
        self.autonFolders = normalizedFolders
        self.autonSequence = autonSequence.map { step in
            var normalizedStep = step
            if let folderID = normalizedStep.folderID, normalizedFolderIDs.contains(folderID) {
                return normalizedStep
            }
            normalizedStep.folderID = defaultFolderID
            return normalizedStep
        }
        self.autonTuning = autonTuning.sanitized()
        self.operatorButtons = operatorButtons
        self.robotBuilder = robotBuilder ?? GoodebotRobotBuilderModel.legacy(
            workspaceName: workspaceName,
            ports: ports,
            pneumaticBanks: pneumaticBanks,
            mechanismLabels: mechanismLabels,
            imuPort: imuPort,
            driveMode: driveMode,
            autonTuning: autonTuning
        )
    }

    public var effectiveAutonFolders: [GoodebotAutonFolder] {
        if autonFolders.isEmpty {
            return [GoodebotAutonFolder()]
        }
        return autonFolders.enumerated().map { index, folder in
            folder.sanitized(index: index)
        }
    }

    public var effectiveAutonSlots: [GoodebotAutonSlot] {
        GoodebotAutonSlot.normalized(autonSlots)
    }

    public func effectiveAutonFolderID(for step: GoodebotBlueprintAutonStep) -> UUID {
        let folders = effectiveAutonFolders
        let validIDs = Set(folders.map(\.id))
        if let folderID = step.folderID, validIDs.contains(folderID) {
            return folderID
        }
        return folders.first?.id ?? UUID()
    }

    public var orderedAutonSequence: [GoodebotBlueprintAutonStep] {
        let folders = effectiveAutonFolders
        return folders.flatMap { folder in
            autonSequence.filter { effectiveAutonFolderID(for: $0) == folder.id }
        }
    }

    public var enabledAutonSequence: [GoodebotBlueprintAutonStep] {
        let enabledIDs = Set(effectiveAutonFolders.filter(\.isEnabled).map(\.id))
        return orderedAutonSequence.filter { enabledIDs.contains(effectiveAutonFolderID(for: $0)) }
    }

    public var enabledAutonFolderCount: Int {
        effectiveAutonFolders.filter(\.isEnabled).count
    }

    public var motorPowerBudgets: [GoodebotMotorPowerBudget] {
        let motorPorts = ports.filter { $0.deviceType == .motor }

        func directPorts(for group: GoodebotMotorGroup) -> [Int] {
            motorPorts.filter { $0.group == group }.map(\.port)
        }

        func sharedPorts(for slots: Set<GoodebotSharedMotorBindingSlot>) -> [Int] {
            let boundPorts = Set(
                sharedMotorBindings
                    .filter { slots.contains($0.targetSlot) }
                    .map(\.sharedPort)
            )
            return motorPorts
                .filter { $0.group == .shared && boundPorts.contains($0.port) }
                .map(\.port)
        }

        let entries: [(GoodebotMotorGroup, [Int], Double?)] = [
            (
                .drive,
                directPorts(for: .drive) + sharedPorts(for: [.driveLeft, .driveRight]),
                gameProfile.drivetrainWattLimit
            ),
            (
                .intake,
                directPorts(for: .intake) + sharedPorts(for: [.intake]),
                gameProfile.motorGroupWattLimit
            ),
            (
                .outake,
                directPorts(for: .outake) + sharedPorts(for: [.outake]),
                gameProfile.motorGroupWattLimit
            ),
            (
                .eject,
                directPorts(for: .eject) + sharedPorts(for: [.eject]),
                gameProfile.motorGroupWattLimit
            ),
            (
                .shared,
                directPorts(for: .shared),
                gameProfile.motorGroupWattLimit
            ),
            (
                .other,
                directPorts(for: .other),
                gameProfile.motorGroupWattLimit
            )
        ]

        return entries
            .map { group, ports, limit in
                GoodebotMotorPowerBudget(
                    group: group,
                    ports: ports,
                    wattsPerMotor: gameProfile.smartMotorWatts,
                    limitWatts: limit
                )
            }
            .filter { $0.motorCount > 0 || $0.limitWatts != nil }
    }

    public var motorPowerBudgetIssues: [String] {
        motorPowerBudgets
            .filter(\.isOverLimit)
            .map { budget in
                "\(budget.group.rawValue) uses \(budget.statusText). Move or remove motors before competition."
            }
    }
}

public struct GoodebotBlueprintAutonStep: Identifiable {
    public let id: UUID
    public var folderID: UUID?
    public var action: GoodebotBlueprintAutonAction
    public var driveDistanceInches: Double
    public var motorSpeed: Int
    public var turnDegrees: Double
    public var mechanismDurationMs: Int
    public var waitDurationMs: Int
    public var targetXInches: Double
    public var targetYInches: Double
    public var targetHeadingDegrees: Double
    public var arcRadiusInches: Double
    public var arcDegrees: Double
    public var arcClockwise: Bool

    public init(
        id: UUID = UUID(),
        folderID: UUID? = nil,
        action: GoodebotBlueprintAutonAction,
        driveDistanceInches: Double = 24,
        motorSpeed: Int = 90,
        turnDegrees: Double = 90,
        mechanismDurationMs: Int = 320,
        waitDurationMs: Int = 350,
        targetXInches: Double = 36,
        targetYInches: Double = 36,
        targetHeadingDegrees: Double = 0,
        arcRadiusInches: Double = 18,
        arcDegrees: Double = 90,
        arcClockwise: Bool = true
    ) {
        self.id = id
        self.folderID = folderID
        self.action = action
        self.driveDistanceInches = driveDistanceInches
        self.motorSpeed = motorSpeed
        self.turnDegrees = turnDegrees
        self.mechanismDurationMs = mechanismDurationMs
        self.waitDurationMs = waitDurationMs
        self.targetXInches = targetXInches
        self.targetYInches = targetYInches
        self.targetHeadingDegrees = targetHeadingDegrees
        self.arcRadiusInches = arcRadiusInches
        self.arcDegrees = arcDegrees
        self.arcClockwise = arcClockwise
    }
}

public struct PortValue: Codable, Hashable {
    public var value: Int
    public var reversed: Bool

    public init(value: Int, reversed: Bool) {
        self.value = value
        self.reversed = reversed
    }

    public func signed() -> Int {
        reversed ? -abs(value) : abs(value)
    }
}

public struct PortMap: Codable {
    public var leftOuter1 = PortValue(value: 6, reversed: true)
    public var leftOuter2 = PortValue(value: 1, reversed: true)
    public var leftMiddle = PortValue(value: 2, reversed: true)
    public var rightOuter1 = PortValue(value: 9, reversed: false)
    public var rightOuter2 = PortValue(value: 8, reversed: false)
    public var rightMiddle = PortValue(value: 5, reversed: false)
    public var intakeLeft = PortValue(value: 13, reversed: false)
    public var intakeRight = PortValue(value: 12, reversed: false)
    public var sharedMotor = PortValue(value: 0, reversed: false)
    public var sharedMotorOutakeReversed = false
    public var eject = PortValue(value: 0, reversed: false)
    public var pneumatic = PortValue(value: 0, reversed: false)
    public var pneumaticBanks: [GoodebotPneumaticPort] = []
    public var adiLinks: [GoodebotADILink] = []
    public var imu = 11

    public init() {}

    public var effectiveEject: PortValue {
        eject.value == 0 ? intakeRight : eject
    }

    public var sharedMotorOuttake: PortValue {
        PortValue(value: sharedMotor.value, reversed: sharedMotorOutakeReversed)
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

    public var resolvedADILinks: [GoodebotADILink] {
        GoodebotADILink.normalized(adiLinks)
    }

    public var leftDriveValues: [PortValue] {
        [leftOuter1, leftOuter2, leftMiddle]
    }

    public var rightDriveValues: [PortValue] {
        [rightOuter1, rightOuter2, rightMiddle]
    }

    public var hasAnyConfiguredDevice: Bool {
        leftDriveValues.contains(where: { $0.value > 0 })
            || rightDriveValues.contains(where: { $0.value > 0 })
            || intakeLeft.value > 0
            || intakeRight.value > 0
            || sharedMotor.value > 0
            || eject.value > 0
            || !resolvedPneumaticBanks.isEmpty
            || !resolvedADILinks.isEmpty
            || imu > 0
    }
}

public struct GoodebotWorkspaceCapabilities: Codable {
    public var leftDriveCount: Int
    public var rightDriveCount: Int
    public var genericDriveCount: Int
    public var intakeCount: Int
    public var outakeCount: Int
    public var sharedMotorCount: Int
    public var ejectCount: Int
    public var pneumaticBankCount: Int
    public var imuCount: Int
    public var adiLinkCount: Int
    public var multiBrainProjectCount: Int

    public init(
        leftDriveCount: Int = 0,
        rightDriveCount: Int = 0,
        genericDriveCount: Int = 0,
        intakeCount: Int = 0,
        outakeCount: Int = 0,
        sharedMotorCount: Int = 0,
        ejectCount: Int = 0,
        pneumaticBankCount: Int = 0,
        imuCount: Int = 0,
        adiLinkCount: Int = 0,
        multiBrainProjectCount: Int = 1
    ) {
        self.leftDriveCount = leftDriveCount
        self.rightDriveCount = rightDriveCount
        self.genericDriveCount = genericDriveCount
        self.intakeCount = intakeCount
        self.outakeCount = outakeCount
        self.sharedMotorCount = sharedMotorCount
        self.ejectCount = ejectCount
        self.pneumaticBankCount = pneumaticBankCount
        self.imuCount = imuCount
        self.adiLinkCount = adiLinkCount
        self.multiBrainProjectCount = multiBrainProjectCount
    }

    public init(
        ports: [GoodebotPortConfig],
        pneumaticBanks: [GoodebotPneumaticPort] = [],
        imuPort: Int = 0,
        multiBrainProjectCount: Int = 1
    ) {
        let motorPorts = ports.filter { $0.deviceType == .motor }
        let driveMotors = motorPorts.filter { $0.group == .drive }

        self.init(
            leftDriveCount: 0,
            rightDriveCount: 0,
            genericDriveCount: driveMotors.count,
            intakeCount: motorPorts.filter { $0.group == .intake }.count,
            outakeCount: motorPorts.filter { $0.group == .outake }.count,
            sharedMotorCount: motorPorts.filter { $0.group == .shared }.count,
            ejectCount: motorPorts.filter { $0.group == .eject }.count,
            pneumaticBankCount: pneumaticBanks.count,
            imuCount: max(imuPort > 0 ? 1 : 0, ports.contains(where: { $0.deviceType == .sensor }) ? 1 : 0),
            adiLinkCount: 0,
            multiBrainProjectCount: multiBrainProjectCount
        )
    }

    public var hasDrive: Bool {
        leftDriveCount + rightDriveCount + genericDriveCount > 0
    }

    public var hasIntake: Bool {
        intakeCount + sharedMotorCount > 0
    }

    public var hasOutake: Bool {
        outakeCount + sharedMotorCount > 0
    }

    public var hasSharedMotor: Bool {
        sharedMotorCount > 0
    }

    public var hasEject: Bool {
        ejectCount > 0
    }

    public var hasPneumatics: Bool {
        pneumaticBankCount > 0
    }

    public var hasIMU: Bool {
        imuCount > 0
    }

    public var hasADILinks: Bool {
        adiLinkCount > 0
    }

    public var isMultiBrain: Bool {
        false
    }

    public var effectiveDriveMotorCount: Int {
        let explicit = leftDriveCount + rightDriveCount
        if explicit > 0 {
            return explicit
        }
        return genericDriveCount
    }

    public var driveDisplayLabel: String {
        let count = max(0, effectiveDriveMotorCount)
        return count > 0 ? "\(count)-Motor Drive" : "Drive Train"
    }

    public var suggestedLeftDriveSlots: Int {
        if leftDriveCount > 0 || rightDriveCount > 0 {
            return max(0, leftDriveCount)
        }
        let fallback = (genericDriveCount + 1) / 2
        return max(0, fallback)
    }

    public var suggestedRightDriveSlots: Int {
        if leftDriveCount > 0 || rightDriveCount > 0 {
            return max(0, rightDriveCount)
        }
        let fallback = genericDriveCount / 2
        return max(0, fallback)
    }

    public var driveProfile: GoodebotDriveProfile {
        GoodebotDriveProfile(capabilities: self)
    }

    public mutating func merge(_ other: GoodebotWorkspaceCapabilities) {
        leftDriveCount += other.leftDriveCount
        rightDriveCount += other.rightDriveCount
        genericDriveCount += other.genericDriveCount
        intakeCount += other.intakeCount
        outakeCount += other.outakeCount
        sharedMotorCount += other.sharedMotorCount
        ejectCount += other.ejectCount
        pneumaticBankCount += other.pneumaticBankCount
        imuCount += other.imuCount
        adiLinkCount += other.adiLinkCount
        multiBrainProjectCount = max(multiBrainProjectCount, other.multiBrainProjectCount)
    }

    public func supports(_ action: ControllerAction) -> Bool {
        switch action {
        case .intakeIn, .intakeOut:
            return hasIntake
        case .outakeOut, .outakeIn:
            return hasOutake
        case .ejecting:
            return hasEject
        case .sixWheelOn, .sixWheelOff:
            return hasDrive
        }
    }

    public func supports(_ action: PlannerControllerAction) -> Bool {
        switch action {
        case .intakeIn, .intakeOut:
            return hasIntake
        case .outakeOut, .outakeIn:
            return hasOutake
        case .recordStart, .recordSave, .saveSlot, .compToggle, .clearSlot, .playSlot, .nextSlot:
            return true
        }
    }

    public func supports(_ action: GoodebotBlueprintAutonAction) -> Bool {
        switch action {
        case .driveForward, .driveBackward, .turnLeft, .turnRight, .swingLeft, .swingRight, .driveToPoint, .turnToHeading, .arc, .arcToPoint:
            return hasDrive
        case .setPose:
            return true
        case .intakeIn, .intakeOut:
            return hasIntake
        case .outakeOut, .outakeIn:
            return hasOutake
        case .ejecting:
            return hasEject
        case .pneumaticOn, .pneumaticOff:
            return hasPneumatics
        case .wait:
            return true
        }
    }
}

public struct GoodebotDriveProfile: Codable {
    public var trackWidthInches: Double
    public var maxSpeedInchesPerSecond: Double
    public var bodyWidthInches: Double
    public var bodyLengthInches: Double
    public var collisionRadiusInches: Double
    public var intakeReachInches: Double
    public var outtakeReachInches: Double
    public var intakePickupRangeInches: Double
    public var outtakeScoreRangeInches: Double

    public init(
        trackWidthInches: Double,
        maxSpeedInchesPerSecond: Double,
        bodyWidthInches: Double,
        bodyLengthInches: Double,
        collisionRadiusInches: Double,
        intakeReachInches: Double,
        outtakeReachInches: Double,
        intakePickupRangeInches: Double,
        outtakeScoreRangeInches: Double
    ) {
        self.trackWidthInches = trackWidthInches
        self.maxSpeedInchesPerSecond = maxSpeedInchesPerSecond
        self.bodyWidthInches = bodyWidthInches
        self.bodyLengthInches = bodyLengthInches
        self.collisionRadiusInches = collisionRadiusInches
        self.intakeReachInches = intakeReachInches
        self.outtakeReachInches = outtakeReachInches
        self.intakePickupRangeInches = intakePickupRangeInches
        self.outtakeScoreRangeInches = outtakeScoreRangeInches
    }

    public init(capabilities: GoodebotWorkspaceCapabilities) {
        let driveMotorCount = max(2, capabilities.effectiveDriveMotorCount)
        let trackWidth = min(15.0, 10.2 + (Double(driveMotorCount) * 0.55))
        let bodyWidth = min(18.0, trackWidth + 2.6)
        let bodyLength = min(18.5, 11.2 + (Double(driveMotorCount) * 0.35) + (capabilities.hasIntake ? 0.7 : 0.0))
        let maxSpeed = min(74.0, max(42.0, 46.0 + (Double(driveMotorCount) * 3.2)))
        let intakeReach = max(4.8, min(7.4, (bodyLength / 2.0) - 0.9 + (capabilities.hasIntake ? 0.5 : 0.0)))
        let outtakeReach = max(4.6, min(7.0, (bodyLength / 2.0) - 1.0 + ((capabilities.hasOutake || capabilities.hasEject) ? 0.4 : 0.0)))
        let collisionRadius = max(5.4, min(8.2, max(bodyWidth, bodyLength) * 0.47))

        self.init(
            trackWidthInches: trackWidth,
            maxSpeedInchesPerSecond: maxSpeed,
            bodyWidthInches: bodyWidth,
            bodyLengthInches: bodyLength,
            collisionRadiusInches: collisionRadius,
            intakeReachInches: intakeReach,
            outtakeReachInches: outtakeReach,
            intakePickupRangeInches: max(5.2, intakeReach + 0.8),
            outtakeScoreRangeInches: max(5.0, outtakeReach + 0.5)
        )
    }
}

public enum ControllerButton: String, CaseIterable, Identifiable, Codable {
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

public enum DriveControlMode: String, CaseIterable, Identifiable, Codable {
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

public enum ControllerAction: String, CaseIterable, Identifiable, Codable {
    case intakeIn = "INTAKE_IN"
    case intakeOut = "INTAKE_OUT"
    case outakeOut = "OUTAKE_OUT"
    case outakeIn = "OUTAKE_IN"
    case ejecting = "EJECTING"
    case sixWheelOn = "SIX_WHEEL_ON"
    case sixWheelOff = "SIX_WHEEL_OFF"

    public var id: String { rawValue }

    public var displayName: String {
        displayName(mechanismLabels: .defaults)
    }

    public func displayName(
        mechanismLabels: GoodebotMechanismLabels = .defaults,
        driveMotorCount: Int = 0
    ) -> String {
        switch self {
        case .intakeIn:
            return "\(mechanismLabels.intake) Forward"
        case .intakeOut:
            return "\(mechanismLabels.intake) Reverse"
        case .outakeOut:
            return "\(mechanismLabels.outake) Forward"
        case .outakeIn:
            return "\(mechanismLabels.outake) Reverse"
        case .ejecting:
            return "\(mechanismLabels.eject) Activate"
        case .sixWheelOn:
            return driveMotorCount > 0 ? "\(driveMotorCount)-Motor Drive On" : "Drive On"
        case .sixWheelOff:
            return driveMotorCount > 0 ? "\(driveMotorCount)-Motor Drive Off" : "Drive Off"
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

public enum ControllerMappingProgram: String, CaseIterable, Identifiable, Codable {
    case goodebotSequence = "Goodebot Sequence"
    case autonPlanner = "Auton Planner"
    case basicBonkers = "Basic Bonkers"
    case imageSelector = "Image Selector"
    case portHealth = "Port Health"

    public var id: String { rawValue }
}

public enum GoodebotBlueprintAutonAction: String, CaseIterable, Identifiable, Codable {
    case driveForward = "DRIVE_FORWARD"
    case driveBackward = "DRIVE_BACKWARD"
    case turnLeft = "TURN_LEFT"
    case turnRight = "TURN_RIGHT"
    case swingLeft = "SWING_LEFT"
    case swingRight = "SWING_RIGHT"
    case setPose = "SET_POSE"
    case driveToPoint = "DRIVE_TO_POINT"
    case turnToHeading = "TURN_TO_HEADING"
    case arc = "ARC"
    case arcToPoint = "ARC_TO_POINT"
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
        displayName(mechanismLabels: .defaults)
    }

    public func displayName(mechanismLabels: GoodebotMechanismLabels = .defaults) -> String {
        switch self {
        case .driveForward:
            return "Drive Forward"
        case .driveBackward:
            return "Drive Backward"
        case .turnLeft:
            return "Turn Left"
        case .turnRight:
            return "Turn Right"
        case .swingLeft:
            return "Swing Left"
        case .swingRight:
            return "Swing Right"
        case .setPose:
            return "Set Pose"
        case .driveToPoint:
            return "Drive To Point"
        case .turnToHeading:
            return "Turn To Heading"
        case .arc:
            return "Arc"
        case .arcToPoint:
            return "Arc To Point"
        case .intakeIn:
            return "\(mechanismLabels.intake) Forward"
        case .intakeOut:
            return "\(mechanismLabels.intake) Reverse"
        case .outakeOut:
            return "\(mechanismLabels.outake) Forward"
        case .outakeIn:
            return "\(mechanismLabels.outake) Reverse"
        case .ejecting:
            return "\(mechanismLabels.eject) Activate"
        case .pneumaticOn:
            return "Pneumatic On"
        case .pneumaticOff:
            return "Pneumatic Off"
        case .wait:
            return "Wait"
        }
    }
}

public enum PlannerControllerAction: String, CaseIterable, Identifiable, Codable {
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
