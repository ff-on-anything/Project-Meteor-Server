require("Global")
require("Battle/Actions")

--[[
A Razor Plume bursting (23550, 23573): wind magic in a circle of 8 round it, about 1,000. Sources:
Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 2980

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
end
