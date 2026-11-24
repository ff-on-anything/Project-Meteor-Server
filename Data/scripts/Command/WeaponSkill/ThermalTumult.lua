require("Global")
require("Battle/Actions")

--[[
The Satin Plume's Thermal Tumult: no damage, Sleep for 30 s on those within 5 of it, through the
enfeeble landing roll. Sources: Data/Docs/Scripts/Content/InstanceRaid/Garuda.md.
--]]

local SLEEP, SLEEP_SECONDS = 228001, 30

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	skill.statusId = SLEEP
	skill.statusDuration = SLEEP_SECONDS
	skill.statusChance = 1.0
	actions.enfeebleSpell(caster, target, skill, action, actionContainer, {})
end
