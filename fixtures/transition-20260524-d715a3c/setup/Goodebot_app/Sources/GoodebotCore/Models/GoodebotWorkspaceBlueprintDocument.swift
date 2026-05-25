import Foundation

public struct GoodebotWorkspaceBlueprintDocument: Codable {
    public static let currentSchemaVersion = 2

    // Small seed structs keep saved JSON stable even while richer in-memory models evolve.
    public struct GameProfileSeed: Codable {
        public var id: String
        public var displayName: String
        public var fieldPresetID: String

        public init(id: String, displayName: String, fieldPresetID: String) {
            self.id = id
            self.displayName = displayName
            self.fieldPresetID = fieldPresetID
        }
    }

    public struct PortSeed: Codable {
        public var port: Int
        public var deviceType: String
        public var reversed: Bool
        public var power: Int
        public var group: String
        public var sharedIntakeReversed: Bool?
        public var sharedOutakeReversed: Bool?

        public init(
            port: Int,
            deviceType: String,
            reversed: Bool,
            power: Int,
            group: String,
            sharedIntakeReversed: Bool? = nil,
            sharedOutakeReversed: Bool? = nil
        ) {
            self.port = port
            self.deviceType = deviceType
            self.reversed = reversed
            self.power = power
            self.group = group
            self.sharedIntakeReversed = sharedIntakeReversed
            self.sharedOutakeReversed = sharedOutakeReversed
        }
    }

    public struct ModuleSeed: Codable {
        public var includeAutonPlanner: Bool
        public var includeImageSelector: Bool
        public var includePortDiagnostics: Bool

        public init(includeAutonPlanner: Bool, includeImageSelector: Bool, includePortDiagnostics: Bool) {
            self.includeAutonPlanner = includeAutonPlanner
            self.includeImageSelector = includeImageSelector
            self.includePortDiagnostics = includePortDiagnostics
        }
    }

    public struct SharedMotorBindingSeed: Codable {
        public var sharedPort: Int
        public var targetGroupID: String
        public var targetGroupTitle: String
        public var targetSlot: String
        public var reversed: Bool

        public init(
            sharedPort: Int,
            targetGroupID: String,
            targetGroupTitle: String,
            targetSlot: String,
            reversed: Bool
        ) {
            self.sharedPort = sharedPort
            self.targetGroupID = targetGroupID
            self.targetGroupTitle = targetGroupTitle
            self.targetSlot = targetSlot
            self.reversed = reversed
        }
    }

    public struct MechanismLabelSeed: Codable {
        public var intake: String
        public var outake: String
        public var eject: String

        public init(intake: String, outake: String, eject: String) {
            self.intake = intake
            self.outake = outake
            self.eject = eject
        }
    }

    public struct AutonStepSeed: Codable {
        public var action: String
        public var folderID: UUID?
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

        private enum CodingKeys: String, CodingKey {
            case action
            case folderID
            case driveDistanceInches
            case motorSpeed
            case turnDegrees
            case mechanismDurationMs
            case waitDurationMs
            case targetXInches
            case targetYInches
            case targetHeadingDegrees
            case arcRadiusInches
            case arcDegrees
            case arcClockwise
        }

        public init(
            action: String,
            folderID: UUID? = nil,
            driveDistanceInches: Double,
            motorSpeed: Int,
            turnDegrees: Double,
            mechanismDurationMs: Int,
            waitDurationMs: Int,
            targetXInches: Double = 36,
            targetYInches: Double = 36,
            targetHeadingDegrees: Double = 0,
            arcRadiusInches: Double = 18,
            arcDegrees: Double = 90,
            arcClockwise: Bool = true
        ) {
            self.action = action
            self.folderID = folderID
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

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            action = try container.decode(String.self, forKey: .action)
            folderID = try container.decodeIfPresent(UUID.self, forKey: .folderID)
            driveDistanceInches = try container.decodeIfPresent(Double.self, forKey: .driveDistanceInches) ?? 24
            motorSpeed = try container.decodeIfPresent(Int.self, forKey: .motorSpeed) ?? 90
            turnDegrees = try container.decodeIfPresent(Double.self, forKey: .turnDegrees) ?? 90
            mechanismDurationMs = try container.decodeIfPresent(Int.self, forKey: .mechanismDurationMs) ?? 320
            waitDurationMs = try container.decodeIfPresent(Int.self, forKey: .waitDurationMs) ?? 350
            targetXInches = try container.decodeIfPresent(Double.self, forKey: .targetXInches) ?? 36
            targetYInches = try container.decodeIfPresent(Double.self, forKey: .targetYInches) ?? 36
            targetHeadingDegrees = try container.decodeIfPresent(Double.self, forKey: .targetHeadingDegrees) ?? 0
            arcRadiusInches = try container.decodeIfPresent(Double.self, forKey: .arcRadiusInches) ?? 18
            arcDegrees = try container.decodeIfPresent(Double.self, forKey: .arcDegrees) ?? 90
            arcClockwise = try container.decodeIfPresent(Bool.self, forKey: .arcClockwise) ?? true
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(action, forKey: .action)
            try container.encodeIfPresent(folderID, forKey: .folderID)
            try container.encode(driveDistanceInches, forKey: .driveDistanceInches)
            try container.encode(motorSpeed, forKey: .motorSpeed)
            try container.encode(turnDegrees, forKey: .turnDegrees)
            try container.encode(mechanismDurationMs, forKey: .mechanismDurationMs)
            try container.encode(waitDurationMs, forKey: .waitDurationMs)
            try container.encode(targetXInches, forKey: .targetXInches)
            try container.encode(targetYInches, forKey: .targetYInches)
            try container.encode(targetHeadingDegrees, forKey: .targetHeadingDegrees)
            try container.encode(arcRadiusInches, forKey: .arcRadiusInches)
            try container.encode(arcDegrees, forKey: .arcDegrees)
            try container.encode(arcClockwise, forKey: .arcClockwise)
        }
    }

    public struct AutonFolderSeed: Codable {
        public var id: UUID
        public var name: String
        public var isEnabled: Bool

        public init(
            id: UUID,
            name: String,
            isEnabled: Bool
        ) {
            self.id = id
            self.name = name
            self.isEnabled = isEnabled
        }

        public init(folder: GoodebotAutonFolder) {
            self.init(id: folder.id, name: folder.name, isEnabled: folder.isEnabled)
        }

        public var folder: GoodebotAutonFolder {
            GoodebotAutonFolder(id: id, name: name, isEnabled: isEnabled)
        }
    }

    public struct AutonSlotSeed: Codable {
        public var number: Int
        public var name: String
        public var isEnabled: Bool

        public init(
            number: Int,
            name: String,
            isEnabled: Bool
        ) {
            self.number = number
            self.name = name
            self.isEnabled = isEnabled
        }

        public init(slot: GoodebotAutonSlot) {
            self.init(number: slot.number, name: slot.name, isEnabled: slot.isEnabled)
        }

        public var slot: GoodebotAutonSlot {
            GoodebotAutonSlot(number: number, name: name, isEnabled: isEnabled)
        }
    }

    public struct AutonTuningSeed: Codable {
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
            robotWeightPounds: Double,
            wheelDiameterInches: Double,
            driveGearRatio: Double,
            trackWidthInches: Double,
            driveDistanceScale: Double,
            turnScale: Double,
            maxAccel: Double,
            brakeStrength: Double,
            driveKP: Double,
            driveKI: Double,
            driveKD: Double,
            turnKP: Double,
            turnKI: Double,
            turnKD: Double,
            headingHoldKP: Double,
            driftCorrection: Double,
            leftDriveBias: Double,
            rightDriveBias: Double,
            settleErrorInches: Double,
            settleErrorDegrees: Double,
            settleTimeMs: Int,
            timeoutMs: Int,
            slewRate: Double,
            driveCurve: Double,
            turnCurve: Double,
            enableOdometry: Bool,
            odomLookaheadInches: Double,
            odomBoomerangDLead: Double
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

        public init(profile: GoodebotAutonTuningProfile = .defaults) {
            let sanitized = profile.sanitized()
            self.init(
                robotWeightPounds: sanitized.robotWeightPounds,
                wheelDiameterInches: sanitized.wheelDiameterInches,
                driveGearRatio: sanitized.driveGearRatio,
                trackWidthInches: sanitized.trackWidthInches,
                driveDistanceScale: sanitized.driveDistanceScale,
                turnScale: sanitized.turnScale,
                maxAccel: sanitized.maxAccel,
                brakeStrength: sanitized.brakeStrength,
                driveKP: sanitized.driveKP,
                driveKI: sanitized.driveKI,
                driveKD: sanitized.driveKD,
                turnKP: sanitized.turnKP,
                turnKI: sanitized.turnKI,
                turnKD: sanitized.turnKD,
                headingHoldKP: sanitized.headingHoldKP,
                driftCorrection: sanitized.driftCorrection,
                leftDriveBias: sanitized.leftDriveBias,
                rightDriveBias: sanitized.rightDriveBias,
                settleErrorInches: sanitized.settleErrorInches,
                settleErrorDegrees: sanitized.settleErrorDegrees,
                settleTimeMs: sanitized.settleTimeMs,
                timeoutMs: sanitized.timeoutMs,
                slewRate: sanitized.slewRate,
                driveCurve: sanitized.driveCurve,
                turnCurve: sanitized.turnCurve,
                enableOdometry: sanitized.enableOdometry,
                odomLookaheadInches: sanitized.odomLookaheadInches,
                odomBoomerangDLead: sanitized.odomBoomerangDLead
            )
        }

        public var profile: GoodebotAutonTuningProfile {
            GoodebotAutonTuningProfile(
                robotWeightPounds: robotWeightPounds,
                wheelDiameterInches: wheelDiameterInches,
                driveGearRatio: driveGearRatio,
                trackWidthInches: trackWidthInches,
                driveDistanceScale: driveDistanceScale,
                turnScale: turnScale,
                maxAccel: maxAccel,
                brakeStrength: brakeStrength,
                driveKP: driveKP,
                driveKI: driveKI,
                driveKD: driveKD,
                turnKP: turnKP,
                turnKI: turnKI,
                turnKD: turnKD,
                headingHoldKP: headingHoldKP,
                driftCorrection: driftCorrection,
                leftDriveBias: leftDriveBias,
                rightDriveBias: rightDriveBias,
                settleErrorInches: settleErrorInches,
                settleErrorDegrees: settleErrorDegrees,
                settleTimeMs: settleTimeMs,
                timeoutMs: timeoutMs,
                slewRate: slewRate,
                driveCurve: driveCurve,
                turnCurve: turnCurve,
                enableOdometry: enableOdometry,
                odomLookaheadInches: odomLookaheadInches,
                odomBoomerangDLead: odomBoomerangDLead
            )
            .sanitized()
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
    }

    public struct OperatorButtonSeed: Codable {
        public struct BlockSeed: Codable {
            public var kind: String
            public var action: String
            public var value: Double
            public var argument: String?

            public init(
                kind: String,
                action: String,
                value: Double,
                argument: String? = nil
            ) {
                self.kind = kind
                self.action = action
                self.value = value
                self.argument = argument
            }
        }

        public var title: String
        public var actionKind: String?
        public var action: String
        public var value: Double
        public var argument: String?
        public var positionX: Double?
        public var positionY: Double?
        public var width: Double?
        public var height: Double?
        public var tintHex: String?
        public var blocks: [BlockSeed]?

        public init(
            title: String,
            actionKind: String? = nil,
            action: String,
            value: Double,
            argument: String? = nil,
            positionX: Double? = nil,
            positionY: Double? = nil,
            width: Double? = nil,
            height: Double? = nil,
            tintHex: String? = nil,
            blocks: [BlockSeed]? = nil
        ) {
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

    public var schemaVersion: Int
    public var migratedFromSchemaVersion: Int?
    public var workspaceName: String
    public var gameProfile: GameProfileSeed
    public var ports: [PortSeed]
    public var pneumaticBanks: [String]
    public var mechanismLabels: MechanismLabelSeed
    public var sharedMotorBindings: [SharedMotorBindingSeed]
    public var modules: ModuleSeed
    public var setupMode: String
    public var multiBrainCount: Int
    public var runtime: String
    public var imuPort: Int
    public var driveMode: String
    public var driveInverted: Bool
    public var driveLeftPorts: [Int]
    public var driveRightPorts: [Int]
    public var controllerMapping: [String: String]
    public var autonSlots: [AutonSlotSeed]
    public var autonFolders: [AutonFolderSeed]
    public var autonSequence: [AutonStepSeed]
    public var autonTuning: AutonTuningSeed
    public var operatorButtons: [OperatorButtonSeed]
    public var robotBuilder: GoodebotRobotBuilderModel

    private enum CodingKeys: String, CodingKey {
        case schemaVersion
        case migratedFromSchemaVersion
        case workspaceName
        case gameProfile
        case ports
        case pneumaticBanks
        case mechanismLabels
        case sharedMotorBindings
        case modules
        case setupMode
        case multiBrainCount
        case runtime
        case imuPort
        case driveMode
        case driveInverted
        case driveLeftPorts
        case driveRightPorts
        case controllerMapping
        case autonSlots
        case autonFolders
        case autonSequence
        case autonTuning
        case operatorButtons
        case robotBuilder
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // Reject unrelated JSON before legacy defaults are applied; otherwise any JSON could look like a blank profile.
        let hasGoodebotProfileShape = [
            .schemaVersion,
            .workspaceName,
            .ports,
            .runtime,
            .robotBuilder,
            .gameProfile,
            .modules
        ].contains { container.contains($0) }
        guard hasGoodebotProfileShape else {
            throw DecodingError.dataCorruptedError(
                forKey: .workspaceName,
                in: container,
                debugDescription: "JSON does not look like a Goodebot profile."
            )
        }
        let decodedSchemaVersion = GoodebotProfileLegacyMigrator.storedSchemaVersion(
            try container.decodeIfPresent(Int.self, forKey: .schemaVersion)
        )
        schemaVersion = Self.currentSchemaVersion
        migratedFromSchemaVersion = GoodebotProfileLegacyMigrator.migratedFromVersion(decodedSchemaVersion)

        // Missing fields are filled from defaults so old profile files survive app upgrades.
        workspaceName = GoodebotProfileLegacyMigrator.normalizedWorkspaceName(
            try container.decodeIfPresent(String.self, forKey: .workspaceName)
        )
        gameProfile = try container.decodeIfPresent(GameProfileSeed.self, forKey: .gameProfile)
            ?? GameProfileSeed(
                id: GoodebotWorkspaceGameProfile.genericV5.id,
                displayName: GoodebotWorkspaceGameProfile.genericV5.displayName,
                fieldPresetID: GoodebotWorkspaceGameProfile.genericV5.fieldPresetID
            )
        ports = try container.decodeIfPresent([PortSeed].self, forKey: .ports) ?? Self.defaultPortSeeds()
        pneumaticBanks = try container.decodeIfPresent([String].self, forKey: .pneumaticBanks) ?? []
        mechanismLabels = try container.decodeIfPresent(MechanismLabelSeed.self, forKey: .mechanismLabels)
            ?? MechanismLabelSeed(
                intake: GoodebotMechanismLabels.defaults.intake,
                outake: GoodebotMechanismLabels.defaults.outake,
                eject: GoodebotMechanismLabels.defaults.eject
            )
        sharedMotorBindings = try container.decodeIfPresent([SharedMotorBindingSeed].self, forKey: .sharedMotorBindings) ?? []
        modules = try container.decodeIfPresent(ModuleSeed.self, forKey: .modules) ?? Self.defaultModuleSeed()
        _ = try container.decodeIfPresent(String.self, forKey: .setupMode)
        setupMode = GoodebotSetupMode.standard.rawValue
        _ = try container.decodeIfPresent(Int.self, forKey: .multiBrainCount)
        multiBrainCount = 1
        runtime = try container.decodeIfPresent(String.self, forKey: .runtime) ?? GoodebotRuntime.goodebot.rawValue
        imuPort = try container.decodeIfPresent(Int.self, forKey: .imuPort) ?? 11
        driveMode = try container.decodeIfPresent(String.self, forKey: .driveMode) ?? DriveControlMode.tank.rawValue
        driveInverted = try container.decodeIfPresent(Bool.self, forKey: .driveInverted) ?? true
        driveLeftPorts = try container.decodeIfPresent([Int].self, forKey: .driveLeftPorts) ?? []
        driveRightPorts = try container.decodeIfPresent([Int].self, forKey: .driveRightPorts) ?? []
        controllerMapping = try container.decodeIfPresent([String: String].self, forKey: .controllerMapping) ?? [:]
        autonSlots = try container.decodeIfPresent([AutonSlotSeed].self, forKey: .autonSlots) ?? []
        autonFolders = try container.decodeIfPresent([AutonFolderSeed].self, forKey: .autonFolders) ?? []
        autonSequence = try container.decodeIfPresent([AutonStepSeed].self, forKey: .autonSequence) ?? Self.defaultAutonSequenceSeeds()
        autonTuning = try container.decodeIfPresent(AutonTuningSeed.self, forKey: .autonTuning)
            ?? AutonTuningSeed(profile: .defaults)
        operatorButtons = try container.decodeIfPresent([OperatorButtonSeed].self, forKey: .operatorButtons) ?? []
        robotBuilder = try container.decodeIfPresent(GoodebotRobotBuilderModel.self, forKey: .robotBuilder)
            ?? GoodebotRobotBuilderModel()
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(Self.currentSchemaVersion, forKey: .schemaVersion)
        try container.encodeIfPresent(migratedFromSchemaVersion, forKey: .migratedFromSchemaVersion)
        try container.encode(workspaceName, forKey: .workspaceName)
        try container.encode(gameProfile, forKey: .gameProfile)
        try container.encode(ports, forKey: .ports)
        try container.encode(pneumaticBanks, forKey: .pneumaticBanks)
        try container.encode(mechanismLabels, forKey: .mechanismLabels)
        try container.encode(sharedMotorBindings, forKey: .sharedMotorBindings)
        try container.encode(modules, forKey: .modules)
        try container.encode(GoodebotSetupMode.standard.rawValue, forKey: .setupMode)
        try container.encode(1, forKey: .multiBrainCount)
        try container.encode(runtime, forKey: .runtime)
        try container.encode(imuPort, forKey: .imuPort)
        try container.encode(driveMode, forKey: .driveMode)
        try container.encode(driveInverted, forKey: .driveInverted)
        try container.encode(driveLeftPorts, forKey: .driveLeftPorts)
        try container.encode(driveRightPorts, forKey: .driveRightPorts)
        try container.encode(controllerMapping, forKey: .controllerMapping)
        try container.encode(autonSlots, forKey: .autonSlots)
        try container.encode(autonFolders, forKey: .autonFolders)
        try container.encode(autonSequence, forKey: .autonSequence)
        try container.encode(autonTuning, forKey: .autonTuning)
        try container.encode(operatorButtons, forKey: .operatorButtons)
        try container.encode(robotBuilder, forKey: .robotBuilder)
    }

    public init(blueprint: GoodebotWorkspaceBlueprint) {
        schemaVersion = Self.currentSchemaVersion
        migratedFromSchemaVersion = nil
        workspaceName = blueprint.workspaceName
        gameProfile = GameProfileSeed(
            id: blueprint.gameProfile.id,
            displayName: blueprint.gameProfile.displayName,
            fieldPresetID: blueprint.gameProfile.fieldPresetID
        )
        ports = blueprint.ports.map {
            PortSeed(
                port: $0.port,
                deviceType: $0.deviceType.rawValue,
                reversed: $0.reversed,
                power: $0.power,
                group: $0.group.rawValue,
                sharedIntakeReversed: $0.group == .shared ? $0.sharedIntakeReversed : nil,
                sharedOutakeReversed: $0.group == .shared ? $0.sharedOutakeReversed : nil
            )
        }
        pneumaticBanks = blueprint.pneumaticBanks.map(\.rawValue)
        mechanismLabels = MechanismLabelSeed(
            intake: blueprint.mechanismLabels.intake,
            outake: blueprint.mechanismLabels.outake,
            eject: blueprint.mechanismLabels.eject
        )
        sharedMotorBindings = blueprint.sharedMotorBindings.map {
            SharedMotorBindingSeed(
                sharedPort: $0.sharedPort,
                targetGroupID: $0.targetGroupID,
                targetGroupTitle: $0.targetGroupTitle,
                targetSlot: $0.targetSlot.rawValue,
                reversed: $0.reversed
            )
        }
        modules = ModuleSeed(
            includeAutonPlanner: blueprint.modules.includeAutonPlanner,
            includeImageSelector: blueprint.modules.includeImageSelector,
            includePortDiagnostics: blueprint.modules.includePortDiagnostics
        )
        setupMode = GoodebotSetupMode.standard.rawValue
        multiBrainCount = 1
        runtime = blueprint.runtime.rawValue
        imuPort = blueprint.imuPort
        driveMode = blueprint.driveMode.rawValue
        driveInverted = blueprint.driveInverted
        driveLeftPorts = blueprint.driveLeftPorts
        driveRightPorts = blueprint.driveRightPorts
        controllerMapping = Dictionary(uniqueKeysWithValues: blueprint.controllerMapping.map { ($0.key.rawValue, $0.value.rawValue) })
        autonSlots = blueprint.effectiveAutonSlots.map(AutonSlotSeed.init(slot:))
        autonFolders = blueprint.effectiveAutonFolders.map(AutonFolderSeed.init(folder:))
        autonSequence = blueprint.autonSequence.map {
            AutonStepSeed(
                action: $0.action.rawValue,
                folderID: $0.folderID,
                driveDistanceInches: $0.driveDistanceInches,
                motorSpeed: $0.motorSpeed,
                turnDegrees: $0.turnDegrees,
                mechanismDurationMs: $0.mechanismDurationMs,
                waitDurationMs: $0.waitDurationMs,
                targetXInches: $0.targetXInches,
                targetYInches: $0.targetYInches,
                targetHeadingDegrees: $0.targetHeadingDegrees,
                arcRadiusInches: $0.arcRadiusInches,
                arcDegrees: $0.arcDegrees,
                arcClockwise: $0.arcClockwise
            )
        }
        autonTuning = AutonTuningSeed(profile: blueprint.autonTuning)
        robotBuilder = blueprint.robotBuilder
        operatorButtons = blueprint.operatorButtons.map {
            OperatorButtonSeed(
                title: $0.title,
                actionKind: $0.actionKind.rawValue,
                action: $0.action.rawValue,
                value: $0.value,
                argument: $0.argument,
                positionX: $0.positionX,
                positionY: $0.positionY,
                width: $0.width,
                height: $0.height,
                tintHex: $0.tintHex,
                blocks: $0.blocks.map { block in
                    OperatorButtonSeed.BlockSeed(
                        kind: block.kind.rawValue,
                        action: block.action.rawValue,
                        value: block.value,
                        argument: block.argument
                    )
                }
            )
        }
    }

    private static func defaultPortSeeds() -> [PortSeed] {
        (1...21).map { port in
            let config = GoodebotPortConfig.defaults(port: port)
            return PortSeed(
                port: config.port,
                deviceType: config.deviceType.rawValue,
                reversed: config.reversed,
                power: config.power,
                group: config.group.rawValue,
                sharedIntakeReversed: config.sharedIntakeReversed,
                sharedOutakeReversed: config.sharedOutakeReversed
            )
        }
    }

    private static func defaultModuleSeed() -> ModuleSeed {
        let modules = GoodebotModuleSelection()
        return ModuleSeed(
            includeAutonPlanner: modules.includeAutonPlanner,
            includeImageSelector: modules.includeImageSelector,
            includePortDiagnostics: modules.includePortDiagnostics
        )
    }

    private static func defaultAutonSequenceSeeds() -> [AutonStepSeed] {
        [
            AutonStepSeed(
                action: GoodebotBlueprintAutonAction.driveForward.rawValue,
                driveDistanceInches: 24,
                motorSpeed: 90,
                turnDegrees: 90,
                mechanismDurationMs: 320,
                waitDurationMs: 350
            ),
            AutonStepSeed(
                action: GoodebotBlueprintAutonAction.wait.rawValue,
                driveDistanceInches: 24,
                motorSpeed: 90,
                turnDegrees: 90,
                mechanismDurationMs: 320,
                waitDurationMs: 350
            )
        ]
    }

    public func makeBlueprint() -> GoodebotWorkspaceBlueprint {
        let portConfigs = ports.map { seed in
            var config = GoodebotPortConfig.defaults(port: seed.port)
            config.deviceType = GoodebotDeviceType(rawValue: seed.deviceType) ?? .none
            config.reversed = seed.reversed
            config.power = seed.power
            config.group = GoodebotMotorGroup(rawValue: seed.group) ?? .other
            config.sharedIntakeReversed = seed.sharedIntakeReversed ?? seed.reversed
            config.sharedOutakeReversed = seed.sharedOutakeReversed ?? seed.reversed
            return config
        }

        let moduleSelection = GoodebotModuleSelection(
            includeAutonPlanner: modules.includeAutonPlanner,
            includeImageSelector: modules.includeImageSelector,
            includePortDiagnostics: modules.includePortDiagnostics
        )

        let decodedSharedBindings = GoodebotSharedMotorBinding.normalized(
            sharedMotorBindings.compactMap { seed in
                guard let targetSlot = GoodebotSharedMotorBindingSlot(rawValue: seed.targetSlot) else {
                    return nil
                }
                return GoodebotSharedMotorBinding(
                    sharedPort: seed.sharedPort,
                    targetGroupID: seed.targetGroupID,
                    targetGroupTitle: seed.targetGroupTitle,
                    targetSlot: targetSlot,
                    reversed: seed.reversed
                )
            }
        )

        let mapping: [ControllerAction: ControllerButton] = Dictionary(
            uniqueKeysWithValues: controllerMapping.compactMap { key, value in
                guard let action = ControllerAction(rawValue: key),
                      let button = ControllerButton(rawValue: value) else {
                    return nil
                }
                return (action, button)
            }
        )

        let steps = autonSequence.map {
            GoodebotBlueprintAutonStep(
                folderID: $0.folderID,
                action: GoodebotBlueprintAutonAction(rawValue: $0.action) ?? .wait,
                driveDistanceInches: $0.driveDistanceInches,
                motorSpeed: $0.motorSpeed,
                turnDegrees: $0.turnDegrees,
                mechanismDurationMs: $0.mechanismDurationMs,
                waitDurationMs: $0.waitDurationMs,
                targetXInches: $0.targetXInches,
                targetYInches: $0.targetYInches,
                targetHeadingDegrees: $0.targetHeadingDegrees,
                arcRadiusInches: $0.arcRadiusInches,
                arcDegrees: $0.arcDegrees,
                arcClockwise: $0.arcClockwise
            )
        }

        let buttons: [GoodebotOperatorButtonBlueprint] = operatorButtons.map {
            let blocks = ($0.blocks ?? []).map { block in
                GoodebotScreenCodeBlock(
                    kind: GoodebotScreenCodeBlockKind(rawValue: block.kind) ?? .runBlueprintAction,
                    action: GoodebotBlueprintAutonAction(rawValue: block.action) ?? .wait,
                    value: block.value,
                    argument: block.argument ?? ""
                )
            }
            return GoodebotOperatorButtonBlueprint(
                title: $0.title,
                actionKind: GoodebotScreenButtonActionKind(rawValue: $0.actionKind ?? "") ?? .runBlueprintAction,
                action: GoodebotBlueprintAutonAction(rawValue: $0.action) ?? .wait,
                value: $0.value,
                argument: $0.argument ?? "",
                positionX: $0.positionX ?? 0.20,
                positionY: $0.positionY ?? 0.20,
                width: $0.width ?? 0.26,
                height: $0.height ?? 0.16,
                tintHex: $0.tintHex ?? "",
                blocks: blocks
            )
        }

        let resolvedRobotBuilder: GoodebotRobotBuilderModel
        if robotBuilder.motors.isEmpty && robotBuilder.sensors.isEmpty && robotBuilder.pneumatics.isEmpty && robotBuilder.importReport.isEmpty {
            // Older profiles did not store Robot Builder state, so rebuild it from legacy port fields.
            resolvedRobotBuilder = GoodebotRobotBuilderModel.legacy(
                workspaceName: workspaceName,
                ports: portConfigs,
                pneumaticBanks: pneumaticBanks.compactMap(GoodebotPneumaticPort.from(string:)),
                mechanismLabels: GoodebotMechanismLabels(
                    intake: mechanismLabels.intake,
                    outake: mechanismLabels.outake,
                    eject: mechanismLabels.eject
                ),
                imuPort: imuPort,
                driveMode: DriveControlMode(rawValue: driveMode) ?? .tank,
                autonTuning: autonTuning.profile
            )
        } else {
            resolvedRobotBuilder = robotBuilder
        }

        return GoodebotWorkspaceBlueprint(
            workspaceName: workspaceName,
            gameProfile: GoodebotWorkspaceGameProfile(
                id: gameProfile.id,
                displayName: gameProfile.displayName,
                fieldPresetID: gameProfile.fieldPresetID
            ),
            ports: portConfigs,
            pneumaticBanks: pneumaticBanks.compactMap(GoodebotPneumaticPort.from(string:)),
            mechanismLabels: GoodebotMechanismLabels(
                intake: mechanismLabels.intake,
                outake: mechanismLabels.outake,
                eject: mechanismLabels.eject
            ),
            sharedMotorBindings: decodedSharedBindings,
            modules: moduleSelection,
            setupMode: .standard,
            multiBrainCount: 1,
            runtime: GoodebotRuntime(storedValue: runtime) ?? .goodebot,
            imuPort: imuPort,
            driveMode: DriveControlMode(rawValue: driveMode) ?? .tank,
            driveInverted: driveInverted,
            driveLeftPorts: driveLeftPorts,
            driveRightPorts: driveRightPorts,
            controllerMapping: mapping,
            autonSlots: autonSlots.map(\.slot),
            autonFolders: autonFolders.map(\.folder),
            autonSequence: steps,
            autonTuning: autonTuning.profile,
            operatorButtons: buttons,
            robotBuilder: resolvedRobotBuilder
        )
    }
}
