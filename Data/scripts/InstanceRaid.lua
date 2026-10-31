require("Global")
require("Utils")

--[[
The instance raids NPCs send the player into: the Grand Company story raids, and Thornmarch from
Pukwa Pika. enterInstanceRaid takes the player and nearby party members into a new copy, or returns
nil when the party is too big or no copy can be made. On a win, Content/InstanceRaid/StoryRaid.lua calls each participant's quest onRaidCleared.
--]]

local TEXT_PARTY_REQUIREMENTS = 52039
local GATE_RANGE = 30

local INSTANCE_RAIDS = {
	lesserIfrit = { contentId = 4, content = "InstanceRaidLesserIfrit", minLevel = 25, partySize = 4 },
	lesserGaruda = { contentId = 12, content = "InstanceRaidLesserGaruda", minLevel = 40, partySize = 8 },
	beaconBattle = { contentId = 13, content = "InstanceRaidBeaconBattle", minLevel = 45, partySize = 8 },
	lesserWhiteGeneral = { contentId = 15, content = "InstanceRaidLesserWhiteGeneral", minLevel = 45, partySize = 8 },
	thornmarch = { contentId = 5, content = "InstanceRaidDarkMoogle", minLevel = 45, partySize = 8 },
}

-- The contentId of the raid a director runs (its script is InstanceRaid/<content>).
function instanceRaidContentId(director)
	local path = director ~= nil and director:GetScriptPath() or ""
	for _, raid in pairs(INSTANCE_RAIDS) do
		if path:sub(-#raid.content) == raid.content then return raid.contentId end
	end
	return 0
end

function getInstanceRaid(key)
	return INSTANCE_RAIDS[key]
end

-- The party members on this server, in the player's area and near them.
local function nearbyParty(player)
	local list = {}
	local party = player.currentParty
	if party == nil or party.members == nil then return list end
	for _, id in ipairs(listToTable(party.members)) do
		if id ~= player.Id then
			local member = GetWorldManager():GetPCInWorld(id)
			if member ~= nil and member.CurrentArea == player.CurrentArea
				and getDistanceBetweenActors(player, member) <= GATE_RANGE then
				table.insert(list, member)
			end
		end
	end
	return list
end

function enterInstanceRaid(key, player)
	local raid = INSTANCE_RAIDS[key]
	if raid == nil or player == nil then return nil end
	local party = nearbyParty(player)
	if #party + 1 > raid.partySize then
		player:SendGameMessage(GetWorldMaster(), TEXT_PARTY_REQUIREMENTS, 0x20, raid.contentId, raid.minLevel, raid.partySize)
		for _, member in ipairs(party) do
			member:SendGameMessage(GetWorldMaster(), TEXT_PARTY_REQUIREMENTS, 0x20, raid.contentId, raid.minLevel, raid.partySize)
		end
		return nil
	end
	return StartContent(raid.content, "", nil, player, { participants = party })
end

-- The client's InstanceRaidBaseClass runs entry and outcome through the director's
-- raidPlayerNoticeEvent. The fight kicks it before the warp in, and before the warp out with
-- player.raidOutcome set (RAID_CLEARED or a failedEvent reason). startEvent arms the client's raid
-- timer; player.raidStarted then tells the fight the player is ready.
RAID_CLEARED = 9

function onRaidPlayerNotice(player, director, raid)
	local outcome = player.raidOutcome
	if outcome == RAID_CLEARED then
		callClientFunction(player, "clearEvent")
	elseif outcome ~= 0 then
		callClientFunction(player, "failedEvent", outcome)
	else
		local enc = GetContentFor(player)
		local start = os.time() - math.floor(enc ~= nil and enc:Elapsed() or 0)
		local finish = start + raid.limit
		player:RunEventFunction("_setInstanceRaid", true)
		local owner = raid.cutsceneOwner and GetStaticActorById(raid.cutsceneOwner) or director
		callClientFunction(player, "startEvent", raid.cutscene, owner, true, raid.contentId, start, finish, 0)
		player.raidStarted = true
	end
	player:EndEvent()
end
