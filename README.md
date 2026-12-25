# Outpostry Sample: isometric barracks and watchtower for Godot 4

Two isometric pixel-art buildings for strategy and base-building games. Each comes in five stages (foundation, half built, finished, damaged, ruined) and four directions, with a separate shadow and a team-colour mask. A small node shows the right sprite and recolours the team while your game runs.

![The five stages of both buildings](screenshots/stages.png)

## What you get

- Barracks and watchtower, 20 sprites each, for 32 x 16 and 64 x 32 pixel tiles
- `OutpostrySampleBuilding`, a node with stage, direction, team colour and shadow strength
- `construct(seconds)`, which plays the building stages and emits `constructed`
- A demo scene: `addons/outpostry_sample/demo/demo.tscn`

## Use it

1. Copy `addons/outpostry_sample` into your project. There is no plugin to enable.
2. Add an `OutpostrySampleBuilding` node and choose a data file, for example `buildings_2x/barracks/barracks.json`.
3. Set the stage and direction. For several buildings, enable *Y Sort* on their parent.

```gdscript
var barracks := OutpostrySampleBuilding.new()
barracks.data_file = "res://addons/outpostry_sample/buildings_2x/barracks/barracks.json"
barracks.recolour_team = true
barracks.team_colour = Color.ROYAL_BLUE
add_child(barracks)
barracks.construct(4.0)
await barracks.constructed
```

Tested with Godot 4.8, Forward+ and Compatibility renderers. Other versions are not tested.

## Licence

Everything in this repository is under the [MIT licence](LICENSE): use it in free and paid games, and change it. Keep the licence text with copies of these files. The licence covers only these files, not the Outpostry program or its other buildings.

## Support

Questions or problems: mazhqc@gmail.com

## The full version

These sprites were exported from [Outpostry](https://maz-hq.itch.io/outpostry), a paid offline tool ($9.99) with 24 buildings, joining walls, fire and smoke, more sizes and settings, and your own colours. You can [try its free edition in your browser](https://maz-hq.github.io/outpostry/try/).

## How AI was used

Generative AI (Claude) wrote the code in this repository, the program that draws the sprites, and these texts. The sprites themselves are drawn by that program from fixed shapes, not by an image generator.
