# goodebot legacy

Setup-only legacy fixtures for Goodebot migration testing.

Each `fixtures/<version>` or `fixtures/transition-YYYYMMDD-<shortsha>` folder contains the pre-personalized files available from that historical tag. The current Goodecode Studio updater writes `LegacyV3.xx.json` files that point at these fixtures when old workspaces need to be converted forward.

These fixtures are intentionally not personalized with a user's robot data or GitHub account.
