require("Global")
require("InstanceRaid")

--[[
The Howling Eye (Hard) director. Its fight is Content/InstanceRaid/InstanceRaidNormalGaruda.lua; entry
and outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 11,
	limit = 1800,
	cutscene = "sum6g000",
	cutsceneOwner = 0xA0F00000 + 110867, -- the Sum6g0 quest actor, owner of sum6g000
	battleMusic = 23,
}

function init()
	return "/Director/InstanceRaid/InstanceRaidNormalGaruda", 40003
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
