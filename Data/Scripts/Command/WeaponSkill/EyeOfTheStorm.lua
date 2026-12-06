require("Global")
require("Battle/Actions")

--[[
The west wind's Eye of the Storm: a typhoon on the arena centre hits everyone between its eye and
44 out every 2 s, about 1,700, and draws them back toward the centre. Sources:
Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 5060

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
	actions.setKnockback(action, target, actions.KNOCKBACK.drawIn)
end
