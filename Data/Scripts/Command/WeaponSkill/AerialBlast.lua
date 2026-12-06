require("Global")
require("Battle/Actions")

--[[
Garuda's Aerial Blast (23546; 23570-23572 share the name): wind magic over the whole arena, about
2,000 with most monolith tiers standing. The fight raises its damage scale as tiers fall and passes
over players a standing monolith shelters. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local MAGNITUDE = 5950

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.attackSpell(caster, target, skill, action, actionContainer, { magnitude = MAGNITUDE })
end
