require("Global")
require("Battle/Actions")

--[[
Garuda's Mistral Shriek (23541 instant, 23569 with its 2 s cast), also her mirages' when they meet:
wind magic in a circle of 22 round the caster, with a knockback. MAGNITUDE is the command sheet's
own value. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 1667

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
	actions.setKnockback(action, target, actions.KNOCKBACK.lv3)
end
