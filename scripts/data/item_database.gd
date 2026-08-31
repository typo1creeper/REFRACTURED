class_name ItemDatabase
extends RefCounted
## Data-only item catalogue. Runtime behavior is resolved by Player capability tags.

const PASSIVES: Array[Dictionary] = [
	{
		"id": "split_lens",
		"name": "Split Lens",
		"desc": "Attacks divide into extra paths.",
		"color": Color("7dd6df")
	},
	{
		"id": "overwound_spring",
		"name": "Overwound Spring",
		"desc": "Faster attacks; slightly less control.",
		"color": Color("e7a33b")
	},
	{
		"id": "piercing_needle",
		"name": "Piercing Needle",
		"desc": "Attacks carry through targets.",
		"color": Color("d5d7c7")
	},
	{
		"id": "compressed_aether",
		"name": "Compressed Aether",
		"desc": "Heavier, stronger attacks.",
		"color": Color("a46ee7")
	},
	{
		"id": "mercury_boots",
		"name": "Mercury Boots",
		"desc": "Movement speed increased.",
		"color": Color("b8d4d8")
	},
	{
		"id": "reinforced_plating",
		"name": "Reinforced Plating",
		"desc": "Maximum integrity increased.",
		"color": Color("b88445")
	},
	{
		"id": "boilers_echo",
		"name": "Boiler's Echo",
		"desc": "Attacks leave a weaker echo.",
		"color": Color("e96e43")
	},
	{
		"id": "magnetized_nails",
		"name": "Magnetized Nails",
		"desc": "Repeated hits tear with magnetism.",
		"color": Color("718ea2")
	},
	{
		"id": "faulty_regulator",
		"name": "Faulty Regulator",
		"desc": "More damage at low integrity.",
		"color": Color("d44842")
	},
	{
		"id": "double_shift",
		"name": "Double Shift",
		"desc": "Character ability recharges faster.",
		"color": Color("f1d863")
	},
	{
		"id": "heat_shielding",
		"name": "Heat Shielding",
		"desc": "Factory hazards deal less damage.",
		"color": Color("bd5638")
	},
	{
		"id": "scrap_dividend",
		"name": "Scrap Dividend",
		"desc": "Room rewards contain more scrap.",
		"color": Color("d6b550")
	},
]

const ACTIVES: Array[Dictionary] = [
	{
		"id": "pneumatic_harness",
		"name": "Pneumatic Harness",
		"desc": "Q: dash through danger.",
		"color": Color("e2b34f"),
		"charge": "time"
	},
	{
		"id": "emergency_boiler",
		"name": "Emergency Boiler",
		"desc": "Q: blast steam around you.",
		"color": Color("dd6946"),
		"charge": "damage"
	},
	{
		"id": "pocket_magneto",
		"name": "Pocket Magneto",
		"desc": "Q: pull, then repel nearby robots.",
		"color": Color("5fa2c1"),
		"charge": "kills"
	},
	{
		"id": "chronometer",
		"name": "Chronometer Prototype",
		"desc": "Q: slow hostile machinery.",
		"color": Color("9975d6"),
		"charge": "rooms"
	},
]


static func passive(id: String) -> Dictionary:
	for item in PASSIVES:
		if item.id == id:
			return item
	return PASSIVES[0]


static func active(id: String) -> Dictionary:
	for item in ACTIVES:
		if item.id == id:
			return item
	return ACTIVES[0]


static func random_passive(rng: RandomNumberGenerator) -> Dictionary:
	return PASSIVES[rng.randi_range(0, PASSIVES.size() - 1)]


static func random_active(rng: RandomNumberGenerator) -> Dictionary:
	return ACTIVES[rng.randi_range(0, ACTIVES.size() - 1)]
