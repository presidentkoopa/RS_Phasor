<p align="center"><img src="design/readme_art/mods/phasor_title.webp" alt="RS Phasor: a marine burns seven monsters with seven beams, red to violet" width="100%"></p>

# RS Phasor

**It does not fire shots. It is on.** Hold the trigger and a solid beam of light stands in the air, exactly where your hand points. It hums, it lights the room, it flares where it lands, and whatever stands in it burns.

**Then you find another one.** Its lens ring goes on the front of yours. The gun gets longer, its mouth gets wider, and the beam changes color: red, orange, yellow, green, cyan, blue, violet. Seven Phasors make one very big Phasor.

**[Download RS Phasor](https://github.com/presidentkoopa/RS_Phasor/releases).** It needs [RS Engine](https://github.com/presidentkoopa/RS_Engine) and your own `doom2.wad`. It will not run on GZDoom or QuestZDoom.

Plays on RS Engine, in VR or on a flat screen. Not worn in a real headset yet.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="contents"></a><img src="design/readme_art/heads/phasor/contents.gif" alt="Contents" height="44">

1. [Overview](#overview)
2. [Seven strengths](#seven-strengths)
3. [How to play](#how-to-play)
4. [Keys](#keys)
5. [Options](#options)
6. [Works with](#works-with)
7. [How it is made](#how-it-is-made)
8. [Limits](#limits)
9. [Tested](#tested)
10. [Credits](#credits)

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

# The deep dive

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="overview"></a><img src="design/readme_art/heads/phasor/overview.gif" alt="Overview" height="44">

One gun, in slot 6. It replaces nothing, so it goes beside any weapon set.

- **A beam that stays on.** It follows your hand at the headset's own speed, not at Doom's 35 steps a second.
- **Seven strengths, seven shapes.** Lamps on both sides of the gun and a dial on its back show how strong it is.
- **Three mouths.** Open, the Focus Lens for one thin fierce beam, or the Prism for three at once.
- **It lights the room** in its own color, where it lands and along the way.
- **You feel it.** The controller hums with the beam, harder with every strength.
- **Either hand.**

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="seven-strengths"></a><img src="design/readme_art/heads/phasor/seven-strengths.gif" alt="Seven strengths" height="44">

Every Phasor you pick up adds its own strength to yours, up to seven. Damage a second, with the beam on the target:

| Strength | Beam | Open | Focus Lens | Prism, all three on it |
|---|---|---|---|---|
| 1 | <img src="design/readme_art/mods/phasor_beam_1.png" alt="red" width="150"> | 105 | 152 | 140 |
| 2 | <img src="design/readme_art/mods/phasor_beam_2.png" alt="orange" width="150"> | 152 | 222 | 175 |
| 3 | <img src="design/readme_art/mods/phasor_beam_3.png" alt="yellow" width="150"> | 210 | 315 | 280 |
| 4 | <img src="design/readme_art/mods/phasor_beam_4.png" alt="green" width="150"> | 257 | 385 | 315 |
| 5 | <img src="design/readme_art/mods/phasor_beam_5.png" alt="cyan" width="150"> | 315 | 467 | 420 |
| 6 | <img src="design/readme_art/mods/phasor_beam_6.png" alt="blue" width="150"> | 362 | 537 | 455 |
| 7 | <img src="design/readme_art/mods/phasor_beam_7.png" alt="violet" width="150"> | 420 | 630 | 560 |

For comparison, Doom's plasma rifle does about 260 a second.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="how-to-play"></a><img src="design/readme_art/heads/phasor/how-to-play.gif" alt="How to play" height="44">

1. Start your weapon set, then load `RS_Phasor_0.8.pk3` after it.
2. You begin with a red one and 60 cells. That can be turned off.
3. One more lies beside every plasma gun and every BFG on the map.
4. Hold the trigger and draw the beam across them. It burns whatever it touches, twelve times a second.
5. Changing the mouth is free. Lens for one big thing, Prism for a crowd.

**What goes on it**

| | What it does |
|---|---|
| **Focus Lens** | Half as much damage again in a thin, bright beam. A third more cells |
| **Prism** | Three beams, 9 degrees apart, each a little under half as strong |
| **Twin Cell** | Burns half the cells. On from the start |
| **Lamp** | A flashlight on its right side. On from the start |

It burns about 4 cells a second with the Twin Cell and 9 without. A plasma rifle burns 12.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="keys"></a><img src="design/readme_art/heads/phasor/keys.gif" alt="Keys" height="44">

| Press | What happens |
|---|---|
| Fire | The beam is on for as long as you hold it |
| Alt fire | Open, Focus Lens, Prism, and round again |

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="options"></a><img src="design/readme_art/heads/phasor/options.gif" alt="Options" height="44">

In the Options menu:

| Row | As it comes | |
|---|---|---|
| Start With a Phasor | Yes | The host decides for everybody |
| Phasor: Twin Cell | On | The host decides for everybody |
| Phasor: Lamp | On | Each player's own |

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="works-with"></a><img src="design/readme_art/heads/phasor/works-with.gif" alt="Works with" height="44">

- **Weapon sets.** It replaces no gun. It looks for the plasma guns and BFGs of the map, or whatever your set puts in their place, and lies down beside them.
- **Two players.** A headset and a flat screen in one game: each sees the other's gun and beam.
- **RS Engine's bodies.** Your avatar's hand closes round the grip, with a finger on the trigger.
- **Two hands.** The pack says where a second hand goes, under the barrel in front of the cell, for a mod that lets both hands hold one gun. Without such a mod it changes nothing.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="how-it-is-made"></a><img src="design/readme_art/heads/phasor/how-it-is-made.gif" alt="How it is made" height="44">

**The beam is light in the air, not a stretched picture.** For every pixel, a shader works out how much glowing air your eye looks through. So it is round from every side, right in both eyes, and a bright dot when you look straight down it.

It has two parts. The solid middle is a layer of the gun, so it moves exactly with your hand. The soft glow round it is a thing in the world, drawn after monsters and mirrors, so it hides nothing.

**The damage is ordinary Doom.** The beam you see is only a picture. The burning is done in the game's own steps, so two machines cannot drift apart over it.

**The gun** is a crystal rod in a coiled flash tube, as in the first laser ever built. The shape is ours.

What the drawing costs on an RTX 3080 Ti, both eyes: about half a millisecond, the Prism about 0.6.

| In this repo | |
|---|---|
| `src/` | The pack: scripts, shaders, models |
| `make.py` | Builds the pk3: `python make.py` |

One file is in the download and not in `src/`: the hum (see Credits). Without it the beam is silent while it is on.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="limits"></a><img src="design/readme_art/heads/phasor/limits.gif" alt="Limits" height="44">

- It needs the OpenGL renderer, which is how RS Engine comes. The beam is not made for Vulkan or GLES.
- A mirror, glass or smoke right behind the solid middle is hidden by it.
- The glow trails the hand a little when you swing it.
- The gun's hand-size setting reaches the whole game, so it can change how big another pack's gun looks, if that pack also has its own hand positions.
- Saved games keep your strength. A new game starts at red.

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="tested"></a><img src="design/readme_art/heads/phasor/tested.gif" alt="Tested" height="44">

With a pretend headset and on a flat screen: all seven strengths in both eyes, lens and Prism, a mirror, monsters and fireballs in the beam, the damage, picking up from one to seven, running dry, and the left hand. Two players in one game stayed in step. It loads with plain Doom II and with a full VR weapon set.

**Not proven yet:** a real headset, a Quest, two players over a real network, how it sounds and feels in a whole game. If you wear it, [tell us how it went](https://github.com/presidentkoopa/RS_Phasor/issues).

<p align="center"><img src="design/readme_art/mods/phasor_divider.png" alt=""></p>

<a name="credits"></a><img src="design/readme_art/heads/phasor/credits.gif" alt="Credits" height="44">

- **The idea** is the Phasor of Unreal4Ever, the Unreal Tournament mod. Nothing of that mod is in here.
- **The beam's math** comes from UZDXREMA. The beam shader is GPL 3.0 or later, as its own file says.
- **The sounds** come from RS_LaserGun. The hum is a stand-in there and here: it was cut from a Klingon disruptor, which is not ours.
- **The gun** was made in the Forge.
- **The monsters on this page** are id Software's, recolored for the RSQ mods. Doom II is not in here. You bring your own.
