import Foundation

public struct GoodebotWorkspaceBlueprintDocument: Codable {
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

    public var workspaceName: String
    public var ports: [PortSeed]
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

    public init(blueprint: GoodebotWorkspaceBlueprint) {
        workspaceName = blueprint.workspaceName
        ports = blueprint.ports.map {
            PortSeed(
                port: $0.port,
                deviceType: $0.deviceType.rawValue,
                reversed: $0.reversed,
                power: $0.power,
                group: $0.group.rawValue
            )
        }
        modules = ModuleSeed(
            includeAutonPlanner: blueprint.modules.includeAutonPlanner,
            includeImageSelector: blueprint.modules.includeImageSelector,
            includePortDiagnostics: blueprint.modules.includePortDiagnostics
        )
        setupMode = blueprint.setupMode.rawValue
        multiBrainCount = blueprint.multiBrainCount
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

        return GoodebotWorkspaceBlueprint(
            workspaceName: workspaceName,
            ports: portConfigs,
            modules: moduleSelection,
            setupMode: GoodebotSetupMode(rawValue: setupMode) ?? .standard,
            multiBrainCount: multiBrainCount,
            runtime: GoodebotRuntime(rawValue: runtime) ?? .goodebot,
            imuPort: imuPort,
            driveMode: DriveControlMode(rawValue: driveMode) ?? .tank,
            driveInverted: driveInverted,
            driveLeftPorts: driveLeftPorts,
            driveRightPorts: driveRightPorts,
            controllerMapping: mapping,
            autonSequence: steps
        )
    }
}
