local modname = minetest.get_current_modname()
local prefix = modname .. "_"
local sessions = {}
local active = {}

local function setting_number(name, default)
	local value = minetest.settings:get(name)
	return tonumber(value) or default
end

local frame_time = math.max(0.03, setting_number("random_jumpscare.frame_time", 0.08))
local sound_gain = math.max(0, math.min(1, setting_number("random_jumpscare.sound_gain", 0.8)))

local characters = {
	"deedee", "foxy", "goldenfreddy", "lefty", "mangle", "moltenfreddy",
	"puppet", "scrapbaby", "scraptrap", "springtrap", "toybonnie", "toychica",
	"toyfreddy", "trashgang", "witheredbonnie", "witheredchica", "witheredfreddy", "xor",
}

local frame_counts = {
	deedee = 10, foxy = 14, goldenfreddy = 13, lefty = 21, mangle = 16,
	moltenfreddy = 16, puppet = 15, scrapbaby = 14, scraptrap = 21,
	springtrap = 41, toybonnie = 13, toychica = 13, toyfreddy = 18,
	trashgang = 5, witheredbonnie = 16, witheredchica = 12,
	witheredfreddy = 35, xor = 11,
}

local sound_choices = {
	deedee = {"deedee1", "deedee2"},
	foxy = {"pizzasim"}, goldenfreddy = {"XSCREAM2_"}, lefty = {"pizzasim", "salvage"},
	mangle = {"pizzasim"}, moltenfreddy = {"pizzasim", "salvage"}, puppet = {"XSCREAM"},
	scrapbaby = {"pizzasim", "salvage"}, scraptrap = {"springtrap", "salvage"},
	springtrap = {"springtrap"}, toybonnie = {"Xscream3"}, toychica = {"Xscream3"},
	toyfreddy = {"Xscream3"}, trashgang = {"trash_gang"}, witheredbonnie = {"XSCREAM"},
	witheredchica = {"XSCREAM"}, witheredfreddy = {"XSCREAM"}, xor = {"xor"},
}

-- duplicate image files are stored once. repeated animation frames point back here
local frame_aliases = {
	toyfreddy = {[13] = 11, [14] = 10, [15] = 11, [16] = 12, [17] = 11, [18] = 10},
	witheredfreddy = {
		[14] = 12, [15] = 11, [16] = 10, [17] = 9, [20] = 18, [21] = 9,
		[22] = 10, [23] = 11, [24] = 12, [25] = 13, [26] = 12, [27] = 11,
		[28] = 10, [29] = 9, [30] = 18, [31] = 19, [32] = 18, [33] = 9,
		[34] = 10, [35] = 11,
	},
}

local function frame_texture(character, frame)
	frame = (frame_aliases[character] or {})[frame] or frame
	return prefix .. character .. "_" .. string.format("%02d", frame) .. ".png"
end

local function setting_bool(name, default)
	local value = minetest.settings:get(name)
	if value == nil then return default end
	value = value:lower()
	return value == "true" or value == "yes" or value == "1"
end

local function is_disabled(player)
	return player:get_meta():get_int("random_jumpscare_disabled") == 1
end

local function clear_animation(player_name, stop_sound)
	local animation = active[player_name]
	if not animation then return end
	local player = minetest.get_player_by_name(player_name)
	if player and animation.hud then player:hud_remove(animation.hud) end
	if stop_sound and animation.sound then minetest.sound_stop(animation.sound) end
	active[player_name] = nil
end

local function show_jumpscare(player, character)
	local player_name = player:get_player_name()
	clear_animation(player_name, true)
	local count = frame_counts[character]
	if not count then return false end

	local animation = {frame = 1}
	active[player_name] = animation
	animation.hud = player:hud_add({
		hud_elem_type = "image",
		position = {x = 0.5, y = 0.5},
		alignment = {x = 0, y = 0},
		offset = {x = 0, y = 0},
		text = frame_texture(character, 1),
		scale = {x = -100, y = -100},
		z_index = 100,
	})

	local sounds = sound_choices[character] or {}
	if #sounds > 0 then
		local sound = sounds[math.random(#sounds)]
		animation.sound = minetest.sound_play(prefix .. sound, {
			to_player = player_name, gain = sound_gain,
		})
	end

	local function next_frame()
		if active[player_name] ~= animation then return end
		local current_player = minetest.get_player_by_name(player_name)
		if not current_player then active[player_name] = nil; return end
		if animation.frame >= count then
			clear_animation(player_name)
			return
		end
		animation.frame = animation.frame + 1
		current_player:hud_change(animation.hud, "text", frame_texture(character, animation.frame))
		minetest.after(frame_time, next_frame)
	end
	minetest.after(frame_time, next_frame)
	return true
end

local function choose_character(session)
	if #session.bag == 0 then
		for i, character in ipairs(characters) do session.bag[i] = character end
		for i = #session.bag, 2, -1 do
			local j = math.random(i)
			session.bag[i], session.bag[j] = session.bag[j], session.bag[i]
		end
	end
	return table.remove(session.bag)
end

local function schedule_next(player_name, session)
	local min_seconds = math.floor(math.max(30, setting_number("random_jumpscare.min_interval", 300)))
	local max_seconds = math.floor(math.max(min_seconds, setting_number("random_jumpscare.max_interval", 600)))
	minetest.after(math.random(min_seconds, max_seconds), function()
		if sessions[player_name] ~= session then return end
		local player = minetest.get_player_by_name(player_name)
		if not player then return end
		if setting_bool("random_jumpscare.enabled", true) and not is_disabled(player) then
			show_jumpscare(player, choose_character(session))
		end
		schedule_next(player_name, session)
	end)
end

minetest.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	local session = {bag = {}}
	sessions[name] = session
	schedule_next(name, session)
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	sessions[name] = nil
	clear_animation(name, true)
end)







--this is a command used to test the mod (not intended for users), and I'm keeping it here just in case I decide to resume the project or fix any future bug
--[[ 
minetest.register_chatcommand("jumpscare", {
	params = "[personaggio]",
	description = "Plays a random jumpscare or one featuring a specific character",
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Questo comando si usa in gioco." end
		local character = (param or ""):lower():gsub("%s+", "")
		if character == "" then character = characters[math.random(#characters)] end
		if not frame_counts[character] then
			return false, "Character not founded. Use /jumpscare to get a random one"
		end
		show_jumpscare(player, character)
		return true, "Jumpscare: " .. character
	end,
})

minetest.register_chatcommand("jumpscare_toggle", {
	description = "Turn random jump cares on or off for yourself",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "This command is used in the game" end
		local meta = player:get_meta()
		local disabled = meta:get_int("random_jumpscare_disabled") == 1
		meta:set_int("random_jumpscare_disabled", disabled and 0 or 1)
		return true, disabled and "Random jumpscare on" or "Random jumpscare off"
	end,
})
]]
