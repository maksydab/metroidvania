# Metroidvania
This is a metroidvania
## Features
- A player controller - it is based upon a state machine
- a nice level system - this one is by far the simplest system, but also one of the more important ones
- Unified ui system
- nice ui
- unfinished levels
- save system

## who made it
### Programmers
- maksydab - main programming and engine handling
- bremy - level design
- Mutant Shrimp - help with overall design
- Jngo - architectural help
### Artists
- bremy - most sprites
- acxle - also a lot of the sprites
- boaz - animations
- palcov - animations
### Music
- Naydrak
- bubblepixel
### Game design
- Mutant shrimp
- bubblepixel
- helen_n.1
- mizzie
### Concept art
- mizzie
- Skiddles Skadoodle
- Mutant shrimp 
- Boaz
- Paxomada
- Spaghetti spider
### Lore writing
- Mizzie
- Philxprints
- Paxomada
## Layout
In `Scripts` we keep all our `.gd` files, we divide that directory into 
- `systems` - where we keep most our reusable systems + UI components in `systems/UI/components/`
- `game` - where we keep most our non reused / in game minor stuff
## More info
go to `docs` for more info
## What this is
This is a rewrite of an hk fangame that i was working on for quiet some time, this time i put more thought into the design of the systems so that development later down the line isn't a horrible horrible pain.
The game plans to be a lot more with areas npcs and so on, but currently i could only get done so much. This version is currently only the groundworks for the far bigger game this plans to be.
## Canvas layers
Canvas layers 1-9 are reserved for in game world stuff like decor and so on
Canvas layers 10-19 are reserved for in game all time overlays - like health
Canvas layers 20-29 are reserved for occasional stuff like npc dialog
Canvas layer 30 is reserved for inventory
canvas layer 32 is reserved for escape menu
