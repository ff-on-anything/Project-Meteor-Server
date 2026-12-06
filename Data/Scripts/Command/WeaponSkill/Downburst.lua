require("Global")
require("Battle/Actions")

--[[
Garuda's Downburst, also her mirages': a 90 degree cone 10 long in front of the caster. POTENCY
lands about 850 from Garuda on a Lv50 tank; the mirages hit harder through their weapon damage. The
fight's damage scale (moveDamageScale) multiplies it. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local POTENCY = 0.71

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.physicalWeaponskill(caster, target, skill, action, actionContainer,
		{ potency = POTENCY * (caster.moveDamageScale or 1) })
end
