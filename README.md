# Meal Buffet

> **Status: v0.5.0.** Canteen meals, custom grill meals and consumables are
> verified in the hub, at camp and during quests. The stamina-cap (hunger) fill
> is new in 0.5.0 and pending in-game verification.

**A REFramework mod for Monster Hunter Wilds.** [Nexus page](https://www.nexusmods.com/monsterhunterwilds/mods/5321) · [Releases](https://github.com/Diegoeyza/meal-buffet/releases)

Applies any canteen meal, any custom grill meal, and any consumable buff
(drugs, seeds, pills, powders, drinks) to your own hunter on demand from the
REFramework menu — no canteen trip, no item used, no voucher.

Pick a meal set, build a custom meal, or tick the consumables you want, then
press Apply. Works in the hub, at camp, and during a quest.

## Replaces Meal Stripper

Meal Buffet includes the same one-click meal strip: the **Clear meal** button.
It also removes the need to strip before eating again — applying a new meal
replaces the active one directly. Remove Meal Stripper if it is installed.

## Canteen Meals

- **Every meal set**: the list is enumerated from the game's own meal master
  data (Kunafa, Azuz, Slid, Suja and the special/event sets), so nothing is
  hardcoded and meals added by a title update show up on their own.
- **Fixed skills, by name**: each set's three regular food skills are listed.
- **Two extra buffs, under your control**: each slot can use the game's own
  weighted roll, be set to nothing, or be a specific buff from that meal's pool.
- **Skill descriptions**: every active or picked skill is shown with a short
  line describing what it does (toggleable).
- **Clear meal**: removes the active meal (max HP/stamina, attack/defence, food
  skills, timer and flags) — the Meal Stripper behaviour.
- **Auto refresh canteen meal outside quest**: while you are in the hub or at a
  camp, the canteen meal you last applied is re-applied when it expires or has
  20 minutes left. Paused after *Clear meal* until you apply again.
- **No cost**: no Meal Voucher, no ingredients, no canteen visit.

## Custom Meal

The game's grill meal: a ration plus an ingredient and a finishing touch.

- **Ration**: Meat (Atk +2), Fish (Def +4) or Veggies (Def +2, Resist +3);
  50 minutes, HP +50 and Stamina +150.
- **Additional Ingredient**: every ingredient from the game's food data, with
  its real name and food skill. It adds its skill and **+20 minutes**.
- **Finishing Touch**: every finishing food, with its name, food skill and
  **+5 resistance**. It does not add time.
- **Two random buffs, one per ingredient**: each can be the game's own roll,
  nothing, or a specific food skill from that ingredient's pool.
- **Nothing is consumed**: ingredients are not taken from your pouch and do not
  need to be in stock, so the full ingredient list is available.
- **Duration**: 50 minutes for the ration, 70 with an additional ingredient.
- **Apply custom meal** / **Clear meal**: same direct-apply path as the canteen
  meals.
- **Auto refresh custom meal outside quest**: the custom meal you last applied
  is re-applied when it expires or has 20 minutes left. It is **exclusive** with
  the canteen refresh checkbox — turning one on turns the other off.

Both refresh checkboxes remember the last applied meal of their kind, including
the random-slot picks, across menu closes and game restarts. The current
selections are saved in `reframework/data/meal_buffet.json`.

## Consumables

- **14 buff items**, grouped as Drugs, Seeds, Pills, Powders and Drinks:
  Demondrug / Mega Demondrug, Armorskin / Mega Armorskin, Might Seed, Adamant
  Seed, Might Pill, Adamant Pill, Demon Powder, Hardshell Powder, Dash Juice,
  Immunizer, Hot Drink, Cool Drink.
- **Nothing is consumed** and nothing has to be in your pouch: the game's own
  `app.cHunterItemBuff:activateItemBuff(type, 1.0, timeScale)` is called, so
  the buff, its duration and its strength are the game's own.
- **One click per buff, or batch**: tick the buffs and press *Apply selected*,
  use a preset, or press *Apply* on a single row.
- **Slot rules**: drugs and their mega versions share a slot, and a seed and its
  pill share a slot — applying one replaces the other.
- **Item Prolonger** (Enduring Jewel): the mod reads the multiplier from your
  hunter (`getSkillItemUsePowerUpTimeRate`), shows it, and can be toggled off.
  A manual level override (Lv0–3) is available for testing.
- **Presets**: one built-in *Standard* set plus four unnamed slots. Tick the
  buffs you want and press *Save selection* on a slot; it applies later as-is.
- **Auto preset on quest start**: applies the chosen preset once when a quest
  begins (no repeated application during the hunt).
- **Auto Hot/Cool Drink on quest start**: one drink per quest, chosen from the
  quest's locale:
  - `ST103` Oilwell Basin → Cool Drink
  - `ST104` Iceshard Cliffs → Hot Drink
  - `ST402` Omega Planetes arena → Hot Drink
  - anything else → no drink
- **Remembers everything**: ticked buffs, the four slots, both auto toggles and
  the Item Prolonger setting live in `reframework/data/meal_buffet.json`.

## Stamina cap (hunger)

The stamina gauge's **maximum** shrinks over time as your hunter gets hungry.
The meal bonus (`_MaxStaminaAdd`) is a separate buff and does not stop that
decay, which is why a meal can be active while the bar is still capped low.

- **Fill stamina cap**: restores the hunger-reduced maximum to the full bar
  (100, or 150 with a meal) using the game's own `cHunterStamina` fields. It
  writes the cap immediately, asks the game to heal it, and resets the hunger
  countdown so the cap does not drop again immediately.
- **Cap only**: the current stamina gauge is not refilled, and the hunger
  system is not disabled.
- **Auto fill stamina cap on quest start**: one-shot per quest, next to the
  existing quest-start toggles. It never runs during the quest. A checkbox
  switched on mid-quest waits for the next quest.
- **No item is consumed** and nothing has to be in your pouch.

## How it works

The active meal is `app.cHunterMealEffect` on the local hunter; the meal
definition itself is an `app.cMealEffect` attached to it.

Canteen meals:

1. read the chosen canteen set from
   `app.user_data.MealDataLobby` (via `app.MealUtil.getMealDataLobby`),
2. create a fresh `app.cMealEffect` and fill it with
   `copyFrom(app.user_data.MealDataLobby.cData, false)`,
3. add the extra buffs with `addRandomTableParam(tableId)` (the game's own
   weighted roll) or `addRandomData(record)` (an exact pick),
4. hand it to the hunter with `cHunterMealEffect:setMealEffect(effect, false)`,
5. write the end state a real canteen eat leaves behind:
   `_DurationTimer = _TimerMax = minutes * 60`, both active flags true.

Custom meals:

1. read the ration from `app.user_data.MealData` and fill the effect with
   `copyFrom(app.user_data.MealData.cData, false)` (base stats and 50 minutes),
2. add the ingredient and finishing touch with
   `addParam(app.user_data.FoodData.cData, gameRoll)` — this adds the food's
   skill, its duration and its resistance; `gameRoll = true` also rolls one of
   its random skills,
3. for an exact random pick, `addParam(..., false)` followed by
   `addRandomData(record)`,
4. attach it and set the timer to the ration plus ingredient time
   (50 + 20 = 70 minutes).

The two refresh checkboxes poll `app.MissionManager.get_IsPlayingQuest()` a few
times a second (no hooks). Outside a quest, when the active meal is gone or has
20 minutes left, the mod re-applies the last applied meal of the checked kind.
Only one of the two checkboxes can be on.

Consumable buffs are applied through `app.cHunterStatus._ItemBuff` with the
game's own `activateItemBuff(buffType, effectRate, timeScale)`: the effect rate
is `1.0` and the time scale is `1.0` or the Item Prolonger multiplier. Clearing
a buff calls `deactivateItemBuff(buffType)`. The quest toggles poll
`app.MissionManager.get_IsPlayingQuest()`, and the Hot/Cool pick reads the
locale from the active quest data.

The stamina cap comes from the local hunter's `app.cHunterStamina` component
(resolved through `app.HunterCharacter.get_HunterStamina`). Its
`_TempMaxStamina` is the hunger-reduced maximum and `_MaxStamina` is the full
maximum. The mod writes the cap directly to the full bar (base 100, the
`_MaxStamina` value, or the active meal's `_MaxStaminaAdd`), asks the game to
heal it with `_RequestHealStaminaMax`, and resets the hunger countdown with
`_RequestResetAutoReduceTimer`. It re-asserts for a few seconds because the game
can briefly clamp `_MaxStamina` to the old cap right after a meal expires. The
current `_Stamina` gauge is never touched.

Only the user-controlled hunter is ever targeted. No save data is written, no
game files are modified, nothing talks to the network, and every SDK call is
`pcall`-guarded.

## Requirements

- Monster Hunter Wilds
- [REFramework for MH Wilds](https://www.nexusmods.com/monsterhunterwilds) (install `dinput8.dll` first)

## Install

1. Install REFramework if you have not already.
2. Copy `reframework/meal_buffet.lua` to
   `<game>\reframework\autorun\meal_buffet.lua`
   (Steam: `...\steamapps\common\MonsterHunterWilds\reframework\autorun\`)
3. Launch the game → REFramework menu (Insert) → **Script Generated UI** →
   **Meal Buffet** confirms it loaded.

`./package.sh` builds two shapes into `dist/`: a flat bundle
(`meal-buffet-<version>.zip`) and a `MealBuffet-<version>.zip` laid out for the
game folder (Nexus/Vortex).

## Usage

1. REFramework menu (Insert) → **Script Generated UI** → **Meal Buffet**.
2. Top of the panel: **Canteen Meals** / **Custom Meal** / **Consumables**.

Canteen Meals:

1. `< Prev` / `Next >` pick a meal set. Base stats and fixed skills are listed.
2. For each extra buff slot, `<` / `>` cycles `game roll` → `none` → each
   specific buff; picked buffs show their description.
3. Press **Apply meal**. The `active skills` list shows what landed.
4. Press **Clear meal** to remove the active meal.
5. Tick **Auto refresh canteen meal outside quest** to keep the last applied
   canteen meal topped up in the hub and at camp (reapplied at 20 minutes left).

Custom Meal:

1. `<` / `>` pick the ration, Additional Ingredient and Finishing Touch.
2. For each of the two random slots, `<` / `>` cycles `game roll` → `none` →
   each food skill in that ingredient's pool.
3. Press **Apply custom meal**.
4. Tick **Auto refresh custom meal outside quest** to keep the last applied
   custom meal topped up. This turns the canteen refresh off, and vice versa.

Consumables:

1. Tick the buffs you want, then **Apply selected**, or press **Apply** on a row.
2. **Standard** applies the built-in set; **Save selection** stores the ticked
   buffs into one of the four slots.
3. **Item Prolonger** toggles the duration bonus; `<` `>` override the level.
4. **Auto preset on quest start** / **Auto Hot/Cool Drink on quest start** are
   one-shot per quest. The panel shows the current quest `stage` so the drink
   decision is visible.
5. At the top, **Fill stamina cap** restores the hunger-reduced max stamina to
   100%; **Auto fill stamina cap on quest start** does it once when a quest
   begins. The current stamina gauge is not refilled.

Reload the script any time: REFramework menu → Script → **Reset scripts**.

## Status and limits

v0.5.0. Canteen meals, custom meals and consumables are verified in game (hub
and quests), including the refresh checkboxes and their exclusivity. The
stamina-cap (hunger) fill is new in 0.5.0 and pending in-game verification.
Meal sets, ingredients and item buffs are the game's own data, so a game patch
that renames an internal field or method makes the panel report the failing
call instead of throwing — a patch may still need a mod update. Treat it as a
single-player / co-op convenience tool rather than a balance mod.

See [CHANGELOG.md](CHANGELOG.md).

## Development

- The apply paths were established with development probes (meal type surface and
  master data, the canteen apply API, the consumable item-buff API, then the
  custom-meal FoodData surface). They are not shipped;
  `tools/consumables_probe.lua`, `tools/custom_meal_probe.lua` and
  `tools/stamina_probe.lua` are kept for future game patches, and the older
  probes remain in the git history.
- `./package.sh` builds both release zips into `dist/`. It reads the version
  from a `local VERSION = "..."` line in `reframework/meal_buffet.lua`.
- If a game patch renames an internal field or method, the mod reports the
  failing call in its status line instead of throwing.
- Syntax gate: the script runs under LuaJIT (Lua 5.1), and REFramework also
  provides `table.unpack`. Check a change with a real Lua 5.1 compiler, not only
  a modern Lua parser — 5.4-only syntax, and even a nested `...`, passes most
  parsers and fails to load in game (`cannot use '...' outside a vararg
  function`).
- Packaging notes for the Nexus release live in `packaging/nexus/`
  (`NEXUS_PAGE.md`, `README.txt`, `MEAL_STRIPPER_RETIREMENT.md`).

## Credits & license

- [REFramework](https://github.com/praydog/REFramework) by praydog
- Mod structure follows [Hunt Dumper](https://github.com/thieleju/HUNT_DUMPER) (MIT) by thieleju
- No GPL or unlicensed code was copied into this repository
- Licensed under Apache-2.0 (see `LICENSE`)
