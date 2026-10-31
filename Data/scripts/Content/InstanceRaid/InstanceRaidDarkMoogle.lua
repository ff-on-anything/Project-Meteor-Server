--[[
Thornmarch: Good King Moggle Mog XII, "A Feast of Fools". Phase 1 brings in the Mog Squad one at
a time, Whiskerwall first. The rites revive all seven and call the King; his Memento Moogle hits
harder the fewer moogles fell before it. In phase 2 he learns each dead moogle's move. Mechanics,
numbers and sources: Data/Docs/Scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.md.
--]]

local Moogle = ContentArea.define("InstanceRaidDarkMoogle")

Moogle.area = {
	zone = 238,
	classPath = "/Area/PrivateArea/Occupancy/RaidDungeonSimple",
	name = "instanceRaidDarkMoogle",
	director = "InstanceRaid/InstanceRaidDarkMoogle",
	raid = true,
	music = 97,
}

local CENTRE = { -2368.0, -22.5, -896.0 }
Moogle.entry = { -2376.0, -22.7, -888.0, 2.36 }

local TIME_LIMIT = 1800
local ARRIVAL_WAIT = 90
-- Thornmarch's sky is the primal one (the client's weather icon special-cases it), sent with the zone-in.
local WEATHER_PRIMAL = 8028
local WIN_EXIT_SECONDS = 300
local FAIL_EXIT_SECONDS = 10
local SPAWN_TYPE_EXIT = 2
local CLEARED = 9
local INVENTORY_KEYITEMS = 0x0064
local FEAST_OF_FOOLS = 110816
local KEYSTONES = { 11000211, 11000212, 11000213, 11000214, 11000215 }
local FAILED = { left = 1, ko = 2, time = 3 }
local FALLBACK_EXIT = { zone = 206, at = { -105.0, 15.5, -1251.0, 0.0 } }
local EXIT_MOOGLE = 1200287
local EXIT_AT = { -2369.0, -21.6, -899.0, 3.14 }

local LEVEL, KING_LEVEL = 50, 52
local NEXT_AT_HPP = 30
local NEXT_AFTER_SECONDS = 60
local SUMMON_AFTER_LAST = 9
local SUMMON_BY = 420
local KING_ARRIVES, MEMENTO_AT, MEMENTO_LANDS = 4, 10, 14
local RING_RADIUS = 8

local BREAK, CURE_IV = 23438, 29013
local A = Action
local MEMENTO_BY_KILLS = { [7] = A.MementoMoogle, [6] = A.MementoMoogle23451, [5] = A.MementoMoogle23452 }
local BLIMP_SECONDS, BLIMP_SPEED, BLIMP_CONTACT = 30, 3, { 1000, 1500 }
local MOD_DEFENSE, MOD_SPEED, MOD_DAMAGE_TAKEN_DOWN = 18, 61, 126
-- The client shows a negative potencial as a Notorious Monster (-1: regular NM).
local POTENCIAL_NM = -1.0

local PROFILE = {
	behaviors = { Roam = false, Leash = { radius = 0 }, Detect = {} },
	senses = { proximity = { range = 40 } },
	rules = {},
}
-- Phase 1: a moogle waits at its spot until the party pulls it.
local IDLE_PROFILE = {
	behaviors = { Roam = false, Leash = { radius = 0 }, Detect = false },
	rules = {},
}

-- move: the signature the King learns when this moogle dies in phase 2.
local SQUAD = {
	whiskerwall = { pool = 9300030, hp = 16000, at = { -2358.0, -22.8, -899.0 }, ring = 20, moves = { A.WhiskerBash }, every = { 14, 20 }, mogdive = true, defense = 400 },
	ruffletuft  = { pool = 9300031, hp = 15000, at = { -2388.0, -22.8, -895.0 }, ring = 212, moves = { A.MoogleGoRound }, every = { 12, 18 }, chain = 3 },
	furryfoot   = { pool = 9300032, hp = 11000, at = { -2383.5, -22.8, -904.6 }, ring = 97, moves = { CURE_IV }, every = { 12, 18 }, mogdive = true },
	woolywart   = { pool = 9300033, hp = 11000, at = { -2379.0, -22.8, -877.0 }, ring = 326, moves = { A.MoogleEyeShot }, every = { 14, 20 }, mogdive = true },
	pomburner   = { pool = 9300034, hp = 9000,  at = { -2381.0, -22.8, -889.0 }, ring = 295, moves = { A.PomFlare }, every = { 18, 24 } },
	shaggysong  = { pool = 9300035, hp = 11000, at = { -2365.0, -22.8, -881.0 }, ring = 158, moves = { A.Maximoogle }, every = { 25, 35 }, mogdive = true },
	tailturner  = { pool = 9300036, hp = 11000, at = { -2356.0, -22.8, -901.0 }, ring = 260, moves = { A.Mognesia, BREAK }, every = { 12, 18 } },
}
local KING = { pool = 9300037, hp = 32000, at = { -2368.9, -22.6, -903.0 }, every = { 8, 12 } }
local LATER = { "ruffletuft", "furryfoot", "woolywart", "pomburner", "shaggysong", "tailturner" }

-- A point on the summoning ring, by compass bearing (degrees clockwise from north, which is -z).
local function ringPoint(bearing)
	local r = math.rad(bearing)
	return { CENTRE[1] + RING_RADIUS * math.sin(r), CENTRE[2], CENTRE[3] - RING_RADIUS * math.cos(r) }
end

local function facing(at)
	return math.atan2(CENTRE[1] - at[1], CENTRE[3] - at[3])
end

function Moogle:setup()
	self:timeLimit(TIME_LIMIT)
	self.cs.Area.zoneInWeather = WEATHER_PRIMAL
	self.cs:SetCleanupSeconds(WIN_EXIT_SECONDS + 5)
	self:arena({ circle = { centre = CENTRE, radius = 20.5 }, out = "push" })
	self.squad, self.keyOf, self.kills = {}, {}, 0
	self.kit = { A.Mogdive }
	self.order = {}
	for i, key in ipairs(LATER) do self.order[i] = key end
	self:shuffle(self.order)
	self.origins = {}
	for _, p in ipairs(self:participants()) do
		local at = p:pos()
		self.origins[p.cs.Id] = { zone = p.cs.CurrentArea.ZoneId, at = { at.x, at.y, at.z, at.rot } }
	end
	self:objective("court", Objective.kill("court"), { wins = true })
end

-- opts.participants follow the starter in (Content.launch sends only the starter).
function Moogle:onStart()
	local director = self.cs.Director
	for _, p in ipairs(self.opts.participants or {}) do
		local player = p.cs or p
		player:AddDirector(director)
		player:SetLoginDirector(director)
		player.raidStarted, player.raidOutcome, player.raidLeaving = false, 0, false
		player:KickEvent(director, "raidPlayerNoticeEvent", true)
		self:warp(wrap(player), self.entry)
	end
	-- The squad waits until everyone has been through the raid event (the director sets
	-- player.raidStarted when startEvent returns).
	waitUntil(function()
		for _, p in ipairs(self:participants()) do
			if not p.cs.raidStarted then return false end
		end
		return true
	end, ARRIVAL_WAIT)
	self:goto("p1")
end

-- opts.at overrides the moogle's own spot; opts.idle waits to be pulled and leaves its body where
-- it falls (phase 1).
function Moogle:spawnMoogle(key, groups, opts)
	opts = opts or {}
	local m = key == "king" and KING or SQUAD[key]
	local at = opts.at or m.at
	local npc = self:spawn(groups[1], { pool = m.pool, level = key == "king" and KING_LEVEL or LEVEL, hp = m.hp,
		at = { at[1], at[2], at[3], facing(at) }, group = groups, faction = "Monster",
		profile = opts.idle and IDLE_PROFILE or PROFILE, keep = opts.idle,
		tags = key == "king" and { "moogleKing" } or nil })
	if npc == nil then return nil end
	npc.cs.charaWork.battleSave.potencial = POTENCIAL_NM
	if m.defense then npc.cs:AddMod(MOD_DEFENSE, m.defense) end
	self.squad[key], self.keyOf[npc.id] = npc, key
	if not opts.idle then
		local target = self:pick(1)[1]
		if target then npc:engage(target) end
	end
	return npc
end

function Moogle:alive(key)
	local npc = self.squad[key]
	return npc ~= nil and npc:isAlive() and npc.cs.CurrentArea ~= nil
end

-- Runs a moogle's moves on its own timer until it dies; hold pauses them through the rites.
function Moogle:drive(key)
	local m = key == "king" and KING or SQUAD[key]
	local npc = self.squad[key]
	self:run(function()
		wait(self:roll(m.every))
		while self:alive(key) and self.squad[key] == npc do
			if not self.hold then self:act(key, npc, m) end
			wait(self:roll(m.every))
		end
	end)
end

function Moogle:act(key, npc, m)
	if not npc:isEngaged() then return end
	local moves = key == "king" and self.kit or m.moves
	local move = moves[self:int(1, #moves)]
	if m.mogdive and self:chance(0.3) then move = A.Mogdive end
	local target = self:targetFor(npc, move, key == "king")
	if target == nil then return end
	npc:use(move, target)
	if move == A.MoogleGoRound and m.chain and self:chance(0.35) then
		for _ = 2, m.chain do
			wait(3.5)
			if not self:alive(key) then return end
			npc:use(move, npc:target() or target)
		end
	end
end

function Moogle:targetFor(npc, move, isKing)
	if move == CURE_IV then
		local best
		for _, other in pairs(self.squad) do
			if other:isAlive() and other.cs.CurrentArea ~= nil and other:hpp() < 80 and npc:distance(other) < 20
				and (best == nil or other:hpp() < best:hpp()) then
				best = other
			end
		end
		return best
	elseif move == A.Maximoogle then
		if isKing then return npc end
		local list = {}
		for _, other in pairs(self.squad) do
			if other:isAlive() and other.cs.CurrentArea ~= nil and not other.blimped then table.insert(list, other) end
		end
		return #list > 0 and list[self:int(1, #list)] or nil
	elseif move == A.MoogleEyeShot or move == A.Mognesia or move == BREAK then
		return self:pick(1)[1]
	end
	return npc:target()
end

-- Maximoogle: the target grows, takes no damage and walks slowly at one player, hurting whoever it touches.
function Moogle:onActionDone(ev)
	if ev.actionId ~= A.Maximoogle or ev.other == nil then return end
	local giant = wrap(ev.other)
	if giant.blimped or not giant:isAlive() then return end
	local king = self.keyOf[ev.actor.id] == "king"
	local cs = giant.cs
	local size, speed = cs:GetSize(), cs:GetMod(MOD_SPEED)
	giant.blimped = true
	cs:AddMod(MOD_DAMAGE_TAKEN_DOWN, 100)
	cs:SetMod(MOD_SPEED, BLIMP_SPEED)
	cs:SetSize(math.min(size + 3, 7))
	local victim = king and self:pick(1)[1] or ev.actor:target()
	if victim then giant:fixate(victim, BLIMP_SECONDS) end
	local contact = BLIMP_CONTACT[king and 2 or 1]
	self:run(function()
		local ends = self:elapsed() + BLIMP_SECONDS
		while self:elapsed() < ends and giant:isAlive() do
			local p = giant:pos()
			self:hazard({ circle = { centre = { p.x, p.y, p.z }, radius = 3 }, damage = contact, source = giant,
				command = A.Maximoogle, name = "maximoogle" })
			wait(2)
		end
		cs:SubtractMod(MOD_DAMAGE_TAKEN_DOWN, 100)
		cs:SetMod(MOD_SPEED, speed)
		cs:SetSize(size)
		giant.blimped = nil
	end)
end

function Moogle:onDied(ev)
	local key = ev.actor and self.keyOf[ev.actor.id]
	if key == nil or key == "king" then return end
	if self:phaseName() == "p1" then
		self.kills = self.kills + 1
		if self.kills >= #LATER + 1 then
			self:after(SUMMON_AFTER_LAST, function() if self:phaseName() == "p1" then self:goto("rites") end end)
		else
			self:callNext(key)
		end
	elseif self:phaseName() == "p2" then
		for _, move in ipairs(SQUAD[key].moves) do table.insert(self.kit, move) end
	end
end

-- The next moogle pops in at its spot while the one before is still up (low on HP), or when it falls.
function Moogle:callNext(fromKey)
	if self.called[fromKey] then return end
	self.called[fromKey] = true
	self:spawnNext()
end

function Moogle:spawnNext()
	local key = table.remove(self.order, 1)
	if key == nil or self:phaseName() ~= "p1" then return end
	local npc = self:spawnMoogle(key, { "squad" }, { idle = true })
	if npc then self:onHp(npc, NEXT_AT_HPP, function() self:callNext(key) end) end
	self:drive(key)
	self.lastArrival = self:elapsed()
end

function Moogle:phase_p1()
	self.called = {}
	local first = self:spawnMoogle("whiskerwall", { "squad" }, { idle = true })
	if first then self:onHp(first, NEXT_AT_HPP, function() self:callNext("whiskerwall") end) end
	self:drive("whiskerwall")
	self.lastArrival = self:elapsed()
	self:every(1, function()
		if #self.order > 0 and self:elapsed() - self.lastArrival >= NEXT_AFTER_SECONDS then
			self:spawnNext()
		end
		if self:elapsed() >= SUMMON_BY then self:goto("rites") end
	end)
end

-- The fallen get up where they lay and every moogle walks to its place on the ring; survivors keep
-- their enmity. The King lands in the ring's north gap; his Memento depends on the kill count.
function Moogle:phase_rites()
	self.hold = true
	for key, m in pairs(SQUAD) do
		local npc = self.squad[key]
		if self:alive(key) then
			npc:setHp(npc:maxHp())
			self:adopt(npc, "court")
		else
			local at = npc and npc:pos()
			if npc then self:despawn(npc) end
			npc = self:spawnMoogle(key, { "court" }, { at = at and { at.x, at.y, at.z } or nil })
			self:drive(key)
		end
		if npc then
			local spot = ringPoint(m.ring)
			npc:push("Mechanic", { steps = { { go = spot, pace = "walk" }, { face = facing(spot), hold = true } } },
				{ duration = MEMENTO_LANDS + 2 })
		end
	end
	wait(KING_ARRIVES)
	local king = self:spawnMoogle("king", { "court" })
	wait(MEMENTO_AT - KING_ARRIVES)
	if king and king:isAlive() then
		king:useNow(MEMENTO_BY_KILLS[self.kills] or A.MementoMoogle23453, self:pick(1)[1] or king:target())
	end
	wait(MEMENTO_LANDS - MEMENTO_AT)
	self.hold = false
	self:drive("king")
	self:goto("p2")
end

-- The keystones are spent on a clear, and "A Feast of Fools" moves on.
function Moogle:rewardClear()
	for _, p in ipairs(self:participants()) do
		local player = p.cs
		local keys = player:GetItemPackage(INVENTORY_KEYITEMS)
		for _, id in ipairs(KEYSTONES) do
			if keys:HasItem(id) then keys:RemoveItem(id) end
		end
		local quest = player:GetQuest(FEAST_OF_FOOLS)
		if quest ~= nil then
			pcall(function() GetLuaInstance():CallLuaFunction(player, quest, "onRaidCleared", true) end)
		end
	end
end

function Moogle:sendOut(player, area, director)
	if player:IsDead() then player:Revive(100) end
	pcall(function() player:RemoveDirector(director) end)
	local o = self.origins[player.Id] or FALLBACK_EXIT
	local x = o.at
	GetWorldManager():DoZoneChange(player, o.zone, nil, 0, SPAWN_TYPE_EXIT, x[1], x[2], x[3], x[4] or 0)
end

-- After a clear the Fretful Moogle offers the way out (Chara/Npc/Object/InstanceRaidExit.lua sets
-- raidLeaving once the client has shown its clear); everyone still here goes at the countdown.
function Moogle:onEnd(result, reason)
	local area, director = self.cs.Area, self.cs.Director
	local outcome = result == "win" and CLEARED or FAILED[reason] or 4
	-- clearEvent and failedEvent need the client's raid started; without it they lock it up.
	local function here(p) return p.cs.playerSession ~= nil and p.cs.CurrentArea == area end
	if result == "win" then
		self:rewardClear()
		for _, p in ipairs(self:participants()) do
			if here(p) then p.cs.raidOutcome = CLEARED end
		end
		area:SpawnActor(EXIT_MOOGLE, "thornmarch_exit", EXIT_AT[1], EXIT_AT[2], EXIT_AT[3], EXIT_AT[4], 0, 0, false)
	end
	local gone = {}
	local ends = self:elapsed() + (result == "win" and WIN_EXIT_SECONDS or FAIL_EXIT_SECONDS)
	while self:elapsed() < ends do
		for _, p in ipairs(self:participants()) do
			local id = p.cs.Id
			if gone[id] == nil and here(p) and p.cs.raidLeaving then
				gone[id] = self:elapsed() + 5
			elseif type(gone[id]) == "number" and self:elapsed() >= gone[id] then
				gone[id] = true
				if here(p) then self:sendOut(p.cs, area, director) end
			end
		end
		wait(1)
	end
	for _, p in ipairs(self:participants()) do
		if here(p) and not gone[p.cs.Id] and p.cs.raidStarted then
			p.cs.raidOutcome = outcome
			p.cs:KickEvent(director, "raidPlayerNoticeEvent", false)
		end
	end
	wait(5)
	for _, p in ipairs(self:participants()) do
		if here(p) then self:sendOut(p.cs, area, director) end
	end
	pcall(function() area:ContentFinished() end)
end

return Moogle
