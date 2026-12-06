require("Global")

--[[
Functions: onTrigger
Desc:   Dev control of the Howling Eye fight you are in: a move runs on the fight's next tick,
        whatever the phase or move timer.
Params: hp <percent> | info | <move> (Data/Docs/Scripts/Content/InstanceRaid/Garuda.md)
--]]

properties = {
	permissions = 0,
	parameters = "ss",
	description = "Garuda fight: !garuda hp <percent> | info | <move> (wheel slipstream downburst song shriek plumes aerial final west south mirage converge nowind rockhit)",
}

local MOVES = {
	wheel = true, slipstream = true, downburst = true, song = true, shriek = true, plumes = true, aerial = true,
	final = true, west = true, south = true, mirage = true, converge = true, nowind = true, rockhit = true,
}

function onTrigger(player, argc, cmd, arg)
	local function say(text) player:SendMessage(0x20, "[garuda] ", text) end
	local enc = GetContentFor(player)
	if enc == nil or enc.Name ~= "InstanceRaidLesserGaruda" and enc.Name ~= "InstanceRaidNormalGaruda" then
		say("not in a Garuda fight")
		return
	end
	if cmd == "hp" then
		local boss = listToTable(enc:Group("boss"))[1]
		local pct = tonumber(arg)
		if boss == nil or pct == nil then
			say("usage: !garuda hp <percent>")
			return
		end
		boss:SetHP(math.max(1, math.floor(boss:GetMaxHP() * pct / 100)))
		say(string.format("Garuda HP %d / %d", boss:GetHP(), boss:GetMaxHP()))
	elseif MOVES[cmd] then
		enc:AddCounter("garuda:" .. cmd, 1)
		say(cmd .. " queued")
	else
		for line in string.gmatch(DescribeContent(), "[^\n]+") do say(line) end
	end
end
