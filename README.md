# Muniyandi's 7 Shifts

A chubby, stylized 3D tea-stall game made for **GitHub Game Off 2026** (theme: **SHIFT**). Built with Godot 4.7 and GDScript.

Muniyandi Anna has 7 days to pay back Rs 10,000 to Vatti Velu. Each day the rules change, with a different meaning of "shift": work shift, bit shift, position shift, reality shift, blame shift, gear shift and shape shift. FOC Kumar keeps showing up in disguise to drink tea for free. You can catch him, or serve him a bad cup on purpose.

## Controls
| Input | Action |
|---|---|
| A / D or Left / Right | Move between Sugar, Kettle and Snacks |
| Tap Space | Add sugar or grab a snack (on Day 2 at the Kettle, tap adds +1) |
| Hold Space at the Kettle | Pour, then release in the green zone |
| Left / Right Shift | That day's SHIFT power |
| E | Flag FOC Kumar |
| Esc | Pause and change volume |
| F1 | Debug panel (debug builds only) |

## The 7 shifts
1. **Work Shift**: your energy drains and the green zone shrinks. Shift drinks a strong chai.
2. **Bit Shift**: fill the glass to a 4-bit number. Tap to add 1, Left Shift doubles it, Right Shift halves it.
3. **Position Shift**: when the siren sounds, press Shift to hide the cart.
4. **Reality Shift**: switch into FOG, where ghosts tip x3, the labels are wrong and the pour is icy.
5. **Blame Shift**: blame your mistakes on the dog, Auto Anna, Kumar or Kalyani.
6. **Gear Shift**: higher gears bring more customers and more money, but the green zone gets smaller.
7. **Shape Shift**: orders change while you serve them, you get a one-time Hero power, and Vatti Velu visits.

## Run it
1. Open `project.godot` in Godot 4.7 or newer. The project uses the Compatibility renderer, so the web export works.
2. Press F5.

## Tests
```
godot --headless --path . res://tests/smoke_test.tscn   # a bot auto-plays Days 1 to 7
godot --path . res://tests/screenshot.tscn              # saves user://screenshot.png
```

## Project layout
- `data/`: `balance.gd` holds all the tunable numbers and `text_bank.gd` holds every player-facing string.
- `scripts/autoload/`: GameState, Juice, Audio and SaveData.
- `scripts/core/`: the service scene, counter (serve flow), day manager, spawner, pour meter, scoring and model loading.
- `scripts/characters/`: Anna, Customer and FreeloaderKumar.
- `scripts/mutators/`: one `ShiftMutator` subclass per day.
- `scripts/ui/`: HUD, menus and screens.
- `assets/models/`: `.glb` models made in Blender. If a file is missing, the game falls back to primitive meshes.

## Credits
See [CREDITS.md](CREDITS.md).
