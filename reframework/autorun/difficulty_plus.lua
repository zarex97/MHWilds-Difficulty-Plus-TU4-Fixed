-- Difficulty Plus: Rex Zakel's Monster Difficulty Plus (Nexus 566), updated to the current Wilds, every change switchable.
-- The values come from difficulty_plus/data.lua: Rex's own values next to the game's current ones.
local DATA = require("difficulty_plus.data")

local CONFIG = "difficulty_plus.json"

-- Menu order; the first entry is the only one that raises the damage monsters deal.
local CATEGORIES = {
    {key = "enrage_attack", label = "Damage: enraged monsters hit harder"},
    {key = "enrage_speed", label = "Enraged monsters move faster"},
    {key = "enrage_length", label = "Enrage lasts longer"},
    {key = "enrage_trigger", label = "Monsters enrage sooner"},
    {key = "enrage_defense", label = "Damage enraged monsters take (Rex's per-monster tweaks)"},
    {key = "exhaustion", label = "Shorter exhaustion, exhausted monsters do not slow down"},
    {key = "guardian_energy", label = "Guardian energy (Guardian Rathalos, Fulgur Anjanath, Ebony Odogaron)"},
    {key = "tempered_speed", label = "Tempered monsters move faster"},
    {key = "health", label = "Monster health and part health x1.25"},
    {key = "wounds", label = "Wounds need 55% more damage"},
}

local state = {
    cfg = {},
    roots = {},
    originals = {},
    in_effect = {},
    counts = {},
    applied = 0,
    differs = 0,
    errors = {},
    edited = {},
    spawned = 0,
    spawned_edited = 0,
}

local function load_config()
    local saved = json.load_file(CONFIG) or {}
    for _, category in ipairs(CATEGORIES) do
        state.cfg[category.key] = saved[category.key] ~= false
    end
end

local function save_config()
    json.dump_file(CONFIG, state.cfg)
end

local function count_values()
    for _, file in ipairs(DATA) do
        for _, value in ipairs(file.values) do
            state.counts[value[1]] = (state.counts[value[1]] or 0) + 1
        end
    end
end

-- Returns the game's shared copy of the file and whether it is a different copy than last time (first use or reload).
local function root_of(file)
    local current = sdk.create_userdata_global(file.type, file.path)
    if not current then
        error("game file not found: " .. file.path)
    end
    local held = state.roots[file.path]
    if held and held:get_address() == current:get_address() then
        return held, false
    end
    if held then held:release() end
    state.roots[file.path] = current:add_ref()
    return state.roots[file.path], true
end

local function element(list, index)
    if list:get_type_definition():is_a("System.Array") then
        return list:get_element(index)
    end
    return list:call("get_Item", index)
end

local function size(list)
    if list:get_type_definition():is_a("System.Array") then
        return list:get_size()
    end
    return list:call("get_Count")
end

local function guid_index(list)
    local index = {}
    for position = 0, size(list) - 1 do
        local item = element(list, position)
        index[item:get_field("_InstanceGuid"):call("ToString()")] = item
    end
    return index
end

local function by_guid(list, guid, indexes)
    local address = list:get_address()
    indexes[address] = indexes[address] or guid_index(list)
    local item = indexes[address][guid]
    if not item then
        error("entry " .. guid .. " not found")
    end
    return item
end

local function walk(root, steps, indexes)
    local object = root
    for _, step in ipairs(steps) do
        if type(step) == "string" then
            object = object:get_field(step)
        elseif type(step) == "number" then
            object = element(object, step)
        else
            object = by_guid(object, step.guid, indexes)
        end
        if not object then
            error("missing step in data path")
        end
    end
    return object
end

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function apply_value(file, index, value, target)
    local category, field, game_value, rex_value = value[1], value[3], value[4], value[5]
    local key = file.path .. "#" .. index
    if state.originals[key] == nil then
        state.originals[key] = target:get_field(field)
        if not close(state.originals[key], game_value) then
            state.differs = state.differs + 1
        end
    end
    local wanted = state.cfg[category] and rex_value or state.originals[key]
    target:set_field(field, wanted)
    local in_effect = state.cfg[category] and close(target:get_field(field), wanted) or false
    if in_effect ~= (state.in_effect[key] or false) then
        state.applied = state.applied + (in_effect and 1 or -1)
        state.in_effect[key] = in_effect
    end
end

local function apply_file(file, force)
    local root, fresh = root_of(file)
    state.edited[root:get_address()] = true
    if not (force or fresh) then
        return
    end
    local indexes = {}
    for index, value in ipairs(file.values) do
        apply_value(file, index, value, walk(root, value[2], indexes))
    end
end

-- force: write every value (start and menu changes); otherwise only files the game loaded again.
local function apply_all(force)
    state.edited = {}
    for _, file in ipairs(DATA) do
        local ok, message = pcall(apply_file, file, force)
        local text = not ok and file.path:match("[^/]+$") .. ": " .. tostring(message):gsub("^.-:%d+: ", "") or nil
        if text and text ~= state.errors[file.path] then
            log.error("[Difficulty Plus] " .. text)
        end
        -- A file can fail before the game has loaded it and succeed at a later spawn.
        state.errors[file.path] = text
    end
end

-- Checks that a spawned monster reads the edited copy, and catches the game loading a fresh one.
local function on_set_package(args)
    state.holder = sdk.to_managed_object(args[2])
end

local function after_set_package(retval)
    local holder = state.holder
    if holder then
        apply_all(false)
        local angry = holder:call("get_AngryParam()")
        state.spawned = state.spawned + 1
        if angry and state.edited[angry:get_address()] then
            state.spawned_edited = state.spawned_edited + 1
        end
    end
    return retval
end

local function enabled_total()
    local total = 0
    for _, category in ipairs(CATEGORIES) do
        if state.cfg[category.key] then
            total = total + (state.counts[category.key] or 0)
        end
    end
    return total
end

local function draw_status()
    imgui.text(string.format("Values in effect: %d of %d switched on. Game values that differ from the build: %d.",
        state.applied, enabled_total(), state.differs))
    imgui.text(string.format("Monsters spawned: %d, reading the edited enrage data: %d (small monsters and monsters Rex did not cover read their own).",
        state.spawned, state.spawned_edited))
    for _, message in pairs(state.errors) do
        imgui.text_colored("Error: " .. message, 0xFF5050FF)
    end
end

local function draw_menu()
    if not imgui.tree_node("Difficulty Plus") then
        return
    end
    local changed = false
    for _, category in ipairs(CATEGORIES) do
        local label = string.format("%s (%d values)", category.label, state.counts[category.key] or 0)
        local clicked, value = imgui.checkbox(label, state.cfg[category.key])
        if clicked then
            state.cfg[category.key] = value
            changed = true
        end
    end
    if changed then
        save_config()
        apply_all(true)
    end
    draw_status()
    imgui.tree_pop()
end

load_config()
count_values()
apply_all(true)
sdk.hook(sdk.find_type_definition("app.EnemyParamHolder"):get_method("setPackage"), on_set_package, after_set_package)
re.on_draw_ui(draw_menu)
