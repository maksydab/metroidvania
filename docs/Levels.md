# Levels
## What are they
Each level is a scene a packed scene, they are being called upon to be loaded mainly by doors through level manager.
## How to use mythical doors
Get a `res://Scripts/systems/Levels/Level_subsystems/Door.tscn` and put it in your scene, it has three fields:
	- DoorID - it's own id
	- destination level - the scene it points to
	- Destination Door ID - to which door in the destinated scene it points to
