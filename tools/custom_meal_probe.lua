-- custom_meal_probe.lua v2 — targeted probe for the custom/grill meal.
-- Throwaway tool: not part of the release, not shipped.
--
-- v1 dumped the master data (rations, food records, item data) but crashed
-- after writing. v2 is split and conservative:
--   * Phase A (automatic): master data only, no cMealEffect instances.
--   * Phase B (button): only copyFrom + addParam, explicit fields only,
--     every effect is released.
--
-- Output:
--   reframework/data/custom_meal_probe2.json          (master data)
--   reframework/data/custom_meal_probe2_effects.json  (experiments)

local VERSION = 2
local OUT_FILE = "custom_meal_probe2.json"
local OUT_EFFECTS = "custom_meal_probe2_effects.json"
local unpack = unpack or table.unpack

local function log(fmt, ...)
    local args = { ... }
    pcall(function() print("[CustomMealProbe2] " .. string.format(fmt, unpack(args))) end)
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

local function primitive_or_type(v)
    if v == nil then return nil end
    if is_primitive(v) then return v end
    local n = type_name(v)
    return n and ("<" .. n .. ">") or tostring(v)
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

local function call_method(obj, name)
    if obj == nil then return nil end
    local v = safe(function() return obj:call(name) end)
    if v ~= nil then return v end
    local td = safe(function() return obj:get_type_definition() end)
    local m = td and safe(function() return td:get_method(name) end)
    if not m then return nil end
    return safe(function() return m:call(obj) end)
end

local function type_method(td, signature)
    if td == nil then return nil end
    return safe(function() return td:get_method(signature) end)
end

local function invoke(m, obj, ...)
    if m == nil then return false, "no_method" end
    local a = { ... }
    local n = select("#", ...)
    local ok, res = pcall(function()
        if n == 0 then return m:call(obj)
        elseif n == 1 then return m:call(obj, a[1])
        elseif n == 2 then return m:call(obj, a[1], a[2])
        else return m:call(obj, a[1], a[2], a[3]) end
    end)
    if not ok then return false, tostring(res) end
    return true, res
end

local function call_sig(obj, signature, ...)
    if obj == nil then return false, "no_object" end
    local td = safe(function() return obj:get_type_definition() end)
    local m = td and type_method(td, signature)
    if m == nil then return false, "no_method:" .. tostring(signature) end
    return invoke(m, obj, ...)
end

local function static_call(typeName, signature, ...)
    local td = safe(sdk.find_type_definition, typeName)
    local m = td and type_method(td, signature)
    if m == nil then return false, "no_static:" .. tostring(typeName) .. "." .. tostring(signature) end
    return invoke(m, nil, ...)
end

local function collection_count(c)
    local n = safe(function() return c:get_Count() end)
    if n == nil then n = safe(function() return c:get_Length() end) end
    return n
end

local function collection_get(c, i)
    local v = safe(function() return c:get_Item(i) end)
    if v ~= nil then return v end
    v = safe(function() return c[i] end)
    if v ~= nil then return v end
    return safe(function() return c:call("get_Item", i) end)
end

local function array_values(arr, max)
    local out = {}
    if arr == nil then return out end
    local n = collection_count(arr)
    if n == nil then
        for i = 0, (max or 50) - 1 do
            local v = collection_get(arr, i)
            if v == nil then break end
            out[#out + 1] = v
        end
    else
        if max and n > max then n = max end
        for i = 0, n - 1 do
            out[#out + 1] = collection_get(arr, i)
        end
    end
    return out
end

local function dump_fields(obj)
    local out, seen = {}, {}
    local td = safe(function() return obj:get_type_definition() end)
    local depth = 0
    while td and depth < 10 do
        for _, f in ipairs(safe(function() return td:get_fields() end) or {}) do
            local name = safe(function() return f:get_name() end)
            if name and not seen[name] then
                seen[name] = true
                local is_static = safe(function() return f:is_static() end)
                local v = safe(function() return f:get_data(is_static and nil or obj) end)
                out[name] = primitive_or_type(v)
            end
        end
        td = safe(function() return td:get_parent_type() end)
        depth = depth + 1
    end
    return out
end

local function enum_entries(enumName)
    local td = safe(sdk.find_type_definition, enumName)
    local out = {}
    if not td then return out end
    for _, f in ipairs(safe(function() return td:get_fields() end) or {}) do
        if safe(function() return f:is_static() end) then
            local name = safe(function() return f:get_name() end)
            local v = safe(function() return f:get_data(nil) end)
            if name and v ~= nil then out[#out + 1] = { name = name, value = v } end
        end
    end
    return out
end

local function list_values(obj, max)
    local out = {}
    if obj == nil then return out end
    local n = call_method(obj, "getDataNum")
    local td = safe(function() return obj:get_type_definition() end)
    local m = td and type_method(td, "getDataByIndex(System.Int32)")
    if m and type(n) == "number" then
        local limit = max and math.min(n, max) or n
        for i = 0, limit - 1 do
            local ok, v = invoke(m, obj, i)
            if ok and v ~= nil then out[#out + 1] = v end
        end
        if #out > 0 then return out end
    end
    local vals = call_method(obj, "getValues") or call_method(obj, "get_Values")
    if vals ~= nil then out = array_values(vals, max) end
    return out
end

local function dump_array(arr)
    local out = {
        type = type_name(arr),
        count = collection_count(arr),
        items = {},
    }
    local n = out.count or 0
    if n > 40 then n = 40 end
    for i = 0, n - 1 do
        local v = collection_get(arr, i)
        local rec = { index = i, value = primitive_or_type(v) }
        if v ~= nil and not is_primitive(v) then
            rec.fields = dump_fields(v)
        end
        out.items[#out.items + 1] = rec
    end
    return out
end

local function resolve_guid(guid)
    if guid == nil then return nil end
    local ok, v = static_call("via.gui.message", "get(System.Guid)", guid)
    if ok then return v end
    return nil
end

local function item_name(item_id)
    local item_setting = nil
    local vm = safe(function() return sdk.get_managed_singleton("app.VariousDataManager") end)
    local setting = vm and field_value(vm, "_Setting")
    item_setting = setting and field_value(setting, "_ItemSetting")
    local item_data = item_setting and field_value(item_setting, "_ItemData")
    if item_data == nil or item_id == nil then return nil end

    local td = safe(function() return item_data:get_type_definition() end)
    local entry = nil
    local m = td and type_method(td, "getDataByFixedId(System.Int32)")
    if m then
        local ok, v = invoke(m, item_data, item_id)
        if ok then entry = v end
    end
    if entry == nil then
        m = td and type_method(td, "getDataByIndex(System.Int32)")
        if m then
            local ok, v = invoke(m, item_data, item_id)
            if ok then entry = v end
        end
    end
    if entry == nil then return nil end
    local guid = call_method(entry, "get_RawName")
        or field_value(entry, "_RawName")
    return resolve_guid(guid)
end

local function skill_name(skill)
    if skill == nil then return nil end
    local ok, guid = static_call("app.MessageUtil",
        "getMealSkillName(app.MealDef.SKILL)", skill)
    if ok and guid ~= nil then return resolve_guid(guid) end
    return nil
end

-- ---------------------------------------------------------------------------
-- state
-- ---------------------------------------------------------------------------

local STATE = {
    data_done = false,
    effects_done = false,
    attempts = 0,
    status = "waiting",
    data = nil,
}

local function dining_setting()
    local vm = safe(function() return sdk.get_managed_singleton("app.VariousDataManager") end)
    if vm == nil then return nil, "no_various_manager" end
    local setting = field_value(vm, "_Setting")
    local facility = setting and field_value(setting, "_FacilitySetting")
    local dining = facility and field_value(facility, "_FacilityDiningSetting")
    if dining == nil then return nil, "no_dining_setting" end
    return dining, "ok", setting, facility
end

-- ---------------------------------------------------------------------------
-- Phase A — master data (no cMealEffect)
-- ---------------------------------------------------------------------------

local function run_data()
    local dining, why, setting, facility = dining_setting()
    local out = { probe_version = VERSION, errors = {} }
    if dining == nil then
        out.errors[#out.errors + 1] = why or "no_dining_setting"
        return out
    end
    out.path = {
        dining_type = type_name(dining),
        setting_type = setting and type_name(setting) or nil,
        facility_type = facility and type_name(facility) or nil,
    }

    local rations = list_values(field_value(dining, "_MealData"), 10)
    out.rations = {}
    for i, cd in ipairs(rations) do
        local tables = array_values(call_method(cd, "get_RandomTable"), 8)
        out.rations[i] = {
            index = i - 1,
            portable_food_type = call_method(cd, "get_PortableFoodType"),
            item_icon = call_method(cd, "get_ItemIcon"),
            time = call_method(cd, "get_Time"),
            health = call_method(cd, "get_Health"),
            stamina = call_method(cd, "get_Stamina"),
            attack = call_method(cd, "get_Attack"),
            defence = call_method(cd, "get_Defence"),
            attr_resist = call_method(cd, "get_AttrResist"),
            skills = array_values(call_method(cd, "get_MealSkill"), 8),
            random_tables = tables,
        }
    end

    out.foods = {}
    local foods = list_values(field_value(dining, "_FoodData"), 400)
    for i, cd in ipairs(foods) do
        local item_id = call_method(cd, "get_ItemId")
        local skill = call_method(cd, "get_MealSkill")
        out.foods[i] = {
            index = i - 1,
            item_id = item_id,
            item_name = item_name(item_id),
            time = call_method(cd, "get_Time"),
            health = call_method(cd, "get_Health"),
            stamina = call_method(cd, "get_Stamina"),
            attack = call_method(cd, "get_Attack"),
            defence = call_method(cd, "get_Defence"),
            attr_resist = call_method(cd, "get_AttrResist"),
            meal_skill = skill,
            meal_skill_name = skill_name(skill),
            is_main = call_method(cd, "get_IsMain"),
            random_tables = array_values(call_method(cd, "get_RandomTable"), 8),
        }
    end

    out.facility_tables = {}
    for _, fname in ipairs({ "_AddFoodsType00", "_AddFoodsType01", "_AddFoodsType02",
                             "_AddFoodsSubType00", "_AddFoodsSubType01",
                             "_AddFoodsSubType02" }) do
        out.facility_tables[fname] = dump_array(field_value(dining, fname))
    end

    out.enable_slots = {}
    for slot = 0, 2 do
        local ok1, v1 = static_call("app.MealUtil",
            "isEnableSlot(app.MealDef.SLOT_TYPE)", slot)
        local ok2, v2 = static_call("app.MealUtil",
            "isEnableAddSlot(app.MealDef.SLOT_TYPE)", slot)
        out.enable_slots[#out.enable_slots + 1] = {
            slot = slot,
            is_enable_slot = ok1 and v1 or nil,
            is_enable_add_slot = ok2 and v2 or nil,
        }
    end

    -- the hunter's current meal effect, if any (read-only)
    out.active_meal = nil
    local pm = safe(function() return sdk.get_managed_singleton("app.PlayerManager") end)
    if pm then
        local list = field_value(pm, "_InstancedPlayerList")
            or field_value(pm, "<InstancedPlayerList>k__BackingField")
        local arr = list and (field_value(list, "_Array")
            or field_value(list, "<Array>k__BackingField") or list)
        for i = 0, 7 do
            local inst = arr and collection_get(arr, i)
            if inst == nil then break end
            local pi = call_method(inst, "get_PlayerInfo")
            local ch = pi and (call_method(pi, "get_Character") or call_method(pi, "get_Hunter"))
                or call_method(inst, "get_Character")
            local st = ch and call_method(ch, "get_HunterStatus")
            if st and call_method(st, "get_IsUserControl") == true
                and call_method(st, "get_IsNpc") ~= true then
                local hm = field_value(st, "_MealEffect")
                if hm then
                    local eff = field_value(hm, "_MealEffect")
                    out.active_meal = {
                        hunter_health = field_value(hm, "_MaxHealthAdd"),
                        hunter_stamina = field_value(hm, "_MaxStaminaAdd"),
                        hunter_duration = field_value(hm, "_DurationTimer"),
                        hunter_timer_max = field_value(hm, "_TimerMax"),
                        hunter_is_active = field_value(hm, "_IsEffectActive"),
                        effect = eff and {
                            health = call_method(eff, "get_MaxHealthAdd"),
                            stamina = call_method(eff, "get_MaxStaminaAdd"),
                            attack = call_method(eff, "get_AttackAdd"),
                            defence = call_method(eff, "get_DefenceAdd"),
                            duration = call_method(eff, "get_DurationTimer"),
                            duration_sec = call_method(eff, "get_DurationSec"),
                            skills = array_values(field_value(eff, "_SkillEnum"), 8),
                        } or nil,
                    }
                end
                break
            end
        end
    end

    return out
end

-- ---------------------------------------------------------------------------
-- Phase B — copyFrom + addParam experiments (explicit fields only)
-- ---------------------------------------------------------------------------

local function new_effect()
    local eff = safe(function() return sdk.create_instance("app.cMealEffect") end)
    if eff then safe(function() eff:add_ref() end) end
    return eff
end

local function release_effect(eff)
    if eff then safe(function() eff:release() end) end
end

local function effect_snapshot(eff)
    if eff == nil then return nil end
    local skills = {}
    for _, v in ipairs(array_values(field_value(eff, "_SkillEnum"), 8)) do
        skills[#skills + 1] = tonumber(v) or safe_str(v)
    end
    return {
        health = call_method(eff, "get_MaxHealthAdd"),
        stamina = call_method(eff, "get_MaxStaminaAdd"),
        attack = call_method(eff, "get_AttackAdd"),
        defence = call_method(eff, "get_DefenceAdd"),
        duration = call_method(eff, "get_DurationTimer"),
        duration_sec = call_method(eff, "get_DurationSec"),
        skills = skills,
        skill_num = field_value(eff, "SKILL_NUM"),
    }
end

local function copy_ration(eff, cd)
    return call_sig(eff, "copyFrom(app.user_data.MealData.cData, System.Boolean)", cd, false)
end

local function add_param(eff, cd, flag)
    return call_sig(eff, "addParam(app.user_data.FoodData.cData, System.Boolean)", cd, flag)
end

local function run_effects()
    local dining = dining_setting()
    local out = { probe_version = VERSION, errors = {}, rations = {} }
    if dining == nil then
        out.errors[#out.errors + 1] = "no_dining_setting"
        return out
    end
    -- The add-food tables are built by the game; do it in this explicit test
    -- phase so the automatic master-data dump stays read-only.
    local setup_ok, setup_err = call_sig(dining, "setupAddFoodsTable()")
    out.setup_add_foods = { ok = setup_ok, err = setup_err }
    out.add_food_tables = {}
    local slot_names = { "BASE_FOOD", "ADD_00", "ADD_01" }
    for slot = 0, 2 do
        for portable = 0, 2 do
            local ok, arr = call_sig(dining,
                "getAddFoodsTable(app.MealDef.SLOT_TYPE, app.MealDef.PORTABLE_FOOD)",
                slot, portable)
            local rec = {
                slot = slot,
                slot_name = slot_names[slot + 1] or tostring(slot),
                portable = portable,
                ok = ok,
                err = ok and nil or arr,
                items = {},
            }
            if ok and arr ~= nil then
                for _, item in ipairs(array_values(arr, 100)) do
                    rec.items[#rec.items + 1] = tonumber(item) or safe_str(item)
                end
            end
            out.add_food_tables[#out.add_food_tables + 1] = rec
        end
    end

    local rations = list_values(field_value(dining, "_MealData"), 10)
    local foods = list_values(field_value(dining, "_FoodData"), 400)

    local main_food, sub_food
    for _, cd in ipairs(foods) do
        if call_method(cd, "get_IsMain") == true and main_food == nil then main_food = cd end
        if call_method(cd, "get_IsMain") ~= true and sub_food == nil then sub_food = cd end
    end
    out.main_food = main_food and {
        item_id = call_method(main_food, "get_ItemId"),
        skill = call_method(main_food, "get_MealSkill"),
        time = call_method(main_food, "get_Time"),
        is_main = call_method(main_food, "get_IsMain"),
        random_tables = array_values(call_method(main_food, "get_RandomTable"), 8),
    } or nil
    out.sub_food = sub_food and {
        item_id = call_method(sub_food, "get_ItemId"),
        skill = call_method(sub_food, "get_MealSkill"),
        time = call_method(sub_food, "get_Time"),
        is_main = call_method(sub_food, "get_IsMain"),
        random_tables = array_values(call_method(sub_food, "get_RandomTable"), 8),
    } or nil

    for r = 1, math.min(#rations, 3) do
        local ration = rations[r]
        local rec = { ration_index = r - 1 }

        local e0 = new_effect()
        local ok_copy, err_copy = copy_ration(e0, ration)
        rec.copy = { ok = ok_copy, err = err_copy }
        rec.after_copy = effect_snapshot(e0)
        release_effect(e0)

        if main_food then
            local e1 = new_effect()
            copy_ration(e1, ration)
            local ok, err = add_param(e1, main_food, true)
            rec.add_main_true = { ok = ok, err = err }
            rec.after_main_true = effect_snapshot(e1)
            release_effect(e1)

            local e2 = new_effect()
            copy_ration(e2, ration)
            ok, err = add_param(e2, main_food, false)
            rec.add_main_false = { ok = ok, err = err }
            rec.after_main_false = effect_snapshot(e2)
            release_effect(e2)
        end

        if sub_food then
            local e3 = new_effect()
            copy_ration(e3, ration)
            local ok, err = add_param(e3, sub_food, true)
            rec.add_sub_true = { ok = ok, err = err }
            rec.after_sub_true = effect_snapshot(e3)
            release_effect(e3)

            local e4 = new_effect()
            copy_ration(e4, ration)
            ok, err = add_param(e4, sub_food, false)
            rec.add_sub_false = { ok = ok, err = err }
            rec.after_sub_false = effect_snapshot(e4)
            release_effect(e4)
        end

        if main_food and sub_food then
            local e5 = new_effect()
            copy_ration(e5, ration)
            local ok1 = add_param(e5, main_food, true)
            local ok2 = add_param(e5, sub_food, true)
            rec.add_both = { main = ok1, sub = ok2 }
            rec.after_both = effect_snapshot(e5)
            release_effect(e5)
        end

        if main_food then
            local e6 = new_effect()
            copy_ration(e6, ration)
            add_param(e6, main_food, true)
            local tables = array_values(call_method(main_food, "get_RandomTable"), 8)
            local results = {}
            for _, tbl in ipairs(tables) do
                if tonumber(tbl) and tonumber(tbl) ~= 0 then
                    local ok, err = call_sig(e6,
                        "addRandomTableParam(app.MealDef.RANDOM_SKILL_TBL_Fixed)", tbl)
                    results[#results + 1] = { table = tbl, ok = ok, err = err }
                end
            end
            rec.main_random = results
            rec.after_main_random = effect_snapshot(e6)
            release_effect(e6)
        end

        out.rations[#out.rations + 1] = rec
    end
    return out
end

-- ---------------------------------------------------------------------------
-- callbacks
-- ---------------------------------------------------------------------------

local function try_data()
    STATE.attempts = STATE.attempts + 1
    local ok, out = pcall(run_data)
    if not ok then
        STATE.status = "data error: " .. tostring(out)
        log("data error: %s", tostring(out))
        return false
    end
    if (out.rations == nil or #out.rations == 0) and out.errors and #out.errors > 0 then
        STATE.status = "waiting: " .. tostring(out.errors[#out.errors])
        return false
    end
    local wrote, err = pcall(function() json.dump_file(OUT_FILE, out) end)
    if not wrote then
        STATE.status = "data dump error: " .. tostring(err)
        return false
    end
    STATE.data = out
    STATE.data_done = true
    STATE.status = "data written"
    log("data written")
    return true
end

local function try_effects()
    local ok, out = pcall(run_effects)
    if not ok then
        STATE.status = "effects error: " .. tostring(out)
        log("effects error: %s", tostring(out))
        return false
    end
    local wrote, err = pcall(function() json.dump_file(OUT_EFFECTS, out) end)
    if not wrote then
        STATE.status = "effects dump error: " .. tostring(err)
        return false
    end
    STATE.effects_done = true
    STATE.status = "effects written"
    log("effects written")
    return true
end

re.on_frame(function()
    if STATE.data_done then return end
    STATE.attempts = STATE.attempts + 1
    if (STATE.attempts % 30) == 0 then
        pcall(try_data)
    end
end)

re.on_draw_ui(function()
    if not imgui.tree_node("Custom Meal Probe 2") then return end
    imgui.text("status: " .. STATE.status)
    if imgui.button("Dump data") then pcall(try_data) end
    imgui.same_line()
    if imgui.button("Test addParam") then pcall(try_effects) end
    imgui.tree_pop()
end)

log("loaded v%d", VERSION)
