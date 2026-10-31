require("Global")
require("Battle/Actions")

--[[
The Tailturner's (and the King's) Break: petrifies one player until Esuna or the status runs out.
--]]

function onMagicPrepare(caster, target, spell)
	return 0
end

function onMagicStart(caster, target, spell)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	actions.enfeebleSpell(caster, target, skill, action, actionContainer, {})
end
