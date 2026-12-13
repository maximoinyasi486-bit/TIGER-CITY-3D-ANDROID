# Vehicle and rail model import status

The main branch now contains eight checksum-verified GLB assets imported from the pinned GoWay model library:
- Road vehicles: sedan, SUV, taxi, bus and truck.
- Rail vehicles: commuter train, double train and metro car.

Runtime wiring in `scripts/main.gd` now points the traffic system and train system to these imported model files. The City Control Center vehicle preview also loads the imported GLB scenes.

Provenance and licence records are stored in `assets/model_licenses/`. These are lightweight game-ready low-poly assets under CC0-1.0 / upstream CC0 declarations; they are not photorealistic or high-polygon assets.
