--[[
The Bowl of Embers: Ifrit, one mechanics module for the InstanceRaidLesserIfrit, InstanceRaidNormalIfrit
and InstanceRaidHyperIfrit directors. Each version is a config over the normal fight's numbers.
Moves, phases, numbers and sources: Data/Docs/Scripts/Content/InstanceRaid/Ifrit.md.
--]]

local Ifrit = ContentArea.define("Ifrit")

-- The content area and director each client director variant runs in.
function Ifrit.areaFor(director, contentId)
	return {
		zone = 240,
		classPath = "/Area/PrivateArea/Occupancy/RaidDungeonSimple",
		name = director:sub(1, 1):lower() .. director:sub(2),
		director = "InstanceRaid/" .. director,
		raid = true,
		contentId = contentId,
		music = 7,
	}
end
Ifrit.entry = { 2508.8, 247.0, 2211.2, 1.56 }
Ifrit.exit = { zone = 174, at = { 1506.872, 282.0, 1295.155, 0.54 } }

local CENTRE = { 2526.60, 248.34, 2208.06 }
local BOSS_AT = { 2542.4, 248.5, 2213.5 }
local POOL_IFRIT, POOL_DUMMY, POOL_NAIL, POOL_HOTAIR = 9207303, 9207305, 9207307, 9207310
local WEATHER_PRIMAL = 8028
local ARRIVAL_WAIT = 90
local EXIT_SECONDS = 10
local SPAWN_TYPE_EXIT = 2
local CLEARED = 9
local FAILED = { left = 1, ko = 2, time = 3 }

local C = {
	AUTO_A = 23003, AUTO_B = 23005, AUTO_C = 23360,
	SEAR = 23361, VULCAN = 23362, INCINERATE = 23363, ERUPTION_READY = 23364, CYCLONE = 23365,
	CYCLONE_ECHO = 23366, PLUME_READY = 23367, RAGE = 23369, INVOKE = 23371, VANISH = 23372,
	APPEAR = 23373, ERUPTION = 23374, ERUPTION_MARK = 23375, PLUME = 23376, NAIL_RISE = 23377,
	HORNS = 23378, PLUME_MARK = 23404, HELLFIRE = 23409, SEAR_BY_BOSS = 23577,
}
local A = {
	AUTO = 0x11001000, AUTO_C = 0x21001000,
	ERUPTION_READY = 0x6F00000D, ERUPTION_THROW = 0x21005000,
	PLUME_READY = 0x6F00000F, PLUME_THROW = 0x2100A000, MARK = 0x211F5000,
	RAGE = 0x2100F000, INVOKE = 0x21011000, VANISH = 0x21012000, APPEAR = 0x21013000,
	HORNS = 0x21014000, ECHO = 0x21008000, NAIL_RISE = 0x21001000, HELLFIRE_READY = 0x6F000010,
	NONE = 0x7C000062,
}
local T = {
	READIES = 30127, RAGE = 34241, INVOKE = 34243, NAIL_APPEARS = 34244, NAIL_FADES = 34245,
	HORNS = 34282, DRAWS_ENERGY = 34283,
}
local CH_ERUPTION, CH_PLUME, CH_HELLFIRE = 0xD0, 0xB0, 0xA0

-- Sub-state mode bits play model timelines. Ifrit: 0x10 hidden, 0x40 raging flames. IfritDummy:
-- 0x10 Radiant Plume circle, 0x20 Eruption circle. IfritAnchor: 0x10 risen. Guard 0x40 is on every
-- Ifrit actor; without it the helpers take the target and Ifrit can't be selected.
local MODE_HIDDEN, MODE_FLAMES = 0x10, 0x40
local MODE_PLUME, MODE_ERUPTION, MODE_RISEN = 0x10, 0x20, 0x10
local GUARD = 0x40
-- The client shows a negative potencial as a Notorious Monster ("??" for the level).
local POTENCIAL_NM = -1.0
local MOD_DEFENSE, MOD_REGEN, MOD_MINIMUM_HP_LOCK, MOD_DAMAGE_TAKEN_DOWN = 18, 48, 114, 126
local MAIN_STATE_PASSIVE, MAIN_STATE_ACTIVE = 0, 2

local DUMMIES = 9
local MARK_TO_HIT = 4
-- A swing still playing on the client swallows the next move's motion.
local WIND_UP = 3
local NAIL_SETTLE = 6
local HELLFIRE_RECOVER = 8
local R_SEAR, R_MARK, R_HELLFIRE, LANE_WIDTH = 8, 7.5, 50, 6
local CORNER = 14.5
local CYCLONE_EDGE = CORNER * math.sqrt(2)
local NAIL_FADE_ANIM, NAIL_FADE_AFTER, NAIL_REMOVE_GAP = 0x04000BB9, 5, 3
local CORPSE_SECONDS = 600

-- { dx, dz, dy } from the centre: the four inner nails, then the hyper fight's outer ring of eight.
local NAIL_OFFSETS = {
	{ 0.6, -11.0, 1.00 }, { 0.2, 11.1, 1.18 }, { -11.5, -2.0, -0.39 }, { 13.3, -1.8, 0.88 },
	{ 15.71, 6.51, 1.22 }, { 6.51, 15.71, 1.73 }, { -6.51, 15.71, 0.29 }, { -15.71, 6.51, -0.10 },
	{ -15.71, -6.51, -0.17 }, { -6.51, -15.71, 0.25 }, { 6.51, -15.71, 1.81 }, { 15.71, -6.51, 1.53 },
}

-- Radiant Plume's 7 m lattice. Six columns: both far points, one inner, three middle; nine: both
-- inner and five middle. The hyper fight adds a ring of nine and a block of four.
local PLUME_FAR = { { 0, 21 }, { 0, -21 } }
local PLUME_INNER = { { 0, 7 }, { 0, -7 } }
local PLUME_MID = { { 14, 0 }, { -14, 0 }, { 14, 14 }, { 14, -14 }, { -14, 14 }, { -14, -14 } }
local PLUME_RING_RADIUS, PLUME_RING_COUNT = 16, 9
local PLUME_BLOCK = { { 5, 5 }, { 5, -5 }, { -5, 5 }, { -5, -5 } }
local PLUME_SECOND_GAP = 1

-- Hellfire by nails still standing out of four; bigger sets keep the shares, and more than
-- three quarters standing is lethal.
local HELLFIRE_NAIL_SCALE = { [0] = 1.0, 1.13, 1.26, 1.39, 10.0 }
local HELLFIRE_LETHAL = 10.0

local BOSS_PROFILE = {
	behaviors = { Roam = false, Leash = false, Detect = false },
	rules = {},
}
local INERT = {
	behaviors = { Idle = false, Roam = false, Combat = false, Leash = false, Detect = false },
	senses = { sight = false, sound = false, magic = false, lowHp = false },
	rules = {},
}

-- The normal fight; lesser and hyper override what differs. Phase lines are per mille of
-- Ifrit's HP. autos: potency of 23003, 23005 and 23360 in percent of an ordinary swing.
local NORMAL = {
	level = 58, hp = 32000, nailHp = 2857, regen = nil, damageTakenDown = 0,
	damageScale = 1, autos = { 100, 100, 125 },
	p2 = 725, p3 = 548, nailAt = { 397 }, nailSets = { { 1, 2, 3, 4 } }, lateAfter = nil,
	firstMove = "cyclone", moveGap = { 10, 14 },
	plume = true, plumeEvery = 40, plumeStyle = "lattice", plumeBeforeRage = false,
	cycloneMinGap = 25, cycloneChance = 0.35, cycloneMaxGap = nil, cycloneTriple = "late",
	sear = { 6, 9 }, searLate = { 4, 5 }, searByBoss = false, searCommand = C.SEAR,
	eruptWaves = { 1, 3 }, eruptFollow = 3, eruptFollowWaves = 3, eruptEarlyFollow = nil, eruptSparesTank = false,
	hellfireCap = 90, hellfireDrawText = false, horns = false, timeLimit = 1800,
}

local function version(overrides)
	local cfg = {}
	for k, v in pairs(NORMAL) do cfg[k] = v end
	for k, v in pairs(overrides) do cfg[k] = v end
	return cfg
end

Ifrit:variant("lesser", version({
	level = 27, hp = 7500, nailHp = 700, regen = 0, damageScale = 0.79, autos = { 40, 40, 50 },
	p2 = 850, p3 = 550, nailAt = { 300 }, nailSets = { { 1, 2 } }, moveGap = { 12, 16 },
	plume = false, cycloneMinGap = 45, cycloneChance = 0.3, cycloneTriple = "never",
	sear = { 8, 11 }, searLate = { 6, 8 }, eruptWaves = { 1, 1 }, eruptFollow = 2, eruptFollowWaves = 2,
	hellfireCap = 75,
}))

Ifrit:variant("normal", version({}))

Ifrit:variant("hyper", version({
	hp = 32767, nailHp = 3800, damageTakenDown = 30, damageScale = 1.15, autos = { 95, 95, 119 },
	p2 = 1000, p3 = false, nailAt = { 800, 600, 300 },
	nailSets = { { 1, 2, 3, 4 }, { 5, 6, 7, 8, 9, 10, 11, 12 }, { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 } },
	lateAfter = 2, firstMove = false, cycloneMinGap = 150, cycloneMaxGap = 210,
	plumeStyle = "patterns", plumeBeforeRage = true, eruptEarlyFollow = 1, eruptSparesTank = true,
	searByBoss = true, searCommand = C.SEAR_BY_BOSS, hellfireCap = 80, hellfireDrawText = true, horns = true,
}))

local function faceRot(fx, fz, tx, tz)
	return math.atan2(tx - fx, tz - fz)
end

local function alive(npc)
	return npc ~= nil and npc:isAlive() and npc.cs.CurrentArea ~= nil
end

local function copyList(list)
	local out = {}
	for i, v in ipairs(list) do out[i] = v end
	return out
end

local function hellfireScale(left, total)
	if total <= 4 then return HELLFIRE_NAIL_SCALE[math.min(left, 4)] end
	local threeQuarters = math.floor(total * 3 / 4)
	if left > threeQuarters then return HELLFIRE_LETHAL end
	return 1.0 + (HELLFIRE_NAIL_SCALE[3] - 1.0) * left / threeQuarters
end

function Ifrit:setup()
	local c = self.cfg
	self.cs.Area.zoneInWeather = WEATHER_PRIMAL
	self:timeLimit(c.timeLimit)
	self:arena({ circle = { centre = CENTRE, radius = 22 }, out = "push" })
	local at = { BOSS_AT[1], BOSS_AT[2], BOSS_AT[3], faceRot(BOSS_AT[1], BOSS_AT[3], CENTRE[1], CENTRE[3]) }
	self.boss = self:spawn("boss", { pool = POOL_IFRIT, level = c.level, hp = c.hp, at = at,
		faction = "Monster", profile = BOSS_PROFILE })
	self:objective("ifrit", Objective.kill("boss"), { wins = true })
	if self.boss == nil then return end
	local cs = self.boss.cs
	self:dress(self.boss)
	-- He can't fall before his last Hellfire.
	cs:SetMod(MOD_MINIMUM_HP_LOCK, 1)
	if c.regen then cs:SetMod(MOD_REGEN, c.regen) end
	if c.damageTakenDown > 0 then cs:SetMod(MOD_DAMAGE_TAKEN_DOWN, c.damageTakenDown) end
	self:setAutos(1)
	-- The helpers wait on Ifrit's spot, passive until the pull.
	self.dummies = {}
	for i = 1, DUMMIES do self.dummies[i] = self:spawnHelper(POOL_DUMMY, at) end
	if not c.searByBoss then self.hotAir = self:spawnHelper(POOL_HOTAIR, at) end

	self.phase, self.now, self.busyUntil = 1, 0, 0
	self.nextMoveAt, self.nextSearAt, self.returnedAt = 0, 0, -1000
	self.lastCycloneAt, self.lastPlumeAt = -1000, -1000
	self.nailPhases, self.nailsLeft, self.nailTotal = 0, 0, 0
	self.nails, self.corpses, self.clones = {}, {}, {}
	self.dummyTurn = 0
end

-- Ifrit waits until everyone has been through the raid event (the director sets
-- player.raidStarted when the intro's startEvent returns).
function Ifrit:onStart()
	waitUntil(function()
		for _, p in ipairs(self:participants()) do
			if not p.cs.raidStarted then return false end
		end
		return true
	end, ARRIVAL_WAIT)
	self:goto("fight")
end

-- Shows each player still here the clear or failure, through the director's raidPlayerNoticeEvent.
-- clearEvent and failedEvent lock the client up unless its raid has started.
function Ifrit:showOutcome(result, reason)
	local area, director = self.cs.Area, self.cs.Director
	local outcome = result == "win" and CLEARED or FAILED[reason] or 4
	for _, p in ipairs(self:participants()) do
		local player = p.cs
		if player.playerSession ~= nil and player.CurrentArea == area and player.raidStarted then
			player.raidOutcome = outcome
			player:KickEvent(director, "raidPlayerNoticeEvent", false)
		end
	end
end

function Ifrit:onEnd(result, reason)
	self:showOutcome(result, reason)
	wait(EXIT_SECONDS)
	local area, director = self.cs.Area, self.cs.Director
	local x = self.exit.at
	for _, p in ipairs(self:participants()) do
		local player = p.cs
		if player.playerSession ~= nil and player.CurrentArea == area then
			if player:IsDead() then player:Revive(100) end
			pcall(function() player:RemoveDirector(director) end)
			GetWorldManager():DoZoneChange(player, self.exit.zone, nil, 0, SPAWN_TYPE_EXIT, x[1], x[2], x[3], x[4] or 0)
		end
	end
	pcall(function() area:ContentFinished() end)
end

-- Actors

-- Set before the spawn reaches the client: the guard and potencial go out with it.
function Ifrit:dress(npc)
	local cs = npc.cs
	cs.currentSubState.guard = GUARD
	cs.charaWork.battleSave.potencial = POTENCIAL_NM
	cs.noExp = true
	cs.moveDamageScale = self.cfg.damageScale
end

-- Never selected, never swings or moves; acts only through the fight's own calls.
function Ifrit:spawnHelper(pool, at, group, extra)
	local spec = { pool = pool, level = self.cfg.level, at = at, faction = "Monster", profile = INERT }
	for k, v in pairs(extra or {}) do spec[k] = v end
	local npc = self:spawn(group or "helpers", spec)
	if npc == nil then return nil end
	self:dress(npc)
	npc.cs.isAutoAttackEnabled = false
	npc:targetable(false)
	return npc
end

function Ifrit:helpers()
	local list = copyList(self.dummies)
	if self.hotAir then table.insert(list, self.hotAir) end
	return list
end

function Ifrit:setAutos(phase)
	local p = self.cfg.autos
	local swings = { { C.AUTO_A, A.AUTO, p[1], 1 }, { C.AUTO_B, A.AUTO, p[2], 1 } }
	if phase >= 2 then swings[3] = { C.AUTO_C, A.AUTO_C, p[3], 6 } end
	self.boss:autoAttacks(swings)
end

function Ifrit:bossMode()
	return (self.hidden and MODE_HIDDEN or 0) + (self.raging and MODE_FLAMES or 0)
end

-- The hidden bit goes before the vanish motion; a leftover chant would block it.
function Ifrit:vanish()
	local boss = self.boss
	self.hidden = true
	boss:hold(true)
	boss.cs.currentSubState.chantId = 0
	boss:mode(self:bossMode())
	boss:targetable(false)
	boss:playAction(C.VANISH, A.VANISH, 0, 1)
end

function Ifrit:appear()
	local boss = self.boss
	self.hidden = false
	boss:targetable(true)
	boss:mode(self:bossMode())
	boss:playAction(C.APPEAR, A.APPEAR, 0, 1)
end

-- Back where he left: the no-op result, the move, the sub-state, the appear. Held 2 s more: a
-- swing that lands before the appear cuts his fade-in.
function Ifrit:returnBoss(back)
	for _, clone in ipairs(self.clones) do self:despawn(clone) end
	self.clones = {}
	local boss = self.boss
	if not alive(boss) then return end
	boss:playAction(0, A.NONE, 0, 1)
	boss:warp({ back.x, back.y, back.z, rot = back.rot })
	self:appear()
	self.returnedAt = self.now
	self:after(2, function()
		if alive(boss) then boss:hold(false) end
	end)
end

function Ifrit:startRage()
	self.raging = true
	self.boss:mode(self:bossMode())
	self.boss:playAction(C.RAGE, A.RAGE, T.RAGE, 1)
end

function Ifrit:throw(command, anim)
	local boss = self.boss
	if not alive(boss) then return end
	boss:chant(0)
	boss:playAction(command, anim, 0, 0)
	boss:hold(false)
end

function Ifrit:nextDummy()
	self.dummyTurn = self.dummyTurn % DUMMIES + 1
	return self.dummies[self.dummyTurn]
end

function Ifrit:busy() return self.now < self.busyUntil end

function Ifrit:setBusy(seconds)
	self.busyUntil = math.max(self.busyUntil, self.now + seconds)
end

function Ifrit:gap(range) return self:int(range[1], range[2]) end

-- The fight, once a second

function Ifrit:phase_fight()
	self:every(1, function() self:tick() end)
end

function Ifrit:tick()
	self.now = self.now + 1
	local boss, c = self.boss, self.cfg
	if not alive(boss) then return end
	self:activateNails()
	if not self.pulled then
		if not boss:isEngaged() then return end
		self.pulled = true
		-- Spawned active, the helpers broke the cutscene skip.
		for _, h in ipairs(self:helpers()) do
			if alive(h) then h.cs:ChangeState(MAIN_STATE_ACTIVE) end
		end
	end

	local hp = math.floor(boss:hp() * 1000 / math.max(boss:maxHp(), 1))
	if not self:busy() and self.windUpUntil == nil then
		local nailAt = c.nailAt[self.nailPhases + 1]
		if self.phase == 1 and hp <= c.p2 then
			self:enterPhase2()
			return
		elseif self.phase == 2 and c.p3 and hp <= c.p3 then
			self:enterPhase3()
			return
		elseif (self.phase == 3 or (self.phase == 2 and not c.p3)) and nailAt and hp <= nailAt then
			self:enterNails()
			return
		end
	end

	if self.raging and not self.hidden and self.now >= self.nextSearAt and self.now >= self.returnedAt + 2 then
		self:sear()
		self.nextSearAt = self.now + self:gap(self.late and c.searLate or c.sear)
	end

	if self.phase == 4 and self.nailsSpawned and not self.hellfireStarted and not self:busy()
		and (self.nailsLeft <= 0 or self.now >= self.hellfireCapAt) then
		self:startHellfire()
		return
	end

	if ((self.phase >= 2 and not self.hellfireStarted) or self.forceMove) and not self:busy()
		and self.now >= self.nextMoveAt then
		self:windUp()
	end
end

-- Phases

function Ifrit:enterPhase2()
	local c = self.cfg
	self.phase = 2
	self:setAutos(2)
	if c.firstMove then
		self.forceMove = c.firstMove
		self.nextMoveAt = self.now + 4
	else
		self.nextMoveAt = self.now + self:gap(c.moveGap)
		self.lastCycloneAt, self.lastPlumeAt = self.now, self.now
	end
end

function Ifrit:enterPhase3()
	local c = self.cfg
	self.phase = 3
	self:startRage()
	self:setBusy(2)
	self.nextSearAt = self.now + 6
	self.lastPlumeAt = self.now + 8 - c.plumeEvery
	self.nextMoveAt = math.max(self.nextMoveAt, self.now + 8)
end

function Ifrit:enterNails()
	local c, boss = self.cfg, self.boss
	self.phase = 4
	self.nailPhases = self.nailPhases + 1
	self.hellfireStarted, self.nailsSpawned = false, false
	boss:playAction(C.INVOKE, A.INVOKE, T.INVOKE, 0)
	self:setBusy(3)
	self.hellfireCapAt = self.now + c.hellfireCap
	self:after(1, function() self:spawnNails() end)
	if c.horns then
		self:setBusy(4)
		self:after(2, function()
			if alive(boss) then boss:playAction(C.HORNS, A.HORNS, T.HORNS, 1) end
		end)
	end
end

-- Move rotation: Radiant Plume every plumeEvery s once raging; Crimson Cyclone at its chance once
-- its gap has passed (always after the longest gap); otherwise Eruption, Incinerate or Vulcan
-- Burst, never the same twice running.

function Ifrit:windUp()
	if self.windUpUntil == nil then
		self.boss:hold(true)
		self.windUpUntil = self.now + WIND_UP
		return
	end
	if self.now < self.windUpUntil then return end
	self.windUpUntil = nil
	self:nextMove()
end

function Ifrit:nextMove()
	local c, t = self.cfg, self.now
	local move = self.forceMove
	if move == nil then
		local sinceCyclone = t - self.lastCycloneAt
		if c.plume and (self.raging or c.plumeBeforeRage) and t - self.lastPlumeAt >= c.plumeEvery then
			move = "plume"
		elseif (c.cycloneMaxGap and sinceCyclone >= c.cycloneMaxGap)
			or (sinceCyclone >= c.cycloneMinGap and self:chance(c.cycloneChance)) then
			move = "cyclone"
		else
			local pool = {}
			for _, m in ipairs({ "eruption", "incinerate", "vulcan" }) do
				if m ~= self.lastMove then table.insert(pool, m) end
			end
			move = pool[self:int(1, #pool)]
		end
	end

	local started
	if move == "plume" then
		started = self:radiantPlume()
	elseif move == "cyclone" then
		started = self:crimsonCyclone()
	elseif move == "eruption" then
		started = self:eruption()
	else
		started = self:bossSkill(move == "vulcan" and C.VULCAN or C.INCINERATE)
		-- A Sear flinch as Vulcan Burst lands makes the client drop its knockback.
		if started and move == "vulcan" then self.nextSearAt = math.max(self.nextSearAt, t + 4) end
		self.boss:hold(false)
	end
	if not started then
		self.boss:hold(false)
		return
	end
	self.forceMove, self.lastMove = nil, move
	self.nextMoveAt = math.max(t + self:gap(c.moveGap), self.busyUntil + 1)
end

-- Vulcan Burst and Incinerate: his own moves, readied for 2 s by their command rows.
function Ifrit:bossSkill(command)
	local boss = self.boss
	local target = boss:target()
	if target == nil or not target:isAlive() then target = self:pick(1)[1] end
	if target == nil or not boss:useNow(command, target) then return false end
	self:setBusy(4)
	return true
end

-- Sear: IfritHotAir jumps onto Ifrit and burns everyone round him; the hyper fight has no HotAir
-- and Ifrit casts it himself.
function Ifrit:sear()
	local c, boss = self.cfg, self.boss
	local p = boss:pos()
	local caster = boss
	if not c.searByBoss then
		caster = self.hotAir
		if not alive(caster) then return end
		caster:warp({ p.x, p.y, p.z, rot = p.rot })
	end
	self:hazard({ circle = { centre = { p.x, p.y, p.z }, radius = R_SEAR }, command = c.searCommand,
		source = caster, name = "sear" })
end

-- A marker's circle goes up with its mark and comes off with the hit.
function Ifrit:mark(dummy, x, y, z, markCommand, mode, hitCommand, name)
	if not alive(dummy) then return end
	dummy:warp({ x, y, z })
	dummy:mode(mode)
	dummy:playAction(markCommand, A.MARK, 0, 1)
	self:hazard({ circle = { centre = { x, y, z }, radius = R_MARK }, delay = MARK_TO_HIT, command = hitCommand,
		source = dummy, name = name, onFire = function() dummy:mode(0) end })
end

-- Shuffled players, with Ifrit's target last when the version spares the tank.
function Ifrit:eruptionCandidates()
	local players = self:pick(99)
	if not self.cfg.eruptSparesTank then return players, #players end
	local tank = self.boss:target()
	local others, tankEntry = {}, nil
	for _, p in ipairs(players) do
		if tank ~= nil and p.id == tank.id then tankEntry = p else table.insert(others, p) end
	end
	local count = #others
	if tankEntry then table.insert(others, tankEntry) end
	return others, count
end

-- Eruption: Ifrit readies for 3 s; from 1 s in a marker jumps onto a player every 2 s and erupts
-- 4 s later. Followed waves re-mark the same players where they now stand.
function Ifrit:eruption()
	local c, boss = self.cfg, self.boss
	local waves = self:gap(c.eruptWaves)
	local followers = self.late and c.eruptFollow or c.eruptEarlyFollow
	local chosen
	if followers then
		local list, others = self:eruptionCandidates()
		if self.phase >= 5 and c.eruptSparesTank then followers = math.max(others, 1) end
		chosen = {}
		for i = 1, math.min(followers, #list) do chosen[i] = list[i] end
		waves = c.eruptFollowWaves
	end
	boss:chant(CH_ERUPTION)
	boss:playAction(C.ERUPTION_READY, A.ERUPTION_READY, T.READIES, 1)
	boss:hold(true)
	self:after(3, function() self:throw(C.ERUPTION_READY, A.ERUPTION_THROW) end)
	for w = 1, waves do
		self:after(1 + (w - 1) * 2, function() self:eruptionWave(chosen) end)
	end
	self:setBusy(1 + (waves - 1) * 2 + MARK_TO_HIT + 1)
	return true
end

function Ifrit:eruptionWave(chosen)
	local targets = chosen or self:pick(1)
	for _, p in ipairs(targets) do
		if p:isAlive() then
			local pos = p:pos()
			self:mark(self:nextDummy(), pos.x, pos.y, pos.z, C.ERUPTION_MARK, MODE_ERUPTION, C.ERUPTION, "eruption")
		end
	end
end

function Ifrit:plumeLattice(count)
	local points = copyList(PLUME_FAR)
	local inner, mid = self:shuffle(copyList(PLUME_INNER)), self:shuffle(copyList(PLUME_MID))
	local nInner, nMid = 1, 3
	if count >= 9 then nInner, nMid = 2, 5 end
	for i = 1, nInner do table.insert(points, inner[i]) end
	for i = 1, nMid do table.insert(points, mid[i]) end
	return self:shuffle(points)
end

function Ifrit:plumeRing()
	local points = {}
	local turn = self:roll(0, 2 * math.pi / PLUME_RING_COUNT)
	for k = 0, PLUME_RING_COUNT - 1 do
		local a = turn + k * 2 * math.pi / PLUME_RING_COUNT
		table.insert(points, { math.cos(a) * PLUME_RING_RADIUS, math.sin(a) * PLUME_RING_RADIUS })
	end
	return points
end

-- The hyper fight: the ring 40 %, the block 30 %, the lattice 30 %; late, ring and block back to
-- back in either order.
function Ifrit:plumeSets()
	if self.cfg.plumeStyle ~= "patterns" then return { self:plumeLattice(self.late and 9 or 6) } end
	if self.late then
		if self:chance(0.5) then return { self:plumeRing(), PLUME_BLOCK } end
		return { PLUME_BLOCK, self:plumeRing() }
	end
	local roll = self:int(1, 100)
	if roll <= 40 then return { self:plumeRing() } end
	if roll <= 70 then return { PLUME_BLOCK } end
	return { self:plumeLattice(6) }
end

function Ifrit:markPlumes(points)
	for i, pt in ipairs(points) do
		self:mark(self.dummies[i], CENTRE[1] + pt[1], CENTRE[2], CENTRE[3] + pt[2], C.PLUME_MARK, MODE_PLUME, C.PLUME, "radiantPlume")
	end
	self.dummyTurn = #points % DUMMIES
end

-- Radiant Plume: Ifrit readies for 3 s as the markers take their points; the columns go up 4 s
-- after the marks. A second set marks 1 s after the first set's columns.
function Ifrit:radiantPlume()
	local boss = self.boss
	local sets = self:plumeSets()
	boss:chant(CH_PLUME)
	boss:playAction(C.PLUME_READY, A.PLUME_READY, T.READIES, 1)
	boss:hold(true)
	self:markPlumes(sets[1])
	self:after(3, function() self:throw(C.PLUME_READY, A.PLUME_THROW) end)
	local busy = MARK_TO_HIT + 2
	if sets[2] then
		self:after(MARK_TO_HIT + PLUME_SECOND_GAP, function() self:markPlumes(sets[2]) end)
		busy = busy + PLUME_SECOND_GAP + MARK_TO_HIT
	end
	self.lastPlumeAt = self.now
	self:setBusy(busy)
	return true
end

-- Crimson Cyclone images: IfritNormal actors, hidden until they appear. Their flames go on a
-- second before the appear, under the hidden bit, so they arrive burning; the no-op result makes
-- the client apply the sub-state.
function Ifrit:spawnClone(x, z, rot)
	local npc = self:spawnHelper(POOL_IFRIT, { x, CENTRE[2], z, rot }, "clones")
	if npc == nil then return nil end
	npc.cs.currentSubState.mode = MODE_HIDDEN
	npc.cs:ChangeState(MAIN_STATE_ACTIVE)
	table.insert(self.clones, npc)
	return npc
end

function Ifrit:ignite(clone)
	if not alive(clone) or not self.raging then return end
	clone:mode(MODE_HIDDEN + MODE_FLAMES)
	clone:playAction(0, A.NONE, 0, 1)
end

function Ifrit:showClone(clone, command, anim)
	if not alive(clone) then return end
	clone:mode(self.raging and MODE_FLAMES or 0)
	clone:playAction(command, anim, 0, 1)
end

-- The dash: hidden as it starts, or the image snaps back to its corner when the motion ends.
function Ifrit:laneHazard(clone, ax, az, bx, bz, delay)
	if not alive(clone) then return end
	self:hazard({ line = { from = { ax, CENTRE[2], az }, to = { bx, CENTRE[2], bz }, width = LANE_WIDTH },
		delay = delay, command = C.CYCLONE, source = clone, name = "crimsonCyclone",
		onFire = function() clone:mode(MODE_HIDDEN) end })
end

function Ifrit:bossToCentre()
	local boss = self.boss
	if alive(boss) then boss:warp({ CENTRE[1], CENTRE[2], CENTRE[3], rot = boss:pos().rot }) end
end

-- Ifrit vanishes; image A appears on one diagonal corner and dashes through the centre while
-- image B answers from the far corner; Ifrit comes back where he left 10 s after the vanish.
function Ifrit:crimsonCyclone()
	local c = self.cfg
	if c.cycloneTriple == "always" or (c.cycloneTriple == "late" and self.late) then return self:tripleCyclone() end
	local sx, sz = self:chance(0.5) and 1 or -1, self:chance(0.5) and 1 or -1
	local ax, az = CENTRE[1] + sx * CORNER, CENTRE[3] + sz * CORNER
	local bx, bz = CENTRE[1] - sx * CORNER, CENTRE[3] - sz * CORNER
	local back = self.boss:pos()
	self:vanish()
	self.lastCycloneAt = self.now
	self:setBusy(12)
	self:run(function()
		wait(1)
		self:bossToCentre()
		local a = self:spawnClone(ax, az, faceRot(ax, az, bx, bz))
		wait(1)
		self:ignite(a)
		wait(1)
		self:showClone(a, C.APPEAR, A.APPEAR)
		self:laneHazard(a, ax, az, bx, bz, 3)
		wait(1)
		local b = self:spawnClone(bx, bz, faceRot(ax, az, bx, bz))
		wait(1)
		self:ignite(b)
		wait(2)
		self:showClone(b, C.CYCLONE_ECHO, A.ECHO)
		wait(1)
		if alive(b) then
			b:mode(MODE_HIDDEN)
			b:playAction(C.VANISH, A.VANISH, 0, 1)
		end
		if alive(a) then a:warp(CENTRE) end
		wait(2)
		self:returnBoss(back)
	end)
	return true
end

-- Three images dash 1 s apart from three of four neighbouring points on the edge, each through the
-- centre to the far side; the empty point's lane is the safe one.
function Ifrit:tripleCyclone()
	local first, skip = self:int(0, 7), self:int(0, 3)
	local lanes = {}
	for j = 0, 3 do
		if j ~= skip then
			local a = (first + j) * math.pi / 4
			local ox, oz = math.cos(a) * CYCLONE_EDGE, math.sin(a) * CYCLONE_EDGE
			table.insert(lanes, { CENTRE[1] + ox, CENTRE[3] + oz, CENTRE[1] - ox, CENTRE[3] - oz })
		end
	end
	local back = self.boss:pos()
	self:vanish()
	self:after(1, function() self:bossToCentre() end)
	for i, lane in ipairs(lanes) do
		self:after(i - 1, function() self:tripleDash(lane) end)
	end
	local last = #lanes - 1
	self:after(10 + last, function() self:returnBoss(back) end)
	self.lastCycloneAt = self.now
	self:setBusy(12 + last)
	return true
end

function Ifrit:tripleDash(lane)
	local ax, az, bx, bz = lane[1], lane[2], lane[3], lane[4]
	wait(1)
	local clone = self:spawnClone(ax, az, faceRot(ax, az, bx, bz))
	wait(1)
	self:ignite(clone)
	wait(1)
	self:showClone(clone, C.APPEAR, A.APPEAR)
	self:laneHazard(clone, ax, az, bx, bz, 3)
	wait(5)
	if alive(clone) then clone:warp(CENTRE) end
end

-- Nails

-- The rise follows the spawn: sent with it, the client drops it and the nails stay sunk.
function Ifrit:spawnNails()
	local c = self.cfg
	self:removeCorpses()
	local set = c.nailSets[math.min(self.nailPhases, #c.nailSets)]
	self.nails, self.nailTotal = {}, 0
	for _, slot in ipairs(set) do
		local o = NAIL_OFFSETS[slot]
		local x, z = CENTRE[1] + o[1], CENTRE[3] + o[2]
		local nail = self:spawnHelper(POOL_NAIL, { x, CENTRE[2] + o[3], z, faceRot(x, z, CENTRE[1], CENTRE[3]) }, "nails",
			{ hp = c.nailHp, corpse = CORPSE_SECONDS })
		if nail then
			nail.cs:SetDespawnTime(CORPSE_SECONDS)
			-- No armour: nails took several times what Ifrit took from the same swings.
			nail.cs:SetMod(MOD_DEFENSE, 0)
			self.nails[nail.id] = nail
			self.nailTotal = self.nailTotal + 1
			log("info", string.format("Ifrit: nail slot %d spawned id %08X at (%.1f, %.1f, %.1f)", slot, nail.cs.Id,
				nail.cs.positionX, nail.cs.positionY, nail.cs.positionZ))
		else
			log("warn", "Ifrit: nail slot " .. slot .. " failed to spawn")
		end
	end
	self.nailsLeft = self.nailTotal
	self.nailsSpawned = true
	self:after(2, function()
		for _, nail in pairs(self.nails) do
			if alive(nail) then
				nail:mode(MODE_RISEN)
				nail:playAction(C.NAIL_RISE, A.NAIL_RISE, 0, 1)
			end
		end
	end)
	self:after(5, function()
		for _, nail in pairs(self.nails) do
			if alive(nail) then self:tell(nil, T.NAIL_APPEARS) end
		end
	end)
	self:after(NAIL_SETTLE, function()
		for _, nail in pairs(self.nails) do
			if alive(nail) then nail:targetable(true) end
		end
	end)
end

-- A nail in reach stays passive until it is first hit.
function Ifrit:activateNails()
	for _, nail in pairs(self.nails) do
		if alive(nail) and nail.cs.currentMainState == MAIN_STATE_PASSIVE and nail:hp() < nail:maxHp() then
			nail.cs:ChangeState(MAIN_STATE_ACTIVE)
		end
	end
end

function Ifrit:onDied(ev)
	local nail = ev.actor and self.nails[ev.actor.id]
	if nail == nil then return end
	self.nails[ev.actor.id] = nil
	table.insert(self.corpses, nail)
	self:tell(nil, T.NAIL_FADES)
	self.nailsLeft = self.nailsLeft - 1
	log("info", "Ifrit: nail died, " .. self.nailsLeft .. " left")
end

function Ifrit:removeCorpses()
	for _, corpse in ipairs(self.corpses) do self:despawn(corpse) end
	self.corpses = {}
end

-- Hellfire: when the last nail falls or at the cap. Nails still up fade and make it hit harder.
-- Ifrit vanishes and takes no damage; he appears at the centre 2 s later, readies for 2 s and
-- burns the arena.
function Ifrit:startHellfire()
	local c, boss = self.cfg, self.boss
	self.hellfireStarted = true
	log("info", "Ifrit: Hellfire, nails left " .. self.nailsLeft)
	self.nextSearAt = math.huge
	local left = 0
	for _, nail in pairs(self.nails) do
		if alive(nail) then left = left + 1 end
	end
	if left > 0 and c.hellfireDrawText then self:tell(nil, T.DRAWS_ENERGY, boss.cs, left) end
	for _, nail in pairs(self.nails) do
		if alive(nail) then
			self:despawn(nail)
			self:tell(nil, T.NAIL_FADES)
		end
	end
	self.nails, self.nailsLeft = {}, 0
	local scale = hellfireScale(left, math.max(self.nailTotal, left))
	self:after(NAIL_FADE_AFTER, function()
		for _, corpse in ipairs(self.corpses) do
			if corpse.cs.CurrentArea ~= nil then corpse:animate(NAIL_FADE_ANIM) end
		end
		wait(NAIL_REMOVE_GAP)
		self:removeCorpses()
	end)

	self:vanish()
	boss.cs.invulnerable = true
	self:setBusy(9)
	self:run(function()
		wait(2)
		if not alive(boss) then return end
		boss:warp({ CENTRE[1], CENTRE[2], CENTRE[3], rot = boss:pos().rot })
		self:appear()
		wait(2)
		boss:chant(CH_HELLFIRE)
		boss:playAction(C.HELLFIRE, A.HELLFIRE_READY, T.READIES, 1)
		self:hazard({ circle = { centre = CENTRE, radius = R_HELLFIRE }, delay = 2, command = C.HELLFIRE,
			source = boss, name = "hellfire",
			onFire = function()
				boss:chant(0)
				boss.cs.moveDamageScale = c.damageScale * scale
			end,
			onResolve = function() boss.cs.moveDamageScale = c.damageScale end })
		wait(3)
		self:hellfireDone()
	end)
end

-- Back to the raging rotation while nail phases remain; after the last he can fall. Nothing goes
-- off for 8 s, then Radiant Plume.
function Ifrit:hellfireDone()
	local c, boss = self.cfg, self.boss
	local final = self.nailPhases >= #c.nailAt
	self.phase = final and 5 or 3
	if self.nailPhases >= (c.lateAfter or #c.nailAt) then self.late = true end
	self.hellfireStarted = false
	if alive(boss) then
		boss.cs.moveDamageScale = c.damageScale
		if final then boss.cs:SetMod(MOD_MINIMUM_HP_LOCK, 0) end
		boss.cs.invulnerable = false
		boss:hold(false)
		if not self.raging then self:startRage() end
	end
	self:setBusy(HELLFIRE_RECOVER)
	self.nextMoveAt = self.now + HELLFIRE_RECOVER
	self.nextSearAt = self.now + HELLFIRE_RECOVER
	if c.plume then self.forceMove = "plume" end
end

return Ifrit
