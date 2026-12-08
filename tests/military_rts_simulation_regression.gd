extends SceneTree
## Headless regression for production, command movement, combat and victory.

const Simulation = preload("res://scripts/military_rts_simulation.gd")


func _initialize() -> void:
	var sim = Simulation.new()
	sim.configure_team(1, 2000)
	sim.configure_team(2, 2000)
	var tank_id: int = sim.produce_unit(1, "tank", Vector2.ZERO)
	var enemy_id: int = sim.produce_unit(2, "infantry", Vector2(8.0, 0.0))
	assert(tank_id > 0 and enemy_id > 0, "Both teams must be able to produce units")
	assert(sim.get_team_resources(1) == 1500, "Production must debit the correct resource cost")
	assert(sim.issue_move(tank_id, Vector2(4.0, 0.0)), "Move command should be accepted")
	sim.tick(0.5)
	assert(Vector2(sim.get_unit(tank_id)["position"]).x > 0.0, "Unit should move toward its destination")
	assert(sim.issue_attack(tank_id, enemy_id), "Enemy attack command should be accepted")
	for _i in range(30):
		sim.tick(0.5)
	assert(sim.get_unit(enemy_id).is_empty(), "Target should be removed after its health reaches zero")
	assert(sim.winner == 1, "The surviving team should win")
	assert(sim.produce_unit(2, "infantry", Vector2.ZERO) == -1, "Production must stop after match completion")
	print("MILITARY_RTS_SIMULATION PASS")
	quit(0)
