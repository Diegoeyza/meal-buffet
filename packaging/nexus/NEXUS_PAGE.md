# Nexus page — Meal Buffet v0.5.1

**Live:** https://www.nexusmods.com/monsterhunterwilds/mods/5321

Upload `dist/MealBuffet-0.5.1.zip` as the main file (Vortex-ready layout).

The Nexus description field uses **BBCode** (not Markdown). Paste the blocks
below straight into the matching fields (BBCode/source view).

**Supersedes Meal Stripper.** This mod includes the same one-click meal strip
(`Clear meal`) and adds the canteen picker, the custom grill meal and the
consumables panel, so Meal Stripper should be retired. The retirement note for
the old page is in `packaging/nexus/MEAL_STRIPPER_RETIREMENT.md`.

---

**Title:**

```
Meal Buffet — Canteen Meals, Custom Grill Meals & Consumables (REFramework)
```

**Short description:**

```
Apply any canteen meal, custom grill meal, or consumable buff to your hunter from the REFramework menu. Pick rations and ingredients, tick buffs, save presets, auto-refresh outside quests. No voucher, no items, no canteen trip.
```

**Full description (BBCode — paste as-is):**

```
[size=6][b]Meal Buffet[/b][/size]

Applies any canteen meal, any custom grill meal, and any consumable buff to your hunter [b]on demand[/b], straight from the REFramework menu — no walk to the canteen, no Meal Voucher, no ingredients, no items used.

Three panels:

[list]
[*][b]Canteen Meals[/b] — pick a meal set, choose or reroll the two extra buffs, press Apply.
[*][b]Custom Meal[/b] — build the game's grill meal: ration + additional ingredient + finishing touch, plus two random food skills.
[*][b]Consumables[/b] — tick drugs, seeds, pills, powders and drinks, then apply them all at once or one at a time.
[/list]

[line]

[size=5][b]Replaces Meal Stripper[/b][/size]

Meal Buffet includes the same one-click meal strip that Meal Stripper provided — it is the [b]Clear meal[/b] button. If you have Meal Stripper installed, remove it: this mod does the same and more. [i]Unlike[/i] Meal Stripper, you do not need to strip and re-eat: applying a new meal replaces the active one directly.

[line]

[size=5][b]Canteen Meals[/b][/size]

[list]
[*][b]Every meal set[/b] — the full list is read from the game's own master data at runtime (Kunafa, Azuz, Slid, Suja and the special/event sets). Nothing is hardcoded, so meals added by a title update appear without a mod update.
[*][b]Fixed skills, shown by name[/b] — each set's three regular food skills are listed.
[*][b]Two extra buffs under your control[/b] — each slot can be left to the game's own weighted roll, set to nothing, or set to a specific buff from that meal's pool. Every active or picked skill is shown with a short description.
[*][b]Apply[/b] — builds the meal with the game's own meal object and hands it to your hunter; the result lists the same food skills as a real canteen meal.
[*][b]Clear meal[/b] — one click removes the active meal buff (max HP, max stamina, attack/defence bonuses and the food skills drop off). This is the Meal Stripper behaviour.
[*][b]Auto refresh canteen meal outside quest[/b] — while you are in the hub or at a camp, the canteen meal you last applied is reapplied when it expires or has 20 minutes left. It pauses after [b]Clear meal[/b] until you apply again.
[*][b]Nothing is spent[/b] — no Meal Voucher, no ingredients, no canteen visit.
[/list]

[line]

[size=5][b]Custom Meal (grill meal)[/b][/size]

[list]
[*][b]Ration[/b] — Meat (Atk +2), Fish (Def +4) or Veggies (Def +2, Resist +3); 50 minutes, HP +50 and Stamina +150.
[*][b]Additional Ingredient[/b] — real ingredient list with real names and food skills. It adds its food skill and [b]+20 minutes[/b].
[*][b]Finishing Touch[/b] — real finishing-food list, with its food skill and [b]+5 resistance[/b]. It does not add time.
[*][b]Two random buffs[/b] — one per ingredient: the game's own roll, nothing, or a specific food skill from that ingredient's pool.
[*][b]Nothing is consumed[/b] — ingredients are not taken from your pouch and do not need to be in stock, so every ingredient is available.
[*][b]Duration[/b] — 50 minutes for the ration, 70 with an additional ingredient.
[*][b]Apply / Clear[/b] — same direct-apply path as the canteen meals.
[*][b]Auto refresh custom meal outside quest[/b] — reapplies the last custom meal you applied. It is [b]exclusive[/b] with the canteen refresh: turning one on turns the other off.
[/list]

Both refresh checkboxes remember the last applied meal of their kind, including
the random-slot picks, across menu closes and game restarts.

[line]

[size=5][b]Consumables[/b][/size]

[list]
[*][b]14 buff items[/b] — Demondrug, Mega Demondrug, Armorskin, Mega Armorskin, Might Seed, Adamant Seed, Might Pill, Adamant Pill, Demon Powder, Hardshell Powder, Dash Juice, Immunizer, Hot Drink, Cool Drink.
[*][b]Nothing is consumed[/b] — the buff is applied through the game's own item-buff system. No item is used and nothing has to be in your pouch.
[*][b]Per row or batch[/b] — press [b]Apply[/b] on one buff, tick several and press [b]Apply selected[/b], or clear everything with one button.
[*][b]Presets[/b] — a built-in [b]Standard[/b] set plus four unnamed slots: tick the buffs you want and press [b]Save selection[/b]. Your sets are stored and applied later as-is.
[*][b]Item Prolonger[/b] (Enduring Jewel) — the multiplier is read from your hunter, shown in the panel, and can be toggled off or overridden to Lv1–3.
[*][b]Slot rules[/b] — a drug and its mega version share a slot, and a seed and its pill share a slot: applying one replaces the other.
[*][b]Auto preset on quest start[/b] — applies the selected preset once when a quest begins, never during the hunt.
[*][b]Auto Hot/Cool Drink on quest start[/b] — one drink per quest based on the locale: Oilwell Basin gets a Cool Drink, Iceshard Cliffs (and the Omega Planetes arena) get a Hot Drink.
[*][b]Stamina max (hunger)[/b] — the stamina gauge's maximum capacity shrinks as your hunter gets hungry; the meal bonus does not stop it. [b]Eat ration[/b] raises the capacity to the game's ration limit (150), fills the current gauge like a ration and resets the hunger countdown.
[*][b]Auto eat ration on quest start[/b] — always runs once at quest start, even at full stamina, so the hunger timer is fresh. Never mid-quest.
[/list]

[line]

[size=5][b]How to use[/b][/size]

[list=1]
[*]Install REFramework, then extract this archive into your game folder (Vortex: install normally). You should end up with:
[code]<game>\reframework\autorun\meal_buffet.lua[/code]
[*]In game, press [b]Insert[/b] to open REFramework → [b]Script Generated UI[/b] → [b]Meal Buffet[/b].
[*]Choose [b]Canteen Meals[/b], [b]Custom Meal[/b] or [b]Consumables[/b] at the top of the panel.
[*]Canteen Meals: [b]< Prev[/b] / [b]Next >[/b] pick a set, [b]<[/b] / [b]>[/b] set each extra buff, then [b]Apply meal[/b].
[*]Custom Meal: [b]<[/b] / [b]>[/b] pick the ration, Additional Ingredient and Finishing Touch; set each random slot; press [b]Apply custom meal[/b].
[*]Consumables: tick buffs and press [b]Apply selected[/b], or press [b]Apply[/b] on a row. [b]Standard[/b] applies the built-in set; [b]Save selection[/b] stores your ticks in one of the four slots.
[*]Stamina max: press [b]Eat ration[/b] in the Consumables panel, or enable [b]Auto eat ration on quest start[/b] for a one-shot ration at quest start (it also resets the hunger timer at full stamina).
[*]The two outside-quest refresh checkboxes are exclusive; the quest-start toggles are one-shot per quest.
[/list]

Default Steam path:
[code]...\steamapps\common\MonsterHunterWilds\[/code]

[line]

[size=5][b]Where it works[/b][/size]

[list]
[*]In the hub and at camp, without a canteen visit.
[*]During a quest, including at the camp canteen.
[*]Nothing is spent: no voucher, no ingredients, no items.
[*]Applying a meal or buff replaces the active one, so you can swap sets freely.
[/list]

[line]

[size=5][b]Status and limits[/b][/size]

[list]
[*][b]Your hunter only.[/b] It only ever writes to your own local hunter. Other players in your lobby or link party are never selected or modified.
[*][b]No save editing.[/b] It does not write save data and does not modify game files. Meals and buffs are runtime state, like eating in game.
[*][b]Single-player and co-op convenience.[/b] It does not change what other players see or do, and nothing is sent over the network.
[*][b]Game-data dependent.[/b] Meals, ingredients, buffs and durations are read from the game at runtime. If a patch renames an internal field or method, the panel reports the failing call instead of throwing; a patch may still need a mod update.
[*]Reload any time: REFramework menu → Script → [b]Reset scripts[/b], or restart the game.
[/list]

[line]

[size=5][b]Safety[/b][/size]

[list]
[*][b]No hooks.[/b] The auto toggles poll the quest state a few times a second while enabled; nothing runs every frame otherwise.
[*]Every SDK call is guarded. As with any mod that writes live game state, a game-side access violation is still possible; use at your own risk.
[*]Back up your save before using mods that change gameplay state, as always.
[/list]

[line]

[size=5][b]Requirements[/b][/size]

[list]
[*]Monster Hunter Wilds
[*][url=https://www.nexusmods.com/monsterhunterwilds]REFramework for MH Wilds[/url] (install [b]dinput8.dll[/b] first)
[/list]

[line]

[size=5][b]Changelog[/b][/size]

[b]0.5.1[/b]
[list]
[*]Auto eat ration on quest start now always runs once, resetting the hunger countdown even at 150/150 stamina.
[/list]

[b]0.5.0[/b]
[list]
[*]Stamina max (hunger): Eat ration raises the stamina capacity to the ration limit (150), fills the current gauge like a ration and resets the hunger countdown.
[*]Auto eat ration on quest start: one-shot per quest, never mid-quest.
[/list]

[b]0.4.0[/b]
[list]
[*]Custom Meal tab: ration + Additional Ingredient + Finishing Touch, with real names, food skills, +20 min and +5 resist.
[*]Two random-buff slots per custom meal: game roll, none, or a specific food skill.
[*]Nothing is consumed; every ingredient is available; duration 50/70 minutes.
[*]Renamed the Meals tab to Canteen Meals.
[*]Auto refresh split into canteen and custom checkboxes; they are exclusive and remember the last applied meal of their kind.
[/list]

[b]0.3.0[/b]
[list]
[*]Meals: auto refresh outside quest, reapplying the last meal at 20 minutes left.
[/list]

[b]0.2.0[/b]
[list]
[*]Consumables panel: drugs, seeds, pills, powders and drinks, with per-row and batch apply/clear. No item is consumed.
[*]Presets: Standard set plus four user slots.
[*]Item Prolonger toggle and level override.
[*]Auto preset on quest start, and auto Hot/Cool Drink on quest start based on the quest locale.
[*]Meals and Consumables panels; settings persist.
[/list]

[b]0.1.1[/b]
[list]
[*]Meal skill descriptions.
[/list]

[b]0.1.0[/b]
[list]
[*]First release: meal picker, random extra buffs, Apply meal, Clear meal.
[/list]

[line]

[size=5][b]Credits[/b][/size]

[list]
[*][url=https://github.com/praydog/REFramework]REFramework[/url] by praydog
[*]Mod structure follows [url=https://github.com/thieleju/HUNT_DUMPER]Hunt Dumper[/url] (MIT) by thieleju
[/list]

Source and issues: [url=https://github.com/Diegoeyza/meal-buffet]github.com/Diegoeyza/meal-buffet[/url]
```

**Changelog field:**

```
0.5.1
- Auto eat ration on quest start now always runs once, resetting the hunger countdown even at 150/150 stamina.

0.5.0
- Stamina max (hunger): Eat ration raises the stamina capacity to the ration limit (150), fills the current gauge like a ration and resets the hunger countdown.
- Auto eat ration on quest start: one-shot per quest, never mid-quest.

0.4.0
- Custom Meal tab: ration + Additional Ingredient + Finishing Touch, with real names, food skills, +20 min and +5 resist.
- Two random-buff slots per custom meal: game roll, none, or a specific food skill.
- Nothing is consumed; every ingredient is available; duration 50/70 minutes.
- Renamed the Meals tab to Canteen Meals.
- Auto refresh split into canteen and custom checkboxes; they are exclusive and each remembers the last applied meal of its kind.

0.3.0
- Meals: auto refresh outside quest, reapplying the last meal at 20 minutes left.

0.2.0
- Consumables panel: drugs, seeds, pills, powders and drinks; per-row and batch apply/clear; no item consumed.
- Presets: Standard set plus four user slots.
- Item Prolonger toggle and level override.
- Auto preset on quest start, and auto Hot/Cool Drink on quest start based on the quest locale.
- Meals and Consumables panels; settings persist.

0.1.1
- Meal skill descriptions.

0.1.0
- First release: meal picker, random extra buffs, Apply meal, Clear meal.
```

**File to upload:** `dist/MealBuffet-0.5.1.zip`

**Suggested Nexus metadata:**
- Category: Gameplay
- Version: 0.5.1
- Requirements: REFramework for MH Wilds
