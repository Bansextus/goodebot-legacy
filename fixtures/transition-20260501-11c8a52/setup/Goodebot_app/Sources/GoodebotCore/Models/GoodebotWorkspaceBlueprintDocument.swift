import Foundation

public struct GoodebotWorkspaceBlueprintDocument: Codable {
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

        public init(
            action: String,
            folderID: UUID? = nil,
            driveDistanceInches: Double,
            motorSpeed: Int,
            turnDegrees: Double,
            mechanismDurationMs: Int,
            waitDurationMs: Int
        ) {
            self.action = action
            self.folderID = folderID
            self.driveDistanceInches = driveDistanceInches
            self.motorSpeed = motorSpeed
            self.turnDegrees = turnDegrees
            self.mechanismDurationMs = mechanismDurationMs
            self.waitDurationMs = waitDurationMs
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
        public var driveDistanceScale: Double
        public var turnScale: Double
        public var maxAccel: Double
        public var brakeStrength: Double

        public init(
            robotWeightPounds: Double,
            driveDistanceScale: Double,
            turnScale: Double,
            maxAccel: Double,
            brakeStrength: Double
        ) {
            self.robotWeightPounds = robotWeightPounds
            self.driveDistanceScale = driveDistanceScale
            self.turnScale = turnScale
            self.maxAccel = maxAccel
            self.brakeStrength = brakeStrength
        }

        public init(profile: GoodebotAutonTuningProfile = .defaults) {
            let sanitized = profile.sanitized()
            self.init(
                robotWeightPounds: sanitized.robotWeightPounds,
                driveDistanceScale: sanitized.driveDistanceScale,
                turnScale: sanitized.turnScale,
                maxAccel: sanitized.maxAccel,
                brakeStrength: sanitized.brakeStrength
            )
        }

        public var profile: GoodebotAutonTuningProfile {
            GoodebotAutonTuningProfile(
                robotWeightPounds: robotWeightPounds,
                driveDistanceScale: driveDistanceScale,
                turnScale: turnScale,
                maxAccel: maxAccel,
                brakeStrength: brakeStrength
            )
            .sanitized()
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

    private enum CodingKeys: String, CodingKey {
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
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        workspaceName = try container.decode(String.self, forKey: .workspaceName)
        gameProfile = try container.decodeIfPresent(GameProfileSeed.self, forKey: .gameProfile)
            ?? GameProfileSeed(
                id: GoodebotWorkspaceGameProfile.genericV5.id,
                displayName: GoodebotWorkspaceGameProfile.genericV5.displayName,
                fieldPresetID: GoodebotWorkspaceGameProfile.genericV5.fieldPresetID
            )
        ports = try container.decode([PortSeed].self, forKey: .ports)
        pneumaticBanks = try container.decodeIfPresent([String].self, forKey: .pneumaticBanks) ?? []
        mechanismLabels = try container.decodeIfPresent(MechanismLabelSeed.self, forKey: .mechanismLabels)
            ?? MechanismLabelSeed(
                intake: GoodebotMechanismLabels.defaults.intake,
                outake: GoodebotMechanismLabels.defaults.outake,
                eject: GoodebotMechanismLabels.defaults.eject
            )
        sharedMotorBindings = try container.decodeIfPresent([SharedMotorBindingSeed].self, forKey: .sharedMotorBindings) ?? []
        modules = try container.decode(ModuleSeed.self, forKey: .modules)
        _ = try container.decodeIfPresent(String.self, forKey: .setupMode)
        setupMode = GoodebotSetupMode.standard.rawValue
        _ = try container.decodeIfPresent(Int.self, forKey: .multiBrainCount)
        multiBrainCount = 1
        runtime = try container.decode(String.self, forKey: .runtime)
        imuPort = try container.decode(Int.self, forKey: .imuPort)
        driveMode = try container.decode(String.self, forKey: .driveMode)
        driveInverted = try container.decode(Bool.self, forKey: .driveInverted)
        driveLeftPorts = try container.decode([Int].self, forKey: .driveLeftPorts)
        driveRightPorts = try container.decode([Int].self, forKey: .driveRightPorts)
        controllerMapping = try container.decode([String: String].self, forKey: .controllerMapping)
        autonSlots = try container.decodeIfPresent([AutonSlotSeed].self, forKey: .autonSlots) ?? []
        autonFolders = try container.decodeIfPresent([AutonFolderSeed].self, forKey: .autonFolders) ?? []
        autonSequence = try container.decode([AutonStepSeed].self, forKey: .autonSequence)
        autonTuning = try container.decodeIfPresent(AutonTuningSeed.self, forKey: .autonTuning)
            ?? AutonTuningSeed(profile: .defaults)
        operatorButtons = try container.decodeIfPresent([OperatorButtonSeed].self, forKey: .operatorButtons) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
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
    }

    public init(blueprint: GoodebotWorkspaceBlueprint) {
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
                waitDurationMs: $0.waitDurationMs
            )
        }
        autonTuning = AutonTuningSeed(profile: blueprint.autonTuning)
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
                waitDurationMs: $0.waitDurationMs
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
            operatorButtons: buttons
        )
    }
}
