# Ifrit: The Bowl of Embers

Script: [`Data/Scripts/Content/InstanceRaid/Ifrit.lua`](../../../../Scripts/Content/InstanceRaid/Ifrit.lua),
one mechanics module with a config per version. Version files:
`InstanceRaidLesserIfrit.lua` (with `StoryRaid.lua` for its Grand Company quest ending),
`InstanceRaidNormalIfrit.lua`, `InstanceRaidHyperIfrit.lua`.
Moves: `Command/WeaponSkill/` (`Sear`, `VulcanBurst`, `Incinerate`, `Eruption`, `RadiantPlume`,
`CrimsonCyclone`, `Hellfire`).
Data: `Data/Sql/Seed/seed_ifrit.sql` (pools 9207303 Ifrit, 9207305 IfritDummy, 9207307 IfritAnchor,
9207310 IfritHotAir; the IfritAnchor class path).

Zone 240 (`wil0Field05a`), area class `RaidDungeonSimple`, entered from the beastman aetheryte in
Southern Thanalan.

| Version | Director | contentID | Party | Ifrit |
|---|---|---|---|---|
| Lesser ("It Kills with Fire") | `InstanceRaidLesserIfrit` | 4 | 4, Lv25+ | Lv27, 7,500 HP, no regen |
| Normal ("Ifrit Bleeds, We Can Kill It") | `InstanceRaidNormalIfrit` | 3 | 8, Lv45+ | Lv58, 32,000 HP, regen 51 per 3 s |
| Hyper (Extreme) | `InstanceRaidHyperIfrit` | 14 | 8, Lv50 | Lv58, 32,767 HP (the 16-bit cap), 30 % less damage taken |

Time limit 30 minutes, no enrage. Ifrit can't fall before his last Hellfire (minimum HP 1 until then).

## Actors

| Actor | Class | Role | Source |
|---|---|---|---|
| Ifrit | IfritNormal 2207303 | The boss. Spawns at (2542.4, 248.5, 2213.5) facing the centre; waits to be hit (no aggro). Swing delay 5 s. Level shown as "??" (potencial -1). No EXP | RCAP |
| IfritDummy × 9 | 2207305 | Eruption and Radiant Plume markers. Stacked on Ifrit, never selectable; passive until the pull, then active (spawned active they broke the cutscene skip) | RCAP; live test |
| IfritHotAir | 2207310 | Jumps onto Ifrit and casts Sear. Not in the hyper fight | RCAP; CL (no hyper HotAir class) |
| Infernal nail | IfritAnchor 2207307, name 3207303 | Spawned 1 s after the invoke, facing the centre, no armour | RCAP |
| Crimson Cyclone image | IfritNormal | Spawned per dash, never selectable, removed when Ifrit returns | our choice (retail's image classes never captured) |

Every Ifrit actor carries sub-state guard 0x40 from its spawn; without it the client lets the helpers
take the target and Ifrit can't be selected. Arena centre C = (2526.60, 248.34, 2208.06).

## Engage and auto-attacks

Ifrit waits until hit. With the pull the helpers go active. Swings are picked by weight each swing:

| Swing | Motion | Weight | From | Potency (lesser / normal / hyper) |
|---|---|---|---|---|
| 23003 | 0x11001000 | 1 | pull | 40 / 100 / 95 |
| 23005 | 0x11001000 | 1 | pull | 40 / 100 / 95 |
| 23360 | 0x21001000 | 6 | phase 2 | 50 / 125 / 119 |

Potency is in percent of an ordinary monster swing. He stops swinging and holds still 3 s before every
move (retail never started a move within 3 s of a swing), during Eruption and Radiant Plume readies,
while vanished, through Hellfire and for 2 s after each return.

## Phases

HP lines in per mille, as Ifrit sends his HP. One phase change per second, only between moves.

| Phase | Lesser | Normal | Hyper | What starts |
|---|---|---|---|---|
| 1 | pull | pull | — | autos only |
| 2 | 850 | 725 | 1000 (from the pull) | 23360 swings; the move rotation |
| 3 | 550 | 548 | none: the rage comes with the first Hellfire | 23369 "Ifrit is engulfed in raging flames." (34241) with the flames (mode 0x40); Sear 6 s later; first Radiant Plume 8 s later |
| 4 | 300 | 397 | 800 / 600 / 300 | 23371 "Ifrit invokes an infernal nail." (34243); nails |
| 5 | after the last Hellfire | | | Ifrit can fall |

The late rules (nine columns, followed Eruptions, faster Sear, triple Crimson Cyclone) start after the
last Hellfire; in the hyper fight after the second.

## Moves

Damage is the move script's magnitude (per 1000, on the caster's level spell unit) times the version's
scale: lesser 0.79, normal 1, hyper 1.15.

| Move | Command | Caster | Readies | Hit motion | Area | Magnitude |
|---|---|---|---|---|---|---|
| Sear | 23361 (hyper 23577) | IfritHotAir warped onto Ifrit; hyper: Ifrit | none | 0x21006000 (23577: 0x21002000) | circle 8 round Ifrit | 635 |
| Vulcan Burst | 23362 | Ifrit | 2 s, chant 0xF0 (command row) | 0x21003000 | circle 16, knockback | 1125 |
| Incinerate | 23363 | Ifrit | 2 s, chant 0xE0 (command row) | 0x21004000 | cone 10, 90° | 2270 |
| Eruption | 23364 readies, 23375 mark, 23374 hit | Ifrit readies 3 s (0x6F00000D, 30127), throws (0x21005000); a marker jumps onto a player, circle on (mode 0x20), marks (0x211F5000) and erupts 4 s later | chant 0xD0 | 0x21003000 | circle 7.5 | 3500 |
| Radiant Plume | 23367 readies, 23404 mark, 23376 hit | Ifrit readies 3 s (0x6F00000F), throws (0x2100A000); markers take their points at once (mode 0x10), columns 4 s later | chant 0xB0 | 0x21002000 | circle 7.5 each | 3100 |
| Crimson Cyclone | 23365 (+ 23366 echo, 0x21008000) | image | none | 0x21007000 | lane corner to corner, 3 either side | 3630 |
| Hellfire | 23409 | Ifrit at the centre | 2 s (0x6F000010, 30127), chant 0xA0 | 0x2100C000 | circle 50 | 3200 × nail factor |

Other motions: 23372 vanish (0x21012000), 23373 appear (0x21013000), 23377 nail rises (0x21001000),
23378 horns regrow (0x21014000, 34282, hyper only). A no-op result (command 0, 0x7C000062) makes the
client apply a queued sub-state change. Sub-state mode bits: Ifrit 0x10 hidden, 0x40 flames; marker
0x10 Plume circle, 0x20 Eruption circle; nail 0x10 risen. Each change goes out right before the action
that carries it.

### Rotation

- Radiant Plume every 40 s once raging (hyper: from the pull).
- Otherwise Crimson Cyclone at its chance once its gap has passed, always after the longest gap.
- Otherwise Eruption, Incinerate or Vulcan Burst at random, never the same twice running.
- The next move comes moveGap later, or 1 s after the current one ends. No Sear within 4 s of a Vulcan
  Burst: a Sear flinch as it lands makes the client drop the knockback.
- A move holds the rotation for: Vulcan Burst and Incinerate 4 s; Eruption 1 + 2 × (waves - 1) + 5 s;
  Plume 6 s (11 s for two sets); Cyclone 12 s (14 s triple); Hellfire 9 s.

| | Lesser | Normal | Hyper |
|---|---|---|---|
| First move | Cyclone 4 s after phase 2 | Cyclone 4 s after phase 2 | none forced |
| moveGap | 12-16 s | 10-14 s | 10-14 s |
| Cyclone gap / chance | 45 s / 0.3, never triple | 25 s / 0.35, triple when late | 150 s / 0.35, always by 210 s, triple when late |
| Sear gap / late | 8-11 / 6-8 s | 6-9 / 4-5 s | 6-9 / 4-5 s |
| Eruption | 1 wave; late 2 players followed for 2 waves | 1-3 waves on random players; late 3 followed for 3 | 1 player followed for 3 waves; late everyone but Ifrit's target |
| Radiant Plume | none | 6 columns; 9 late | ring, block or lattice; late ring and block back to back |

### Crimson Cyclone

T = the vanish (mode 0x10, then 23372). +1 Ifrit to C, image A on a diagonal corner C ± (14.5, 14.5);
+2 A's flames light under the hidden bit (when raging); +3 A appears (23373); +4 image B on the far
corner facing along the dash; +6 A hides and dashes (23365); +7 B appears with 23366; +8 B vanishes, A
to C; +10 Ifrit returns where he left (no-op, move, sub-state, 23373) and is held 2 s more.

Triple: the edge ring at 14.5 × √2 from C is cut into 8 points 45° apart; 3 of 4 neighbouring points
each send an image through C to the far side, 1 s apart, each on the single dash's timing. The empty
point's lane is safe.

### Radiant Plume points

A 7 m lattice round C. Six columns: (0, ±21), one of (0, ±7), three of (±14, 0) and (±14, ±14). Nine:
both (0, ±21), both (0, ±7), five of the six 14 m points. Hyper adds a ring of nine 16 m out at a random
turn (safe middle) and a block of four at (±5, ±5) (safe outside); early it picks ring 40 %, block 30 %,
lattice 30 %; late both sets, the second marking 1 s after the first set's columns.

## Nails and Hellfire

| | Lesser | Normal | Hyper |
|---|---|---|---|
| Nails | 2 (north, south) | 4 | 4 inner / 8 outer ring at 17 m / all 12 |
| Nail HP | 700 | 2,857 | 3,800 |
| Hellfire at the latest | 75 s after the invoke | 90 s | 80 s |

Nail offsets from C (dx, dz, dy): inner (0.6, -11.0, 1.00), (0.2, 11.1, 1.18), (-11.5, -2.0, -0.39),
(13.3, -1.8, 0.88); outer ring (±15.71, ±6.51) and (±6.51, ±15.71). Each rises 2 s after its spawn
(mode 0x10 + 23377), "An infernal nail appears!" (34244) once each at 5 s, selectable at 6 s, and goes
active when first hit. A nail's death sends 34245.

Hellfire starts when the last nail falls or at the cap. Nails still up fade (34245 each; hyper first
"Ifrit draws energy from the N remaining infernal nails", 34283). Ifrit vanishes and takes no damage;
+2 s he appears at C; +4 s readies (chant 0xA0); +6 s the hit; +7 s back to the raging rotation, or to
phase 5 after the last nail phase. The dead nails fade (0x04000BB9) 5 s after the start and are removed
3 s later. Nothing goes off for 8 s after the hit, then Radiant Plume.

Nail factor by nails left of four: 0 → 1.0, 1 → 1.13, 2 → 1.26, 3 → 1.39, 4 → 10 (lethal). Bigger sets
keep the shares: up to three quarters standing rises evenly to 1.39; more is lethal.

## Not built yet

- Horns as breakable parts (hyper); only the regrow motion and line play.
- Hyper's Hellfire copies (motion slots 13 and 14) and its own Hyper actor classes; the hyper fight uses
  the normal pools.
- Retail's spacing of Ifrit from the tank (he stops at his normal melee reach).
- Lesser Ifrit's own client classes (2107301-2107303); the lesser fight uses the normal pools.

## Sources

| Id | Source |
|---|---|
| RCAP | 1.23b retail captures of the normal (Hard) fight, a Lv50 party wipe: duty entry and the fight through its nail phase, Hellfire and into the last phase. Phases, positions, timings, motions, chants, sub-state bits, texts, Ifrit's true HP (32,000), nail HP (2,857) and swing counts |
| CL | 1.23b client data: actor classes, command rows 23361-23409 and 23576-23595, texts 34241-34283, model motion slots |
| VID | 2012 retail clear videos of the hyper fight: three nail phases, Hellfire 57-80 s after each invoke, the rage after the first Hellfire, horns regrowing, triple Crimson Cyclone, Hard Hellfire damage by nails left |
| OURS | Our choice where the record is silent: the lesser fight's numbers, the hyper fight's phase lines, nail sets, Plume patterns and Eruption rules, version damage scales, the nail factor's fit, move gaps and the Cyclone chance |
