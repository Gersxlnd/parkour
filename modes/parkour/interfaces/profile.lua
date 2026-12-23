-- the map count's line: colour and help link
TR.style{
	private_maps = {"<bl>", " <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n"},
}

do
	local X, Y = 150, 25 -- under the 25px top bar
	local X_WITH_MAPS = 20 -- the window makes room for the maps panel at its right
	local background = "img@1a2714d0168" -- 500x375, the badge panel and the X drawn in
	local highlighter = "img@1a25136b247" -- 40x40, under the badge used with F2
	-- badge panel: 3 columns of 40px cells, from 29, 69 (inside 14-164, 55-361)
	local cell_x, cell_y, columns = 29, 69, 3

	local nameCache = {}
	local function formatName(name)
		if nameCache[name] then
			return nameCache[name]
		end

		nameCache[name] = string.gsub(
			string.gsub(name, "(#%d%d%d%d)", "<font size='15'><g>%1</g></font>"),
			"([Hh]t)tp", "%1<->tp"
		)
		return nameCache[name]
	end

	local staff = {
		{"admin", "172e0cf7ce5.png"},
		{"bot", "172e0cf7ce5.png"},
		{"mod", "173eeb6cd94.png"},
		{"mapper", "17323cc35d1.png"},
		{"translator", "173f3263916.png"}
	}
	local ids = {
		name = allocateId("textarea"), badges = allocateId("textarea"), stats = allocateId("textarea"),
		info = allocateId("textarea"), close = allocateId("textarea"),
		maps = allocateId("textarea"), maps_header = allocateId("textarea"), maps_text = allocateId("textarea"), maps_pages = allocateId("textarea"),
		maps_close = allocateId("textarea"), maps_x = allocateId("textarea"), maps_x_link = allocateId("textarea"),
		maps_tabs = {allocateId("textarea"), allocateId("textarea"), allocateId("textarea")},
	}
	local shown = newSessionTable() -- [player] = {profile, data, badge group described}
	local maps_panel = newSessionTable() -- [player] = {difficulty, page} while the maps panel is open
	local drawn_x = newSessionTable() -- [player] = where their window is
	local unsaved = newSessionTable() -- [player] = true: their F2 badge changed, saved on close

	local function hasBadge(file, group)
		local pbg = file and file.badges
		return badges[group] and pbg and pbg[group] and pbg[group] > 0
	end

	-- the badge group a player shows with F2, nil for a random one
	function emoteBadge(player)
		local file = players_file[player]
		local group = file and file.be
		if group and not hasBadge(file, group) then
			file.be = nil -- the badge is gone: saved with the next save
			return
		end
		return group
	end

	-- the badge group described: the given one, else the last one they have
	local function shownGroup(file, group)
		if group and hasBadge(file, group) then
			return group
		end
		for index = #badges, 1, -1 do
			if hasBadge(file, index) then
				return index
			end
		end
	end

	-- the stats and your own map count's switch
	local function switch(to)
		return function(text)
			return "<a href='event:prof_maps:" .. to .. "'><j>[" .. text .. "]</j></a>"
		end
	end
	TR.style{
		profile = function(text)
			return "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>" .. text
		end,
		make_public = switch("public"),
		make_private = switch("private"),
	}
	-- each badge's description in the info box, [group][index]
	local texts = {}
	for group, list in next, badges do
		texts[group] = {}
		for index = 1, #list do
			texts[group][index] = badgeText(group, index, function(text)
				return "<v>" .. text
			end)
		end
	end

	local function infoText(player, profile, data, group)
		local file = data or players_file[profile]
		group = shownGroup(file, group)
		if not group then
			return ""
		end
		return TR.get(texts[group][file.badges[group]], player)
	end

	-- the badges' links, one textarea over the panel: a line per row (a size
	-- 33 Verdana line is ~40px), tabstops for the columns (40px apart, from
	-- the text's start 2px into the textarea); 3 spaces at 33 are ~35px
	local function badgeLinks(file)
		local lines, line, count = {}, {}, 0
		for index = 1, #badges do
			if hasBadge(file, index) then
				count = count + 1
				line[#line + 1] = "<a href='event:big_badge:" .. index .. "'>   </a>"
				if count % columns == 0 then
					lines[#lines + 1] = table.concat(line, "\t")
					line = {}
				end
			end
		end
		if #line > 0 then
			lines[#lines + 1] = table.concat(line, "\t")
		end
		return "<textformat tabstops='[40,80]'><font size='33'>" .. table.concat(lines, "\n") .. "</font></textformat>"
	end

	local function statsText(player, profile, file)
		local displayStats = (not file.private_maps or player == profile or (perms[player] and perms[player].see_private_maps))

		-- the number and the arrow open and close the maps panel
		local authored = MapAuthors.of(profile)
		if authored then
			authored = TR.get("authored_maps", player, "<a href='event:authored:panel'><v>" .. authored.total
				.. "</v> <j>" .. (maps_panel[player] and "«" or "»") .. "</j></a>")
		end

		local text = TR.get(
			"profile", player,
			file.private_maps and TR.get("private_maps", player) or "",

			displayStats and string.format(
				"<%s>★ %s</%s> <G>-</G> <%s>★★ %s</%s> <G>-</G> <%s>★★★ %s</%s>\n\n",
				difficulty_color[1], file.dc[1], difficulty_color[1],
				difficulty_color[2], file.dc[2], difficulty_color[2],
				difficulty_color[3], file.dc[3], difficulty_color[3]
			) or "",

			displayStats and TR.get("map_count", player, file.c, file.week[1], file:hourCount(os.time())) or "",

			profile == player and TR.get(file.private_maps and "make_public" or "make_private", player) or "",

			leaderboard[profile] and ("#" .. leaderboard[profile]) or "N/A",

			weekleaderboard[profile] and ("#" .. weekleaderboard[profile]) or "N/A",

			(displayStats and TR.get("title_count", player, file.tc, file.cc) or "")
				.. (authored and (displayStats and "\n\n" or "") .. authored or ""),

			displayStats and TR.get(
				"quest_stats",
				player,
				file:questCompletions(5), file:questCompletions(1),
				file:questStreak(5), file:questStreak(1)
			) or ""
		)
		if authored then
			-- lower blank lines, so the added line fits over the badge's text
			text = string.gsub(text, "\n\n", "\n<font size='8'>\n</font>")
		end
		return text
	end

	-- the maps panel: a page per difficulty, right of the window (500-760, 0-375).
	-- No image has it, so its boxes are textareas (they show 5px bigger on each side)
	local MAPS_PER_PAGE = 28 -- 2 columns
	local BOX, BOX_BORDER = 0x0F1D18, 0x33644F -- the window's colours
	local TAB_ON, TAB_ON_BORDER = 0x24473B, 0x6FC4A4

	-- the page's header and codes
	local function mapsPageText(player, authored, difficulty, page)
		local codes, color = authored[difficulty], difficulty_color[difficulty]
		local parts, code = {}
		for index = (page - 1) * MAPS_PER_PAGE + 1, math.min(#codes, page * MAPS_PER_PAGE) do
			code = codes[index]
			parts[#parts + 1] = "<a href='event:authored:@" .. code .. "'>@" .. code .. "</a>" .. (index % 2 == 0 and "\n" or "\t")
		end
		return "<font size='13'>" .. TR.get("rotation_maps", player, authored.total) .. "</font>\n<font size='12'><" .. color .. ">"
			.. string.rep("★", difficulty) .. "</" .. color .. ">  " .. #codes .. "</font>", "<g>" .. string.rep("─", 21)
			.. "</g>\n<textformat tabstops='[120]'><font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'><"
			.. color .. ">" .. table.concat(parts) .. "</" .. color .. "></font></textformat>"
	end

	local function drawMaps(layer, player, authored, X)
		local panel = maps_panel[player]
		if not panel then return end -- opening and closing it moves the window, which clears the layer

		-- the chosen difficulty, else the first one with maps
		local difficulty = panel[1]
		if not difficulty or #authored[difficulty] == 0 then
			difficulty = #authored[1] > 0 and 1 or #authored[2] > 0 and 2 or 3
		end
		local pages = math.ceil(#authored[difficulty] / MAPS_PER_PAGE)
		local page = math.max(1, math.min(pages, panel[2]))
		panel[1], panel[2] = difficulty, page

		layers.setText(layer, player, ids.maps, "", X + 505, Y + 5, 250, 365, BOX, BOX_BORDER, 0.88)
		-- two textareas around the X's link: they are sent again on every page, so
		-- they'd cover it
		local header, codes = mapsPageText(player, authored, difficulty, page)
		layers.setText(layer, player, ids.maps_header, header, X + 512, Y + 12, 202, 42)
		layers.setText(layer, player, ids.maps_text, codes, X + 512, Y + 45, 236, 263)

		-- only for more than a page in the same difficulty
		layers.setText(layer, player, ids.maps_pages, pages > 1 and ("<p align='center'>"
			.. (page > 1 and "<a href='event:authored:page" .. (page - 1) .. "'><v>«</v></a>" or "<g>«</g>")
			.. "  " .. page .. " / " .. pages .. "  "
			.. (page < pages and "<a href='event:authored:page" .. (page + 1) .. "'><v>»</v></a>" or "<g>»</g>")) or nil,
			X + 512, Y + 310, 236, 18)

		local stars, color, on
		for index = 1, 3 do
			on = index == difficulty
			color = #authored[index] > 0 and difficulty_color[index] or "g"
			stars = "<" .. color .. ">" .. string.rep("★", index) .. "</" .. color .. ">"
			if not on and #authored[index] > 0 then
				stars = "<a href='event:authored:" .. index .. "'>" .. stars .. "</a>"
			end
			layers.setText(layer, player, ids.maps_tabs[index], "<p align='center'><font size='13'>" .. stars,
				X + 519 + 80 * (index - 1), Y + 335, 62, 16, on and TAB_ON or BOX, on and TAB_ON_BORDER or BOX_BORDER, on and 1 or 0.88)
		end

		-- its X, like the window's: the box is 723-747, 12-36
		layers.setText(layer, player, ids.maps_close, "", X + 728, Y + 17, 14, 14, 0x14271F, BOX_BORDER, 1)
		layers.setText(layer, player, ids.maps_x, "<p align='center'><font size='12' face='Verdana' color='#D2B1AA'><b>×", X + 720, Y + 14, 30, 22)
		layers.setText(layer, player, ids.maps_x_link, "<a href='event:authored:panel'><font size='50'>   </font></a>", X + 714, Y + 8, 37, 37)
	end

	-- data: the profile's data when it isn't in the room.
	-- group: the badge described, nil for their F2 one on their own profile,
	-- else the last one they have
	Profile = Window.new(function(self, player, profile, data, group)
		if not group and profile == player then
			group = emoteBadge(player)
		end
		local authored = MapAuthors.of(profile)
		if not authored or shown[player] and shown[player][1] ~= profile then
			maps_panel[player] = nil
		end
		shown[player] = {profile, data, group}
		local file = data or players_file[profile]
		local layer = self.layer
		local X = maps_panel[player] and X_WITH_MAPS or X
		if drawn_x[player] and drawn_x[player] ~= X then
			layers.clear(layer, player) -- a text that didn't change isn't sent again
		end
		drawn_x[player] = X
		layers.setImage(layer, player, "bg", background, ":1", X, Y, 1)

		-- staff icons from the top right, leftwards
		local x = X + 427
		for index = 1, #staff do
			if not file.hidden and ranks[ staff[index][1] ][profile] then
				layers.setImage(layer, player, "staff" .. index, staff[index][2], ":3", x, Y + 14, 1)
				x = x - 25
			else
				layers.setImage(layer, player, "staff" .. index)
			end
		end

		-- the badges in the panel's cells, in order; the highlighter under the
		-- F2 badge, own profile only
		local emote = profile == player and emoteBadge(player)
		local highlighted = false
		local count, cx, cy = 0
		for index = 1, #badges do
			if hasBadge(file, index) then
				count = count + 1
				cx = X + cell_x + 40 * ((count - 1) % columns)
				cy = Y + cell_y + 40 * math.floor((count - 1) / columns)
				layers.setImage(layer, player, "badge" .. index, badges[index][file.badges[index]][1], ":3", cx + 5, cy + 5, 1)
				if index == emote then
					highlighted = true
					layers.setImage(layer, player, "highlight", highlighter, ":2", cx, cy, 1)
				end
			else
				layers.setImage(layer, player, "badge" .. index)
			end
		end
		if not highlighted then
			layers.setImage(layer, player, "highlight")
		end

		-- the described badge's 100x100 image at the bottom right (388-488, 261-361)
		local described = shownGroup(file, group)
		if described then
			layers.setImage(layer, player, "big", badges[described][file.badges[described]][2], ":3", X + 388, Y + 261, 1)
		else
			layers.setImage(layer, player, "big")
		end

		layers.setText(layer, player, ids.name, "<font size='20' face='Verdana'><v><b>" .. formatName(profile), X + 13, Y + 8, 310, 34)
		-- badge links over the panel's cells
		layers.setText(layer, player, ids.badges, badgeLinks(file), X + cell_x + 3, Y + cell_y - 2, 40 * columns, 290)
		layers.setText(layer, player, ids.stats, statsText(player, profile, file), X + 175, Y + 52, 315, 205)
		-- the described badge's help text, left of its big image
		layers.setText(layer, player, ids.info, infoText(player, profile, data, group), X + 175, Y + 261, 205, 100)
		-- the X box is 459-486, 13-40
		layers.setText(layer, player, ids.close, "<a href='event:hideprofile'><font size='50'>   </font></a>", X + 454, Y + 8, 37, 37)
		drawMaps(layer, player, authored, X)
	end, function(self, player)
		shown[player], maps_panel[player], drawn_x[player] = nil, nil, nil
		if unsaved[player] then
			unsaved[player] = nil
			savePlayerData(player)
		end
	end)

	-- only a profile whose data loaded
	local function valid(profile, data)
		local file = data or players_file[profile]
		return file and file.v == data_version
	end

	function Profile:show(player, profile, data)
		if valid(profile, data) then
			Window.show(self, player, profile, data)
		end
	end

	function Profile:update(player, profile, data)
		if valid(profile, data) then
			Window.update(self, player, profile, data)
		end
	end

	onEvent("ParsedTextAreaCallback", function(id, player, action, args)
		if action == "big_badge" then
			if not Profile.open[player] then return end
			if not checkCooldown(player, "big_badge", 500) then return end
			local group = tonumber(args)
			local profile, data = shown[player][1], shown[player][2]
			if not group or not hasBadge(data or players_file[profile], group) then
				return
			end

			-- own profile: the clicked badge is shown with F2, the chosen one
			-- clicked again goes back to random
			if profile == player and players_file[player] then
				local file = players_file[player]
				if emoteBadge(player) == group then
					file.be = nil
				else
					file.be = group
				end
				unsaved[player] = true
			end
			-- the layer sends only what changed: the info, big badge and highlighter
			Profile:draw(player, profile, data, group)
		elseif action == "authored" then
			if not Profile.open[player] then return end
			if not checkCooldown(player, "authored", 300) then return end
			local profile, data, group = shown[player][1], shown[player][2], shown[player][3]
			local authored = MapAuthors.of(profile)
			local panel = maps_panel[player]
			if args == "panel" then
				maps_panel[player] = not panel and {nil, 1} or nil
			elseif not panel or not authored then
				return
			elseif string.sub(args, 1, 1) == "@" then
				-- in the chat, to copy it
				local code = tonumber(string.sub(args, 2))
				if code and table.find(authored[ panel[1] ], code) then
					local color = difficulty_color[ panel[1] ]
					tfm.exec.chatMessage("<v>[#] <n>@" .. code .. " <" .. color .. ">" .. string.rep("★", panel[1]), player)
				end
				return
			elseif string.sub(args, 1, 4) == "page" then
				panel[2] = tonumber(string.sub(args, 5)) or 1
			elseif authored[tonumber(args)] then
				panel[1], panel[2] = tonumber(args), 1
			end
			Profile:draw(player, profile, data, group)
		elseif action == "prof_maps" then
			if not checkCooldown(player, "mapsToggle", 500) then return end
			if not players_file[player] then return end

			if args == "public" then
				players_file[player].private_maps = nil
			else
				players_file[player].private_maps = true
			end

			savePlayerData(player)

			-- only the stats change: the layer sends only them
			local args = Profile.open[player] and shown[player]
			if args and args[1] == player then
				Profile:draw(player, args[1], args[2], args[3])
			end
		end
	end)
end
