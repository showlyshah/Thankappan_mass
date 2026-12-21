# Thankappan the Unbeatable

An offline, single-player Android action platformer built with Godot 4.\n\nThe active experimental branch `dev/3d-prototype` contains a separate third-person 3D vertical slice. The original 2D implementation remains preserved on `dev/two-stage-prototype` and is not overwritten by the 3D experiment.

**Official tagline:** "nammal madakki kuthiya.... moneeee...."

## Project direction

- 20 stages across five Kerala-inspired fantasy worlds.
- Distinct environment, traversal routes, enemies, hazards, secrets and final boss for every stage.
- Karate-based combat; each defeated boss awards a permanent signature technique.
- Coin rewards, stage-by-stage shops, capped permanent upgrades and tiered healing medicine.
- Cinematic pixel-art presentation with Kerala-inspired scenery, sound and humour.
- Respectful fictional fantasy: no sacred figures or living religious traditions as villains, enemies or combat spectacle.
- Android landscape orientation, offline single-player, target 60 FPS.

## Development safety rules

- Keep `main` stable; all implementation and experiments belong on a dedicated development branch.
- Make small, documented commits and validate changes incrementally.
- Do not replace working systems wholesale.
- Preserve every removed or replaced component as a complete copy under the exact path `unused code / repair code/`, with a clear tag, reason and component name.
- Do not claim a build or test passed unless it was actually run and verified.
- Deliver an APK only after a successful Android export and artifact verification.

## Current status

- `dev/two-stage-prototype`: preserved 2D prototype.
- `dev/3d-prototype`: experimental third-person 3D vertical slice with procedural jungle scenery, player movement, combat, enemies, a boss encounter and mobile touch controls.
- 3D characters currently use procedural placeholder geometry and procedural motion; production-quality rigged character models, authored animation clips, audio, effects polish and device performance tuning remain future work.
- Automated Godot validation and Android export are being run on the 3D branch before an APK is offered.
