require("Global")
require("Battle/Moogle")

--[[
Thornmarch moogle move. Mogdive, a single hit on the moogle's target.
--]]

local BAND = { 200, 600 }

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	moogle.hit(caster, target, skill, action, actionContainer, moogle.roll(caster, BAND))
end
