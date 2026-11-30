-- stamina_probe.lua v1 — discovery probe for the hunger / stamina-cap feature.
-- Throwaway tool: not part of the release, not shipped, not loaded by the mod.
--
-- Confirms on this build:
--   * app.cHunterStamina fields and getters
--   * which request flag restores _TempMaxStamina to _MaxStamina
--   * whether the request flags are consumed on the next update
--   * whether a direct _TempMaxStamina write sticks
--
-- Output: reframework/data/stamina_probe.json
--
-- Usage: drop this file in reframework/autorun/, load a save, open the
-- REFramework menu -> Script Generated UI -> Stamina Probe. Eat a ration (or
-- use "Simulate hunger") and watch the JSON + the in-game gauge.

local VERSION = 2
local OUT_FILE = "stamina_probe.json"
local STAMINA_TYPE = "app.cHunterStamina"
local SAMPLE_EVERY = 30   -- frames (0.5 s at 60 fps)
local DUMP_EVERY = 60     -- frames (1 s)
local MAX_SAMPLES = 240
local MAX_ACTIONS = 80
local unpack = unpack or table.unpack

local function log(fmt, ...)
    local args = { ... }
    pcall(function() print("[StaminaProbe] " .. string.format(fmt, unpack(args))) end)
end

local function safe(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

local function is_primitive(v)
    local t = type(v)
    return t == "number" or t == "boolean" or t == "string"
end

local function safe_str(v)
    if v == nil then return nil end
    if is_primitive(v) then return v end
    return tostring(v)
end

local function type_name(obj)
    if obj == nil then return nil end
    local td = safe(function() return obj:get_type_definition() end)
    return td and safe(function() return td:get_full_name() end) or nil
end

local function find_field_descriptor(obj, name)
    if obj == nil then return nil end
    local td = safe(function() return obj:get_type_definition() end)
    local depth = 0
    while td and depth < 10 do
        for _, f in ipairs(safe(function() return td:get_fields() end) or {}) do
            if safe(function() return f:get_name() end) == name then return f end
        end
        td = safe(function() return td:get_parent_type() end)
        depth = depth + 1
    end
    return nil
end

local function field_value(obj, name)
    local f = find_field_descriptor(obj, name)
    if not f then return nil end
    local is_static = safe(function() return f:is_static() end)
    return safe(function() return f:get_data(is_static and nil or obj) end)
end

local function write_field(obj, typeName, name, value)
    if obj == nil then return false, "no_object" end
    local ok = safe(function() obj:set_field(name, value) return true end)
    if ok then return true, "set_field" end
    local td = safe(sdk.find_type_definition, typeName)
    if not td then return false, "no_type" end
    local ok2 = safe(function()
        sdk.set_native_field(obj, td, name, value)
        return true
    end)
    return ok2 == true, ok2 and "set_native_field" or "write_failed"
end

local function call_method(obj, name)
    if obj == nil then return nil end
    local v = safe(function() return obj:call(name) end)
    if v ~= nil then return v end
    local td = safe(function() return obj:get_type_definition() end)
    local m = td and safe(function() return td:get_method(name) end)
    if not m then return nil end
    return safe(function() return m:call(obj) end)
end

local function declared_call(obj, typeName, methodName)
    if obj == nil then return nil end
    local td = safe(sdk.find_type_definition, typeName)
    local m = td and safe(function() return td:get_method(methodName) end)
    if not m then return nil end
    return safe(function() return m:call(obj) end)
end

local function call_sig(obj, signature, ...)
    local td = safe(function() return obj:get_type_definition() end)
    local m = td and safe(function() return td:get_method(signature) end)
    if m == nil and td ~= nil then
        local base = signature:match("^([^(]+)")
        if base then m = safe(function() return td:get_method(base) end) end
    end
    if not m then return false, "no_method:" .. tostring(signature) end
    local args = { ... }
    local ok, err = pcall(function() m:call(obj, unpack(args)) end)
    return ok, ok and "ok" or tostring(err)
end

-- DahliaFloatBox: read()/decode(), then m_value/_Value, then raw float.
local function box_read(box)
    if box == nil then return nil end
    if is_primitive(box) then return box end
    local v = safe(function() return box:read() end)
    if type(v) ~= "number" then v = safe(function() return box:decode() end) end
    if type(v) ~= "number" then v = field_value(box, "m_value") end
    if type(v) ~= "number" then v = field_value(box, "_Value") end
    if type(v) ~= "number" then v = safe(function() return box:read_float(0) end) end
    return type(v) == "number" and v or nil
end

local function collection_count(c)
    local n = safe(function() return c:get_Count() end)
    if n == nil then
        local get_count = safe(function() return c.get_Count end)
        if get_count then n = safe(function() return get_count:call(c) end) end
    end
    if n == nil then n = safe(function() return c:get_Length() end) end
    return n
end

local function collection_get(c, i)
    local v = safe(function() return c:get_Item(i) end)
    if v ~= nil then return v end
    local get_item = safe(function() return c.get_Item end)
    if get_item then
        local got = safe(function() return get_item:call(c, i) end)
        if got ~= nil then return got end
    end
    return safe(function() return c[i] end)
end

local function instanced_array(pm)
    local list = field_value(pm, "_InstancedPlayerList")
        or field_value(pm, "<InstancedPlayerList>k__BackingField")
        or field_value(pm, "_PlayerList")
    if not list then return nil end
    return field_value(list, "_Array")
        or field_value(list, "<Array>k__BackingField")
        or field_value(list, "_Items")
        or list
end

local function character_of(inst, pi)
    for _, name in ipairs({ "get_Character", "get_Hunter", "get_Player" }) do
        local v = pi and call_method(pi, name)
        if v ~= nil and v ~= 0 then return v end
    end
    for _, name in ipairs({ "get_Hunter", "get_Character" }) do
        local v = call_method(inst, name)
        if v ~= nil and v ~= 0 then return v end
    end
    return field_value(inst, "<Character>k__BackingField") or field_value(inst, "_Character")
end

local function local_hunter()
    local pm = safe(function() return sdk.get_managed_singleton("app.PlayerManager") end)
    if not pm then return nil, "no_player_manager" end
    local arr = instanced_array(pm)
    if arr then
        for i = 0, 7 do
            local inst = collection_get(arr, i)
            if inst == nil then break end
            local pi = call_method(inst, "get_PlayerInfo")
            local ch = character_of(inst, pi)
            local st = ch and call_method(ch, "get_HunterStatus")
            if st and call_method(st, "get_IsUserControl") == true
                and call_method(st, "get_IsNpc") ~= true then
                return { character = ch, status = st }, "user_control"
            end
        end
    end
    return nil, "no_user_controlled_status"
end

local function stamina_of(who)
    if who == nil then return nil end
    local sta = declared_call(who.character, "app.HunterCharacter", "get_HunterStamina")
    if sta == nil then sta = declared_call(who.status, "app.cHunterStatus", "get_Stamina") end
    if sta == nil then sta = declared_call(who.status, "app.HunterStatus", "get_Stamina") end
    if sta == nil then sta = field_value(who.status, "_Stamina") end
    if sta == 0 then sta = nil end
    return sta
end

local FIELDS = {
    "_Stamina",
    "_MaxStamina",
    "_TempMaxStamina",
    "_TempAutoMaxReduceTimer",
    "_StaminaTough",
    "_MaxStaminaTough",
    "_AutoMaxReduceTimer",
    "_AutoMaxReduceTimeRate",
    "_IsStopRecover",
    "_IsStopAutoReduceMaxStamina",
    "_IsStaminaNoUse",
    "_RequestResetStamina",
    "_RequestAddStamina",
    "_RequestAddMaxStamina",
    "_RequestSetMaxStaminaTough",
    "_RequestHealStaminaMax",
    "_RequestResetAutoReduceTimer",
}

local function values(sta)
    if sta == nil then return nil end
    local out = { type = type_name(sta), getters = {} }
    for _, name in ipairs(FIELDS) do
        local v = field_value(sta, name)
        if is_primitive(v) then
            out[name] = v
        elseif v ~= nil then
            out[name] = { type = type_name(v), value = box_read(v) }
        end
    end
    for _, name in ipairs({
        "get_StaminaLimit", "get_MaxStamina", "get_MaxStaminaTotal",
        "get_StaminaTotal", "get_StaminaNormalized",
    }) do
        local v = call_method(sta, name)
        if is_primitive(v) then
            out.getters[name] = v
        elseif v ~= nil then
            out.getters[name] = { type = type_name(v), value = box_read(v) }
        end
    end
    return out
end

local STATIC = {}

local function method_name(m)
    local n = safe(function() return m:get_name() end)
    if n == nil then n = safe(function() return m:get_full_name() end) end
    return safe_str(n)
end

local function dump_box_type()
    local td = safe(sdk.find_type_definition, "via.rds.DahliaFloatBox")
    if td == nil then return nil end
    local out = { type = safe(function() return td:get_full_name() end), fields = {}, methods = {} }
    for _, f in ipairs(safe(function() return td:get_fields() end) or {}) do
        out.fields[#out.fields + 1] = {
            name = safe(function() return f:get_name() end),
            type = safe(function() return f:get_type():get_name() end),
        }
    end
    for _, m in ipairs(safe(function() return td:get_methods() end) or {}) do
        out.methods[#out.methods + 1] = {
            name = method_name(m),
            params = safe(function() return m:get_num_params() end),
        }
    end
    return out
end

local function dump_stamina(who)
    local sta = stamina_of(who)
    if sta == nil then return { ok = false, reason = "no_stamina_object" } end
    if STATIC.type == nil then
        local td = safe(function() return sta:get_type_definition() end)
        local fields, methods = {}, {}
        for _, f in ipairs(safe(function() return td:get_fields() end) or {}) do
            fields[#fields + 1] = {
                name = safe(function() return f:get_name() end),
                type = safe(function() return f:get_type():get_name() end),
            }
        end
        for _, m in ipairs(safe(function() return td:get_methods() end) or {}) do
            methods[#methods + 1] = {
                name = method_name(m),
                params = safe(function() return m:get_num_params() end),
            }
        end
        STATIC.type = type_name(sta)
        STATIC.fields = fields
        STATIC.methods = methods
        STATIC.box = dump_box_type()
    end
    return {
        ok = true,
        type = STATIC.type,
        fields = STATIC.fields,
        methods = STATIC.methods,
        box = STATIC.box,
        values = values(sta),
    }
end

local STATE = {
    who = nil,
    reason = nil,
    tick = 0,
    samples = {},
    actions = {},
    pending = nil,
    status = "waiting for hunter",
    last_dump = nil,
}

local function sample()
    if STATE.who == nil then return end
    local sta = stamina_of(STATE.who)
    if sta == nil then return end
    STATE.samples[#STATE.samples + 1] = {
        t = os.date("%H:%M:%S"),
        v = values(sta),
    }
    while #STATE.samples > MAX_SAMPLES do table.remove(STATE.samples, 1) end
end

local function dump()
    local out = {
        probe_version = VERSION,
        wall = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        hunter = STATE.who ~= nil,
        reason = STATE.reason,
        status = STATE.status,
        stamina = STATE.who and dump_stamina(STATE.who) or nil,
        samples = STATE.samples,
        actions = STATE.actions,
    }
    local ok = safe(function() json.dump_file(OUT_FILE, out) return true end)
    STATE.last_dump = ok and os.date("%H:%M:%S") or "failed"
end

-- Run one action, then let the watcher show whether it sticks.
local function run_action(tag, fn)
    local sta = STATE.who and stamina_of(STATE.who) or nil
    if sta == nil then
        STATE.status = "no stamina object"
        return
    end
    local before = values(sta)
    local ok, err = pcall(fn, sta)
    local after = values(sta)
    STATE.actions[#STATE.actions + 1] = {
        t = os.date("%H:%M:%S"),
        tag = tag,
        ok = ok and true or false,
        err = ok and nil or tostring(err),
        before = before,
        after = after,
    }
    while #STATE.actions > MAX_ACTIONS do table.remove(STATE.actions, 1) end
    STATE.pending = { tag = tag, frames = 300, before = before }
    STATE.status = tag .. (ok and "" or (" FAILED: " .. tostring(err)))
    log("%s ok=%s", tag, tostring(ok))
end

local function get_cap()
    local sta = STATE.who and stamina_of(STATE.who) or nil
    if sta == nil then return nil end
    return tonumber(field_value(sta, "_TempMaxStamina")),
        box_read(field_value(sta, "_MaxStamina"))
end

re.on_frame(function()
    pcall(function()
        STATE.tick = STATE.tick + 1
        -- Re-resolve periodically and after area/quest transitions; never call
        -- through a stale managed object.
        if STATE.who ~= nil then
            local stale = sdk.is_managed_object ~= nil
                and not safe(sdk.is_managed_object, STATE.who.character)
            if stale or (STATE.tick % 600) == 0 then STATE.who = nil end
        end
        if STATE.who == nil then
            local who, reason = local_hunter()
            if who then
                STATE.who = who
                STATE.reason = reason
                STATE.status = "hunter found"
                log("hunter found")
            else
                STATE.reason = reason
            end
            return
        end
        if (STATE.tick % SAMPLE_EVERY) == 0 then sample() end
        if (STATE.tick % DUMP_EVERY) == 0 then dump() end
        if STATE.pending ~= nil then
            STATE.pending.frames = STATE.pending.frames - 1
            if STATE.pending.frames <= 0 then
                local sta_now = stamina_of(STATE.who)
                STATE.actions[#STATE.actions + 1] = {
                    t = os.date("%H:%M:%S"),
                    tag = STATE.pending.tag .. " (result)",
                    ok = true,
                    before = STATE.pending.before,
                    after = sta_now and values(sta_now) or nil,
                }
                STATE.pending = nil
            end
        end
    end)
end)

re.on_draw_ui(function()
    pcall(function()
        if not imgui.tree_node("Stamina Probe v" .. VERSION) then return end
        imgui.text("JSON: reframework/data/" .. OUT_FILE .. "  (written every second)")
        imgui.text("status: " .. STATE.status .. "  dump: " .. tostring(STATE.last_dump))

        local cap, max = get_cap()
        if cap ~= nil or max ~= nil then
            imgui.text(string.format("cap: %s / max: %s", tostring(cap), tostring(max)))
        else
            imgui.text("cap: unavailable (" .. tostring(STATE.reason) .. ")")
        end
        imgui.separator()

        if imgui.button("Dump now") then dump() end
        imgui.same_line()
        if imgui.button("Request heal max") then
            run_action("request _RequestHealStaminaMax", function(sta)
                local ok, err = write_field(sta, STAMINA_TYPE, "_RequestHealStaminaMax", true)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("Reset hunger timer") then
            run_action("request _RequestResetAutoReduceTimer", function(sta)
                local ok, err = write_field(sta, STAMINA_TYPE, "_RequestResetAutoReduceTimer", true)
                if not ok then error(err) end
            end)
        end

        if imgui.button("Add max +150") then
            run_action("request _RequestAddMaxStamina 150", function(sta)
                local ok, err = write_field(sta, STAMINA_TYPE, "_RequestAddMaxStamina", 150)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("Direct cap = 150") then
            run_action("direct _TempMaxStamina = 150", function(sta)
                local ok, err = write_field(sta, STAMINA_TYPE, "_TempMaxStamina", 150)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("setStaminaMax(limit)") then
            run_action("method setStaminaMax(limit)", function(sta)
                local limit = box_read(call_method(sta, "get_StaminaLimit")) or 150
                local ok, err = call_sig(sta, "setStaminaMax(System.Single)", limit)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("addStaminaMax(diff)") then
            run_action("method addStaminaMax(limit - max)", function(sta)
                local limit = box_read(call_method(sta, "get_StaminaLimit")) or 150
                local max = box_read(call_method(sta, "get_MaxStamina")) or 0
                local diff = math.max(0, limit - max)
                local ok, err = call_sig(sta, "addStaminaMax(System.Single)", diff)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("resetAutoMaxReduceTimer()") then
            run_action("method resetAutoMaxReduceTimer()", function(sta)
                local ok, err = call_sig(sta, "resetAutoMaxReduceTimer()")
                if not ok then error(err) end
            end)
        end

        if imgui.button("Heal + add 150") then
            run_action("heal + additive 150", function(sta)
                local a, ea = write_field(sta, STAMINA_TYPE, "_RequestHealStaminaMax", true)
                local b, eb = write_field(sta, STAMINA_TYPE, "_RequestResetAutoReduceTimer", true)
                local c, ec = write_field(sta, STAMINA_TYPE, "_RequestAddMaxStamina", 150)
                if not a or not b or not c then error(tostring(ea or eb or ec)) end
            end)
        end
        imgui.same_line()
        if imgui.button("Direct cap = max") then
            run_action("direct _TempMaxStamina = _MaxStamina", function(sta)
                local _, m = get_cap()
                if m == nil then error("no _MaxStamina value") end
                local ok, err = write_field(sta, STAMINA_TYPE, "_TempMaxStamina", m)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("Reset current stamina") then
            run_action("request _RequestResetStamina", function(sta)
                local ok, err = write_field(sta, STAMINA_TYPE, "_RequestResetStamina", true)
                if not ok then error(err) end
            end)
        end

        if imgui.button("Simulate hunger (max 60)") then
            run_action("setStaminaMax(60) + setStamina(60)", function(sta)
                local max = box_read(call_method(sta, "get_MaxStamina")) or 150
                local ok, err = call_sig(sta, "setStaminaMax(System.Single)", 60)
                if not ok then
                    ok, err = call_sig(sta, "addStaminaMax(System.Single)", 60 - max)
                end
                if not ok then error(err) end
                call_sig(sta, "setStamina(System.Single)", 60)
                write_field(sta, STAMINA_TYPE, "_TempMaxStamina", 60)
            end)
        end
        imgui.same_line()
        if imgui.button("Simulate hunger (temp cap 40%)") then
            run_action("direct _TempMaxStamina = 40% of max", function(sta)
                local _, m = get_cap()
                if m == nil or m <= 0 then error("no _MaxStamina value") end
                local ok, err = write_field(sta, STAMINA_TYPE, "_TempMaxStamina", m * 0.4)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("Toggle stop decay") then
            run_action("toggle _IsStopAutoReduceMaxStamina", function(sta)
                local cur = field_value(sta, "_IsStopAutoReduceMaxStamina") == true
                local ok, err = write_field(sta, STAMINA_TYPE, "_IsStopAutoReduceMaxStamina", not cur)
                if not ok then error(err) end
            end)
        end
        imgui.same_line()
        if imgui.button("Clear log") then
            STATE.samples = {}
            STATE.actions = {}
            STATE.status = "log cleared"
        end

        imgui.separator()
        imgui.text("Suggested test: Simulate hunger (max 60), then Eat ration")
        imgui.text("(stamina) in the mod. Watch max/cap for ~10 s.")
        imgui.tree_pop()
    end)
end)

log("loaded v%s", tostring(VERSION))
