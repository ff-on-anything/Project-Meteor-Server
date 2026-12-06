require("Global")
require("Battle/Moogle")

--[[
Thornmarch moogle move. Moogle-Go-Round: hits everyone around the caster.
--]]

local BAND = { 450, 650, king = { 850, 1050 } }

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	moogle.hit(caster, target, skill, action, actionContainer, moogle.roll(caster, BAND))
end
