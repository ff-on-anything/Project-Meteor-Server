require("Global")
require("Battle/Actions")

--[[
Garuda's Wicked Wheel: a spin, circle 10 round her, that throws those it hits back. POTENCY lands
about 870 on a Lv50 tank. The fight's damage scale (moveDamageScale) multiplies it. Sources:
Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local POTENCY = 0.72

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.physicalWeaponskill(caster, target, skill, action, actionContainer,
		{ potency = POTENCY * (caster.moveDamageScale or 1) })
	actions.setKnockback(action, target, actions.KNOCKBACK.lv2)
end
