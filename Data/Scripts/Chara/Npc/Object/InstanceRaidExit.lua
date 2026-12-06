require("Global")
require("InstanceRaid")

--[[
The way out of an instance raid after a clear (Thornmarch's Fretful Moogle). askExit asks 52042; on
Yes the director's raidPlayerNoticeEvent shows the client's clear and the fight sends the player back
where they entered (player.raidLeaving).
--]]

function init(npc)
	return false, false, 0, 0
end

function onEventStarted(player, npc, eventType, eventName)
	local director = player.CurrentArea:GetContentDirector()
	local yes = callClientFunction(player, "askExit", instanceRaidContentId(director))
	player:EndEvent()
	if yes ~= true or player.raidOutcome ~= RAID_CLEARED or player.raidLeaving then
		return
	end
	player.raidLeaving = true
	if player.raidStarted then
		player:KickEvent(director, "raidPlayerNoticeEvent", false)
	end
end
