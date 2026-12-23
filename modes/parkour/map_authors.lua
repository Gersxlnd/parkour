-- Who made each map in rotation: the init file's authors, a string of
--   \1 name \2 code \2 code ... \1 name \2 code ... \1
-- with names without #0000. Every room loads the file all the time, so it's
-- left as it is and only searched when someone opens a profile. A map that
-- isn't there has an unknown author.
local MapAuthors = {}

-- the name as the game writes it, nil if it isn't one: "ghost" -> "Ghost#0000"
function MapAuthors.normalize(name)
	local plus, first, rest, tag = string.match(name, "^(%+?)(%a)([%w_]+)(.*)$")
	if not first then return end
	if tag == "" then
		tag = "#0000"
	elseif not string.find(tag, "^#%d%d%d%d$") then
		return
	end
	return plus .. string.upper(first) .. string.lower(rest) .. tag
end

do
	local LISTS = {"maps", "maps2", "maps3", "maps4", "maps5"}

	-- authors without a map, and without its author if it was the only one
	local function drop(authors, code)
		code = "\2" .. code
		local from = string.find(authors, code .. "\2", 1, true) or string.find(authors, code .. "\1", 1, true)
		if not from then return authors end

		local before, after = string.sub(authors, 1, from - 1), string.sub(authors, from + #code)
		if string.sub(after, 1, 1) == "\1" then
			before = string.gsub(before, "\1[^\1\2]*$", "")
		end
		return before .. after
	end

	function MapAuthors.add(data, code, author)
		author = "\1" .. string.gsub(author, "#0000$", "") .. "\2"

		local authors = drop(data.authors, code)
		if authors == "" then
			authors = "\1"
		end
		local _, to = string.find(authors, author, 1, true)
		if to then
			data.authors = string.sub(authors, 1, to) .. code .. "\2" .. string.sub(authors, to + 1)
		else
			data.authors = authors .. string.sub(author, 2) .. code .. "\1"
		end
	end

	-- after removing a map from a list: it may still be in another
	function MapAuthors.remove(data, code)
		for index = 1, #LISTS do
			if table.find(data[ LISTS[index] ], code) then return end
		end
		data.authors = drop(data.authors, code)
	end
end

do
	local LISTS = {"maps", "maps2", "maps3"} -- the difficulties in rotation
	local file = {} -- the init file's data, as last loaded
	local cache = {} -- [player] = what of() returns, until the next load

	function MapAuthors.load(data)
		file, cache = data, {}
	end

	local function search(player)
		local authors = file.authors
		if not authors then return false end

		local _, from = string.find(authors, "\1" .. string.gsub(player, "#0000$", "") .. "\2", 1, true)
		if not from then return false end

		local made = {}
		for code in string.gmatch(string.sub(authors, from, string.find(authors, "\1", from, true)), "%d+") do
			made[tonumber(code)] = true
		end

		local found, total = {}, 0
		local list, codes
		for difficulty = 1, #LISTS do
			list, codes = file[ LISTS[difficulty] ], {}
			for index = 1, #list do
				if made[ list[index] ] then
					codes[#codes + 1] = list[index]
				end
			end
			table.sort(codes)
			found[difficulty] = codes
			total = total + #codes
		end
		found.total = total
		return total > 0 and found
	end

	-- a player's maps in rotation: {total, [difficulty] = {codes, sorted}}, nil if none
	function MapAuthors.of(player)
		if cache[player] == nil then
			cache[player] = search(player)
		end
		return cache[player] or nil
	end
end
