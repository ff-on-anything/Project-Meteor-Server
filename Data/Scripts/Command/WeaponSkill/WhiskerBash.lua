require("Global")
require("Battle/Moogle")

--[[
Thornmarch moogle move. Whisker Bash: a single hit that pacifies (no weaponskills).
--]]

local BAND = { 300, 500, king = { 450, 750 } }

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	moogle.hit(caster, target, skill, action, actionContainer, moogle.roll(caster, BAND))
	action:TryStatus(caster, target, skill, actionContainer, true)
end
