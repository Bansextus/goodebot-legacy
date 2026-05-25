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

The packaged Goodebot app always opens on the `Create` / `Import` start screen and keeps the bundled Goodebot branding/resources in sync with the build.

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
