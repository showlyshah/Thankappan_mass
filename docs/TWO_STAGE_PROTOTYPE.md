# Two-Stage Prototype — Test Contract

## Purpose
A deliberately small playable skeleton for user testing before content expansion.

## Stage 1 — Crystal Cavern
- Tutorial-friendly opening stage.
- Three basic enemies and a final boss: Stone-Fist Karan.
- Boss awards the permanent **Monsoon Breaker** Karate technique.
- 5 coins per basic enemy; 10 coins for the boss.

## Stage 2 — Monsoon Cliffs
- More vertical platform layout and a faster enemy mix.
- Four basic enemies and a final boss: Monsoon Warden.
- Boss awards the permanent **Thunder Palm** Karate technique.
- Retains Stage 1 technique progression.
- 5 coins per basic enemy; 10 coins for the boss.

## Prototype rules
- Hero baseline health: 100.
- Hero base Karate hit: 10 damage.
- Basic enemy health: 30 in Stage 1, 38 in Stage 2.
- Boss health: 120 in Stage 1, 119 in Stage 2 (matching the approved early-game progression). Stage 2 boss attacks more frequently to create a different challenge.
- Boss contact attack damage: 11; basic enemy damage: 6 or 7.
- Basic attack deals 10 damage; the first learned special technique deals 16 damage with a 2.8-second cooldown.
- Boss appears after the regular enemies are defeated and the hero reaches the arena approach.
- Basic attack deals 10 damage; the first learned special technique deals 16 damage with a 2.8-second cooldown.
- Boss appears after the regular enemies are defeated and the hero reaches the arena approach.
- Blocking reduces incoming damage to 25% while held.
- Medicine restores 1% max health in Stage 1 and 2% in Stage 2; carried medicine is limited.
- Each defeated basic enemy awards 5 coins; boss awards 10.
- Permanent upgrade caps remain 20% health and 20% Karate power.
- Progress is saved locally using Godot ConfigFile.

## Controls
Keyboard:
- Move: A/D or arrow keys
- Jump: Space, W or Up
- Attack: J or Z
- Block: K or X
- Special technique: L (unlocks after Stage 1 boss)
- Medicine: H

Touch:
- Enlarged on-screen left/right (104×112), jump/hit (112×112), guard/skill (112×100) and separated medicine (92×88) touch targets with higher-contrast pressed states.

## Acceptance boundary
This prototype is not yet user-accepted. Once the user accepts Stage 1 or Stage 2, that stage's files and gameplay rules are frozen. Do not modify accepted-stage files, shared logic they depend on, or their data without explicit permission. New content must be isolated behind new files/resources. Any unavoidable major shared-system change requires approval before implementation.

## Current limitations
- Original vector-painted 2D sprite atlases now drive frame-based hero idle, run, jump, attack, guard and hurt animations; regular enemies and bosses have separate animated atlases.
- Stage 1 and Stage 2 now use individually illustrated far, middle and foreground SVG layers with camera-driven parallax; crystal motes, monsoon rain and drifting mist remain animated overlays.
- These are original prototype art assets, not yet the final hand-polished sprite sheets, cinematic sequences, sound or boss signature-move cinematics.
- The first two boss techniques are recorded in progression. A manual skill button is available after the first technique is learned; both techniques currently share the same prototype damage/cooldown behavior.
- Godot import/runtime validation and physical-device testing are required for this art pass.

## First playtest checklist
Please test these independently and report the stage, action and what happened:
- [ ] Hero moves left/right and faces the correct direction.
- [ ] Jump reaches the raised platforms; landing feels stable.
- [ ] Attack hits enemies only when they are in front and close enough.
- [ ] Guard reduces incoming damage.
- [ ] Enemy health bars decrease and enemies are defeated.
- [ ] Coins are collected by touching them and by defeating enemies.
- [ ] Medicine consumes one dose and restores the displayed amount.
- [ ] Stage 1 boss appears only after regular enemies are cleared.
- [ ] Stage 1 boss awards Monsoon Breaker and unlocks Stage 2.
- [ ] Special technique can be used in Stage 2 and observes its cooldown.
- [ ] Stage 2 feels distinct and its boss awards Thunder Palm.
- [ ] Retry and replay buttons work; coins and unlocked skills persist after restarting the app.
