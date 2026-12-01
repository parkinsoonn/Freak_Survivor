# Freak Survivor

A wave-based 2D pixel art survival game in the style of Vampire Survivors / Brotato, ported from Unity to **Godot 4.7**.

Pick a character, then hold out against hordes of monsters until each wave's timer runs out. Collect the gold they drop and spend it at the travelling merchant's shop on your character, your skills and four weapons: pistol, lightsaber, lightning and boomerang. Max out two weapons to unlock an evolution. Enemies get faster and spawn more often as the waves go on, and a big boss shows up every 10 waves.

![Gameplay](docs/gameplay.png)

![Shadow Priest boss](docs/boss.png)

![Shop](docs/shop.png)

![Main menu](docs/menu.png)

## Gameplay

1. **Main menu:** pick a character, a difficulty (Easy / Normal / Hard) and a language (TR / EN), then **PLAY**.
2. **Wave:** a "WAVE N" banner slides by and the timer starts. Each wave lasts `min(20 + 5 × (N − 1), 60)` seconds.
3. Every enemy you kill drops **gold** (Freak Pile 50, Shadow Priest 80, golem 10, Shooter 2, the rest 1). Gold inside your pickup range flies to you; the **magnet** pulls in all gold on the ground.
4. **When the timer runs out:** the remaining enemies are cleared and any gold you didn't pick up disappears.
5. **Shop:** buy upgrades with your gold, then press **NEXT WAVE**.
6. When you die, the Game Over screen shows the wave you reached plus kills, gold collected and play time. Your best wave is saved and shown on the main menu; gold and upgrades only last for the current run.

A **golem** (mini boss) appears halfway through every 3rd wave. Every 10th wave a big boss rises out of the ground a quarter of the way in, alternating between two bosses (wave 10 Freak Pile, 20 Shadow Priest, 30 Freak Pile, ...). Both enrage at half health (faster, more attacks) and survive the nuke (it only takes a quarter of their health). The boss's name and health bar are shown at the top of the screen.

- **Freak Pile:** a ring of orbs, an aimed volley, a fan shot, a spinning spiral and ground blasts at your feet.
- **Shadow Priest:** teleports next to you and fires a ring of orbs, summons enemies around itself (at most 12 alive) and sends a line of ground blasts toward you.

### Characters

| Character | Health | Starts with |
|---|---|---|
| **Soldier** | 4 | Pistol |
| **Saber Monk** | 5 (slower fire rate once the pistol is bought) | Lightsaber |
| **Wizard** | 3, moves faster | Lightning |

Only the Soldier can shoot from the start; the others have to buy the pistol in the shop first. The chosen character is saved.

### Controls

| Key | Action |
|---|---|
| WASD / Arrow keys | Move |
| Mouse | Aim |
| Left click (hold) | Shoot (once the pistol is unlocked) |
| Shift | Dash (briefly invulnerable) |
| Q | Nuke (kills every enemy on screen, 60 s cooldown) |
| E | Barrier (shield, 2 s invulnerable, 15 s cooldown) |
| Esc | Pause (during a wave) |

### Shop

| Category | Upgrades |
|---|---|
| **Character** | Move Speed, Max Health, Pickup Range, Heal (unlimited) |
| **Skills** | Dash cooldown, Barrier Time, Barrier cooldown, Nuke cooldown |
| **Weapons** (tabs) | **Pistol:** Pistol (unlocks it; the Soldier starts with it), Fire Rate, Bullet Count, Bullet Speed, Bullet Size |
| | **Lightsaber:** Lightsaber (first purchase unlocks it, then +1 saber), Spin Speed, Saber Size, Orbit |
| | **Lightning:** Lightning (unlocks a bolt that chains between 3 nearby enemies, then +1 chain), Strike Rate, Range |
| | **Boomerang:** Boomerang (unlocks it, then +1 boomerang; thrown at the nearest enemies, pierces on the way out and back), Throw Rate, Range, Boomerang Size |
| | **Evolution:** one-time cards that unlock once both required weapons are maxed (see below) |

Prices go up with every level: `round(base_cost × cost_growth ^ level)`.

### Weapon evolutions

| Evolution | Requires (both maxed) | Effect |
|---|---|---|
| **Plasma Bullet** | Bullet Count + Lightsaber | Bullets pierce up to 3 enemies |
| **Storm Saber** | Lightsaber + Lightning | Each saber hit chains lightning to 2 more enemies |
| **Thunder Boomerang** | Boomerang + Lightning | Each boomerang hit chains lightning to 2 more enemies |

### Enemies

Rat, Eye, Mummy, Zombie, Goblin and the **Golem** mini boss. Their speed and spawn rate scale with the chosen difficulty and the wave number.

From wave 2 the **Exploder** joins: it rushes you, flashes red for a moment and blows up (dodge out of range or kill it first). From wave 3 the **Shooter** keeps its distance and fires slow purple orbs at you.

## Running the game

1. Install [Godot 4.7](https://godotengine.org/).
2. Open `project.godot` in Godot and press **F5** (main scene: `scenes/main_menu.tscn`).

**Test wave (editor only):** when the game is run from the Godot editor, the main menu shows a `< TEST DALGA N >` selector. Picking a wave above 1 starts the run in the shop with 9999 gold, then NEXT WAVE starts that wave; such runs never update the best-wave record. The selector does not exist in exported builds.

**Windows build:** *Project → Export → Windows Desktop* produces `build/FreakSurvivor.exe` (`build/` is not tracked by git). From the command line:

```bash
godot --headless --path . --export-release "Windows Desktop" build/FreakSurvivor.exe
```

### Tests

| Test | Checks |
|---|---|
| `test_upgrades.gd` | shop pricing, purchase logic, unlocks and evolution locks, translations |
| `test_characters.gd` | starting weapons, unlocks and translations per character |
| `test_boomerang.gd` | boomerang flies out, turns back, hits once per pass, frees itself |
| `test_boss_rotation.gd` | which big boss appears on which wave |
| `test_ground_blast.gd` | ground blast damage inside / outside its radius |

```bash
godot --headless --path . -s tests/test_upgrades.gd
```

Each prints `<name>: OK` on success; a failed assert exits with code 1.

## Project structure

```
scenes/          main_menu, game, gold, bullet, isin_kilici (lightsaber), boomerang, miknatis (magnet), enemies/
scripts/
  game_manager.gd      score, gold, kills (kill_enemy), sounds (play_sound), pause / game over
  wave_manager.gd      wave loop: INTRO → FIGHT → CLEANUP → SHOP
  enemy_spawner.gd     spawn rate by wave number, golem, alternating big bosses
  boss_enemy.gd        big boss base (Freak Pile); priest_boss.gd extends it
  shop_panel.gd        shop UI (cards are built in code)
  upgrades.gd          shop data and purchase logic
  characters.gd        character data (sprite, stats, starting weapons)
  settings.gd          difficulty, volume, language, character (autoload: Settings)
  transition.gd        fade between scenes (autoload: Transition)
  tools/sheet_to_frames.gd   Aseprite sheet JSON → SpriteFrames .tres
assets/
  audio/sfx/           sound effects (Kenney, CC0)
  sprites/ui/          shop UI assets + Aseprite Lua generators
  sprites/player/      Saber Monk and Wizard
  sprites/weapons/     boomerang
  sprites/boss/        Freak Pile and Shadow Priest
  sprites/merchant/    merchant
  sprites/pickups/     gold coin
  sprites/map/         ground and decorations
  translations/        strings.csv (TR / EN)
tests/           see the Tests table
```

Code comments are in Turkish.

### Adding a new upgrade

No code changes needed, only data: add an entry to `LIST` in `scripts/upgrades.gd`. `target` is the node path in the game scene and `method` is the function called on it (`target.call(method, amount)`). Add the English name and description to `assets/translations/strings.csv` as well; the test catches missing translations.

### Translations

All text lives in `assets/translations/strings.csv` (`keys,tr,en`). The key is the Turkish text itself. Code uses `tr("...")`; Labels in scenes whose text is a key are translated automatically. The language is changed from the main menu and saved; on first launch the game starts in English unless the system language is Turkish.

### Pixel art assets

The UI assets (shop panel, cards, icons, buttons, banner, purchase flash, merchant, gold coin), the new characters, the boomerang and the Shadow Priest are generated with Aseprite Lua scripts. Each script outputs an `.aseprite` file, a sprite sheet `.png`, a `.json` and a preview `.gif`:

```bash
aseprite -b --script-param out=assets/sprites/ui --script assets/sprites/ui/upgrade_icons.lua
```

Animated sheets are turned into a `SpriteFrames` resource with one animation per tag:

```bash
godot --headless --path . -s scripts/tools/sheet_to_frames.gd -- res://assets/sprites/boss/boss_rahip_sheet.json res://assets/sprites/boss/boss_rahip_frames.tres loop=idle,walk,idle_p2
```

## Credits

**parkinson** and **oridantes**

Sound effects: [Kenney](https://kenney.nl) (CC0): Interface Sounds, Impact Sounds, Sci-fi Sounds.
