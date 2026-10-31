-- Thornmarch (Good King Moggle Mog XII). Fight: Data/scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.lua,
-- spec and sources: Data/Docs/Scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.md.
-- Apply after seed_mobskill_01_commands.sql and seed_mobskill_02_statuses.sql (they rewrite 23001-23999),
-- then restart the Map Server.

-- ---- class paths: the 1.23b MoogleDark classes (tools/seed/data/client_monster_classes.txt) ---------------
UPDATE gamedata_actor_class SET classPath = CASE id
        WHEN 2210401 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkTanker'    -- Whiskerwall Kupdi Koop
        WHEN 2210402 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkAttacker'  -- Ruffletuft Kupta Kapa
        WHEN 2210403 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkHealer'    -- Furryfoot Kupli Kipp
        WHEN 2210404 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkSniper'    -- Woolywart Kupqu Kogi
        WHEN 2210405 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkNuker'     -- Pukla Puki the Pomburner
        WHEN 2210406 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkBuffer'    -- Puksi Piko the Shaggysong
        WHEN 2210407 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkDebuffer'  -- Pukna Pako the Tailturner
        WHEN 2210408 THEN '/Chara/Npc/Monster/Moogle/MoogleDarkKing'      -- Good King Moggle Mog XII
    END
  WHERE id BETWEEN 2210401 AND 2210408 AND classPath = '';
-- Property flags (targetable) and event conditions as every other monster class has them.
UPDATE gamedata_actor_class t JOIN gamedata_actor_class s ON s.id = 2207303
  SET t.propertyFlags = s.propertyFlags, t.eventConditions = s.eventConditions
  WHERE t.id BETWEEN 2210401 AND 2210408;

-- ---- pools (levels and HP come from the fight script) -------------------------------------------------------
-- (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType)
DELETE FROM server_battlenpc_pools WHERE poolId BETWEEN 9300030 AND 9300037;
INSERT INTO server_battlenpc_pools (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType) VALUES
  (9300030, 2210401, 'whiskerwall', 25, 0, 1, 4200, 1, 1, 0, 0),
  (9300031, 2210402, 'ruffletuft',  25, 0, 1, 4200, 1, 1, 0, 0),
  (9300032, 2210403, 'furryfoot',   25, 0, 1, 4200, 1, 1, 0, 0),
  (9300033, 2210404, 'woolywart',   25, 0, 1, 4200, 1, 1, 0, 0),
  (9300034, 2210405, 'pomburner',   25, 0, 1, 4200, 1, 1, 0, 0),
  (9300035, 2210406, 'shaggysong',  25, 0, 1, 4200, 1, 1, 0, 0),
  (9300036, 2210407, 'tailturner',  25, 0, 1, 4200, 1, 1, 0, 0),
  (9300037, 2210408, 'moggle_mog',  25, 0, 1, 4200, 1, 1, 0, 0);

-- ---- moves: the fight times them, so no TP; the area moves get their shapes ------------------------------
UPDATE server_battle_commands SET tpCost = 0 WHERE id BETWEEN 23414 AND 23424 OR id BETWEEN 23451 AND 23453;
UPDATE server_battle_commands SET aoeType = 1, aoeRange = 8,  aoeTarget = 1 WHERE id = 23417;   -- Moogle-Go-Round, around the caster
UPDATE server_battle_commands SET aoeType = 1, aoeRange = 15, aoeTarget = 1 WHERE id = 23421;   -- Pom Flare, around the caster
UPDATE server_battle_commands SET aoeType = 1, aoeRange = 6,  aoeTarget = 0 WHERE id = 23423;   -- Mognesia, around the target
UPDATE server_battle_commands SET aoeType = 1, aoeRange = 50, aoeTarget = 1 WHERE id IN (23424, 23451, 23452, 23453); -- Memento Moogle
UPDATE server_battle_commands SET statusId = 223013, statusDuration = 15, statusChance = 1 WHERE id = 23415; -- Whisker Bash: pacification
-- Maximoogle goes on an ally moogle; the fight applies the giant form itself.
UPDATE server_battle_commands SET statusId = 0, statusDuration = 0, statusChance = 0, mainTarget = 17, validTarget = 17 WHERE id = 23422;

-- ---- moves missing from the monster sheet seed --------------------------------------------------------------
-- 23438 Break: client sheet row 23438 (EffectMagic, Earth, 2 s cast, range 12). The animation is Mognesia's
-- slot until the real one is known. 29013 Cure IV: a client command with no seed row; Cure's animation.
DROP TEMPORARY TABLE IF EXISTS thornmarch_cmd;
CREATE TEMPORARY TABLE thornmarch_cmd AS SELECT * FROM server_battle_commands WHERE id = 23423;
UPDATE thornmarch_cmd SET id = 23438, name = 'break', aoeType = 0, aoeRange = 0, basePotency = 0, statusId = 223004,
  statusDuration = 30, statusChance = 1, castType = 3, castTime = 2000, recastTime = 3, tpCost = 0,
  worldMasterTextId = 30328, commandType = 4, actionType = 4, actionProperty = 8;
REPLACE INTO server_battle_commands SELECT * FROM thornmarch_cmd;
DROP TEMPORARY TABLE thornmarch_cmd;

CREATE TEMPORARY TABLE thornmarch_cmd AS SELECT * FROM server_battle_commands WHERE id = 27346;
UPDATE thornmarch_cmd SET id = 29013, name = 'cure_iv', mainTarget = 17, validTarget = 17, `range` = 20,
  castTime = 2000, recastTime = 7, mpCost = 0, validUser = 2;
REPLACE INTO server_battle_commands SELECT * FROM thornmarch_cmd;
DROP TEMPORARY TABLE thornmarch_cmd;

-- ---- the way in: Pukwa Pika south of Turning Leaf (West Shroud, quest_marker 11062806) -------------------
-- She and her two moogles talk through quests (Sum6m0, Dftfst). Ground height from the zone navmesh,
-- plus the 0.5 a moogle hovers; layout and facing placed in game against a retail screenshot.
UPDATE gamedata_actor_class SET
    classPath = '/Chara/Npc/Populace/PopulaceStandard',
    propertyFlags = 19,
    eventConditions = '{"talkEventConditions":[{"unknown1":4,"unknown2":0,"conditionName":"talkDefault"}],"noticeEventConditions":[{"unknown1":0,"unknown2":1,"conditionName":"noticeEvent"}]}'
WHERE id IN (1001836, 1001837, 1001838) AND classPath = '';

DELETE FROM server_eventnpc_spawn_locations WHERE uniqueId LIKE 'thornmarch\_%';
INSERT INTO server_eventnpc_spawn_locations
    (actorClassId, uniqueId, zoneId, privateAreaName, privateAreaLevel, positionX, positionY, positionZ, rotation, motionPack)
VALUES
    (1001836, 'thornmarch_pukwa_pika', 153, '', 0, -1344.97, -15.20, 359.72, 3.014, 0),
    (1001837, 'thornmarch_frightened', 153, '', 0, -1341.41, -15.35, 355.79, 3.138, 0),
    (1001838, 'thornmarch_fretful',    153, '', 0, -1348.13, -15.32, 356.08, 2.798, 0);

-- ---- the way out: the Fretful Moogle the fight spawns after a clear (InstanceRaidExit, askExit) ---------
UPDATE gamedata_actor_class SET
    classPath = '/Chara/Npc/Object/InstanceRaidExit',
    propertyFlags = 19,
    eventConditions = '{"talkEventConditions":[{"unknown1":4,"unknown2":0,"conditionName":"talkDefault"}],"noticeEventConditions":[{"unknown1":0,"unknown2":1,"conditionName":"noticeEvent"}]}'
WHERE id = 1200287 AND classPath = '';
