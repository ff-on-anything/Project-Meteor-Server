require("Global")
require("InstanceRaid")

--[[
The Thornmarch director. Its fight is Content/InstanceRaid/InstanceRaidDarkMoogle.lua; entry and
outcome go through raidPlayerNoticeEvent (InstanceRaid.lua).
--]]

local RAID = {
	contentId = 5,
	limit = 1800,
	cutscene = "sum6m000",
	cutsceneOwner = 0xA0F00000 + 110816, -- the Sum6m0 quest actor
}

function init()
	return "/Director/InstanceRaid/InstanceRaidDarkMoogle", 40003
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
