require("Global")
require("InstanceRaid")

--[[
The Bowl of Embers director. Its fight is Content/InstanceRaid/InstanceRaidNormalIfrit.lua; entry and
outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 3,
	limit = 1800,
	cutscene = "sum6a000",
	cutsceneOwner = 0xA0F00000 + 110627, -- the Sum6a0 quest actor, owner of sum6a000
	battleMusic = 23,
}

function init()
	return "/Director/InstanceRaid/InstanceRaidNormalIfrit", 40003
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
