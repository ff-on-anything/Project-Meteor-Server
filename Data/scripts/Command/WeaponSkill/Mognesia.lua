require("Global")
require("Battle/Moogle")

--[[
Mognesia drains MP from everyone around its target instead of dealing damage. The hit shows the
amount with the client's MP label.
--]]

local BAND = { 300, 800, king = { 400, 1000 } }
local TEXT_MAGIC_HIT = 30319
local EFFECT_MP_DAMAGE = 0x30000202

function onSkillPrepare(caster, target, skill)
	return 0
end

function onSkillStart(caster, target, skill)
	return 0
end

function onSkillFinish(caster, target, skill, action, actionContainer)
	local drained = math.min(target:GetMP(), moogle.roll(caster, BAND))
	target:DelMP(drained)
	action.amount = drained
	action.worldMasterTextId = TEXT_MAGIC_HIT
	action.effectId = EFFECT_MP_DAMAGE
	actionContainer:AddAction(action)
end
