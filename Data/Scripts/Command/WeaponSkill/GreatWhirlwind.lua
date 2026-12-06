require("Global")
require("Battle/Actions")

--[[
A wind column's Great Whirlwind: wind magic on whoever stands within 7 of it, every 2 s, pushing
them out. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 3500

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
	actions.setKnockback(action, target, actions.KNOCKBACK.lv2)
end
