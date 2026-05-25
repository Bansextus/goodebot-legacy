# Goodebot

Goodebot is a robotics workspace app for VEX V5 / PROS projects. It is designed to help a team create or import a robot project, configure motors and controls, write or convert robot code, preview robot behavior in a digital twin, and build/upload code from one place.

The repo currently contains several related pieces:

- A macOS SwiftUI desktop app named **Goodebot**.
- A shared Swift module named **GoodebotCore** that holds the project model, port maps, controller maps, Goodecode conversion logic, import logic, virtual brain logic, and build/upload workflows.
- A second macOS SwiftUI tool named **Goodebrain** for inspecting/booting `.goodebrain` packages.
- A Swift command-line target named **goodebot-cli**.
- Windows UI experiments using Avalonia / C#.
- Python tools for scanning PROS/VEXcode projects and converting them into Goodebot-friendly data.
- A VS Code extension for `.goode.py` / Goodecode files.
- Templates, examples, generated documentation, and web workspace files.

## Main idea

Goodebot turns a robot code project into a guided workspace. Instead of jumping between many separate tools, the app groups the workflow into sections:

1. **Home** – start screen and project overview.
2. **Personalization** – team/project branding and names.
3. **Workspace** – create/import a PROS, VEXcode, or Goodecode workspace.
4. **Hardware** – edit port maps, motors, sensors, pneumatics, and IMU settings.
5. **Controls** – map controller buttons and drive style.
6. **Goodecode Studio** – edit Goodecode Python-style robot files.
7. **Blocks** – build screen/autonomous actions through app UI blocks.
8. **Simulate** – preview robot behavior with VirtualBrain / digital twin features.
9. **Deploy** – build and upload configured projects.
10. **Settings** – app and project settings.
11. **Auton Slots** – configure and test autonomous slot behavior.

## Quick start: build the macOS app

Requirements:

- macOS with Swift 5.9 or newer.
- Xcode Command Line Tools or Xcode.
- PROS CLI is recommended for real PROS build/upload workflows.
- GitHub CLI is optional for GitHub sign-in/release workflows.
- QEMU is optional for deeper Goodebrain / exact V5 runtime experiments.

Build Goodebot:

```bash
cd Goodebot_app
./build_goodebot.sh
```

Default output:

```text
builds/Goodebot/Goodebot.app
builds/Goodebot/Goodebot-macOS.zip
```

Open the app:

```bash
open ../builds/Goodebot/Goodebot.app
```

The app launches into a **Create / Import** workflow:

- **Create** generates a new Goodebot workspace.
- **Import** loads existing PROS, VEXcode, or Goodecode projects.

## Build Goodebrain

Goodebrain is a separate macOS app for `.goodebrain` packages and exact V5 runtime experiments.

```bash
cd Goodebot_app
./build_goodebrain.sh
```

Default output:

```text
builds/Goodebrain/Goodebrain.app
builds/Goodebrain/Goodebrain-macOS.zip
```

## Cross-platform CLI build

The Swift package includes a command-line product named `goodebot-cli`.

```bash
cd Goodebot_app
./build_crossplatform.sh
```

Or directly:

```bash
swift build -c release --product goodebot-cli
```

CLI usage:

```text
Usage: goodebot <command> [options]

Commands:
  init [name]              Create a new workspace in ~/GoodebotWorkspaces
  goodecode-init           Scaffold native Goodecode files in the active workspace
  scan-motors              Scan configured projects for motor declarations
  benchmark-import <path>  Time PROS import preview, hydration, and import
  build                    Build all configured projects
  upload                   Upload all configured projects, building if needed
  simulate                 Run VirtualBrain simulation and print telemetry
  run-auton                Run the loaded auton plan in simulation
  ports                    Print current port map
  controllers              Print controller mapping

Options:
  --project <path>         Use a specific PROS project folder or project.pros file
  --repo <url|path>        Clone or open a repository before running
  --slot <number>          Set the PROS upload slot or auton slot
  --verbose                Stream Goodebot logs
  --json                   Output JSON instead of plain text
  --json-stream            Emit JSON line events for telemetry streaming
  --help                   Show help
```

Examples:

```bash
goodebot init "343B Robot"
goodebot ports --project /path/to/MyProsProject
goodebot controllers --project /path/to/MyProsProject
goodebot build --project /path/to/MyProsProject
goodebot run-auton --project /path/to/MyProsProject --slot 1
```

## Windows builds

The repo contains multiple Windows-facing folders. They are useful, but they are not as central as the macOS SwiftUI app yet.

Relevant locations:

```text
Goodebot_app/Sources/GoodebotWindowsUI/   Avalonia UI target near the Swift package
Goodebot_app/Sources/GoodebotWindowsCLI/  Swift CLI entry point
Windows/GoodebotShell/                    C# Avalonia shell prototype
Windows/GoodebotWindows/                  C# solution/workspace
Windows/GoodebotWindowsNative/            Native-style C# core/CLI experiments
```

PowerShell scripts:

```powershell
cd Goodebot_app
./build_windows.ps1
./build_windows_app.ps1
```

`build_windows.ps1` builds the Swift CLI and copies it to `Goodebot_app/release/goodebot.exe`.

`build_windows_app.ps1` builds the Swift CLI, publishes the Avalonia UI, and places release files in `Goodebot_app/release/`.

## Goodecode

Goodecode is the Python-style authoring layer for Goodebot. A normal Goodecode workspace looks like this:

```text
MyRobot.goodecode/
  goodecode.toml
  src/
    main.goode.py
    screen.goode.py
  static/
    auton_slot.txt
    auton_plans_slot1.txt
  runtime/
    goodebot_runtime.txt
```

Typical `main.goode.py` shape:

```python
from typing import Any


def initialize(ctx: Any) -> None:
    ctx.project_title("My Robot")
    ctx.status("Ready")
    ctx.use_brain_icon("goodebot")
    configure_robot(ctx)


def configure_robot(ctx: Any) -> None:
    left_drive = ctx.motor_group(ports=[1, 2, 3], name="Left Drive")
    right_drive = ctx.motor_group(ports=[-4, -5, -6], name="Right Drive")
    intake = ctx.motor(port=7, name="Intake")
    arm = ctx.motor(port=8, name="Arm")


def autonomous(ctx: Any) -> None:
    ctx.status("Autonomous")
    ctx.drive_for(24, units="in", speed=80)
    ctx.turn_to(90, units="deg", speed=70)
    ctx.intake(100)
    ctx.sleep_ms(1000)
    ctx.intake(0)


def opcontrol(ctx: Any) -> None:
    ctx.status("Driver control ready")
    while ctx.enabled():
        left = ctx.axis3()
        right = ctx.axis2()
        ctx.drive_tank(left, right)
        ctx.sleep_ms(20)
```

Goodebot can import PROS/VEXcode projects and generate a Goodecode workspace that keeps the original code under an `imports/original` reference folder.

## VS Code extension

The repo includes a Goodecode VS Code extension in:

```text
vscode/goodecode-extension/
```

It contributes:

- `.goode.py` / `.goodecode` language support.
- Syntax highlighting.
- Snippets.
- Sidebar view.
- Commands for opening Goodecode, creating starter files, creating screen templates, and building for Goodebot.

Package the extension:

```bash
cd vscode/goodecode-extension
npm install
npm run package
```

Prebuilt `.vsix` files are also present in that folder.

## Repository layout

```text
.
├── Goodebot_app/                  Main Swift package and app source
│   ├── Package.swift              Swift Package Manager manifest
│   ├── Sources/
│   │   ├── GoodebotCore/          Shared core model, importers, compiler, virtual brain
│   │   ├── GoodebotMacUI/         Main macOS SwiftUI app
│   │   ├── GoodebrainMacUI/       Goodebrain macOS app
│   │   ├── GoodebotWindowsCLI/    Swift CLI target
│   │   └── GoodebotWindowsUI/     Avalonia/C# Windows UI target
│   ├── build_goodebot.sh          Builds and packages Goodebot.app
│   ├── build_goodebrain.sh        Builds and packages Goodebrain.app
│   ├── build_crossplatform.sh     Builds the Swift CLI for the host OS
│   ├── build_windows.ps1          Windows CLI build helper
│   └── build_windows_app.ps1      Windows app build helper
│
├── Windows/                       Windows/Avalonia shells and native experiments
├── tools/                         Python and shell utilities
├── templates/                     EasyTemplate, runtime, reference app, and examples
├── vscode/goodecode-extension/    VS Code extension for Goodecode
├── docs/                          Generated docs, roadmaps, web workspace
├── images/                        Image assets and splash art
├── builds/                        Generated local build outputs
├── .codex-tmp/                    Temporary research/debug/import artifacts
└── README.md                      Project overview
```

## Main Swift modules

### `GoodebotCore`

Shared logic used by the app and CLI. Important files:

```text
Goodebot_app/Sources/GoodebotCore/Models/Types.swift
Goodebot_app/Sources/GoodebotCore/Models/TaheraModel.swift
Goodebot_app/Sources/GoodebotCore/Models/GoodecodeCompiler.swift
Goodebot_app/Sources/GoodebotCore/Models/AutonPlanBuilder.swift
Goodebot_app/Sources/GoodebotCore/VirtualBrain/VirtualBrainCore.swift
Goodebot_app/Sources/GoodebotCore/ExactBrain/
Goodebot_app/Sources/GoodebotCore/PlatformAbstractions.swift
```

What it handles:

- Workspace state.
- PROS/VEXcode/Goodecode import.
- Port maps and robot capabilities.
- Controller mappings.
- Autonomous step models.
- Screen/button blueprint models.
- Goodecode artifact generation.
- VirtualBrain simulation state.
- Exact V5 / Goodebrain backend abstractions.
- File/dialog/controller abstractions so the core can be reused outside macOS UI.

### `GoodebotMacUI`

The main macOS SwiftUI app.

Important files:

```text
Goodebot_app/Sources/GoodebotMacUI/TaheraApp.swift
Goodebot_app/Sources/GoodebotMacUI/GoodebotModel.swift
Goodebot_app/Sources/GoodebotMacUI/Views/RootView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/HomeView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/PortMapView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/ControllerMappingView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/GoodecodeView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/VirtualBrainView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/BuildUploadView.swift
Goodebot_app/Sources/GoodebotMacUI/Views/GoodebotWorkspaceViews.swift
```

What it handles:

- App launch and menu behavior.
- Create/import workflow.
- Workspace navigation.
- Hardware/port editor.
- Controller mapping editor.
- Goodecode editor screens.
- Digital twin views.
- Build/upload UI.
- Splash audio/resources.
- Theme and branding.

### `GoodebrainMacUI`

A separate app focused on `.goodebrain` packages and exact V5 runtime inspection.

Important file:

```text
Goodebot_app/Sources/GoodebrainMacUI/GoodebrainApp.swift
```

What it handles:

- Opening `.goodebrain` packages.
- Displaying package/runtime information.
- Launching or preparing QEMU-backed V5 runtime experiments when available.

## Python tools

The root `tools/` folder contains utilities used for conversion, docs, packaging, and development.

Common tools:

| Tool | Purpose |
|---|---|
| `goodebot_cli.py` | Python CLI for scanning, migration, digital twin generation, and batch PROS builds. |
| `common.py` | Shared project-discovery helpers. |
| `migrate_to_easytemplate.py` | Rewrites/imports PROS projects into EasyTemplate-style variants. |
| `pros_to_digital_twin.py` | Converts a PROS project into digital twin JSON. |
| `vexcode_to_digital_twin.py` | Converts VEXcode files into digital twin JSON. |
| `code_to_nodes.py` | Converts code into Goodebot blueprint/node graph data. |
| `goodebrain_pack.py` | Packs user-owned V5 dumps into `.goodebrain` packages. |
| `goodebrain_probe.py` | Inspects `.goodebrain` archives. |
| `goodebrain_capture_atlas.py` | Captures/collects Goodebrain screen images. |
| `generate_code_manual_docs.py` | Generates the Swift code manual in `docs/code-manual`. |
| `generate_code_manual_pdf.py` | Generates a PDF version of the code manual. |
| `generate_copy_inventory.py` | Builds copy/text inventory data. |
| `version_manager.py` | Development/test version manager. |
| `build_exact_v5_bridge.sh` | Builds the exact V5 bridge helper. |
| `download_qemu_macos.sh` | Downloads/prepares QEMU for macOS helper workflows. |

Python CLI examples:

```bash
python3 tools/goodebot_cli.py scan --source /path/to/repo
python3 tools/goodebot_cli.py scan-folder --projects-root /path/to/projects
python3 tools/goodebot_cli.py migrate --source /path/to/repo --output /path/to/output
python3 tools/goodebot_cli.py twin --source /path/to/repo --output /path/to/twin-output
python3 tools/goodebot_cli.py build-all --workspace /path/to/generated-workspace
```

## Templates and examples

```text
templates/easytemplate/                 Starter EasyTemplate-style PROS project
templates/goodecode_examples/           Example Goodecode workspaces
templates/runtime/goodebot_runtime.txt  Runtime reference text
templates/reference_app_repo/           Reference/Tahera app template mirror
```

The `tahera_sequence` example shows a complete Goodecode workspace with:

- `src/main.goode.py`
- `src/screen.goode.py`
- controller mapping files
- port map files
- static autonomous slot files
- runtime text
- workspace branding

## Docs and web workspace

```text
docs/code-manual/       Generated Swift code manual
docs/roadmaps/          Planning/backlog docs
docs/goodebot-web/      Browser workspace shell
docs/copy/              Copy inventory CSV
docs/chunks/            Generated documentation chunks
docs/all-written-text.txt
```

The web workspace in `docs/goodebot-web/` is deployed by the GitHub Actions workflow in:

```text
.github/workflows/goodebot-web-pages.yml
```

That workflow publishes `docs/goodebot-web` to GitHub Pages when files in that folder change on `main`.

## Generated and temporary folders

These folders are useful locally, but they are usually not the main source code:

```text
builds/       Local packaged app outputs and compiled helpers
.codex-tmp/   Temporary research/debug/import assets
```

If the repository becomes too large or difficult to push to GitHub, these are the first folders to review, move outside the repo, or ignore.

## Build output notes

The main build scripts place output under `builds/` by default:

```text
builds/Goodebot/
builds/Goodebrain/
builds/exact-v5-bridge/
```

The macOS app packaging script also uses cache/staging folders such as:

```text
~/.goodebot-build-cache/
~/.goodebot-packages/
```

## Troubleshooting

### `swift: command not found`

Install Xcode Command Line Tools:

```bash
xcode-select --install
```

Then verify:

```bash
swift --version
```

### PROS build/upload features do not work

Install or fix PROS CLI, then verify:

```bash
pros --version
```

Goodebot can still open and inspect workspaces without PROS, but real PROS builds/uploads need the PROS CLI.

### GitHub features do not work

Install GitHub CLI and sign in:

```bash
gh auth login
```

Then verify:

```bash
gh auth status
```

### Goodebrain cannot boot exact V5 runtime

Make sure QEMU is installed or available where the build scripts can find it:

```bash
which qemu-system-arm
```

You can also use:

```bash
tools/download_qemu_macos.sh
```

### macOS blocks the app from opening

If this is a local unsigned build, remove quarantine attributes:

```bash
xattr -cr builds/Goodebot/Goodebot.app
open builds/Goodebot/Goodebot.app
```

## Development notes

- `Goodebot_app/Package.swift` is the main Swift package manifest.
- The macOS app depends on `GoodebotCore`.
- The Swift CLI also depends on `GoodebotCore`.
- `GoodebotCore` intentionally avoids direct SwiftUI/AppKit dependencies where possible so logic can be reused by CLI and future cross-platform UIs.
- `PlatformAbstractions.swift` defines file dialog, controller input, and file system abstraction points.
- `GoodebotModel.swift` bridges the core model into the macOS UI.
- Generated code/manual files should be regenerated from scripts instead of hand-edited when possible.

## Recommended cleanup before a public release

Before publishing or sharing the repository widely, consider:

1. Removing or ignoring `builds/` if the built apps do not need to live in Git.
2. Removing or ignoring `.codex-tmp/` because it contains temporary research/debug files.
3. Keeping only the latest useful `.vsix` extension package, or moving old versions to GitHub Releases.
4. Moving large app zips and binary outputs to GitHub Releases.
5. Keeping `docs/code-manual/` only if generated documentation is meant to be committed.
6. Checking that any V5 dumps, firmware files, or copied third-party material are allowed to be distributed.

## Short summary

Goodebot is a robotics control center for VEX/PROS teams. The macOS app is the main product, `GoodebotCore` is the shared engine, Goodecode is the Python-style robot scripting layer, VirtualBrain handles simulation, Goodebrain handles `.goodebrain` packages, and the rest of the repo contains conversion tools, templates, Windows experiments, docs, and editor support.
