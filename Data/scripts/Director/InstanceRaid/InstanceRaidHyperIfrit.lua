require("Global")
require("InstanceRaid")

--[[
The Bowl of Embers director. Its fight is Content/InstanceRaid/InstanceRaidHyperIfrit.lua; entry and
outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 14,
	limit = 1800,
	cutscene = "none",
	battleMusic = 23,
}

function init()
	return "/Director/InstanceRaid/InstanceRaidHyperIfrit", 40003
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
