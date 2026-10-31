require("Global")
require("Battle/Moogle")

--[[
The Furryfoot's (and the King's) Cure IV on a hurt moogle.
--]]

local BAND = { 1900, 2100, king = { 2900, 3100 } }

function onMagicPrepare(caster, target, spell)
	return 0
end

function onMagicStart(caster, target, spell)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.healSpell(caster, target, skill, action, actionContainer, { amount = moogle.roll(caster, BAND) })
end
