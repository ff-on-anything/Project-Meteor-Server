require("Global")
require("Battle/Actions")

--[[
Garuda's Slipstream, also her mirages': wind magic in a 90 degree cone 10 long, about 750 on a Lv50
tank, and a 3 s stun on a hit. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 2230
local STUN, STUN_SECONDS = 223015, 3

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	skill.statusId = STUN
	skill.statusDuration = STUN_SECONDS
	skill.statusChance = 1.0
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
end
