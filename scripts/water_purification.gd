extends RefCounted

## Small, transactional model for the documented water-purification chain.
## The host game owns inventory, elapsed time, UI and persistence.
const COLLECT_SECONDS := 30.0
const DIRTY_WATER := "dirty water"
const CHARCOAL := "charcoal"
const PURIFIED_WATER := "purified water"

static func collect_rainwater(inventory: Dictionary, elapsed: float, last_collection: float) -> Dictionary:
	if elapsed - last_collection < COLLECT_SECONDS:
		return {"ok": false, "reason": "not_ready", "last": last_collection}
	if not _add(inventory, DIRTY_WATER, 1):
		return {"ok": false, "reason": "inventory_full", "last": last_collection}
	return {"ok": true, "reason": "collected", "last": elapsed}

static func purify(inventory: Dictionary) -> Dictionary:
	if int(inventory.get(DIRTY_WATER, 0)) < 1 or int(inventory.get(CHARCOAL, 0)) < 1:
		return {"ok": false, "reason": "missing_ingredients"}
	var snapshot := inventory.duplicate(true)
	_consume(inventory, DIRTY_WATER, 1)
	_consume(inventory, CHARCOAL, 1)
	if not _add(inventory, PURIFIED_WATER, 1):
		inventory.clear()
		inventory.merge(snapshot, true)
		return {"ok": false, "reason": "inventory_full"}
	return {"ok": true, "reason": "purified"}

static func drink(inventory: Dictionary, thirst: float, amount := 35.0) -> Dictionary:
	if int(inventory.get(PURIFIED_WATER, 0)) < 1:
		return {"ok": false, "thirst": thirst}
	_consume(inventory, PURIFIED_WATER, 1)
	return {"ok": true, "thirst": minf(100.0, thirst + amount)}

static func _consume(inventory: Dictionary, item: String, amount: int) -> void:
	inventory[item] = int(inventory[item]) - amount
	if inventory[item] <= 0:
		inventory.erase(item)

static func _add(inventory: Dictionary, item: String, amount: int) -> bool:
	var next := inventory.duplicate(true)
	next[item] = int(next.get(item, 0)) + amount
	var slots := 0
	for count in next.values():
		slots += int(ceili(float(count) / 50.0))
	if slots > 20:
		return false
	inventory.clear()
	inventory.merge(next, true)
	return true
