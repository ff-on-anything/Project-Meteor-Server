require("Global")

--[[
Functions: onTrigger
Desc:   Dev test. Takes a share of your target's max HP as if you hit it: you get the hate and the
        kill credit (EXP, quest kills, content deaths).
Params: <percent of max HP> (100 kills it)
--]]

properties = {
	permissions = 0,
	parameters = "s",
	description = "Damages your target by a percent of its max HP: !damage <percent>",
}

function onTrigger(player, argc, percent)
	local target = gmTarget(player)
	if target == nil then
		player:SendMessage(0x20, "", "Target a living monster first.")
		return
	end
	local pct = tonumber(percent)
	if pct == nil or pct <= 0 then
		player:SendMessage(0x20, "", "Usage: !damage <percent of max HP>")
		return
	end
	local hp = target:GetHP()
	local n = math.max(1, math.ceil(target:GetMaxHP() * math.min(pct, 100) / 100))
	gmHit(player, target, n)
	player:SendMessage(0x20, "", string.format("%s: %d -> %d HP", target:GetName(), hp, math.max(0, hp - n)))
end
