require("Global")
require("Battle/Moogle")

--[[
Thornmarch moogle move. Moogle Eye Shot: a heavy ranged hit on one player.
--]]

local BAND = { 1100, 1800, king = { 2200, 2800 } }

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	moogle.hit(caster, target, skill, action, actionContainer, moogle.roll(caster, BAND))
end
