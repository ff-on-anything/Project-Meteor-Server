-- The Howling Eye: Garuda, her monoliths, plumes, mirages and wind columns for
-- Data/scripts/Content/InstanceRaid/Garuda.lua (both versions use these pools; level and HP come from
-- the fight script). Sources and numbers: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
-- Idempotent. Restart the map server after applying (actor classes, pools and battle commands load at
-- boot).
--
-- Pool id = actor class id + 7000000. No move lists: every Garuda move is started by the fight script.

-- ---- actor classes -----------------------------------------------------------------------------------
-- The client's Garuda classes have empty class paths, and the map server skips classes without one.
-- Which class path goes with which id follows the names. Property flags and event conditions as
-- IfritNormal's for the fighting actors, IfritDummy's for the monoliths and the wind column.
UPDATE gamedata_actor_class t JOIN gamedata_actor_class s ON s.id = 2207303
  SET t.classPath = CASE t.id
        WHEN 2209501 THEN '/Chara/Npc/Monster/Garuda/GarudaNormal'        -- Garuda (the Grand Company raid spawns her as GarudaLesser)
        WHEN 2209510 THEN '/Chara/Npc/Monster/Garuda/GarudaFeather'       -- Razor Plume
        WHEN 2209512 THEN '/Chara/Npc/Monster/Garuda/GarudaFeather'       -- Satin Plume
        WHEN 2209514 THEN '/Chara/Npc/Monster/Garuda/GarudaMirageNormal'  -- Suparna
        WHEN 2209515 THEN '/Chara/Npc/Monster/Garuda/GarudaMirageNormal'  -- Chirada
      END,
      t.propertyFlags = s.propertyFlags,
      t.eventConditions = IFNULL(t.eventConditions, s.eventConditions)
  WHERE t.id IN (2209501, 2209510, 2209512, 2209514, 2209515) AND t.classPath = '';

UPDATE gamedata_actor_class t JOIN gamedata_actor_class s ON s.id = 2207305
  SET t.classPath = CASE t.id
        WHEN 2209506 THEN '/Chara/Npc/Monster/Garuda/GarudaLesser'        -- Monolith (m526 variants 1-4)
        WHEN 2209507 THEN '/Chara/Npc/Monster/Garuda/GarudaLesser'
        WHEN 2209508 THEN '/Chara/Npc/Monster/Garuda/GarudaLesser'
        WHEN 2209509 THEN '/Chara/Npc/Monster/Garuda/GarudaLesser'
        WHEN 2209516 THEN '/Chara/Npc/Monster/Lentigo/LentigoGarudaTyphoon' -- wind column (m999 e003)
      END,
      t.propertyFlags = s.propertyFlags,
      t.eventConditions = IFNULL(t.eventConditions, s.eventConditions)
  WHERE t.id IN (2209506, 2209507, 2209508, 2209509, 2209516) AND t.classPath = '';

-- ---- pools -------------------------------------------------------------------------------------------
-- (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType)
-- Genus 59 gives the wind affinities. combatDmgMult and delays are our fit: Garuda a step under Ifrit's
-- 5.5 at 5 s.
DELETE FROM server_battlenpc_pools WHERE poolId IN (9209501, 9209506, 9209507, 9209508, 9209509, 9209510, 9209512, 9209514, 9209515, 9209516);
INSERT INTO server_battlenpc_pools (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType) VALUES
  (9209501, 2209501, 'garuda',             59, 0, 1, 4000, 5.0, 1, 0, 0),   -- GarudaNormal: Garuda
  (9209506, 2209506, 'garuda_monolith_1',  59, 0, 1, 5000, 1,   0, 0, 0),   -- Monolith
  (9209507, 2209507, 'garuda_monolith_2',  59, 0, 1, 5000, 1,   0, 0, 0),
  (9209508, 2209508, 'garuda_monolith_3',  59, 0, 1, 5000, 1,   0, 0, 0),
  (9209509, 2209509, 'garuda_monolith_4',  59, 0, 1, 5000, 1,   0, 0, 0),
  (9209510, 2209510, 'garuda_razor_plume', 59, 0, 1, 4000, 2.0, 1, 0, 0),   -- GarudaFeather: Razor Plume
  (9209512, 2209512, 'garuda_satin_plume', 59, 0, 1, 5000, 1,   1, 0, 0),   -- GarudaFeather: Satin Plume
  (9209514, 2209514, 'garuda_suparna',     59, 0, 1, 4000, 4.0, 1, 0, 0),   -- GarudaMirageNormal: Suparna
  (9209515, 2209515, 'garuda_chirada',     59, 0, 1, 4000, 4.0, 1, 0, 0),   -- GarudaMirageNormal: Chirada
  (9209516, 2209516, 'garuda_typhoon',     59, 0, 1, 5000, 1,   0, 0, 0);   -- LentigoGarudaTyphoon: wind column

-- ---- pool mods: HP (0); the fight sets HP per version anyway. MobModifier.Roams (24) = 0. ------------
DELETE FROM server_battlenpc_pool_mods WHERE poolId IN (9209501, 9209506, 9209507, 9209508, 9209509, 9209510, 9209512, 9209514, 9209515, 9209516);
INSERT INTO server_battlenpc_pool_mods (poolId, modId, modVal, isMobMod) VALUES
  (9209501, 0, 32767, 0), (9209510, 0, 1100, 0), (9209512, 0, 2500, 0),
  (9209514, 0, 9000, 0), (9209515, 0, 6000, 0),
  (9209501, 24, 0, 1), (9209506, 24, 0, 1), (9209507, 24, 0, 1), (9209508, 24, 0, 1), (9209509, 24, 0, 1),
  (9209510, 24, 0, 1), (9209512, 24, 0, 1), (9209514, 24, 0, 1), (9209515, 24, 0, 1), (9209516, 24, 0, 1);

-- ---- battle commands: corrections to the generated Garuda rows ---------------------------------------
-- Cast times, ranges, damage type and element stay as the command sheet has them. The fight fires every
-- move itself, so what matters here is the hit motion; the area columns are kept in step for anything
-- that reads the rows. Areas: the sheet's range read as the area's size; cones 90 degrees
-- (aoeConeAngle 0.5, in units of pi). Motions 0x21 << 24 | slot << 12 on Garuda's m851 (Downburst 2,
-- Wicked Wheel 3, Slipstream 4, Mistral Shriek 5, Mistral Song 6, Aerial Blast 11), the wind column's
-- m999 e003 (Great Whirlwind 15, Eye of the Storm 18) and the plumes' m527 (1).
UPDATE server_battle_commands SET aoeType = 2, aoeTarget = 1, aoeRange = 10, aoeConeAngle = 0.5,
    modelAnimation = 2, effectAnimation = 0, battleAnimation = 553656320 WHERE id = 23537;                 -- Downburst
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 10, aoeConeAngle = 0,
    modelAnimation = 3, effectAnimation = 0, battleAnimation = 553660416 WHERE id = 23538;                 -- Wicked Wheel
UPDATE server_battle_commands SET aoeType = 2, aoeTarget = 1, aoeRange = 10, aoeConeAngle = 0.5,
    modelAnimation = 4, effectAnimation = 0, battleAnimation = 553664512 WHERE id = 23539;                 -- Slipstream
UPDATE server_battle_commands SET aoeType = 2, aoeTarget = 1, aoeRange = 30, aoeConeAngle = 0.5,
    modelAnimation = 6, effectAnimation = 0, battleAnimation = 553672704 WHERE id IN (23540, 23568);       -- Mistral Song
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 22, aoeConeAngle = 0,
    modelAnimation = 5, effectAnimation = 0, battleAnimation = 553668608 WHERE id IN (23541, 23569);       -- Mistral Shriek
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 50, aoeConeAngle = 0,
    modelAnimation = 11, effectAnimation = 0, battleAnimation = 553693184 WHERE id IN (23546, 23570, 23571, 23572); -- Aerial Blast
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 8, aoeConeAngle = 0,
    modelAnimation = 1, effectAnimation = 0, battleAnimation = 553652224 WHERE id IN (23550, 23573);       -- Featherlance
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 5, aoeConeAngle = 0,
    modelAnimation = 1, effectAnimation = 0, battleAnimation = 553652224 WHERE id = 23552;                 -- Thermal Tumult
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 12, aoeConeAngle = 0,
    modelAnimation = 15, effectAnimation = 0, battleAnimation = 553709568 WHERE id = 23556;                -- Great Whirlwind
UPDATE server_battle_commands SET aoeType = 1, aoeTarget = 1, aoeRange = 44, aoeMinRange = 12, aoeConeAngle = 0,
    modelAnimation = 18, effectAnimation = 0, battleAnimation = 553721856 WHERE id = 23559;                -- Eye of the Storm
