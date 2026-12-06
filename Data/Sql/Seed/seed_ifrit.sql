-- The Bowl of Embers: Ifrit and his helpers for Data/Scripts/Content/InstanceRaid/Ifrit.lua (all three
-- versions use these pools; level and HP come from the fight script). Sources and numbers:
-- Data/Docs/Scripts/Content/InstanceRaid/Ifrit.md. Idempotent. Restart the map server after applying
-- (actor classes and pools load at boot).
--
-- Pool id = actor class id + 7000000. No move lists: every Ifrit move is started by the fight script.
-- combatDelay 5000: Ifrit swings about every 5 s. combatDmgMult 5.5 fits his swings to retail hits
-- on Lv50 players. Genus 54 (fire elemental) gives him the fire affinities.

-- ---- actor class: the infernal nail ------------------------------------------------------------------
-- 2207307 is the client's IfritAnchor (displayName 3207303 "infernal nail"); its classPath is empty, and
-- the map server skips classes without one. Event conditions and property flags as IfritDummy's.
UPDATE gamedata_actor_class t JOIN gamedata_actor_class s ON s.id = 2207305
  SET t.classPath = '/Chara/Npc/Monster/Ifrit/IfritAnchor', t.propertyFlags = s.propertyFlags,
      t.eventConditions = IFNULL(t.eventConditions, s.eventConditions)
  WHERE t.id = 2207307 AND t.classPath = '';

-- ---- pools -------------------------------------------------------------------------------------------
-- (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType)
DELETE FROM server_battlenpc_pools WHERE poolId IN (9207303, 9207305, 9207307, 9207310);
INSERT INTO server_battlenpc_pools (poolId, actorClassId, name, genusId, currentJob, combatSkill, combatDelay, combatDmgMult, aggroType, immunity, linkType) VALUES
  (9207303, 2207303, 'ifrit',        54, 0, 1, 5000, 5.5, 1, 0, 0),   -- IfritNormal: Ifrit and the Crimson Cyclone images
  (9207305, 2207305, 'ifrit_dummy',  54, 0, 1, 5000, 1,   0, 0, 0),   -- IfritDummy: Eruption and Radiant Plume markers
  (9207307, 2207307, 'ifrit_nail',   54, 0, 1, 5000, 1,   0, 0, 0),   -- IfritAnchor: infernal nail
  (9207310, 2207310, 'ifrit_hotair', 54, 0, 1, 5000, 1,   0, 0, 0);   -- IfritHotAir: Sear

-- ---- pool mods: HP (0), MP (1), Regen (48) ---------------------------------------------------------------
-- All Ifrit actors have 4400 MP. Regen 51 HP per 3 s tick: Ifrit's HP recovery during the fight, fitted
-- together with his 32,000 HP. The lesser fight turns it off in its config.
DELETE FROM server_battlenpc_pool_mods WHERE poolId IN (9207303, 9207305, 9207307, 9207310);
INSERT INTO server_battlenpc_pool_mods (poolId, modId, modVal, isMobMod) VALUES
  (9207303, 0, 32000, 0), (9207303, 1, 4400, 0), (9207303, 48, 51, 0),
  (9207305, 1, 4400, 0),
  (9207307, 0, 2857, 0), (9207307, 1, 4400, 0),
  (9207310, 1, 4400, 0);
