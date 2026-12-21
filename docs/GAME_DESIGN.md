# Game Design — Approved Pillars

## Identity
- Title: **Thankappan the Unbeatable**
- Official tagline: **nammal madakki kuthiya.... moneeee....**
- Single-player, offline Android 2D platformer.
- Godot 4; landscape presentation; 60 FPS target.
- HD pixel-art presentation with cinematic lighting and Kerala-inspired fantasy.

## World structure
20 stages in five worlds, four stages per world. Every stage must have its own environment, traversal routes, verticality, secrets, hazards, enemy mix, rewards, visual identity and boss arena. No palette-swapped duplicate stages.

## Stage progression
The first half of each stage should let the hero use newly acquired abilities with confidence. The latter half should progressively combine old and new abilities. Never require an ability before it is unlocked. Each stage ends with its own distinctive boss.

## Karate progression
- The hero begins with basic unarmed Karate actions.
- No weapon unlocks.
- Each boss awards a permanent signature Karate technique when defeated.
- The hero retains all earned techniques.
- Later bosses can use techniques already introduced by earlier bosses.
- Special techniques are selected manually; they are not auto-fired.

## Boss balance
Boss health progression (as a percentage of the hero's baseline health):
120, 119, 119, 118, 118, 117, 117, 116, 116, 115, 115, 114, 114, 113, 113, 112, 112, 111, 111, 110.
Boss equivalent hit damage is 10% higher than the hero's equivalent hit. Keep health and damage as separate balance variables.
Bosses should be difficult through fair patterns, counters, timing and tactical AI, not endless stat inflation. Vulnerability windows reward the correct previously learned technique with a modest 5–10% damage bonus.

## Economy and healing
Coins come from combat, treasure, secrets, challenges and stage completion. Shop inventory improves after each stage. Permanent upgrades are capped at +20% health and +20% Karate power. Medicine restores the current stage's tier percentage (1% at Stage 1 up to 20% at Stage 20), is limited in carried quantity and consumed on use.

## Kerala creative direction
Celebrate the Western Ghats, monsoon forests, waterfalls, backwaters, fictional forts and palaces, paddy fields, canals, Kerala-inspired architecture, mural-inspired ornament, chenda/Idakka/flute textures, local humour and optional Malayalam dialogue with English subtitles.

All locations and characters are fictional. Do not portray deities, sacred symbols or religious figures as villains, bosses, enemies or jokes. Do not stage combat or destruction in sacred worship spaces. Do not caricature living religious traditions or communities.

## Mobile controls
Support left/right movement, jump, attack, block and a dedicated skill control. Skill tap executes the selected technique; hold opens the technique wheel. Provide adjustable button size, position and opacity, left-handed layout, multitouch, pause, optional haptics and safe-area-aware HUD.

## Secrets and rewards
Include the 20 approved Easter eggs, 20 golden relics, secret discovery journal, Secret Master, hidden dojo, optional 21st boss and alternate ending. Keep undiscovered secrets spoiler-free in the journal.
