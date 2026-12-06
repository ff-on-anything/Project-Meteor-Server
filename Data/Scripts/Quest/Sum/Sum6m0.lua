require("Global")
require("Quest")
require("InstanceRaid")

--[[
A Feast of Fools (Sum6m0, 110816). Level 45, any DoW/DoM. Louisoix sends you after the five
enchanted keystones; Pukwa Pika, south of Turning Leaf, takes you through the ward into Thornmarch
(Content/InstanceRaid/InstanceRaidDarkMoogle.lua). After a clear, Pukwa Pika sends you back to Louisoix.
--]]

-- Sequence Numbers
local SEQ_000 = 0   -- Win the five enchanted keystones from their guardians.
local SEQ_010 = 10  -- Bring them to Pukwa Pika.
local SEQ_020 = 20  -- Enter the ward with Pukwa Pika.
local SEQ_030 = 30  -- Back from the ward: talk to Pukwa Pika.
local SEQ_035 = 35  -- Report to Louisoix.

-- Actor Class Ids
local ENPC_LOUISOIX = 1060022
local ENPC_PUKWA_PIKA = 1001836

-- Quest Markers
local MRKR_PUKWA_PIKA = 11062806
local MRKR_GUARDIANS = { 11062801, 11062802, 11062803, 11062804, 11062805 }

local KEYSTONES = { 11000211, 11000212, 11000213, 11000214, 11000215 }
-- Each guardian (West Shroud, quest_marker 11062801-11062805) yields its keystone.
local GUARDIAN_KEYSTONE = {
	[2100519] = 11000211, -- Queen Gougou
	[2101515] = 11000212, -- Buata
	[2101011] = 11000213, -- Capricious Cassie
	[2106221] = 11000214, -- Spiteful
	[2102806] = 11000215, -- Great Oak
}
local TEXT_KEY_ITEM_OBTAINED = 25117
local TEXT_OBJECTIVES_COMPLETE = 25225
local TIME_LIMIT_MINUTES = 30
local CHOICE_FIGHT = 1

local function hasKeystones(player)
	local keys = player:GetItemPackage(INVENTORY_KEYITEMS)
	for _, id in ipairs(KEYSTONES) do
		if not keys:HasItem(id) then return false end
	end
	return true
end

-- Pukwa Pika's "fight / requirements / nothing" menu; Fight takes the party in.
local function askThornmarch(player, quest)
	local choice = callClientFunction(player, "delegateEvent", player, quest, "processEvent020_2nd", 0, TIME_LIMIT_MINUTES)
	player:EndEvent()
	if choice == CHOICE_FIGHT then
		enterInstanceRaid("thornmarch", player)
	end
end

function onStart(player, quest)
	quest:StartSequence(SEQ_000)
end

function onFinish(player, quest)
end

function onStateChange(player, quest, sequence)
	if sequence == SEQ_ACCEPT then
		quest:SetENpc(ENPC_LOUISOIX, QFLAG_TALK)
	elseif sequence == SEQ_000 then
		quest:SetENpc(ENPC_LOUISOIX)
		quest:SetENpc(ENPC_PUKWA_PIKA)
		for classId in pairs(GUARDIAN_KEYSTONE) do quest:SetENpc(classId) end
	elseif sequence == SEQ_010 then
		quest:SetENpc(ENPC_LOUISOIX)
		quest:SetENpc(ENPC_PUKWA_PIKA, QFLAG_TALK)
	elseif sequence == SEQ_020 then
		quest:SetENpc(ENPC_LOUISOIX)
		quest:SetENpc(ENPC_PUKWA_PIKA, QFLAG_TALK)
	elseif sequence == SEQ_030 then
		quest:SetENpc(ENPC_LOUISOIX)
		quest:SetENpc(ENPC_PUKWA_PIKA, QFLAG_TALK)
	elseif sequence == SEQ_035 then
		quest:SetENpc(ENPC_LOUISOIX, QFLAG_REWARD)
		quest:SetENpc(ENPC_PUKWA_PIKA)
	end
end

local talk = {
	[SEQ_ACCEPT] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			local accepted = callClientFunction(player, "delegateEvent", player, quest, "processEventLOUISOIXStart", 0)
			if accepted == 1 then
				player:AcceptQuest(quest)
			end
			player:EndEvent()
			return true
		end,
	},
	[SEQ_000] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent000")
		end,
		[ENPC_PUKWA_PIKA] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent005")
		end,
	},
	[SEQ_010] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent000")
		end,
		[ENPC_PUKWA_PIKA] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent015", TIME_LIMIT_MINUTES, 0)
			quest:StartSequence(SEQ_020)
		end,
	},
	[SEQ_020] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent000")
		end,
		[ENPC_PUKWA_PIKA] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent020")
			askThornmarch(player, quest)
			return true
		end,
	},
	[SEQ_030] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent000")
		end,
		[ENPC_PUKWA_PIKA] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent030")
			quest:StartSequence(SEQ_035)
		end,
	},
	[SEQ_035] = {
		[ENPC_LOUISOIX] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent035")
			if showQuestRewards(player, quest) then
				player:CompleteQuest(quest)
			end
		end,
		[ENPC_PUKWA_PIKA] = function(player, quest, npc, eventName)
			callClientFunction(player, "delegateEvent", player, quest, "processEvent030_2")
		end,
	},
}

function onTalk(player, quest, npc, eventName)
	if runQuestHandler(talk, player, quest, npc, eventName) then return end

	quest:UpdateENPCs()
	player:EndEvent()
end

function onKillBNpc(player, quest, classId)
	local keystone = GUARDIAN_KEYSTONE[classId]
	if quest:GetSequence() ~= SEQ_000 or keystone == nil then return end
	local keys = player:GetItemPackage(INVENTORY_KEYITEMS)
	if keys:HasItem(keystone) then return end
	keys:AddItem(keystone, 1, 1)
	player:SendGameMessage(GetWorldMaster(), TEXT_KEY_ITEM_OBTAINED, 0x20, keystone)
	if hasKeystones(player) then
		attentionMessage(player, TEXT_OBJECTIVES_COMPLETE, quest:GetQuestId())
		quest:StartSequence(SEQ_010)
	end
end

-- The fight calls this for each participant on a clear.
function onRaidCleared(player, quest)
	if quest:GetSequence() == SEQ_020 then
		quest:StartSequence(SEQ_030)
	end
end

function getJournalMapMarkerList(player, quest)
	local sequence = quest:GetSequence()
	if sequence == SEQ_000 then
		return MRKR_GUARDIANS[1], MRKR_GUARDIANS[2], MRKR_GUARDIANS[3], MRKR_GUARDIANS[4], MRKR_GUARDIANS[5]
	elseif sequence == SEQ_010 or sequence == SEQ_020 or sequence == SEQ_030 then
		return MRKR_PUKWA_PIKA
	end
end
