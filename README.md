# RUSH HOUR

### A taxi game written entirely in x86 assembly. Yes, really.

![Rush Hour title screen](screenshots/01-main-menu.png)

The city is busy, the passengers are impatient, and somebody left boxes in the middle of the road again. You are the only taxi driver in town who can be trusted to get everyone where they need to go.

No game engine. No C++. No graphics library. Every road, every car and every honk is 32-bit MASM, drawn straight into the Windows console one character at a time.

---

## Table of contents

- [The pitch](#the-pitch)
- [How to play](#how-to-play)
- [Game modes](#game-modes)
- [Pick your ride](#pick-your-ride)
- [Who is who on the map](#who-is-who-on-the-map)
- [Points and penalties](#points-and-penalties)
- [Power-ups](#power-ups)
- [Features](#features)
- [Under the hood](#under-the-hood)
- [Run it yourself](#run-it-yourself)
- [Project structure](#project-structure)
- [Credits](#credits)

---

## The pitch

Pick up passengers. Drop them off. Don't run anyone over. Don't run out of fuel. Chain your deliveries together for combo points, grab power-ups, and try to get your name onto the high score board before the clock runs out.

Every round builds a brand new city, so no two games look the same.

![A fresh city at the start of a round](screenshots/03-gameplay.png)

---

## How to play

| Key | What it does |
|---|---|
| Arrow keys | Drive your taxi |
| SPACE | Pick up a passenger / drop them off |
| P | Pause (and unpause) |
| ESC | Quit the round |

1. Find a waiting passenger (the arrow in the stats panel points the way).
2. Drive next to them and press **SPACE** to pick them up.
3. Their destination starts blinking on the map. Get there.
4. Press **SPACE** again to drop them off and collect your fare.
5. Repeat until you're the best driver in the city.

![Mid-delivery with a x3 combo and a shield active](screenshots/04-combo.png)

---

## Game modes

| Mode | The goal |
|---|---|
| **Career** | Deliver 5 passengers to win. No time limit, but traffic keeps speeding up. |
| **Time Attack** | Score as much as you can before the clock hits zero. The timer flashes when you're almost out. |
| **Endless** | No timer, no finish line. Just you, the city, and your high score. |
| **Daily Challenge** | Everyone gets the same city for the whole day. Compare scores with your friends. |

And three difficulty levels to choose from:

| Difficulty | Traffic | Time Attack timer |
|---|---|---|
| Easy | Slow | 180 seconds |
| Medium | Normal | 120 seconds |
| Hard | Fast | 90 seconds |

---

## Pick your ride

| | Yellow Taxi | Red Taxi |
|---|---|---|
| Speed | Fast | Slow |
| Hitting an obstacle | -4 pts | -2 pts |
| Hitting a car | -2 pts | -3 pts |

The yellow taxi gets there first. The red taxi survives the trip. Choose wisely.

---

## Who is who on the map

There's a key in the stats panel during every game, so you never have to guess.

| Symbol | Meaning |
|---|---|
| `►` (yellow) | You! Look for the blinking "YOU" label at the start |
| `☻` | A passenger waiting for a ride |
| Blinking block | Your passenger's destination |
| `▬` | Other cars on the road (don't hit them) |
| `♀` `♂` | Pedestrians (definitely don't hit them) |
| `♣` | Trees |
| `◘` (orange) | Boxes blocking the road |
| `♦` | Bonus points |
| `♥` | Shield power-up |
| `»` | Speed boost power-up |
| `✲` | Freeze power-up |
| `◘` (green) | Fuel |

![The how to play screen with the full icon key](screenshots/02-how-to-play.png)

---

## Points and penalties

| Event | Points |
|---|---|
| Pick up a passenger | +10 |
| Drop off a passenger | +10, multiplied by your combo |
| Grab a bonus | +10 |
| Hit a pedestrian | -5 |
| Hit an obstacle | -4 (yellow) / -2 (red) |
| Hit another car | -2 (yellow) / -3 (red) |

**Combos:** deliver passengers back to back quickly and your multiplier climbs to x2, x3, and all the way up to x4. Crash, or take too long, and it's gone.

---

## Power-ups

| Power-up | What it does |
|---|---|
| **Shield** | Your next crash costs you nothing |
| **Speed Boost** | Your taxi moves faster for a few seconds |
| **Freeze** | All cars and pedestrians stop in their tracks for a few seconds |

Keep an eye on your **fuel gauge** too. It drains while you drive, so grab fuel pickups before the bar runs out.

---

## Features

**Gameplay**
- Randomly generated city every round: roads, buildings, parks, lane markings and zebra crossings
- 4 game modes and 3 difficulty levels
- 2 taxis with different speeds and crash penalties
- Moving traffic and wandering pedestrians
- Combo multiplier up to x4
- 3 power-ups and a fuel system
- "3, 2, 1, GO!" countdown before every round

**On screen**
- Full-color console graphics that stretch to fit your terminal window
- Stats panel with score, fuel bar, active power-up, delivery progress and a direction arrow
- Floating "+10" score pop-ups
- Crash flash and a blinking destination marker
- Pause screen
- Animated taxi driving across the main menu

**Replay value**
- Top 5 high scores for every mode, saved between games
- Statistics screen: games played, passengers delivered, best combo, best score
- Daily Challenge with a new city every day

**Sound**
- Sound effects for pickups, drop-offs, bonuses and crashes
- Jingles on the main menu and the win screen

![Level complete with the high score board](screenshots/05-win-screen.png)

---

## Under the hood

| | |
|---|---|
| **Language** | x86 Assembly (MASM, 32-bit) |
| **Library** | [Irvine32](https://github.com/meixinchoy/Irvine-library) (console I/O, random numbers, file handling) |
| **Windows API** | Console size and colors, window title, Beep for sound |
| **IDE** | Visual Studio 2022 |
| **Platform** | Windows (best in Windows Terminal) |

Some of the fun problems this game solves in pure assembly:

- **The map** is a single byte array. Every cell is road, wall, park or decoration, and it's indexed with `row * width + column`.
- **The city generator** places horizontal and vertical roads at random, then makes sure every part of the map is still reachable.
- **Collision detection** checks the taxi's next cell against walls, cars, pedestrians, obstacles and pickups before every move.
- **The game loop** reads the keyboard without blocking, moves every NPC on its own timer, and redraws only what changed.
- **High scores and stats** are read from and written to text files, so they're still there next time.
- **The screen size** is read from Windows at runtime, so the city grows to fill whatever window you're using.

---

## Run it yourself

**The quick way:** download the `.exe` from the [Releases](../../releases) page and double-click it. Windows may show a "Windows protected your PC" message. Click **More info**, then **Run anyway**.

**Build it from source:**

1. Install **Visual Studio 2022** with the **Desktop development with C++** workload (it includes MASM).
2. Download the [Irvine32 library](https://github.com/meixinchoy/Irvine-library) and extract it so that `Irvine32.inc` and `Irvine32.lib` are directly inside `C:\Irvine`.
3. Clone this repo and open the `.sln` file in Visual Studio.
4. In the top toolbar, set the configuration to **Debug** and the platform to **x86**. x64 won't work, because Irvine32 is 32-bit.
5. Press **Ctrl + F5** and start driving.

Tip: maximize the window before you start a game. The bigger the window, the bigger the city.

---

## Project structure

```
RUSH-HOUR/
├── i242594_COALFINALPROJECT.sln          Visual Studio solution
├── i242594_COALFINALPROJECT/
│   ├── Source.asm                        The entire game
│   ├── i242594_COALFINALPROJECT.vcxproj  Project settings (MASM + Irvine32)
│   └── highscores.txt                    Saved high scores
└── screenshots/                          Images used in this README
```

---

## Credits

Designed and programmed by **Adina Ahmad**, as the final project for a Computer Organization and Assembly Language (COAL) course.

The Irvine32 library is by Kip R. Irvine, from *Assembly Language for x86 Processors*.

If you made it this far, you deserve a free ride. Hop in.
