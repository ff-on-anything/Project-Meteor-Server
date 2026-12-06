--[[
The Howling Eye, director InstanceRaidLesserGaruda: Content/InstanceRaid/Garuda.lua with its lesser numbers.
The Grand Company quest's raid, so it takes the party in and ends like the other story raids
(Content/InstanceRaid/StoryRaid.lua).
--]]
local StoryRaid = require("Content/InstanceRaid/StoryRaid")
local Garuda = require("Content/InstanceRaid/Garuda"):as("lesser")
Garuda.area = Garuda.areaFor("InstanceRaidLesserGaruda", 12)
Garuda.story = { quests = 30, bonus = "company", exit = { zone = 143, at = { 1006.0, 299.0, -66.0, 2.4 } } }

local garudaStart = Garuda.onStart

function Garuda:onStart()
	StoryRaid.begin(self)
	garudaStart(self)
end

function Garuda:onEnd(result, reason)
	self:clearAdds()
	self:showOutcome(result, reason)
	StoryRaid.onEnd(self, result)
end

return Garuda
