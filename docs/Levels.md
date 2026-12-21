# Levels
## What are they
Each level is a scene a packed scene, they are being called upon to be loaded mainly by doors through level manager.
## How to use mythical doors
Get a `res://Scripts/systems/Levels/Level_subsystems/Door.tscn` and put it in your scene, it has three fields:
	- DoorID - it's own id
	- destination level - the scene it points to
	- Destination Door ID - to which door in the destinated scene it points to
So in short if you want to go from sceneA.tscn to sceneB.tscn you gotta place in both doors let's say in sceneA it will have a door id of 1 and in sceneB.tscn it will have a door id of 2 
then door with door id of 1 would have params like
- doorID = 1
- destination level = sceneB.tscn
- destination door ID = 2
then door with door id of 2 would have params like
- doorID = 2
- destination level = sceneA.tscn
- destination door ID = 1

## How to use mythical benches
Each bench consists of the bench and a bench sprite, in bench sprite you need to set a bench_id and the scene.
In scene you pass in a scene path and in the bench_id you pass a negative number that is unique to this bench in this room, they can repeat across rooms tho.
The benches need all to be located in benches node prefferably node 2D.
