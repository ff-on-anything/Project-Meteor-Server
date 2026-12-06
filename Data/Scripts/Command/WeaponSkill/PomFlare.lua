require("Global")
require("Battle/Moogle")

--[[
Thornmarch moogle move. Pom Flare: a long cast that burns everyone in a wide ring around the caster.
--]]

local BAND = { 1000, 1500, king = { 2000, 2500 } }

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	moogle.hit(caster, target, skill, action, actionContainer, moogle.roll(caster, BAND))
end
