extends SceneTree

const Water = preload("res://scripts/water_purification.gd")
var failures := 0

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: "+label)
	else:
		push_error("FAIL: "+label)
		failures += 1

func _initialize() -> void:
	var inventory := {}
	var early := Water.collect_rainwater(inventory, 29.9, 0.0)
	check(not early.ok and inventory.is_empty(), "collector enforces 30-second wait")
	var collected := Water.collect_rainwater(inventory, 30.0, 0.0)
	check(collected.ok and inventory.get("dirty water", 0) == 1 and collected.last == 30.0, "collector yields explicitly untreated water")
	var before := inventory.duplicate()
	check(not Water.purify(inventory).ok and inventory == before, "missing charcoal fails without consumption")
	inventory.charcoal = 1
	check(Water.purify(inventory).ok and inventory == {"purified water": 1}, "charcoal and dirty water produce purified water")
	var drank := Water.drink(inventory, 80.0)
	check(drank.ok and drank.thirst == 100.0 and inventory.is_empty(), "drinking consumes purified water and caps thirst")
	inventory = {"dirty water": 1, "charcoal": 1}
	for i in range(19):
		inventory["item_%d" % i] = 50
	before = inventory.duplicate()
	check(not Water.purify(inventory).ok and inventory == before, "full backpack rolls the recipe back atomically")
	print("RESULT: %d failures" % failures)
	quit(1 if failures else 0)
