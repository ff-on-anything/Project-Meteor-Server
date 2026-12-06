require("Global")
require("InstanceRaid")

--[[
The Bowl of Embers director. Its fight is Content/InstanceRaid/InstanceRaidLesserIfrit.lua; entry and
outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 4,
	limit = 1800,
	cutscene = "sum6a000",
	-- The Grand Company quest the player holds owns the scene; InstanceRaidLesserIfrit's
	-- processStartEvent plays that quest's GC010105 first when the extra arguments are there.
	questIds = { 111416, 111616, 111816 },
	cutsceneOwner = 0xA0F00000 + 111616,
	startArgs = function(player, owner) return 1, owner end,
	battleMusic = 23,
}

function init()
	return "/Director/InstanceRaid/InstanceRaidLesserIfrit", 40003
end

function main()
end

function onEventStarted(player, director, eventType, eventName)
	if eventName == "raidPlayerNoticeEvent" then
		onRaidPlayerNotice(player, director, RAID)
		return
	end
	player:EndEvent()
end
