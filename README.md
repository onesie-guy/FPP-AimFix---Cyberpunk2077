# FPP-AimFix - Cyberpunk2077
A lightweight Cyberpunk 2077 mod that prevents modded headwear and accessories from blocking the camera when drawing or holding a weapon in First-Person Perspective (FPP).

## Description
A very simple mod to fix clothing blocking the camera when holding a weapon in First Person.

I use a large amount of modded clothing in my game with many of them being "Photo Mode only". I also use a Third Person mod so I like to decorate my entire character including the head. Unfortunately, some modded clothing can block the camera when you pull out a weapon. This mod simply aims to fix that by automatically unequipping any head item when a weapon is drawn preventing them from blocking your view. Upon holstering your weapon, all items will reequip themselves.

The mod essentially just waits for a weapon to be drawn and then goes through and unequips Equipment-EX slots that are problematic in FPP with modded clothing.

> **Disclaimer:** This is my first mod, I have some experience with Lua (I worked with luau iykyk) but never actually worked on a project like this. It was a learning curve especially when trying to find the correct things inside the RedModding.org documentation so expect some possible bugs (I couldn't find any but I'm sure there will be some)


## Features
* **Customise Slots:** If you so wish you may also use the mod's UI in CET to add more Equipment-EX slots to be unequipped, or remove some slots that you want to remain equipped.
* **Holster Delay:** When a weapon gets changed it can sometimes trigger the script to reequip the clothing. This short delay ensures they remain out of the way until the weapon is holstered. You can mess around with this value if you find the clothing keeps appearing then disappearing when switching weapon.
* **Manual Override:** You can also go into CET's bindings section and add a 'Manual Override' keybind that, when pressed, will manually unequip the selected slots. The automated system that unequips and reequips the slots will respect this manual override.


## Requirements
This mod relies on CET and Equipment-Ex in order to function. Ensure both are installed before using this mod.
* [Cyber Engine Tweaks (CET)](https://www.nexusmods.com/cyberpunk2077/mods/107)
* [Equipment-EX](https://www.nexusmods.com/cyberpunk2077/mods/6945)


## Installation
Here are two ways to install this mod after installing the requirements above:

### Manual Installation
1. Download the latest '.7z' archive from [Releases](../../releases) page or from the [Nexus page](https://www.nexusmods.com/cyberpunk2077/mods/40251).
2. Extract the archive.
3. Drag and drop the 'bin' folder straight into the game's main directory.
4. Enjoy!

### Mod Manager
1. Download the latest version from the [Nexus page](https://www.nexusmods.com/cyberpunk2077/mods/40251) to the mod manager of your choice: MO2 or Vortex.
2. Enable the mod.
3. Enjoy!

***The load order for this mod isn't reliant on specific placement. Feel free to place it wherever.***


## Compatibility
* **Game Versions:** Built and tested on 2.5 with the latest version of Equipment-Ex and CET. Older versions remain untested, and as of 12/12/2026 2.51 is also untested while requirements update.
* **Other Mods:** I have a pretty extensive modlist and found 0 issues. It may conflict with mods that change outfit while a weapon is drawn so keep that in mind.
* **TPP mods:** As of V1.1 it has the ability to be compatible with TPP mods that allow TPP while a weapon is drawn. Currently it only works with [Complete Third Person Overhaul (CTO)](https://www.nexusmods.com/cyberpunk2077/mods/38266) so long as you install the patch from the `OptionalPatches` folder or from nexus. More can be added upon request.


## Permissions
Feel free to download, use, and edit this mod for your own **personal use**. However, I kindly request that you **ask for my permission before uploading or redistributing** any modified files.
