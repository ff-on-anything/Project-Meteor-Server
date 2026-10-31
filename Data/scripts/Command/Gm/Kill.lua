require("Global")
require("Utils")

--[[
Functions: onTrigger
Desc:   Dev test. Kills your target, or every monster within 50 yalms, as if you had: you get the
        hate and the kill credit (EXP, quest kills, content deaths).
Params: (none) your target | all
--]]

properties = {
	permissions = 0,
	parameters = "s",
	description = "Kills your target: !kill | !kill all (monsters within 50 yalms)",
}

local RANGE = 50

function onTrigger(player, argc, scope)
	if scope == "all" then
		local n = 0
		for _, m in ipairs(listToTable(player.CurrentArea:GetMonsters())) do
			if m:IsAlive() and getDistanceBetweenActors(player, m) <= RANGE then
				gmHit(player, m, m:GetHP())
				n = n + 1
			end
		end
		player:SendMessage(0x20, "", string.format("Killed %d monster(s).", n))
		return
	end
	local target = gmTarget(player)
	if target == nil then
		player:SendMessage(0x20, "", "Target a living monster first, or use !kill all.")
		return
	end
	gmHit(player, target, target:GetHP())
end
