**English** · [Español](README.es.md)

# DispelGlow

Makes the Magic buffs on your enemy target and focus glow when your character can purge or dispel them.

**For World of Warcraft 3.3.5a (Wrath of the Lich King, build 12340).** Not made for Retail or the Classic clients.

[![Latest release](https://img.shields.io/github/v/release/zxxdev/DispelGlow)](https://github.com/zxxdev/DispelGlow/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

<p align="center">
  <img src="docs/images/target-frame-glow.png" width="340" alt="An enemy target frame in the game, with its health bar, resource bar and portrait. Below them, the buffs that are Magic effects have a bright yellow border around their icons; the other buffs have none.">
  <br><sub>Magic buffs your character can remove glow; the others do not.</sub>
</p>

In arenas and battlegrounds, purging the right buff at the right time wins fights, but the default target frame shows every buff the same way. A mage gets a glowing border on the buffs Spellsteal can take; the other classes that can remove Magic from an enemy get nothing. DispelGlow gives them the same border.

## What it does

The glow appears only if your character has one of these spells:

| Class | Spell |
|---|---|
| Shaman | Purge |
| Priest | Dispel Magic, Mass Dispel |
| Hunter | Tranquilizing Shot |
| Warrior | Shield Slam (see the shield setting below) |
| Warlock | Devour Magic, while the Felhunter is out |
| Mage | Nothing to add: Spellsteal already has the game's own glow |

- Only **enemies**: a friendly target or focus never glows.
- Only **Magic** buffs: the ones these spells can remove.
- A character too low to have the spell sees nothing until it is learned. After a respec or a dual spec swap, it looks again.
- Works with any client language.

## Install

1. Download **DispelGlow-&lt;version&gt;.zip** from the [latest release](https://github.com/zxxdev/DispelGlow/releases/latest) (not the "Source code" files).
2. Unzip it into the `Interface\AddOns` folder inside your WoW folder. You should now have `Interface\AddOns\DispelGlow`.
3. Restart the game. When you update, `/reload` is enough.

## Usage

There is nothing to set up. Type `/dglow` (or `/dispelglow`) to see whether the glow is on. It answers with one of:

```text
DispelGlow: on, with Shield Slam.
DispelGlow: off until a shield is equipped: Shield Slam needs one.
DispelGlow: off until the spell is learned (or, for a warlock, the Felhunter is out).
DispelGlow: off. This class has no spell that removes Magic from an enemy.
DispelGlow: nothing to add, Spellsteal already has the game's own glow.
```

A warrior sees the glow with or without a shield, so the buffs to take off are known before the shield is back on. To see it only while a shield is equipped, as Shield Slam needs one, type `/dglow shield on`; `/dglow shield off` goes back. The setting is saved for each character and only matters to a warrior.

## Good to know

- Only the target and focus frames of the game's own interface. Party, arena and other unit frame addons are not covered.
- It shows what *can* be removed, not what is worth removing.
- It does not check range, cooldown, mana or rage.
- Tranquilizing Shot also removes Enrage effects; only Magic buffs glow.

## Problems?

Found a bug? Tell us in the [issues](https://github.com/zxxdev/DispelGlow/issues).

## License

[MIT](LICENSE). World of Warcraft is a trademark of Blizzard Entertainment; this addon is not affiliated with or endorsed by Blizzard.
