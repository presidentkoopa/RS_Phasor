<p align="center">
<img src="docs/page/name_phasor.png" alt="RS Phasor" width="100%">
</p>

<h3 align="center">A beam weapon for RS Engine, in VR or on a flat screen</h3>

<p align="center">Hold the trigger and the beam is on. Seven strengths, red to violet.</p>

<p align="center"><a href="#ingame"><b>In the game</b></a> &middot; <a href="#mouths"><b>Lens and prism</b></a> &middot; <a href="#how"><b>How to use it</b></a> &middot; <a href="#works"><b>What works</b></a></p>

<p align="center">
<img src="docs/page/open_phasor.webp" alt="The Phasor in seven strengths, one after the other: red, orange, yellow, green, cyan, blue, violet. Its front grows a lens ring each time" width="100%">
</p>

<br>

<a name="ingame"></a>
<p align="center"><img src="docs/page/h_ingame.png" alt="In the game" height="62"></p>

<p align="center">
<img src="docs/page/ig_ph_violet.jpg" alt="In the game: a wide violet beam burns a pink monster and colors the floor" width="100%">
</p>

<p align="center">
<img src="docs/page/ig_ph_red.jpg" alt="In the game: strength one, a thin red beam" width="49.4%">
<img src="docs/page/ig_ph_prism.jpg" alt="In the game: the prism splits the beam in three" width="49.4%">
</p>

<p align="center">
<img src="docs/page/ig_ph_green.jpg" alt="In the game: two players, one with a green beam across the room, one with the prism" width="100%">
</p>

<p align="center">
<img src="docs/page/ig_ph_two.jpg" alt="In the game: another player burns a monster with a cyan beam" width="49.4%">
<img src="docs/page/ig_ph_hands.jpg" alt="In the game: both hands on the gun, a cyan beam" width="49.4%">
</p>

<br>

<a name="mouths"></a>
<p align="center"><img src="docs/page/h_mouths.png" alt="Lens and prism" height="62"></p>

<p align="center">
<img src="docs/page/ph_lens.jpg" alt="The Phasor with the focus lens: a narrow steel tip, cyan crystal, a cell below" width="100%">
</p>

<p align="center">
<img src="docs/page/ph_prism.jpg" alt="The Phasor with the prism, blue" width="49.4%">
<img src="docs/page/ph_back.jpg" alt="The Phasor from behind: seven violet lamps on its side" width="49.4%">
</p>

<br>

<a name="how"></a>
<p align="center"><img src="docs/page/h_howit.png" alt="How to use it" height="62"></p>

- **Fire:** the beam is on for as long as you hold it. Draw it across them.
- **Alt fire:** open, focus lens, prism, and round again.
- **Stronger:** pick up another one. They lie beside every plasma gun and BFG on the map. Up to seven.
- **Focus lens:** one thin beam, half as much damage again, a third more cells.
- **Prism:** three beams, each a little under half as strong.
- **Slot 6.** It replaces no gun, so it goes beside any weapon set.
- **Options:** start with one or not, the twin cell, the lamp.

<br>

<a name="works"></a>
<p align="center"><img src="docs/page/h_works.png" alt="What works" height="62"></p>

<table align="center">
<tr><td><b>RS Phasor</b></td><td>Plays on RS Engine, in VR and on a flat screen</td></tr>
</table>

<details>
<summary><b>Damage</b></summary>
<br>

Damage a second, with the beam on the target. Doom’s plasma rifle does about 260.

| Strength | Beam | Open | Focus lens | Prism, all three on it |
|---|---|---|---|---|
| 1 | red | 105 | 152 | 140 |
| 2 | orange | 152 | 222 | 175 |
| 3 | yellow | 210 | 315 | 280 |
| 4 | green | 257 | 385 | 315 |
| 5 | cyan | 315 | 467 | 420 |
| 6 | blue | 362 | 537 | 455 |
| 7 | violet | 420 | 630 | 560 |

</details>

<details>
<summary><b>What it needs</b></summary>
<br>

- [RS Engine](https://github.com/presidentkoopa/RS_Engine) and your own Doom 2. It does not run on GZDoom or QuestZDoom.
- The OpenGL renderer, which is how RS Engine comes.
- Build the pack: `python make.py`. Everything it is made of is in `src/`.
- [The manual](docs/MANUAL.md): keys, options, how the beam is drawn, limits.

</details>

<details>
<summary><b>Credits</b></summary>
<br>

- **The idea** is the Phasor of Unreal4Ever, the Unreal Tournament mod. Nothing of that mod is in here.
- **The beam’s math** comes from UZDXREMA. The beam shader is GPL 3.0 or later, as its own file says.
- **The sounds** come from RS_LaserGun. The hum was cut from a Klingon disruptor, which is not ours.
- **The gun** was made in the forge.
- **Doom** and the monsters in the pictures are id Software’s.
- Directed by PresidentKoopa. Modelled and coded by Claude.

</details>
