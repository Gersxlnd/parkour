-- File migration, built with: python builder.py --migrate 261223_map_authors
-- The init file from file 17 to file 18, with the author of each map in
-- rotation (see modes/parkour/map_authors.lua) from the list below. File 17
-- isn't changed, so rooms on the module before this keep their maps: run it
-- right before the update, which reads file 18 (what changes in file 17 after
-- it, maps or ranks, is lost).
-- !load reads file 17 and shows what file 18 will hold, !save writes it.
{% require-package "tech/filemanager" %}
{% require-file "modes/parkour/filemanagers.lua" %}

local function saveFile(id, data)
  system.saveFile(filemanagers[tostring(id)]:dump(data), id)
end

function map_authors_2612()
  local name = "261223_map_authors"
  local from_id, to_id = 17, 18
  local lists = {"maps", "maps2", "maps3", "maps4", "maps5"}
  -- {author without #0000, their maps}
  local made = {
    {"Elmattjuan", 7631757, 7633661, 7633753, 7634376, 7634454, 7634715, 7634990, 7635335, 7636940, 7638026, 7639005, 7639520, 7641758, 7643522, 7644848, 7645085, 7646182, 7647260, 7648155, 7648542, 7651719, 7652530, 7652736, 7652941, 7653176, 7653393, 7654810, 7656250, 7656463, 7656993, 7657088, 7657106, 7657455, 7657625, 7659415, 7659573, 7659581, 7659600, 7659612, 7659787, 7661543, 7664952, 7669508, 7669793, 7671525, 7672093, 7675203, 7677975, 7678676, 7679634, 7680753, 7682428, 7682554, 7683247, 7683429, 7683962, 7684129, 7684247, 7686820, 7688089, 7688209, 7688273, 7689226, 7689498, 7690831, 7690882, 7691262, 7691732, 7692171, 7692281, 7692589, 7699228, 7700050, 7702503, 7705686, 7709862, 7717601, 7724450, 7731385, 7734970},
    {"Katmok", 7657685, 7658097, 7660237, 7666858, 7667831, 7668136, 7668588, 7668998, 7678709, 7680817, 7681400, 7682202, 7683760, 7687039, 7687300, 7689470, 7690914, 7692753, 7693740, 7693754, 7693792, 7697371, 7697372, 7700738, 7702446, 7707661, 7734306, 7735504, 7749506, 7751288, 7753648, 7795599, 7821715, 7864773},
    {"Oriacc", 7630792, 7635369, 7635668, 7636035, 7637382, 7637767, 7638012, 7641381, 7647559, 7647837, 7647840, 7648023, 7648748, 7651282, 7652281, 7652716, 7652979, 7654379, 7657473, 7659373, 7660213, 7660233, 7661141, 7661883, 7664028, 7664203, 7664365, 7666729, 7673231, 7673383, 7678353, 7678622, 7722630},
    {"Stovedove", 7678002, 7681166, 7681171, 7686886, 7692679, 7700719, 7707500, 7711727, 7711771, 7713969, 7715135, 7720264, 7723659, 7727850, 7733177, 7734204, 7736844, 7739560, 7837745, 7871961, 7942228, 7942934, 7943697, 7944603, 7944761, 7963436},
    {"Blood#3565", 7573427, 7573465, 7574000, 7574622, 7577606, 7579000, 7582006, 7597298, 7597820, 7598149, 7598208, 7598750, 7598784, 7606060, 7618265, 7623375, 7653641, 7655829},
    {"B0wl#7075", 7677072, 7677254, 7677727, 7678336, 7679804, 7680795, 7681284, 7682753, 7684277, 7690494, 7690816, 7690892, 7692596, 7693560, 7698960, 7699969, 7713014},
    {"Uhuge", 5615419, 5674149, 5889600, 5923777, 5965494, 6180642, 6295010, 6316456, 6608954, 6692082, 7106881, 7137341, 7294514, 7308569, 7633369, 7954249, 7955762},
    {"Vincentfarm", 6110576, 7828869, 7836144, 7836514, 7842431, 7857950, 7877900, 7889166, 7889281, 7889297, 7889619, 7891599, 7891601, 7891602, 7941079, 7953101},
    {"Benevolente#3520", 7623232, 7698560, 7699881, 7701766, 7703480, 7713073, 7719504, 7719604, 7732454, 7862381, 7862384, 7873197, 7922358},
    {"Currint", 6661142, 6661151, 6661155, 6661169, 6661172, 6661182, 6661185, 6661186, 6661188, 6661190, 6661191, 6661212},
    {"Jasseh", 6650429, 6781318, 6800745, 6809154, 7705014, 7705471, 7706303, 7908283, 7948659},
    {"Puyolyeri", 7645936, 7645958, 7666977, 7689092, 7694292, 7697370, 7718602, 7720358, 7783873},
    {"Flash01#1465", 7659528, 7662933, 7663149, 7666518, 7672353, 7673916, 7701083, 7707267},
    {"Reses#2305", 7719521, 7761151, 7824529, 7828750, 7947145, 7947150, 7947432, 7965164},
    {"Mosby#0095", 7646959, 7647505, 7648947, 7652516, 7715385, 7723570, 7746824},
    {"Quaree_x#7132", 6108521, 6108646, 6151153, 6163393, 6174675, 6194607, 6210970},
    {"Xorcist", 873188, 898704, 917344, 919090, 941431, 968049, 6807607},
    {"Anotherbob2", 7197746, 7231473, 7312472, 7322660, 7651329, 7751927},
    {"Geneeskunde", 7648256, 7665143, 7673545, 7685100, 7958196, 7967255},
    {"Kilomuis", 7589934, 7607788, 7623883, 7640633, 7661805, 7742839},
    {"Lawlzfail", 7669842, 7677024, 7678377, 7684006, 7716199, 7748538},
    {"Zaurye", 7680160, 7689580, 7692090, 7792890, 7796140, 7804070},
    {"Antoni0#8587", 7920730, 7923030, 7933038, 7952090, 7958065},
    {"Erayaltun1#7987", 7666146, 7666902, 7667333, 7678044, 7695521},
    {"Jaw#9368", 7947582, 7951926, 7961851, 7971144, 7971753},
    {"Nettoork", 7171137, 7197833, 7506432, 7566459, 7568359},
    {"Pisse", 7556104, 7800612, 7894691, 7951008, 7956665},
    {"Ulovemea", 7664860, 7676096, 7676339, 7686806, 7693452},
    {"Widabapo#0511", 7398189, 7432833, 7496109, 7683277, 7741031},
    {"Zasadesu", 7632451, 7698612, 7727211, 7950296, 7954302},
    {"Bitstev", 7692330, 7755029, 7768553, 7769456},
    {"K1ng#8785", 7666289, 7667983, 7669038, 7671066},
    {"Lezkip", 4612890, 4746775, 5027504, 7290120},
    {"Lorencchi#3782", 7635730, 7636088, 7647393, 7661627},
    {"Ratitih#5405", 7623076, 7626311, 7637709, 7648073},
    {"Zeus#6550", 7913612, 7941098, 7959075, 7963044},
    {"A_4k#3858", 7724468, 7732368, 7732462},
    {"Aritxo", 7971878, 7976178, 7978502},
    {"Chocojell", 7795409, 7946584, 7951862},
    {"Joao#7285", 7569215, 7571727, 7571737},
    {"Rioxmaps#3702", 7962433, 7964207, 7967541},
    {"Urook#1131", 7687662, 7687674, 7698515},
    {"Diskrevoada#4232", 7658974, 7664290},
    {"Eagles#0177", 7636962, 7638067},
    {"Gronki", 7673095, 7700991},
    {"Guisanper", 7700293, 7783065},
    {"Joserrr#9552", 7702730, 7729196},
    {"Josujoaoarze", 7623689, 7631751},
    {"Ledgiic", 7958774, 7959334},
    {"Portwave#0020", 7409313, 7778257},
    {"Star#8558", 7589819, 7636491},
    {"Toxicstroke#7751", 7666879, 7667326},
    {"Yinjackson", 7963766, 7964092},
    {"Acoolname#4878", 7871955},
    {"Alarobzein", 7715830},
    {"Cyclone#3550", 7578163},
    {"Damlaa#6069", 7952280},
    {"Ghibil#8171", 7962151},
    {"Gu101010#4616", 7686626},
    {"Hej3y", 7661677},
    {"Hgfgghjkfare", 5331185},
    {"Homeen#3343", 7672411},
    {"Jinta#1642", 7964090},
    {"Jitotranss", 7594671},
    {"Johnny#1049", 7689043},
    {"Laarianna", 7659247},
    {"Larisdm", 7570693},
    {"Marijose12", 7679559},
    {"Markoneytor#6890", 7158034},
    {"Niddleofc", 7565716},
    {"Nnaaaz", 7839339},
    {"Noblekid#3088", 7568533},
    {"Omgjrn", 7760285},
    {"Razealvaro", 7681355},
    {"Rdzoze", 7746618},
    {"Renax#3834", 7613775},
    {"Sentry#6802", 7590861},
    {"Sladkoru#5992", 7963723},
    {"Tocutoeltuco", 7740628},
    {"Vintage#0246", 6534290},
    {"Xelderr", 7693537},
  }

  -- file 17: file 18's layout before authors
  local map = {
    { name = "ranks", type = "dictionary", objects = { type = "number" } },
  }
  for index = 1, #lists do
    map[index + 1] = { name = lists[index], type = "array", objects = { type = "number" } }
  end
  map[#map + 1] = { name = "map_polls", type = "array", objects = { type = "number" } }
  local manager = FileManager.new({ type = "dictionary", map = map }):disableValidityChecks():prepare()

  -- file 18's data, after !load
  local converted

  local function convert(data, size)
    local in_file, total = {}, 0
    for i = 1, #lists do
      local list = data[ lists[i] ]
      for position = 1, #list do
        in_file[ list[position] ] = true
      end
      total = total + #list
    end

    -- only the maps in the file, and the authors with any
    local authors, count = {}, 0
    for index = 1, #made do
      local author = {made[index][1]}
      for i = 2, #made[index] do
        local code = made[index][i]
        if in_file[code] then
          author[#author + 1] = code
          in_file[code] = nil
        end
      end
      if #author > 1 then
        count = count + 1
        authors[count] = "\1" .. table.concat(author, "\2")
      end
    end
    data.authors = table.concat(authors) .. "\1"

    local unknown = {}
    for code in next, in_file do
      unknown[#unknown + 1] = "@" .. code
    end
    table.sort(unknown)

    converted = data
    tfm.exec.chatMessage(string.format("Maps: %d, authors: %d, maps without author: %d. File %d %d B -> file %d %d B.",
      total, count, #unknown, from_id, size, to_id, #filemanagers[tostring(to_id)]:dump(data)))
    for i = 1, #unknown, 50 do
      tfm.exec.chatMessage("Without author: " .. table.concat(unknown, " ", i, math.min(#unknown, i + 49)))
    end
    tfm.exec.chatMessage("Type !save to write file " .. to_id .. ".")
  end

  function eventLoop()end

  function eventFileLoaded(fileNumber, fileData)
    if tonumber(fileNumber) == from_id then
      convert(manager:load(fileData), #fileData)
    end
  end

  function eventChatCommand(playerName, command)
    if command == "load" then
      system.loadFile(from_id)
    elseif command == "save" then
      if not converted then
        tfm.exec.chatMessage("Nothing loaded, type !load first.")
        return
      end
      saveFile(to_id, converted)
      tfm.exec.chatMessage("Saved file " .. to_id .. ".")
    end
  end

  tfm.exec.chatMessage("Migration " .. name .. ": type !load to read file " .. from_id .. ".")
end

map_authors_2612()
