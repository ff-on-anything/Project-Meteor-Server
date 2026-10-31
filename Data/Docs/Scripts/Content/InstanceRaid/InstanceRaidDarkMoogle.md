# InstanceRaidDarkMoogle: Thornmarch

Script: [`Data/scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.lua`](../../../../scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.lua)
Moves: `Data/scripts/Battle/Moogle.lua` and the per-move scripts under `Command/WeaponSkill/`
(`Mogdive`, `WhiskerBash`, `MoogleGoRound`, `PomFlare`, `MoogleEyeShot`, `Mognesia`, `MementoMoogle`)
and `Command/Magic/` (`Break`, `CureIv`).
Data: `Data/sql/seed/seed_thornmarch.sql` (class paths, pools 9300030-9300037, move shapes, Break and Cure IV).

Good King Moggle Mog XII, the "A Feast of Fools" fight (patch 1.20). Zone 238 (`fst0Field04`),
client director `/Director/InstanceRaid/InstanceRaidDarkMoogle`, contentID 5.

## Way in

| Step | What | Source |
|---|---|---|
| Quest | "A Feast of Fools" (`Quest/Sum/Sum6m0.lua`, 110816) from Louisoix, Apkallus Falls | CL `Sum6m0` script and text |
| Keystones | Key items 11000211-11000215, one per guardian killed while on the quest: Queen Gougou (class 2100519), Buata (2101515), Capricious Cassie (2101011), Spiteful (2106221), Great Oak (2102806), all level 55 in the West Shroud. The fifth moves the quest to Pukwa Pika | CL text 26-30, `xtx/displayName`, `quest_marker` 11062801-11062805 |
| Pukwa Pika | Class 1001836, West Shroud (153) at (-1345.0, -15.2, 359.7), a frightened and a fretful moogle in front of her, hovering 0.5, placed in game | CL `quest_marker` 11062806, navmesh height, retail screenshot for layout |
| Menu | processEvent020_2nd: fight / review requirements / nothing; after the quest, Dftfst opens it | CL `Sum6m0` |
| Entry | `enterInstanceRaid("thornmarch")` (`InstanceRaid.lua`), raid area class `RaidDungeonSimple`, kick `raidPlayerNoticeEvent` before the warp (its `startEvent` lifts the loading screen of the same-map warp), then `_setInstanceRaid(true)` and `startEvent("sum6m000", Sum6m0 actor, true, 5, start, finish, 0)` | Bowl of Embers capture pattern, CL `InstanceRaidBaseClass` |
| Exit | Kick `raidPlayerNoticeEvent` again: `clearEvent` or `failedEvent(reason)`, then back where the player entered | same |
| Clear | Keystones removed; the quest moves to Pukwa Pika, then Louisoix. A Fretful Moogle (class 1200287, client class `InstanceRaidExit`) appears near the centre and asks whether to leave (`askExit`, 52042); the rest leave when the 5 minutes run out | R-MOG Entry & rules, CL text 58-73, V-A 14:36 |

The first-run quest flow shows Pukwa Pika's line 56 before the menu (our choice: the client gives the
first run no menu of its own). The quest's sequence numbers are ours.

## Flow

| Step | Rule | Source |
|---|---|---|
| Time limit | 30:00; the fight fails at 0:00 | R-MOG Entry & rules |
| Win | Every moogle that stands in phase 2 is dead, the King included, in any order | R-MOG Entry & rules |
| Phase 1 start | Whiskerwall alone | R-MOG Fight flow |
| Arrivals | The other six in a random order. Each pops in at its own spot and waits to be pulled; the next appears when the one being fought drops to 30% HP (about 8-12 s before it falls), at its death, or 60 s after the last arrival | V-A (pop-in, idle, timing); 30% is our fit; the 60 s rule is R-MOG's model |
| Rites | 9 s after the 7th phase-1 death, or at 7:00 | R-MOG Summon sequence |
| Revival | The fallen lie where they fell until the rites; then they get up there and every moogle walks to the summoning ring (radius 8 round the centre). Survivors heal to full and keep their enmity | V-A 2:26, 5:04-5:16; R-MOG Fight flow |
| King | Arrives 4 s into the rites; readies Memento Moogle at 10 s; it lands about 13-14 s in. The squad waits until it lands | R-MOG Summon sequence |
| Phase 2 | All eight fight at once. Each moogle that dies gives the King its move | R-MOG King inheritance |

## Arena

Floor y ≈ -22.6, a disc walled at radius ≈ 22.8 round (-2368, -896) (zone collision). North is -z.

| Who | Phase-1 spot (x, z) | Ring bearing (° from north) |
|---|---|---|
| Party entry | (-2376, -888), facing NE | — |
| Whiskerwall | (-2358, -899) | 20 |
| Furryfoot | (-2383.5, -904.6) | 97 |
| Shaggysong | (-2365, -881) | 158 |
| Ruffletuft | (-2388, -895) | 212 |
| Tailturner | (-2356, -901) | 260 |
| Pomburner | (-2381, -889) | 295 |
| Woolywart | (-2379, -877) | 326 |
| King | (-2368.9, -903), in the ring's north gap, facing the centre | — |

From V-A's minimap (north-up, player-centred): bearings are reliable, distances ±20%. The ring and
the King are medium confidence; some phase-1 spots rest on brief markers (Ruffletuft, Woolywart,
Shaggysong: low). Moogles hover 0.5 above the floor (set in game; V-A suggested about 1.0, low confidence).

## Memento Moogle

The fight picks the command variant by the phase-1 kill count.

| Kills | Command | Damage | Source |
|---|---|---|---|
| 7 | 23424 | ~1,000 (±10%) | R-MOG Memento table, video values |
| 6 | 23451 | ~2,000 | R-MOG Memento table, "Memento Moogle II", 2,026 |
| 5 | 23452 | ~3,000 | Our choice: R-MOG says only "survivable with Sentinel and Stoneskin" |
| 0-4 | 23453 | 9,999, not softened | R-MOG Memento table, "Memento Moogle IV" |

The variant order (23424 = I, 23451 = II, 23452 = III, 23453 = IV) is an inference from the sheet order.

## Moves

Moves deal set bands (`Battle/Moogle.lua`), cut by Sentinel-style damage reduction. The King's copy
uses the second band.

| Move | Users | Shape | Band | King | Source |
|---|---|---|---|---|---|
| Mogdive 23414 | PLD, RNG, WHM, BRD, King | single | 200-600 | same | R-MOG Abilities |
| Whisker Bash 23415 | PLD | single, pacification 15 s | 300-500 | 450-750 | R-MOG Abilities; King band and duration are our choice |
| Moogle-Go-Round 23417 | WAR | circle r8 round the caster; sometimes chained 3 times | 450-650 | 850-1,050 | R-MOG Abilities (video 440-622, King 857) |
| Pom Flare 23421 | BLM | circle r15 round the caster, 4 s cast | 1,000-1,500 | 2,000-2,500 | R-MOG Abilities |
| Moogle Eye Shot 23420 | RNG | single, a random player | 1,100-1,800 | 2,200-2,800 | R-MOG Abilities (video 1,036-1,859, King ~2,500) |
| Mognesia 23423 | THF | circle r6 round a random player; drains MP | 300-800 MP | 400-1,000 MP | R-MOG Abilities; King band is our choice |
| Break 23438 | THF | single, a random player; petrification 30 s | — | — | R-MOG Abilities; duration is our choice |
| Cure IV 29013 | WHM | the most hurt moogle under 80% | 1,900-2,100 | 2,900-3,100 | R-MOG Abilities |
| Maximoogle 23422 | BRD on a random moogle; the King on himself | giant for 30 s: no damage taken, slow, fixated on the caster's target (the King: a random player); touching it hurts every 2 s in r3 | 1,000 | 1,500 | R-MOG Abilities; duration, speed and touch radius are our choice |

Radii are our choice: the client sheet gives ranges (Go-Round 8, Pom Flare and Mognesia 12, Memento 50)
but no area size. The sheet's cast times stay.

## Numbers that need tuning

- HP: Whiskerwall 16,000, Ruffletuft 15,000, Pomburner 9,000, the rest 11,000, King 32,000 (HP is 16-bit).
  Fitted to R-MOG's clear pace (25-45 s a moogle, about 1:45 on the King) and video B's parse.
- Levels: squad 50, King 52. Whiskerwall gets Defense +400 for the documented physical resistance.
- Move timers: 8-35 s per moogle (in the script).

## Not built yet

- Pukwa Pika's unmarked-keystone exchange (two unmarked for one enchanted, processEvent015_2nd_exchange)
  and keystones for repeat runs.
- Text lines: "The moogles begin the rites of summoning." and the exit countdown (text ids unknown).
- Call for help, Woolywart's ranged auto-attacks, Pomburner roaming, the King's possible
  invulnerability at the start of phase 2 (Famitsu only), the chest, keystones and moogle weapons.
- Summoning and arrival animations; moogles getting up from where they fell (they respawn there).
- The Fretful Moogle walking up to the party (it appears in place) and its dialogue (InstanceRaidExit
  as the client class is our inference: the model is the fretful moogle's).

## Sources

| Id | Source |
|---|---|
| R-MOG | Moogle Battle 1.x Reference (research artifact https://claude.ai/artifact/M84tx2b6ZAbcjcAPcWUygG): patch 1.20-1.23a notes, forum strategy threads, the Famitsu guide, the wiki and two frame-analysed 1.23 clears |
| CL | 1.23b client: the MoogleDark actor classes, command sheet rows 23414-23453 and 23438 |
| V-A | R-MOG's video A, "FFXIV Moggle mog fight 1.0 version" (Sayo, WHM view, 1.23): https://youtu.be/YsIeRqLols4, frame-by-frame with minimap tracking |
