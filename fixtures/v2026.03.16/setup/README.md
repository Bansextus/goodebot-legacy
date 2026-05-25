# Goodebot

Goodebot is now a single app workflow.

There is no separate installer flow anymore. On first launch, the app shows:
1. `Create` to generate new PROS projects from the Goodebot wizard.
2. `Import` to load existing PROS projects (including multi-project workspaces like NUG).

## Build

```bash
cd /path/to/goodebot/templates/reference_app_repo/Mac\ Aplications/Tahera
./build_app.sh
```

Default build output folder:
`<Goodebot-repo>/V1 builds/Goodebot`

## Runtime Notes

- Blueprint code blocks are enabled only for workspaces created through the in-app `Create` flow.
- Imported workspaces stay in source-code mode for editing/browsing.

## CLI Tools

`bin/goodebot` provides utility commands:
- `scan`
- `scan-folder`
- `migrate`
- `twin`
- `build-all`
- `ide`
