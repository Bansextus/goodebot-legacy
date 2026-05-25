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

        public init(port: Int, deviceType: String, reversed: Bool, power: Int, group: String) {
            self.port = port
            self.deviceType = deviceType
            self.reversed = reversed
            self.power = power
            self.group = group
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
        public var driveDistanceInches: Double
        public var motorSpeed: Int
        public var turnDegrees: Double
        public var mechanismDurationMs: Int
        public var waitDurationMs: Int

        public init(
            action: String,
            driveDistanceInches: Double,
            motorSpeed: Int,
            turnDegrees: Double,
            mechanismDurationMs: Int,
            waitDurationMs: Int
        ) {
            self.action = action
            self.driveDistanceInches = driveDistanceInches
            self.motorSpeed = motorSpeed
            self.turnDegrees = turnDegrees
            self.mechanismDurationMs = mechanismDurationMs
            self.waitDurationMs = waitDurationMs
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
    public var autonSequence: [AutonStepSeed]
    public var operatorButtons: [OperatorButtonSeed]

    private enum CodingKeys: String, CodingKey {
        case workspaceName
        case gameProfile
        case ports
        case pneumaticBanks
        case mechanismLabels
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
        case autonSequence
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
        autonSequence = try container.decode([AutonStepSeed].self, forKey: .autonSequence)
        operatorButtons = try container.decodeIfPresent([OperatorButtonSeed].self, forKey: .operatorButtons) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(workspaceName, forKey: .workspaceName)
        try container.encode(gameProfile, forKey: .gameProfile)
        try container.encode(ports, forKey: .ports)
        try container.encode(pneumaticBanks, forKey: .pneumaticBanks)
        try container.encode(mechanismLabels, forKey: .mechanismLabels)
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
        try container.encode(autonSequence, forKey: .autonSequence)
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
                group: $0.group.rawValue
            )
        }
        pneumaticBanks = blueprint.pneumaticBanks.map(\.rawValue)
        mechanismLabels = MechanismLabelSeed(
            intake: blueprint.mechanismLabels.intake,
            outake: blueprint.mechanismLabels.outake,
            eject: blueprint.mechanismLabels.eject
        )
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
        autonSequence = blueprint.autonSequence.map {
            AutonStepSeed(
                action: $0.action.rawValue,
                driveDistanceInches: $0.driveDistanceInches,
                motorSpeed: $0.motorSpeed,
                turnDegrees: $0.turnDegrees,
                mechanismDurationMs: $0.mechanismDurationMs,
                waitDurationMs: $0.waitDurationMs
            )
        }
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
            return config
        }

        let moduleSelection = GoodebotModuleSelection(
            includeAutonPlanner: modules.includeAutonPlanner,
            includeImageSelector: modules.includeImageSelector,
            includePortDiagnostics: modules.includePortDiagnostics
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
            autonSequence: steps,
            operatorButtons: buttons
        )
    }
}
