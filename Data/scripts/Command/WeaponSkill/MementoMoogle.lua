require("Global")
require("Battle/Moogle")

--[[
The King's Memento Moogle as he arrives: it hits the whole arena. The fight picks the variant by
how many moogles fell in phase 1 (7, 6, 5, fewer); the last one is a wipe that no defence softens.
--]]

local DAMAGE = { [23424] = 1000, [23451] = 2000, [23452] = 3000, [23453] = 9999 }
local LETHAL = 23453

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	local base = DAMAGE[skill.id] or DAMAGE[LETHAL]
	local amount = skill.id == LETHAL and base or math.random(math.floor(base * 0.9), math.floor(base * 1.1))
	moogle.hit(caster, target, skill, action, actionContainer, amount, skill.id == LETHAL)
end
