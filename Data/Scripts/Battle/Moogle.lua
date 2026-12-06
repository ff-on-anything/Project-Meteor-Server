require("Global")
require("Modifiers")
require("Battle/Actions")

--[[
The Thornmarch moogles' moves deal set bands of damage, not formula damage; the fight
(Content/InstanceRaid/InstanceRaidDarkMoogle.lua) is tuned to them. A band is { min, max, king = { min, max } }:
the King's copy of a move hits harder. Bands and sources: Data/Docs/Scripts/Content/InstanceRaid/InstanceRaidDarkMoogle.md.
--]]

moogle = moogle or {}

function moogle.isKing(caster)
	return caster:HasTag("moogleKing")
end

function moogle.roll(caster, band)
	local b = (moogle.isKing(caster) and band.king) or band
	return math.random(b[1], b[2])
end

-- Sentinel-style damage cuts still apply; fixed skips them (the lethal Memento).
function moogle.hit(caster, target, skill, action, container, amount, fixed)
	if not fixed then
		amount = amount * (1 - target:GetMod(Modifier.DamageTakenDown) / 100)
	end
	action.amount = math.max(0, math.floor(amount))
	action.enmity = 0
	action.hitRate = 100
	action.critRate = 0
	action.parryRate = 0
	action.blockRate = 0
	action.resistRate = 0
	pcall(function() action.ratesFromScript = true end)
	pcall(function() action.mitigationFromScript = true end)
	action:DoAction(caster, target, skill, container)
end

return moogle
