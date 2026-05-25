# Goodebot

Goodebot is now a single app workflow.

There is no separate installer flow anymore. On first launch, the app shows:
1. `Create` to generate new PROS projects from the Goodebot wizard.
2. `Import` to load existing PROS projects (including multi-project workspaces like NUG).

## Build

```bash
cd /path/to/goodebot/Goodebot_app
./build_goodebot.sh
```

Default build output folder:
`<Goodebot-repo>/builds/Goodebot`

Installer preview build:

```bash
cd /path/to/goodebot/Goodebot_app
./build_installer_preview.sh
```

The installer preview bundle always opens on the `Create` / `Import` start screen, resets app settings, and seeds the installer-facing workspace assets used for packaging checks.

## Runtime Notes

- Blueprint code blocks are enabled only for workspaces created through the in-app `Create` flow.
- Imported workspaces stay in source-code mode for editing/browsing.
- The README screen now supports in-app `Preview` and `Edit` modes so `README.md` can be reviewed like rendered Markdown and updated without leaving Goodebot.

## CLI Tools

`bin/goodebot` provides utility commands:
- `scan`
- `scan-folder`
- `migrate`
- `twin`
- `build-all`
- `ide`
