# Random Jumpscare

A Luanti mod that occasionally displays an animatronic jumpscare for each player. Jumpscares are scheduled independently, at random intervals from 90 seconds to 15 minutes.

## Characters

- **FNAF 1:** Freddy, Bonnie, Foxy, Golden Freddy
- **FNAF 2:** Toy Freddy, Toy Bonnie, Toy Chica, Withered Freddy, Withered Bonnie, Withered Chica, Mangle, Puppet
- **FNAF 3:** Springtrap
- **FNAF 4:** Nightmare Freddy
- **Sister Location:** Bon-Bon
- **Pizzeria Simulator:** Scraptrap, Lefty, Molten Freddy, Scrap Baby, Trash and the Gang
- **Ultimate Custom Night:** Dee Dee, XOR
- **Easter egg:** Job Application, selected with a 1-in-200 chance when a random jumpscare occurs

## Audio and animation

Each character uses its configured sound. The Job Application easter egg uses `metal_pipe`. The image sequence is timed to the selected sound's duration, so sequences with a sound choice of different lengths stay in sync. Characters with repeated frames use aliases to the retained image files.

## Commands

- `/jumpscare [character]` plays a random jumpscare or one for the named character.
- `/jumpscare_toggle` turns random jumpscares on or off for the current player.

## Configuration

Set these options in `minetest.conf`:

- `random_jumpscare.enabled` (default `true`)
- `random_jumpscare.min_interval` (default `90` seconds; minimum 90)
- `random_jumpscare.max_interval` (default `900` seconds)
- `random_jumpscare.frame_time` (default `0.08`; fallback when a sound has no duration entry)
- `random_jumpscare.sound_gain` (default `0.8`, range 0–1)

## Rights

The mod code is licensed under GNU GPL version 3.0; see [LICENSE.txt](LICENSE.txt). Third-party media are excluded from that code license. See [MEDIA-LICENSE.md](MEDIA-LICENSE.md) for the media rights notice.

Five Nights at Freddy's and its characters are the property of their respective rights holders. This is an unofficial fan project and is not affiliated with or endorsed by them.
