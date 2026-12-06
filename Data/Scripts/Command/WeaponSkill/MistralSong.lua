require("Global")
require("Battle/Actions")

--[[
Garuda's Mistral Song (23540 instant, 23568 with its 1 s cast): wind magic in a cone 30 long from
where she lands, about 3,000 before mitigation, with a knockback. A standing monolith between her
and a player shelters them (the fight's hazard passes over them). Sources:
Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 8930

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
