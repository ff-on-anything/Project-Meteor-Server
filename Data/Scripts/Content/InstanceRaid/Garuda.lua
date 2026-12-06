--[[
The Howling Eye: Garuda, one mechanics module for the InstanceRaidLesserGaruda and
InstanceRaidNormalGaruda directors. The normal (Hard) fight is the base config; the Grand Company
version overrides what differs. Moves, phases, numbers and sources:
Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local Garuda = ContentArea.define("Garuda")

-- The content area and director each client director variant runs in.
function Garuda.areaFor(director, contentId)
	return {
		zone = 239,
		classPath = "/Area/PrivateArea/Occupancy/RaidDungeonSimple",
		name = director:sub(1, 1):lower() .. director:sub(2),
		director = "InstanceRaid/" .. director,
		raid = true,
		contentId = contentId,
		music = 7,
	}
end
Garuda.entry = { 1492.225, 302.065, -252.857, 1.615 }
Garuda.exit = { zone = 143, at = { 1006.0, 299.0, -66.0, 2.4 } }

local CENTRE = { 1504.0, 302.0, -256.0 }
local POOL_BOSS, POOL_RAZOR, POOL_SATIN = 9209501, 9209510, 9209512
local POOL_SUPARNA, POOL_CHIRADA, POOL_WIND = 9209514, 9209515, 9209516
local ROCK_POOLS = { 9209506, 9209507, 9209508, 9209509 }
-- Monoliths and wind columns take Ifrit's helper class: its client script hides the minimap dot
-- every Garuda class shows. Name and model still come from the actor class.
local HELPER_CLASS = "/Chara/Npc/Monster/Ifrit/IfritDummy"
local WEATHER_PRIMAL = 8028
local ARRIVAL_WAIT = 90
local EXIT_SECONDS = 10
local SPAWN_TYPE_EXIT = 2
local CLEARED = 9
local FAILED = { left = 1, ko = 2, time = 3 }

local C = {
	AUTO = 23536, DOWNBURST = 23537, WHEEL = 23538, SLIPSTREAM = 23539, SONG = 23540, SHRIEK = 23541,
	TAKEOFF = 23542, LAND = 23543, PLUMAGE = 23544, AERIAL = 23546, LANCE = 23550, TUMULT = 23552,
	WHIRLWIND = 23556, EYE = 23559, SONG_CAST = 23568, SHRIEK_CAST = 23569,
}
local A = {
	AUTO = 0x11001000, READY = 0x6F00000B, TAKEOFF = 0x2100C000, LAND = 0x2100D000, PLUMAGE = 0x21009000,
	COMMIT = 0x7C000062,
}
local T = { READIES = 30127, WARPED_AIR = 34281 }
-- Readies to hit by command; a version's cfg.cast overrides by name.
local CAST = { [C.DOWNBURST] = 1, [C.WHEEL] = 1, [C.SLIPSTREAM] = 3, [C.SONG_CAST] = 1, [C.SHRIEK_CAST] = 2, [C.AERIAL] = 3 }
local CAST_NAME = { [C.DOWNBURST] = "downburst", [C.WHEEL] = "wheel", [C.SLIPSTREAM] = "slipstream", [C.AERIAL] = "aerial" }
-- The name each move's damage scale goes by in a version's moveScale.
local MOVE_NAME = {
	[C.DOWNBURST] = "downburst", [C.WHEEL] = "wheel", [C.SLIPSTREAM] = "slipstream",
	[C.SONG] = "song", [C.SONG_CAST] = "song", [C.SHRIEK] = "shriek", [C.SHRIEK_CAST] = "shriek",
	[C.AERIAL] = "aerial", [C.LANCE] = "featherlance", [C.WHIRLWIND] = "whirlwind", [C.EYE] = "eye",
}
local BASIC = { wheel = C.WHEEL, slipstream = C.SLIPSTREAM, downburst = C.DOWNBURST }
local BASICS = { C.WHEEL, C.SLIPSTREAM, C.DOWNBURST }

-- No text sheet rows are known for these, so they go out as system chat.
local SAY_SOAR = "Garuda soars high."
local SAY_WEST = "Garuda summons the west winds."
local SAY_SOUTH = "Garuda summons the south winds."
local SAY_MIRAGES = "Garuda's mirages are taking physical form."

-- Monolith tiers by mode bits (top 0x10, middle 0x20, base 0x40), kept cumulative so a client that
-- loads the rock late rebuilds it; 0x80 clears all. Break motions by tiers before the hit; slot 5
-- only shakes the rock.
local ROCK_MODE = { [3] = 0, [2] = 0x10, [1] = 0x30, [0] = 0x70 }
local ROCK_BREAK = { [3] = 0x21001000, [2] = 0x21002000, [1] = 0x21003000 }
local ROCK_COLLAPSE_MODE, ROCK_COLLAPSE, ROCK_SHAKE = 0x80, 0x21004000, 0x21005000
local WIND_TORNADO, WIND_TYPHOON = 0x10, 0x20
local GUARD = 0x40
local POTENCIAL_NM = -1.0
local MOD_REGEN, MOD_DELAY, MOD_PHYSICAL_RESIST, MOD_MAGIC_RESIST = 48, 59, 71, 72
local MOD_MINIMUM_HP_LOCK, MOD_DAMAGE_TAKEN_DOWN, MOD_COMBAT_DMG_MULT = 114, 126, 132
local MOB_FREE_FOR_ALL = 23
local MAIN_STATE_PASSIVE, MAIN_STATE_ACTIVE = 0, 2

-- Offsets from the arena centre. The arena ring collider has radius 21; the monoliths stand on the
-- zone's own colliders, inside it.
local BOSS_SPAWN = { 19.69, -0.16, -0.65, -1.503 }
local EDGE_R, PLUME_RING, SOUTH_R, SIDE = 19, 17, 14, 14
local ROCKS = { { 6.4, -5.8 }, { -4.9, 4.9 }, { -6.4, -6.5 }, { 7.9, 6.6 } }
local EDGES = { { 0, -EDGE_R }, { EDGE_R, 0 }, { 0, EDGE_R }, { -EDGE_R, 0 } }
local ROCK_COVER = 4.5
local ROCK_JUMP_GAP = 3
local SATIN_SPAWN = { 0, 17 }
local R_WHEEL, R_CONE, R_SONG, R_SHRIEK, R_AERIAL, R_LANCE, R_TUMULT, R_WHIRLWIND = 10, 10, 30, 22, 50, 8, 5, 7
-- Wicked Wheel chips a monolith only when the spin reaches its body; at 7-8.5 it visibly missed.
local R_WHEEL_ROCK = 6
local R_ROCK_BLOCK = 2.6
local R_EYE_OUTER = 44
local MIRAGE_DIAG = 8.5
local WHEEL_REACH = 8
local PLUME_WARN, PLUME_GOTO, PLUME_AT_ROCK = 3, 6, 3
local CONE_DEGREES = 90
local WIND_RESYNC, WIND_ARM = 3, 2.5

-- A broken monolith's collision is a box in the zone layout. A MapObjOnlyShowHide 5900007 bound to
-- it runs "hide" and turns it off; bound while the rock still stood, the broken pillar stayed drawn,
-- so it goes in 2 s after the rock, 6 yalms out from it (binding ignores where it stands).
local PILLAR_LAYOUT, PILLAR_OFF_CLASS = 202, 5900007
local PILLAR_INSTANCE = { 16741, 16742, 16740, 16743 }
local PILLAR_OFF_DELAY, PILLAR_OFF_AWAY = 2, 6

local BOSS_PROFILE = {
	behaviors = { Roam = false, Leash = false, Detect = false },
	rules = {},
}
local INERT = {
	behaviors = { Idle = false, Roam = false, Combat = false, Leash = false, Detect = false },
	senses = { sight = false, sound = false, magic = false, lowHp = false },
	rules = {},
}

-- The normal (Hard) fight; lesser overrides what differs. HP lines are per mille of Garuda's HP.
-- rotation "random": basics on their own timer, Songs, waves and jumps on theirs. "cycle": five
-- moves in turn every moveGap s.
local NORMAL = {
	level = 55, hp = 32767, regen = nil, damageTakenDown = 45, dmgScale = 0.65, moveScale = {},
	autoScale = 0.9, autoDelayScale = nil, classPath = nil,
	plumeLevel = 55, plumeHp = 300, mobilePlumeHp = 350, satinHp = 2500, suparnaHp = 9000, chiradaHp = 6000,
	cloneResist = 90, cloneDmgMult = 5.5, cloneAutoScale = 0.8,
	aerialAt = 600, aerialHold = false, aerialForceAt = 200, finalAt = 400, finalHold = false,
	rotation = "random", moveGap = 8, basicGap = { 6, 10, 20 },
	basicWeights = {
		before = { wheel = 8, downburst = 2, slipstream = 1 },
		after = { downburst = 1, slipstream = 1 },
	},
	cast = { wheel = 2.5, downburst = 2 }, basicsBreakRocks = { [C.WHEEL] = 0 },
	edgeMistral = "song", songSpot = "edge", edgeRandom = true, songFirst = 40, songEvery = 54,
	songDegrees = 110, plumesAfterSong = 18,
	-- Per landing spot: takeoff to land, land to readies, readies to hit.
	jumpTiming = { rock = { 2, 1.5, 3 }, edge = { 2, 1, 3 }, target = { 2, 0.5, 1 } },
	jumpFirst = 20, jumpEvery = 60, plumesAfterJump = 30, shriekAfter = true,
	plumeWave = 6, plumeLife = 15, mobilePlumeLife = 20, aerialPlumes = { 5, 5 },
	bigWaveAfter = 38, bigWaveMin = 5, aerialLead = 5, aerialSpot = "centre",
	-- Aerial Blast's scale by monolith tiers left (12 = all up), interpolated.
	aerialCurve = { { 12, 1.0 }, { 9, 1.0 }, { 7, 1.75 }, { 3, 4.25 }, { 0, 4.95 } },
	windAfterAerial = false, windTick = 2, eyeInner = 14, eyeInnerFinal = 14, eyeFinalScale = 1.5,
	southPeriod = 40, pulseOn = 4, pulsePeriod = 8,
	patternSpan = 80, finalFirst = 3, finalDelay = 13, mirageDelay = 3, patternWarp = false,
	southSpan = 62, cloneGap = { 40, 45 }, cloneConverge = false, cloneAct = { 10, 15 },
	cloneMove = "downburst", cloneRunMax = 2,
	satinArm = 3, satinLife = 30, satinPlumeLife = 30,
	texts = true, timeLimit = 1800,
}

local function version(overrides)
	local cfg = {}
	for k, v in pairs(NORMAL) do cfg[k] = v end
	for k, v in pairs(overrides) do cfg[k] = v end
	return cfg
end

-- The Grand Company raid keeps its earlier rules where Hard follows the video: the cycle of five,
-- HP holds, the west wind after Aerial Blast, the sheet's cast times, every move breaking
-- monoliths, the edge jump in turn, no final patterns.
Garuda:variant("lesser", version({
	classPath = "/Chara/Npc/Monster/Garuda/GarudaLesser",
	level = 44, hp = 15000, plumeLevel = 42, plumeHp = 600, dmgScale = 0.85, damageTakenDown = 0,
	aerialAt = 500, aerialPlumes = { 12 }, finalAt = false, edgeMistral = "song", shriekAfter = false,
	rotation = "cycle", aerialHold = true, windAfterAerial = true, cast = {}, basicsBreakRocks = true,
	songSpot = "edge", edgeRandom = false, songDegrees = 90, jumpTiming = false, aerialSpot = "centre",
	autoScale = 1.0, mobilePlumeHp = 600, plumeLife = 25, mobilePlumeLife = 15, texts = false,
	moveScale = { wheel = 0.694, downburst = 0.634, slipstream = 1.076, song = 0.5375, featherlance = 0.805, eye = 0.395 },
	aerialCurve = { { 12, 0.504 }, { 0, 1.513 } },
}))

Garuda:variant("normal", version({}))

local function faceRot(fx, fz, tx, tz)
	return math.atan2(tx - fx, tz - fz)
end

local function alive(npc)
	return npc ~= nil and npc:isAlive() and npc.cs.CurrentArea ~= nil
end

local function dist(x1, z1, x2, z2)
	local dx, dz = x1 - x2, z1 - z2
	return math.sqrt(dx * dx + dz * dz)
end

local function xz(a)
	return a.cs.positionX, a.cs.positionZ
end

local function inCone(x, z, fx, fz, px, pz, radius, degrees)
	local d = dist(px, pz, x, z)
	if d > radius then return false end
	if d < 0.01 then return true end
	local off = math.atan2(pz - z, px - x) - math.atan2(fz - z, fx - x)
	off = math.atan2(math.sin(off), math.cos(off))
	return math.abs(off) <= degrees * math.pi / 360
end

local function curveAt(curve, x)
	if x >= curve[1][1] then return curve[1][2] end
	for k = 2, #curve do
		local a, b = curve[k - 1], curve[k]
		if x >= b[1] then return b[2] + (a[2] - b[2]) * (x - b[1]) / (a[1] - b[1]) end
	end
	return curve[#curve][2]
end

local function clampArena(x, z, r)
	local d = dist(x, z, CENTRE[1], CENTRE[3])
	if d <= r then return x, z end
	return CENTRE[1] + (x - CENTRE[1]) * r / d, CENTRE[3] + (z - CENTRE[3]) * r / d
end

function Garuda:setup()
	local c = self.cfg
	self.cs.Area.zoneInWeather = WEATHER_PRIMAL
	self:timeLimit(c.timeLimit)
	local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
	local at = { cx + BOSS_SPAWN[1], cy + BOSS_SPAWN[2], cz + BOSS_SPAWN[3], BOSS_SPAWN[4] }
	self.boss = self:spawn("boss", { pool = POOL_BOSS, level = c.level, hp = c.hp, at = at, classPath = c.classPath,
		faction = "Monster", profile = BOSS_PROFILE })
	self:objective("garuda", Objective.kill("boss"), { wins = true })
	if self.boss == nil then return end
	local boss = self.boss
	self:dress(boss)
	if c.regen then boss.cs:SetMod(MOD_REGEN, c.regen) end
	if c.damageTakenDown > 0 then boss.cs:SetMod(MOD_DAMAGE_TAKEN_DOWN, c.damageTakenDown) end
	if c.autoDelayScale then boss.cs:SetMod(MOD_DELAY, math.floor(boss.cs:GetMod(MOD_DELAY) * c.autoDelayScale)) end
	boss:autoAttacks({ { C.AUTO, A.AUTO, math.floor(100 * c.autoScale), 1 } })
	self.actors = { boss = boss }

	self.phase, self.now, self.busyUntil = 1, 0, 0
	self.casting, self.basicTurn = {}, {}
	self.aerialAt = 0
	if c.aerialHold then self:hpLock(c.aerialAt) end

	self.rocks = {}
	for i, o in ipairs(ROCKS) do
		local x, z = cx + o[1], cz + o[2]
		local npc = self:spawnHelper(ROCK_POOLS[i], { x, cy, z, 0 }, "rocks")
		self.rocks[i] = { npc = npc, x = x, z = z, tiers = 3, hits = 0, chip = 0 }
		-- Garuda and the mirages chase in a straight line: steer them round a standing monolith.
		self.cs:AddBlocker("rock" .. i, x, z, R_ROCK_BLOCK)
	end
	self.wave = { active = false, plumes = {}, timers = {}, n = 0, total = 0 }
	self.winds = nil
end

-- Garuda waits until everyone has been through the raid event (the director sets
-- player.raidStarted when the intro's startEvent returns).
function Garuda:onStart()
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
function Garuda:showOutcome(result, reason)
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

-- Garuda down or the fight lost: her mirages die with her, plumes and the Satin Plume go.
function Garuda:clearAdds()
	for _, who in ipairs({ "suparna", "chirada" }) do
		local a = self.actors and self.actors[who]
		if alive(a) then a.cs:DelHP(a:hp()) end
		if self.actors then self.actors[who] = nil end
	end
	self.clonesOpen = false
	if self.satin then self:despawn(self.satin) end
	self.satin, self.satinOpen = nil, false
	if self.wave then self:clearWave() end
end

function Garuda:onEnd(result, reason)
	self:clearAdds()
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
function Garuda:dress(npc)
	local cs = npc.cs
	cs.currentSubState.mode = 0
	cs.currentSubState.guard = GUARD
	cs.charaWork.battleSave.potencial = POTENCIAL_NM
	cs.noExp = true
	cs.moveDamageScale = self.cfg.dmgScale
end

-- Never selected, never swings or moves; acts only through the fight's own calls.
function Garuda:spawnHelper(pool, at, group)
	local npc = self:spawn(group, { pool = pool, level = self.cfg.level, at = at, classPath = HELPER_CLASS,
		faction = "Monster", profile = INERT })
	if npc == nil then return nil end
	self:dress(npc)
	npc.cs.isAutoAttackEnabled = false
	npc:targetable(false)
	return npc
end

function Garuda:players()
	local out = {}
	for _, p in ipairs(self:participants()) do
		if p:isAlive() and p.cs.CurrentArea == self.cs.Area then table.insert(out, p) end
	end
	return out
end

function Garuda:randomPlayer() return self:pick(1)[1] end

function Garuda:targetOf(a)
	local t = a:target()
	if t ~= nil and t:isAlive() then return t end
	return self:randomPlayer()
end

function Garuda:farthestFrom(x, z)
	local best, bd = nil, -1
	for _, p in ipairs(self:players()) do
		local px, pz = xz(p)
		local d = dist(px, pz, x, z)
		if d > bd then best, bd = p, d end
	end
	return best
end

function Garuda:partyCentroid()
	local sx, sz, n = 0, 0, 0
	for _, p in ipairs(self:players()) do
		local px, pz = xz(p)
		sx, sz, n = sx + px, sz + pz, n + 1
	end
	if n == 0 then return nil end
	return sx / n, sz / n
end

function Garuda:ringCount(x, z, inner, outer)
	local n = 0
	for _, p in ipairs(self:players()) do
		local px, pz = xz(p)
		local d = dist(px, pz, x, z)
		if d >= inner and d <= outer then n = n + 1 end
	end
	return n
end

function Garuda:say(text)
	if not self.cfg.texts then return end
	for _, p in ipairs(self:participants()) do p.cs:SendMessage(0x20, "", text) end
end

function Garuda:castOf(cmd)
	local c, name = self.cfg, CAST_NAME[cmd]
	if c.cast and name and c.cast[name] then return c.cast[name] end
	return CAST[cmd] or 2
end

function Garuda:hpLock(permille)
	local boss = self.boss
	if not alive(boss) then return end
	if not permille or permille <= 0 then
		boss.cs:SetMod(MOD_MINIMUM_HP_LOCK, 0)
	else
		boss.cs:SetMod(MOD_MINIMUM_HP_LOCK, math.max(1, math.floor(boss:maxHp() * permille / 1000)))
	end
end

function Garuda:busy() return self.now < self.busyUntil end

function Garuda:setBusy(seconds)
	self.busyUntil = math.max(self.busyUntil, self.now + seconds)
end

function Garuda:randRange(r)
	if type(r) == "table" then return self:int(r[1], r[2]) end
	return r
end

-- A triangular draw over { min, mode, max }.
function Garuda:randTri(r)
	local a, m, b = r[1], r[2], r[3]
	local u = self:roll(0, 1)
	if u < (m - a) / (b - a) then return a + math.sqrt(u * (b - a) * (m - a)) end
	return b - math.sqrt((1 - u) * (b - a) * (b - m))
end

-- A move going off now from source: the shape, through the command's battle script, scaled by the
-- version's damage scale times its moveScale entry and extra.
function Garuda:fire(def)
	local c, source = self.cfg, def.source
	local scale = c.dmgScale * (c.moveScale[MOVE_NAME[def.command]] or 1) * (def.extra or 1)
	local onFire = def.onFire
	def.extra = nil
	def.onFire = function()
		if alive(source) then source.cs.moveDamageScale = scale end
		if onFire then onFire() end
	end
	return self:hazard(def)
end

-- The fight, once a second

function Garuda:phase_fight()
	self:every(1, function() self:tick() end)
end

function Garuda:tick()
	self.now = self.now + 1
	local t, boss, c = self.now, self.boss, self.cfg
	if not alive(boss) then return end
	self:debugTick()
	if self.pulledAt == nil then
		if not boss:isEngaged() then return end
		self.pulledAt = t
		self.nextMoveAt = t + c.moveGap
		self.nextBasicAt = t + self:randTri(c.basicGap)
		self.nextSongAt = t + c.songFirst
		-- Passive helpers don't show their timelines.
		for _, r in ipairs(self.rocks) do
			if alive(r.npc) then r.npc.cs:ChangeState(MAIN_STATE_ACTIVE) end
		end
	end

	self:rocksTick()
	self:plumesTick()
	self:windTick()
	self:satinTick()
	self:clonesTick()

	local hp = math.floor(boss:hp() * 1000 / math.max(boss:maxHp(), 1))
	if c.rotation == "random" then
		self:hardTick(t, hp)
		return
	end

	if self.phase == 1 and hp <= c.aerialAt and not self:busy() then
		self:startAerialPrep()
		return
	end
	if self.phase == 2 then
		if self.aerialAt > 0 and t >= self.aerialAt and not self:busy() then
			self:aerialBlast()
		elseif self.aerialAt == 0 and not self.wave.active then
			self.aerialAt = t + c.aerialLead
		end
		return
	end
	if self.phase == 3 and c.finalAt and hp <= c.finalAt and not self:busy() and not self.wave.active then
		self:startFinal()
		return
	end
	if self.phase == 4 then self:finalTick() end
	if not self:busy() and t >= self.nextMoveAt then self:nextMove() end
end

-- Hard: basics on their own random timer; Songs, plume waves, jumps and phase changes on theirs.
-- Nothing waits for a plume wave.
function Garuda:hardTick(t, hp)
	local c = self.cfg
	local free = not self:busy() and not self.casting.boss

	if self.phase == 1 then
		if hp <= c.aerialAt then
			self:startAerialPrep()
		elseif free and t >= self.nextSongAt then
			if self:mistral() then
				self.nextSongAt = t + c.songEvery
				self.plumesAt = t + c.plumesAfterSong
				free = false
			end
		end
		if self.phase == 1 and self.plumesAt and t >= self.plumesAt and not self.wave.active then
			self.plumesAt = nil
			self:startWave("rock", c.plumeWave, c.plumeLife)
		end
	end

	if self.phase == 2 then
		if self.aerialAt == 0 and hp <= c.aerialForceAt and free then
			self:clearWave()
			self:aerialBlast()
			return
		end
		if self.aerialAt > 0 and t >= self.aerialAt and free then
			self:aerialBlast()
			return
		end
		if self.aerialAt == 0 then
			if not self.bigWave and t >= self.bigWaveAt and not self.wave.active then
				self.bigWave = true
				self:startWave("rock", c.aerialPlumes, c.plumeLife)
			elseif self.bigWave and not self.wave.active then
				self.aerialAt = t + c.aerialLead
			end
		end
		if self.aerialAt < 0 then return end
	end

	if self.phase == 3 then
		if hp <= c.finalAt and free then
			self:startFinal()
			return
		end
		if free and t >= self.nextJumpAt then
			if self:mistral() then
				self.nextJumpAt = t + c.jumpEvery
				self.plumesAt = t + c.plumesAfterJump
				free = false
			end
		end
		if self.plumesAt and t >= self.plumesAt and not self.wave.active then
			self.plumesAt = nil
			self:startWave("mobile", c.plumeWave, c.mobilePlumeLife)
		end
	end

	if self.phase == 4 then self:finalTick() end

	if free and not self:busy() and t >= self.nextBasicAt then
		if self:basicSpecial("boss", self:pickBasic()) then self.nextBasicAt = t + self:randTri(c.basicGap) end
	end
end

function Garuda:pickBasic()
	local c = self.cfg
	local w = self.phase <= 2 and c.basicWeights.before or c.basicWeights.after
	local total = 0
	for _, x in pairs(w) do total = total + x end
	local r = self:roll(0, total)
	for _, name in ipairs({ "wheel", "downburst", "slipstream" }) do
		local x = w[name] or 0
		if r < x then return BASIC[name] end
		r = r - x
	end
	return C.DOWNBURST
end

-- The Grand Company rotation: three basics, a Mistral jump, a plume wave, every moveGap s. A plume
-- wave holds it, except in the final patterns.
function Garuda:nextMove()
	local c = self.cfg
	if self.phase ~= 4 and self.wave.active then return end
	local started
	if self.phase == 4 then
		if self.converging then return end
		started = self:basicSpecial("boss")
	else
		local slot = (self.rotation or 0) % 5 + 1
		if slot <= 3 then
			started = self:basicSpecial("boss")
		elseif slot == 4 then
			started = self:mistral()
		elseif self.phase == 1 then
			started = self:startWave("rock", c.plumeWave, c.plumeLife)
		else
			started = self:startWave("mobile", c.plumeWave, c.mobilePlumeLife)
		end
		if started then self.rotation = (self.rotation or 0) + 1 end
	end
	if started then self.nextMoveAt = math.max(self.now + c.moveGap, self.busyUntil + 1) end
end

-- Wicked Wheel, Slipstream, Downburst for Garuda or a mirage; forced is the command, else the three
-- in turn. Readies, then the hit after its cast; a cone points where the target stood at the readies.
function Garuda:basicSpecial(who, forced)
	local a = self.actors[who]
	if not alive(a) or self.casting[who] then return false end
	local tgt = self:targetOf(a)
	if tgt == nil then return false end
	local cmd = forced
	if cmd == nil then
		local n = self.basicTurn[who] or 0
		cmd = BASICS[n % #BASICS + 1]
		self.basicTurn[who] = n + 1
	end
	local ax, az = xz(a)
	local tx, tz = xz(tgt)
	if cmd == C.WHEEL and dist(ax, az, tx, tz) > WHEEL_REACH then return false end
	local cast = self:castOf(cmd)
	a:face(tgt)
	self.casting[who] = true
	a:hold(true)
	a:playAction(cmd, A.READY, T.READIES, 1)
	self:after(cast, function() self:basicHit(who, cmd, tx, tz) end)
	if who == "boss" then self:setBusy(cast + 1) end
	return true
end

function Garuda:basicHit(who, cmd, fx, fz)
	local a = self.actors[who]
	self.casting[who] = false
	if not alive(a) then return end
	local x, z = xz(a)
	local at = { x, CENTRE[2], z }
	if cmd == C.WHEEL then
		self:fire({ circle = { centre = at, radius = R_WHEEL }, command = cmd, source = a, name = "wickedWheel" })
	else
		self:fire({ cone = { centre = at, radius = R_CONE, angle = CONE_DEGREES, facing = faceRot(x, z, fx, fz) },
			command = cmd, source = a, name = "basic" })
	end
	local br = self.cfg.basicsBreakRocks
	if who == "boss" and br == true then
		self:rocksHitBy(cmd, x, z, fx, fz)
	elseif who == "boss" and type(br) == "table" and br[cmd] ~= nil then
		self:rocksHitBy(cmd, x, z, fx, fz, br[cmd])
	end
	a:hold(false)
end

-- Mistral Song and Shriek: Garuda takes off, lands and lets go. Landing spots: "rock" close behind
-- the standing monolith nearest the party, facing it; "edge" one of N, E, S, W facing the centre;
-- "target" by her target. Before Aerial Blast a standing monolith between her and a player
-- shelters them.
function Garuda:mistral(forceKind, forceSpot)
	local c, boss = self.cfg, self.boss
	local cx, cz = CENTRE[1], CENTRE[3]
	local kind, spot, jrock
	if self.phase <= 2 then
		kind, spot = c.edgeMistral, c.songSpot or "edge"
	else
		local n = self.mistralCount or 0
		self.mistralCount = n + 1
		if c.rotation == "random" then
			if n == 0 or self:chance(0.5) then kind, spot = "shriek", "edge" else kind, spot = "song", "target" end
		elseif c.shriekAfter and n % 2 == 1 then
			kind, spot = "shriek", "edge"
		else
			kind, spot = "song", "target"
		end
	end
	kind, spot = forceKind or kind, forceSpot or spot
	local tgt = self:targetOf(boss)
	local jx, jz, fx, fz
	if spot == "rock" then
		local px, pz = self:partyCentroid()
		local i, rx, rz
		if px ~= nil then i, rx, rz = self:nearestRock(px, pz) end
		if i ~= nil then
			local dx, dz = rx - px, rz - pz
			local d = math.sqrt(dx * dx + dz * dz)
			if d < 0.5 then
				dx, dz = rx - cx, rz - cz
				d = math.sqrt(dx * dx + dz * dz)
			end
			if d < 0.01 then dx, dz, d = 1, 0, 1 end
			jx, jz = clampArena(rx + dx / d * ROCK_JUMP_GAP, rz + dz / d * ROCK_JUMP_GAP, EDGE_R)
			fx, fz, jrock = px, pz, i
		else
			spot = "edge"
		end
	end
	if spot == "target" then
		if tgt == nil then return false end
		local tx, tz = xz(tgt)
		local dx, dz = cx - tx, cz - tz
		local d = math.sqrt(dx * dx + dz * dz)
		if d < 0.5 then dx, dz, d = 1, 0, 1 end
		jx, jz = clampArena(tx + dx / d * 5, tz + dz / d * 5, EDGE_R)
		fx, fz = tx, tz
	elseif spot == "edge" then
		local i = (self.edgeTurn or 0) % #EDGES + 1
		if c.edgeRandom then i = self:int(1, #EDGES) end
		self.edgeTurn = i
		jx, jz, fx, fz = cx + EDGES[i][1], cz + EDGES[i][2], cx, cz
	end
	local tm = c.jumpTiming and c.jumpTiming[spot] or { 1, 1, nil }
	self.jump = { x = jx, z = jz, fx = fx, fz = fz, kind = kind, rock = jrock, hit = tm[3], shelter = self.phase <= 2 }
	self:takeOff()
	self:say(SAY_SOAR)
	self:after(tm[1], function() self:mistralLand() end)
	self:after(tm[1] + tm[2], function() self:mistralReady() end)
	self:setBusy(math.max(6, tm[1] + tm[2] + (tm[3] or 2) + 1))
	return true
end

function Garuda:takeOff()
	local boss = self.boss
	boss.cs.hateContainer:Snapshot()
	boss:hold(true)
	boss.cs.invulnerable = true
	boss:targetable(false)
	boss:playAction(C.TAKEOFF, A.TAKEOFF, 0, 1)
end

function Garuda:land(x, z, fx, fz)
	local boss = self.boss
	boss:warp({ x, CENTRE[2], z, rot = faceRot(x, z, fx, fz) })
	boss:playAction(C.LAND, A.LAND, 0, 1)
end

-- Back to her place on her enmity list as it was at the takeoff.
function Garuda:release()
	local boss = self.boss
	boss:hold(false)
	boss.cs.hateContainer:Restore()
end

function Garuda:mistralLand()
	local j = self.jump
	if alive(self.boss) then self:land(j.x, j.z, j.fx, j.fz) end
end

function Garuda:mistralReady()
	local boss, j = self.boss, self.jump
	if not alive(boss) then return end
	boss.cs.invulnerable = false
	boss:targetable(true)
	local song = j.kind == "song"
	if j.shelter then
		j.cmd = song and C.SONG or C.SHRIEK
	else
		j.cmd = song and C.SONG_CAST or C.SHRIEK_CAST
	end
	boss:playAction(j.cmd, A.READY, T.READIES, 1)
	local hit = j.hit
	if hit == nil or hit <= 0 then hit = CAST[j.cmd] or 2 end
	self:after(hit, function() self:mistralHit() end)
end

-- True when a standing monolith is on the line from Garuda to the player, 10-95 % of the way.
function Garuda:sheltered(bx, bz, p)
	local px, pz = xz(p)
	local lx, lz = px - bx, pz - bz
	local len2 = lx * lx + lz * lz
	if len2 <= 0.01 then return false end
	for _, r in ipairs(self.rocks) do
		if r.tiers > 0 then
			local t = ((r.x - bx) * lx + (r.z - bz) * lz) / len2
			if t > 0.10 and t < 0.95 and dist(bx + lx * t, bz + lz * t, r.x, r.z) <= ROCK_COVER then return true end
		end
	end
	return false
end

function Garuda:mistralHit()
	local boss, j = self.boss, self.jump
	if not alive(boss) then return end
	local x, z = xz(boss)
	local song = j.cmd == C.SONG or j.cmd == C.SONG_CAST
	local spare
	if j.shelter then spare = function(p) return self:sheltered(x, z, p) end end
	local at = { x, CENTRE[2], z }
	if song then
		self:fire({ cone = { centre = at, radius = R_SONG, angle = self.cfg.songDegrees or CONE_DEGREES,
			facing = faceRot(x, z, j.fx, j.fz) }, command = j.cmd, source = boss, name = "mistralSong", spare = spare })
	else
		self:fire({ circle = { centre = at, radius = R_SHRIEK }, command = j.cmd, source = boss, name = "mistralShriek",
			spare = spare })
	end
	-- Song takes half a tier from each of the two standing monoliths nearest her.
	if j.rock then
		self:damageRock(j.rock)
	elseif song then
		if self.phase < 3 then
			local near = {}
			for i, r in ipairs(self.rocks) do
				if self:rockStanding(i) then table.insert(near, { i, dist(x, z, r.x, r.z) }) end
			end
			table.sort(near, function(a, b) return a[2] < b[2] end)
			for k = 1, math.min(2, #near) do self:damageRock(near[k][1], 0.5) end
		end
	else
		self:rocksHitBy(j.cmd, x, z, j.fx, j.fz)
	end
	self:release()
end

-- Monoliths. Each hit removes a tier, one a second at most so every break plays.

function Garuda:rockStanding(i)
	local r = self.rocks[i]
	return r.tiers - r.hits > 0
end

-- The standing monolith nearest (x, z): its index and position.
function Garuda:nearestRock(x, z)
	local best, bd, bx, bz = nil, 1e9, nil, nil
	for i, r in ipairs(self.rocks) do
		if self:rockStanding(i) then
			local d = dist(r.x, r.z, x, z)
			if d < bd then best, bd, bx, bz = i, d, r.x, r.z end
		end
	end
	return best, bx, bz
end

function Garuda:rocksHitBy(cmd, x, z, fx, fz, amount)
	if self.phase >= 3 then return end
	local degrees = self.cfg.songDegrees or CONE_DEGREES
	for i, r in ipairs(self.rocks) do
		local hit = false
		if cmd == C.WHEEL then
			hit = dist(x, z, r.x, r.z) <= R_WHEEL_ROCK
		elseif cmd == C.SHRIEK or cmd == C.SHRIEK_CAST then
			hit = dist(x, z, r.x, r.z) <= R_SHRIEK
		elseif cmd == C.SONG or cmd == C.SONG_CAST then
			hit = inCone(x, z, fx, fz, r.x, r.z, R_SONG, degrees)
		elseif cmd == C.SLIPSTREAM or cmd == C.DOWNBURST then
			hit = inCone(x, z, fx, fz, r.x, r.z, R_CONE, CONE_DEGREES)
		end
		if hit then self:damageRock(i, amount) end
	end
end

-- amount in tiers (default 1); fractions add up until a whole tier breaks. A hit that completes a
-- tier plays that tier's break, any other hit only shakes the rock.
function Garuda:damageRock(i, amount)
	local r = self.rocks[i]
	if r.tiers - r.hits <= 0 then return end
	local chip = r.chip + (amount or 1)
	local whole = math.floor(chip + 1e-6)
	r.chip = chip - whole
	if whole > 0 then
		r.hits = r.hits + whole
	elseif alive(r.npc) then
		r.npc:playAction(0, ROCK_SHAKE, 0, 1)
	end
end

function Garuda:rockTiersLeft()
	local n = 0
	for _, r in ipairs(self.rocks) do n = n + math.max(0, r.tiers - r.hits) end
	return n
end

-- The sub-state goes before the break motion that carries it.
function Garuda:rocksTick()
	for i, r in ipairs(self.rocks) do
		if r.hits > 0 and r.tiers > 0 then
			r.hits, r.tiers = r.hits - 1, r.tiers - 1
			if alive(r.npc) then
				r.npc:mode(ROCK_MODE[r.tiers])
				r.npc:playAction(0, ROCK_BREAK[r.tiers + 1], 0, 1)
				if r.tiers == 0 then self:after(1, function() self:rockGone(i) end) end
			end
		end
	end
end

function Garuda:rockGone(i)
	local r = self.rocks[i]
	if r.npc ~= nil then self:despawn(r.npc) end
	r.npc = nil
	self.cs:ClearBlocker("rock" .. i)
	if r.pillarOff then return end
	r.pillarOff = true
	self:after(PILLAR_OFF_DELAY, function()
		local dx, dz = ROCKS[i][1], ROCKS[i][2]
		local d = math.max(0.01, math.sqrt(dx * dx + dz * dz))
		local x, z = r.x + dx / d * PILLAR_OFF_AWAY, r.z + dz / d * PILLAR_OFF_AWAY
		self.cs:SpawnMapObject(PILLAR_OFF_CLASS, string.format("grdpillaroff%d", i), x, CENTRE[2], z, PILLAR_LAYOUT,
			PILLAR_INSTANCE[i])
	end)
end

function Garuda:collapseRocks()
	for i, r in ipairs(self.rocks) do
		r.tiers, r.hits, r.chip = 0, 0, 0
		if alive(r.npc) then
			r.npc:mode(ROCK_COLLAPSE_MODE)
			r.npc:playAction(0, ROCK_COLLAPSE, 0, 1)
			self:after(1, function() self:rockGone(i) end)
		end
	end
end

-- Plume waves. "rock": Razor Plumes by the monoliths that drift about and, near the end, fly to the
-- nearest standing pillar; a burst there breaks a tier. "mobile": plumes from the edge that go for
-- the party. Either way a plume bursts (Featherlance, circle 8) when its time is up. Batches come
-- two plumes a second, Plumage before each.

function Garuda:startWave(kind, batches, life)
	local w = self.wave
	if w.active then return false end
	if type(batches) ~= "table" then batches = { batches } end
	w.active, w.kind, w.life, w.n, w.total, w.plumes, w.timers = true, kind, life, 0, 0, {}, {}
	self.lastPlumageAt = self.now
	local at = 0
	for _, count in ipairs(batches) do
		table.insert(w.timers, self:after(at, function() self:plumageBatch(count) end))
		at = at + math.ceil(count / 2) + 1 + 5
		w.total = w.total + count
	end
	return true
end

function Garuda:plumageBatch(count)
	local boss, w = self.boss, self.wave
	if alive(boss) then boss:playAction(C.PLUMAGE, A.PLUMAGE, 0, 1) end
	for k = 1, count do
		table.insert(w.timers, self:after(1 + math.floor((k - 1) / 2), function() self:spawnPlume() end))
	end
end

function Garuda:spawnPlume()
	local c, w = self.cfg, self.wave
	local n = w.n + 1
	w.n = n
	local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
	local a = (n - 1) / math.max(w.total, 1) * 2 * math.pi
	local x, z, rock
	if w.kind == "rock" then
		rock = (n - 1) % #ROCKS + 1
		x, z = cx + ROCKS[rock][1] + math.cos(a) * 3, cz + ROCKS[rock][2] + math.sin(a) * 3
	else
		x, z = cx + math.cos(a) * PLUME_RING, cz + math.sin(a) * PLUME_RING
	end
	local hp = w.kind == "mobile" and c.mobilePlumeHp or c.plumeHp
	local profile = w.kind == "rock" and INERT or BOSS_PROFILE
	local plume = self:spawn("plumes", { pool = POOL_RAZOR, level = c.plumeLevel, hp = hp, at = { x, cy, z, faceRot(x, z, cx, cz) },
		faction = "Monster", profile = profile })
	if plume == nil then return end
	self:dress(plume)
	w.plumes[n] = { npc = plume, at = self.now, rock = rock }
	if w.kind == "rock" then
		-- They stand by their monolith and never fight back; hittable at once.
		plume.cs.isAutoAttackEnabled = false
		plume.cs:SetMobMod(MOB_FREE_FOR_ALL, 1)
	else
		local t = self:randomPlayer()
		if t ~= nil then plume:engage(t) end
	end
end

function Garuda:plumesTick()
	local w = self.wave
	if not w.active then return end
	local life, open = w.life, 0
	for i = 1, w.n do
		local s = w.plumes[i]
		local p = s and s.npc
		if alive(p) and not s.burst then
			open = open + 1
			-- An inert plume goes active once hit; passive monsters show no effects.
			if p.cs.currentMainState == MAIN_STATE_PASSIVE and p:hp() < p:maxHp() then p.cs:ChangeState(MAIN_STATE_ACTIVE) end
			local age = self.now - s.at
			local rockPlume = w.kind == "rock"
			if age >= life then
				self:burstPlume(i)
			elseif rockPlume and not s.going and age >= life - PLUME_GOTO then
				s.going = true
				local px, pz = xz(p)
				local rock, rx, rz = self:nearestRock(px, pz)
				if rock ~= nil then
					local dx, dz = px - rx, pz - rz
					local d = math.max(0.01, math.sqrt(dx * dx + dz * dz))
					s.gx, s.gz = rx + dx / d * PLUME_AT_ROCK, rz + dz / d * PLUME_AT_ROCK
					p:moveTo({ s.gx, CENTRE[2], s.gz })
				else
					p:hold(true)
				end
			elseif age >= life - PLUME_WARN and not s.warned then
				-- It readies and telegraphs its burst so the party can step out.
				s.warned = true
				p:playAction(C.LANCE, A.READY, T.READIES, 1)
				if not s.going then p:hold(true) end
			elseif s.going or s.warned then
				-- On its way to its pillar, or warned: no more drifting.
			elseif p:hp() < p:maxHp() then
				-- Hit: it holds still so the party can finish it.
				if not s.still then
					s.still = true
					p:hold(true)
				end
			elseif rockPlume and self.now >= (s.moveAt or 0) then
				local ang, r = self:roll(0, 2 * math.pi), math.sqrt(self:roll(0, 1)) * PLUME_RING
				p:moveTo({ CENTRE[1] + math.cos(ang) * r, CENTRE[2], CENTRE[3] + math.sin(ang) * r })
				s.moveAt = self.now + 2 + self:roll(0, 5)
			end
		end
	end
	if open == 0 and w.n >= w.total then w.active = false end
end

function Garuda:burstPlume(i)
	local s = self.wave.plumes[i]
	s.burst = true
	local p = s.npc
	if not alive(p) then return end
	p:hold(true)
	if p.cs.currentMainState == MAIN_STATE_PASSIVE then p.cs:ChangeState(MAIN_STATE_ACTIVE) end
	local x, z = xz(p)
	self:fire({ circle = { centre = { x, CENTRE[2], z }, radius = R_LANCE }, command = C.LANCE, source = p, name = "featherlance" })
	-- A burst chips the monolith it has drifted up to, if any.
	local rock, rx, rz = self:nearestRock(x, z)
	if rock ~= nil and dist(x, z, rx, rz) <= R_LANCE then self:damageRock(rock) end
	self:after(2, function()
		if p.cs.CurrentArea ~= nil then self:despawn(p) end
	end)
end

function Garuda:clearWave()
	local w = self.wave
	for _, h in ipairs(w.timers or {}) do h:cancel() end
	for i = 1, w.n do
		local s = w.plumes[i]
		if s and s.npc and s.npc.cs.CurrentArea ~= nil then self:despawn(s.npc) end
	end
	w.active, w.plumes, w.timers, w.n, w.total = false, {}, {}, 0, 0
end

-- Aerial Blast: the big Plumage, the last plume, the jump, the hit over the whole arena, harder for
-- every monolith tier lost. A standing monolith between Garuda and a player shelters them. All
-- monoliths collapse.

function Garuda:startAerialPrep()
	local c = self.cfg
	self.phase = 2
	self.aerialAt = 0
	if c.rotation == "random" then
		self.nextSongAt = math.huge
		self.plumesAt = nil
		self.bigWave = false
		self.bigWaveAt = math.max(self.now + c.bigWaveMin, (self.lastPlumageAt or -1e9) + c.bigWaveAfter)
		return
	end
	self:clearWave()
	self:startWave("rock", c.aerialPlumes, c.plumeLife)
end

function Garuda:aerialBlast()
	local c = self.cfg
	local lx, lz = CENTRE[1], CENTRE[3]
	self.aerialAt = -1
	self.aerialScale = curveAt(c.aerialCurve, self:rockTiersLeft())
	if c.aerialSpot == "party" then
		local px, pz = self:partyCentroid()
		local i, rx, rz
		if px ~= nil then i, rx, rz = self:nearestRock(px, pz) end
		if i ~= nil then lx, lz = clampArena((rx + px) / 2, (rz + pz) / 2, EDGE_R) end
	end
	self.aerialSpot = { lx, lz }
	self:takeOff()
	self:say(SAY_SOAR)
	self:after(1, function() self:aerialLand() end)
	self:after(2, function() self:aerialReady() end)
	self:setBusy(8)
end

function Garuda:aerialLand()
	local x, z = self.aerialSpot[1], self.aerialSpot[2]
	local fx, fz = self:partyCentroid()
	if fx == nil or dist(fx, fz, x, z) < 0.5 then fx, fz = x, z + 1 end
	if alive(self.boss) then self:land(x, z, fx, fz) end
end

function Garuda:aerialReady()
	local boss = self.boss
	if not alive(boss) then return end
	boss:targetable(true)
	boss:playAction(C.AERIAL, A.READY, T.READIES, 1)
	self:after(CAST[C.AERIAL], function() self:aerialHit() end)
end

function Garuda:aerialHit()
	local c, boss = self.cfg, self.boss
	if alive(boss) then
		local x, z = xz(boss)
		self:fire({ circle = { centre = { x, CENTRE[2], z }, radius = R_AERIAL }, command = C.AERIAL, source = boss,
			name = "aerialBlast", extra = self.aerialScale, spare = function(p) return self:sheltered(x, z, p) end })
		boss.cs.invulnerable = false
		self:release()
	end
	self:collapseRocks()
	self:clearWave()
	self:setBusy(4)
	local hp = alive(boss) and math.floor(boss:hp() * 1000 / math.max(boss:maxHp(), 1)) or 0
	if c.rotation == "random" then
		if c.finalAt and hp < c.finalAt then
			self.phase, self.pattern, self.nextPatternAt = 4, 0, self.now + c.finalDelay
		else
			self.phase, self.nextJumpAt, self.mistralCount = 3, self.now + c.jumpFirst, 0
		end
		self.nextBasicAt = self.now + 6
		return
	end
	self.phase = 3
	self:hpLock(c.finalHold and c.finalAt or 0)
	self.nextMoveAt = self.now + 6
	if c.windAfterAerial and not (c.finalAt and hp <= c.finalAt) then self:setWind("west", 0) end
end

-- Winds. Four columns are spawned once and placed per pattern (west, south, mirage); a column is
-- on when its mode bit is (0x10 whirlwind, 0x20 typhoon). Whoever stands in an active one is hit
-- every windTick s: Great Whirlwind round a whirlwind, Eye of the Storm from the eye out.

function Garuda:ensureWinds()
	if self.winds then return end
	self.winds = {}
	for i = 1, 4 do
		local npc = self:spawnHelper(POOL_WIND, { CENTRE[1], CENTRE[2], CENTRE[3], 0 }, "winds")
		if npc then npc.cs:ChangeState(MAIN_STATE_ACTIVE) end
		self.winds[i] = { npc = npc, mode = 0, nextHit = 0 }
	end
end

function Garuda:setWind(mode, side)
	local c = self.cfg
	self:ensureWinds()
	self.windMode, self.windSide, self.windSince = mode, side or 1, self.now
	local final = mode == "west" and self.phase == 4
	self.eyeInner = final and c.eyeInnerFinal or c.eyeInner
	self.eyeScale = final and c.eyeFinalScale or 1
	if mode == "west" then
		self:say(SAY_WEST)
	elseif mode == "south" then
		self:say(SAY_SOUTH)
	end
	self:windPlace(true)
end

-- Where column i stands `ahead` s from now.
function Garuda:windSpot(i, ahead)
	local cx, cz = CENTRE[1], CENTRE[3]
	local mode, side = self.windMode, self.windSide or 1
	if mode == "south" and i > 1 then
		local turn = (self.now + (ahead or 0) - self.windSince) / self.cfg.southPeriod * 2 * math.pi
		local a = (i - 2) / 3 * 2 * math.pi + turn
		return cx + math.sin(a) * SOUTH_R, cz - math.cos(a) * SOUTH_R
	elseif mode == "mirage" then
		if i == 1 then return cx + side * 12, cz - 12 end
		if i == 2 then return cx + side * 12, cz + 12 end
		if i == 4 then return cx - side * 17, cz end
	end
	return cx, cz
end

function Garuda:windWanted(i)
	local mode, c = self.windMode, self.cfg
	if mode == nil then return 0 end
	local pulse = (self.now - self.windSince) % c.pulsePeriod < c.pulseOn
	if mode == "west" then return i == 1 and WIND_TYPHOON or 0 end
	if mode == "south" then return (i ~= 1 or pulse) and WIND_TORNADO or 0 end
	if mode == "mirage" then return (i > 2 or pulse) and WIND_TORNADO or 0 end
	return 0
end

-- Clients drew the columns up to 17 yalms from where the server had them, so a column off its spot
-- goes back at once, and every WIND_RESYNC s each one's position goes out again.
function Garuda:windPlace(force)
	local resync = self.now >= (self.windResyncAt or 0)
	if resync then self.windResyncAt = self.now + WIND_RESYNC end
	for i, w in ipairs(self.winds) do
		if alive(w.npc) then
			local x, z = self:windSpot(i)
			local wx, wz = xz(w.npc)
			if force or resync or self.windMode == "south" or dist(wx, wz, x, z) > 0.5 then
				w.npc:warp({ x, CENTRE[2], z, rot = 0 })
			end
		end
	end
end

-- A column that comes on waits WIND_ARM s before it first hits: time to step out of it.
function Garuda:windTick()
	if not self.winds then return end
	local c = self.cfg
	if self.windMode ~= nil then self:windPlace(false) end
	for i, w in ipairs(self.winds) do
		local npc = w.npc
		if alive(npc) then
			local want = self:windWanted(i)
			if want ~= w.mode then
				w.mode = want
				npc:mode(want)
				npc:playAction(0, A.COMMIT, 0, 1)
				w.nextHit = self.now + WIND_ARM
			end
			if want ~= 0 and self.now >= w.nextHit then
				local hit = 0
				if want == WIND_TYPHOON then
					hit = self:ringCount(CENTRE[1], CENTRE[3], self.eyeInner, R_EYE_OUTER)
					if hit > 0 then
						self:fire({ donut = { centre = CENTRE, inner = self.eyeInner, radius = R_EYE_OUTER }, command = C.EYE,
							source = npc, name = "eyeOfTheStorm", extra = self.eyeScale })
					end
				else
					local x, z = xz(npc)
					hit = self:ringCount(x, z, 0, R_WHIRLWIND)
					if hit > 0 then
						self:fire({ circle = { centre = { x, CENTRE[2], z }, radius = R_WHIRLWIND }, command = C.WHIRLWIND,
							source = npc, name = "greatWhirlwind" })
					end
				end
				if hit > 0 then w.nextHit = self.now + c.windTick end
			end
		end
	end
end

-- The final patterns. Hard: any of the three at random, repeats allowed, a new roll every
-- patternSpan s, warped air first. Without patternSpan: no immediate repeat, at most cloneRunMax
-- mirage patterns in a row, the next once the adds are down.

function Garuda:startFinal()
	local c = self.cfg
	self:clearWave()
	self.phase = 4
	self:hpLock(0)
	if c.patternSpan then
		self.pattern, self.nextPatternAt = 0, self.now
		self:finalTick()
		return
	end
	self:finalPattern(self:int(1, 3))
end

function Garuda:clonesUp()
	return alive(self.actors.suparna) or alive(self.actors.chirada)
end

function Garuda:finalPattern(pick)
	local c, boss = self.cfg, self.boss
	local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
	self.lastPattern = pick
	self.patternRun = pick == 2 and 0 or (self.patternRun or 0) + 1
	self.pattern, self.nextPatternAt = pick, math.huge
	if pick == 1 then
		self:setWind("west", 0)
		if alive(boss) and c.patternWarp ~= false then boss:warp({ cx, cy, cz, rot = boss:pos().rot }) end
		if not self:clonesUp() then self:spawnClones(cx - 8, cz, cx + 8, cz) end
	elseif pick == 2 then
		self:setWind("south", 0)
		if alive(boss) and c.patternWarp ~= false then boss:warp({ cx + SIDE, cy, cz, rot = faceRot(cx + SIDE, cz, cx, cz) }) end
		self.southAt = self.now
		self:spawnSatin()
		self:startWave("mobile", c.plumeWave, c.satinPlumeLife)
	else
		local side = self:chance(0.5) and -1 or 1
		self:setWind("mirage", side)
		self:tell(nil, T.WARPED_AIR)
		if alive(boss) and c.patternWarp ~= false then
			boss:warp({ cx + side * SIDE, cy, cz, rot = faceRot(cx + side * SIDE, cz, cx, cz) })
		end
		if not self:clonesUp() then self:after(c.mirageDelay or 0, function() self:mirageForm(side) end) end
	end
end

-- Hard: Suparna north-east, Chirada south-east of the centre.
function Garuda:mirageForm(side)
	local cx, cz = CENTRE[1], CENTRE[3]
	if self:clonesUp() then return end
	if self.cfg.patternWarp == false and alive(self.boss) then
		self:spawnClones(cx + MIRAGE_DIAG, cz - MIRAGE_DIAG, cx + MIRAGE_DIAG, cz + MIRAGE_DIAG)
		return
	end
	self:spawnClones(cx + side * SIDE, cz + 7, cx + side * SIDE, cz - 7)
end

function Garuda:finalTick()
	local c = self.cfg
	local pattern = self.pattern or 0
	if c.patternSpan then
		if self.now >= (self.nextPatternAt or math.huge) and not self:busy() then
			local pick = (pattern == 0 and c.finalFirst) or self:int(1, 3)
			self:finalPattern(pick)
			self.nextPatternAt = self.now + c.patternSpan
		end
		return
	end
	if pattern == 2 then
		if not self.satinOpen and not self.wave.active and self.nextPatternAt == math.huge then
			self.nextPatternAt = math.max(self.now, self.southAt + c.southSpan)
		end
	elseif pattern == 1 or pattern == 3 then
		if not self.clonesOpen and self.nextPatternAt == math.huge then
			self.nextPatternAt = self.now + self:randRange(c.cloneGap)
		end
	end
	if self.now >= (self.nextPatternAt or math.huge) and not self:busy() then
		local pick = 2
		if (self.patternRun or 0) < c.cloneRunMax then
			local choices = {}
			for k = 1, 3 do
				if k ~= self.lastPattern then table.insert(choices, k) end
			end
			pick = choices[self:int(1, #choices)]
		end
		self:finalPattern(pick)
	end
end

-- Suparna resists magic, Chirada physical attacks. They form with no enmity and go for whoever
-- builds it on them, move every cloneAct s and, with cloneConverge a number, meet Garuda at the
-- centre after that many s for three Mistral Shrieks.
function Garuda:spawnClones(sx, sz, kx, kz)
	local c = self.cfg
	local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
	local list = {
		{ "suparna", POOL_SUPARNA, c.suparnaHp, sx, sz, MOD_MAGIC_RESIST },
		{ "chirada", POOL_CHIRADA, c.chiradaHp, kx, kz, MOD_PHYSICAL_RESIST },
	}
	for _, s in ipairs(list) do
		local a = self:spawn("mirages", { pool = s[2], level = c.level, hp = s[3], at = { s[4], cy, s[5], faceRot(s[4], s[5], cx, cz) },
			faction = "Monster", profile = BOSS_PROFILE })
		if a ~= nil then
			self:dress(a)
			if c.cloneDmgMult then a.cs:SetMod(MOD_COMBAT_DMG_MULT, c.cloneDmgMult) end
			a:autoAttacks({ { C.AUTO, A.AUTO, math.floor(100 * (c.cloneAutoScale or c.autoScale)), 1 } })
			a.cs:SetMod(s[6], c.cloneResist)
			self.actors[s[1]] = a
			self.cloneNext = self.cloneNext or {}
			self.cloneNext[s[1]] = self.now + self:randRange(c.cloneAct)
		end
	end
	self:say(SAY_MIRAGES)
	self.clonesOpen, self.cloneAt = true, self.now
	self.converged, self.converging = false, false
end

function Garuda:clonesTick()
	if not self.clonesOpen then return end
	local c = self.cfg
	local s, k = self.actors.suparna, self.actors.chirada
	if not alive(s) and not alive(k) then
		self.clonesOpen = false
		self.actors.suparna, self.actors.chirada = nil, nil
		return
	end
	if not self.converging then
		local forced = c.cloneMove and BASIC[c.cloneMove] or nil
		for _, who in ipairs({ "suparna", "chirada" }) do
			if alive(self.actors[who]) and self.now >= (self.cloneNext[who] or 0) then
				self:basicSpecial(who, forced)
				self.cloneNext[who] = self.now + self:randRange(c.cloneAct)
			end
		end
	end
	local converge = c.cloneConverge or (self.forceConverge and 0) or nil
	if converge and not self.converged and self.now - self.cloneAt >= converge and not self:busy() and not self.casting.boss then
		self.converged, self.converging = true, true
		local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
		local spots = { boss = { cx, cz }, suparna = { cx - 4, cz }, chirada = { cx + 4, cz } }
		for who, p in pairs(spots) do
			local a = self.actors[who]
			if alive(a) then
				a:hold(true)
				a:warp({ p[1], cy, p[2], rot = a:pos().rot })
				a:playAction(C.SHRIEK_CAST, A.READY, T.READIES, 1)
			end
		end
		self:after(CAST[C.SHRIEK_CAST], function() self:convergeHit() end)
		self:setBusy(CAST[C.SHRIEK_CAST] + 2)
	end
end

function Garuda:convergeHit()
	for _, who in ipairs({ "boss", "suparna", "chirada" }) do
		local a = self.actors[who]
		if alive(a) then
			local x, z = xz(a)
			self:fire({ circle = { centre = { x, CENTRE[2], z }, radius = R_SHRIEK }, command = C.SHRIEK_CAST, source = a,
				name = "mistralShriek" })
			a:hold(false)
		end
	end
	self.converging = false
end

-- The Satin Plume goes for the player farthest from the centre and, once armed, puts whoever it
-- reaches to sleep (Thermal Tumult, circle 5); it is gone after that or after satinLife s.
function Garuda:spawnSatin()
	local c = self.cfg
	local cx, cy, cz = CENTRE[1], CENTRE[2], CENTRE[3]
	local x, z = cx + SATIN_SPAWN[1], cz + SATIN_SPAWN[2]
	local s = self:spawn("plumes", { pool = POOL_SATIN, level = c.plumeLevel, hp = c.satinHp, at = { x, cy, z, faceRot(x, z, cx, cz) },
		faction = "Monster", profile = BOSS_PROFILE })
	if s == nil then return end
	self:dress(s)
	s.cs.isAutoAttackEnabled = false
	local t = self:farthestFrom(cx, cz)
	if t ~= nil then s:engage(t) end
	self.satin, self.satinAt, self.satinOpen = s, self.now, true
end

function Garuda:satinTick()
	if not self.satinOpen then return end
	local c, s = self.cfg, self.satin
	if not alive(s) then
		self.satinOpen = false
		return
	end
	local age = self.now - self.satinAt
	local x, z = xz(s)
	if age >= c.satinArm and self:ringCount(x, z, 0, R_TUMULT) > 0 then
		s:hold(true)
		s.cs.isAutoAttackEnabled = false
		self:fire({ circle = { centre = { x, CENTRE[2], z }, radius = R_TUMULT }, command = C.TUMULT, source = s, name = "thermalTumult" })
		self.satinOpen = false
		self:after(3, function() self:satinGone() end)
	elseif age >= c.satinLife then
		self.satinOpen = false
		self:after(1, function() self:satinGone() end)
	end
end

function Garuda:satinGone()
	local s = self.satin
	if s ~= nil and s.cs.CurrentArea ~= nil then self:despawn(s) end
	self.satin = nil
end

function Garuda:onDied(ev)
	if ev.actor ~= nil and self.boss ~= nil and ev.actor.id == self.boss.id then self:clearAdds() end
end

-- Dev moves (Command/Gm/Garuda.lua): the GM command adds 1 to the encounter's "garuda:<move>"
-- counter and the next tick runs the move, whatever the phase, busy state or move timer.
local DEBUG_MOVES = { "wheel", "slipstream", "downburst", "song", "shriek", "plumes", "aerial", "final", "west",
	"south", "mirage", "converge", "nowind", "rockhit" }

function Garuda:debugTick()
	for _, what in ipairs(DEBUG_MOVES) do
		local key = "garuda:" .. what
		local n = self.cs:Counter(key)
		if n > 0 then
			self.cs:AddCounter(key, -n)
			self:debugMove(what)
		end
	end
end

function Garuda:debugMove(what)
	local c, boss = self.cfg, self.boss
	-- A move before the pull would leave her idle, walking home.
	if not boss:isEngaged() then
		local p = self:randomPlayer()
		if p ~= nil then boss:engage(p) end
	end
	local early = self.phase <= 2
	if BASIC[what] then
		self:basicSpecial("boss", BASIC[what])
	elseif what == "song" then
		self:mistral("song", early and (c.songSpot or "edge") or "target")
	elseif what == "shriek" then
		self:mistral("shriek", "edge")
	elseif what == "plumes" then
		self:clearWave()
		local first = self.phase == 1
		self:startWave(first and "rock" or "mobile", c.plumeWave, first and c.plumeLife or c.mobilePlumeLife)
	elseif what == "aerial" then
		if self.phase == 1 then
			self:startAerialPrep()
			if c.rotation == "random" then self.bigWaveAt = self.now end
		else
			self:clearWave()
			self:aerialBlast()
		end
	elseif what == "final" then
		self:startFinal()
	elseif what == "west" then
		self:finalPattern(1)
	elseif what == "south" then
		self:finalPattern(2)
	elseif what == "mirage" then
		self:finalPattern(3)
	elseif what == "converge" then
		self.forceConverge, self.converged = true, false
	elseif what == "nowind" then
		self.windMode = nil
	elseif what == "rockhit" then
		for i = 1, #ROCKS do self:damageRock(i) end
	end
end

return Garuda
