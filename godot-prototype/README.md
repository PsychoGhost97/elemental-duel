# Elemental Duel — Godot prototype

This is an isolated Godot 4 prototype in the `godot-prototype` branch. It does not replace the existing HTML/PWA game or any release build.

## Prototype scope
- Turn-based combat foundation.
- Single-player versus a basic AI controller.
- Local two-player hot-seat mode.
- Shared combat rules for both modes.
- Five elemental types and the established cycle.

## Important source-audit caveats
The prototype is intentionally marked provisional. The inspected GitHub `combat-dev` source contains a 10-creature roster and a flat +2 elemental bonus, while older project notes describe different roster/combat details. The Dropbox `1.0.2-combat-dev2` ZIP has been located but its binary contents have not yet been verified. Therefore, all prototype stats and damage values are temporary test fixtures, not canonical game balance.

Before expanding the roster or finalizing rules, reconcile the Dropbox archive against the GitHub branches and preserve the latest confirmed mechanics.

## Run
Open this folder in Godot 4.x and run `project.godot`. The first screen lets you choose Single Player or Local Two Players.

## Not included yet
Final art, imported audio, polished menus, save data, online multiplayer, Android export configuration, and definitive balance values. No deployment or release is performed from this branch.
