require("Global")
require("InstanceRaid")

--[[
The Howling Eye director. Its fight is Content/InstanceRaid/InstanceRaidLesserGaruda.lua; entry and
outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 12,
	limit = 1800,
	cutscene = "sum6g000",
	cutsceneOwner = 0xA0F00000 + 111630, -- the Gcl104 quest actor
	battleMusic = 23,
}

function init()
	return "/Director/InstanceRaid/InstanceRaidLesserGaruda", 40003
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
