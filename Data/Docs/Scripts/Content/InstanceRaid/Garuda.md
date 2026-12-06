# Garuda: The Howling Eye

Script: [`Data/Scripts/Content/InstanceRaid/Garuda.lua`](../../../../Scripts/Content/InstanceRaid/Garuda.lua),
one mechanics module with a config per version. Version files:
`InstanceRaidLesserGaruda.lua` (with `StoryRaid.lua` for its Grand Company quest ending) and
`InstanceRaidNormalGaruda.lua` (Hard).
Moves: `Command/WeaponSkill/` (`Downburst`, `WickedWheel`, `Slipstream`, `MistralSong`, `MistralShriek`,
`AerialBlast`, `Featherlance`, `ThermalTumult`, `GreatWhirlwind`, `EyeOfTheStorm`).
Data: `Data/Sql/Seed/seed_garuda.sql` (pools 9209501 Garuda, 9209506-09 monoliths, 9209510 Razor Plume,
9209512 Satin Plume, 9209514 Suparna, 9209515 Chirada, 9209516 wind column; the Garuda class paths; the
command rows' areas and motions).
Dev command: `!garuda hp <percent> | info | <move>` (`Command/Gm/Garuda.lua`).

Zone 239 (`roc0Field02a`), area class `RaidDungeonSimple`, weather 8028, entry music 7 and battle
music 23 from the intro on. Entered from the beastman aetheryte guide in Coerthas Central Highlands:
the Grand Company version on the quest's raid step (Gcl104 / Gcg104 / Gcu104 sequence 10), Hard with
"Taming the Tempest" (Sum6g0, 110867) in the journal; or `!content start InstanceRaidNormalGaruda`.
Entry point (1492.225, 302.065, -252.857, 1.615), behind the west monoliths; exit to zone 143 at
(1006.0, 299.0, -66.0, 2.4).

| Version | Director | contentID | Party | Garuda | Intro |
|---|---|---|---|---|---|
| Lesser ("In for Garuda Wakening") | `InstanceRaidLesserGaruda` | 12 | up to 8, Lv40+ | Lv44, 15,000 HP, as class GarudaLesser | `sum6g000` (Gcl104) |
| Normal (Hard, "Taming the Tempest") | `InstanceRaidNormalGaruda` | 11 | 8, Lv45+ | Lv55, 32,767 HP, 45 % less damage taken | `sum6g000` (Sum6g0) |

Time limit 30 minutes, no enrage. The Grand Company version ends through `StoryRaid.onEnd` (the
quest's `onRaidCleared`, then the exit); Hard shows the clear or failure and puts everyone outside
10 s later.

## Actors

Arena centre C = (1504.0, 302.0, -256.0), the centre of the zone's arena ring collider (radius 21).
Every actor carries sub-state guard 0x40 and potencial -1 (level "??") from its spawn, and gives no EXP.

| Actor | Class | Role | Source |
|---|---|---|---|
| Garuda | GarudaNormal 2209501 (lesser: GarudaLesser) | Spawns at C + (19.69, -0.16, -0.65), facing -1.503, by the outer ring; waits to be hit. One swing, 23536, motion 0x11001000 | CL; OURS |
| Monolith × 4 | 2209506-09 (m526 variants 1-4), as IfritDummy | At C + (6.4, -5.8), (-4.9, 4.9), (-6.4, -6.5), (7.9, 6.6), on the zone's own colliders. Three tiers each. Never selectable; active from the pull | CL; OURS |
| Razor Plume | GarudaFeather 2209510 | Plume waves. Bursts (Featherlance) when its time is up | CL; WEB |
| Satin Plume | GarudaFeather 2209512 | South wind pattern: Thermal Tumult (sleep) | CL; WEB |
| Suparna, Chirada | GarudaMirageNormal 2209514 / 2209515 | Mirages: Suparna resists magic, Chirada physical attacks (90 % each) | CL; WEB |
| Wind column × 4 | 2209516 (m999 e003), as IfritDummy | Whirlwinds (mode 0x10) and the typhoon (mode 0x20) | CL; OLD |

Monoliths and columns take IfritDummy's class path: its client script hides the minimap dot every
Garuda class shows. Garuda and the mirages chase straight over the arena (no navmesh for the zone)
and steer round each standing monolith (a 2.6 circle).

### Monoliths

Mode bits clear a tier: top 0x10, middle 0x20, base 0x40, kept cumulative (0, 0x10, 0x30, 0x70); 0x80
clears all. Break motions 0x21001000 / 0x21002000 / 0x21003000 by tiers before the hit, 0x21004000 the
collapse; 0x21005000 only shakes the rock. One tier breaks per second at most. A rock with no tier left
is removed 1 s later; 2 s after that a MapObjOnlyShowHide 5900007 is bound to its collision box (layout
202, instances 16741, 16742, 16740, 16743 by rock) 6 out from the pillar, which turns the box off.

What breaks tiers (before Aerial Blast only):

| Hit | Lesser | Hard |
|---|---|---|
| Wicked Wheel, rock centre within 6 of Garuda | 1 tier | shake only |
| Slipstream, Downburst (cone 10, 90°) | 1 tier | none |
| Mistral Song from behind a rock | that rock, 1 tier | that rock, 1 tier |
| Mistral Song from the edge | half a tier from each of the two nearest | the same |
| Mistral Shriek (circle 22) | 1 tier each | 1 tier each |
| A plume bursting within 8 of a rock | 1 tier | 1 tier |

Aerial Blast collapses them all.

## Damage

Each move's script has its own magnitude or potency; the version's `dmgScale` (Hard 0.65, lesser 0.85)
multiplies every Garuda move from every actor, and the lesser version adds per-move scales: Wicked
Wheel 0.694, Downburst 0.634, Slipstream 1.076, Mistral Song 0.5375, Featherlance 0.805, Eye of the
Storm 0.395. Garuda's swing is 90 % of an ordinary one on Hard (100 % lesser); the mirages swing at 80 %
with weapon damage ×5.5.

| Move | Command | Caster | Area | Script | Extra |
|---|---|---|---|---|---|
| Downburst | 23537 | Garuda, mirages | cone 10, 90° | potency 0.71 | |
| Wicked Wheel | 23538 | Garuda | circle 10 | potency 0.72 | knockback 2; only within 8 of her target |
| Slipstream | 23539 | Garuda, mirages | cone 10, 90° | magnitude 2230 | stun 3 s |
| Mistral Song | 23540 / 23568 | Garuda | cone 30 (Hard 110°, lesser 90°) | 8930 | knockback 3; sheltered players passed over |
| Mistral Shriek | 23541 / 23569 | Garuda, mirages | circle 22 | 1667 (row potency ×3) | knockback 3 |
| Aerial Blast | 23546 | Garuda | circle 50 | 5950 × tier curve | sheltered players passed over |
| Featherlance | 23550 | Razor Plume | circle 8 | 2980 | |
| Thermal Tumult | 23552 | Satin Plume | circle 5 | none | Sleep 30 s |
| Great Whirlwind | 23556 | wind column | circle 7 | 3500 | knockback 2 |
| Eye of the Storm | 23559 | wind column | ring from the eye to 44 | 5060 (final west ×1.5) | draws in |

The instant Song and Shriek (23540, 23541) go with a sheltered jump (before Aerial Blast), the cast
versions (23568, 23569) after. Shelter: a standing monolith on the line from Garuda to the player,
10-95 % of the way, its centre within 4.5 of the line.

Aerial Blast's scale by monolith tiers left (12 = all standing), linear between points: Hard 12 → 1.0,
9 → 1.0, 7 → 1.75, 3 → 4.25, 0 → 4.95; lesser 12 → 0.504, 0 → 1.513.

Readies: the move's command, motion 0x6F00000B, text 30127, Garuda held still. Readies to hit: Wicked
Wheel 1 s (Hard 2.5), Downburst 1 s (Hard 2), Slipstream 3 s, Aerial Blast 3 s. Other motions: 23542
takeoff 0x2100C000, 23543 land 0x2100D000, 23544 Plumage 0x21009000; a no-op result (command 0,
0x7C000062) applies a column's sub-state.

## Hard (normal)

| Phase | From | What happens |
|---|---|---|
| 1 | pull | A basic every 6-20 s (triangular, mode 10): Wicked Wheel 8, Downburst 2, Slipstream 1. Mistral Song 40 s after the pull, then every 54 s; a wave of six Razor Plumes 18 s after each Song |
| 2 | 600 ‰ | No more Songs. The big wave (5 + 5 plumes) 38 s after the last Plumage, at least 5 s after the line. 5 s after the last plume, Aerial Blast; at 200 ‰ it goes at once |
| 3 | after Aerial Blast, HP ≥ 400 ‰ | Downburst 1, Slipstream 1. A Mistral jump 20 s after Aerial Blast, then every 60 s: the first a Shriek from an edge, then Shriek-at-edge or Song-at-the-tank at even odds. Six mobile plumes 30 s after each jump |
| 4 | 400 ‰ (or straight after Aerial Blast below it) | Final patterns: warped air 13 s after Aerial Blast (or at once), then one at random every 80 s, repeats allowed |

Mistral Song before Aerial Blast lands just inside the ring at N, E, S or W (at random) facing C.
Jump timing (takeoff → land → readies → hit): edge 2 / 1 / 3 s, behind a rock 2 / 1.5 / 3 s, at the
target 2 / 0.5 / 1 s. While aloft Garuda is untargetable, takes no damage and her enmity is frozen;
it is put back as it was at the takeoff when she lets go. "Garuda soars high." with every jump.

Plume waves: Plumage, then two plumes a second; batches 7 s + 1 s per pair apart. Rock plumes appear
3 from their monolith, drift to a random spot every 2-7 s, stand still once hit, fly to the nearest
standing monolith 6 s before they burst, ready the burst 3 s before (Featherlance readies), and burst
15 s after they appear (300 HP, Lv55). Mobile plumes come from the 17 ring and chase a random player
(350 HP, burst after 20 s). Inert plumes go active when hit.

## Lesser (Grand Company)

The cycle of five every 8 s: three basics in turn (Wicked Wheel, Slipstream, Downburst; the sheet's
cast times), a Mistral jump, a wave of six plumes. A running plume wave holds the cycle.

| Phase | From | What happens |
|---|---|---|
| 1 | pull | The cycle; Mistral Song from the edge points in turn (N, E, S, W); rock plume waves of six (600 HP, Lv42, burst after 25 s) |
| 2 | 500 ‰ (HP holds there) | One wave of twelve rock plumes; 5 s after it ends, Aerial Blast from C |
| 3 | after Aerial Blast | The hold lifts; the west wind comes up; the cycle with mobile plumes (600 HP, 15 s) and Mistral Song at the tank |

No final patterns, no mirages, no texts.

## Winds and final patterns

Columns hit whoever is inside every 2 s, 2.5 s after they come on. Pulsing columns are on 4 s out of 8.

| Pattern | Columns | Garuda | Adds | Line |
|---|---|---|---|---|
| West wind | 1 typhoon on C; Eye of the Storm outside 14 | stays | the mirages at C ± 8 if none are up | "Garuda summons the west winds." |
| South wind | 1 on C pulsing; 2-4 circling clockwise 14 out, a turn every 40 s | stays | Satin Plume at C + (0, 17), six mobile plumes (30 s) | "Garuda summons the south winds." |
| Warped air | 1 and 2 pulsing at C + (±12, ∓12) and (±12, 12), 3 on C, 4 at C ∓ (17, 0) | stays | Suparna C + (8.5, -8.5), Chirada C + (8.5, 8.5), 3 s after the line, if none are up | 34281 "The air around you begins to warp and bend...", then "Garuda's mirages are taking physical form." |

Columns resend their position every 3 s and snap back when off their spot. Mirages: Downburst every
10-15 s and swings, no convergence on Hard (`!garuda converge` forces it: all three to C, Mistral Shriek
23569 after 2 s). The Satin Plume chases the player farthest from C, lets Thermal Tumult go on whoever
it reaches from 3 s on, and is gone 3 s after or at 30 s. Garuda's death kills the mirages and removes
the plumes.

## Not built yet

- Party bot hints (cover points, hazard lanes, gathering for Aerial Blast).
- The clear coffer, its loot (Garuda's weapons) and the exit object after a Hard clear.
- Hiding Garuda's model while aloft (only untargetable).
- Text sheet rows for the four system lines.

## Sources

| Id | Source |
|---|---|
| CL | 1.23b client data: command rows 23536-23573 (names, cast times, ranges, Mistral Shriek's magnitude), actor classes and names, the monster classes under `Monster/Garuda`, text 34281, the arena ring and monolith colliders, model motion slots (`client/docs/garuda_monoliths.md`) |
| VID | A 1.23b clear video of the Hard fight (YouTube goKSqF9fldE): timings, damage, the move mix, phase order, Song behind the monoliths, the big wave, Aerial Blast among the rocks, mirages after it |
| WEB | 2012 forum and Japanese guides (1.22): Aerial Blast by pillars left, Mistral jumps after it, plume HP, the final patterns' lines, the mirages' resistances. The video wins where they disagree |
| OLD | Older 1.x recordings: the monoliths and their cover, the wind patterns and their columns |
| OURS | Our choice where the record is silent: levels and HP, damage scales, the Grand Company version's rules, layouts, timings between moves, the tier curve's fit, pulse and tick |

No retail capture of the Howling Eye exists. Research summary:
[Garuda Encounter Research](https://claude.ai/artifact/Ty5whvYG42cFzaTM2u7bzF).
