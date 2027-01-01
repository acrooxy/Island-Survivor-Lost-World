# Water purification chain (component proposal)

The documented gap is that collectors currently grant safe thirst restoration directly. `scripts/water_purification.gd` models a staged alternative: collect one **dirty water** every 30 seconds, craft **charcoal** from 2 wood, build a **Water Filter** (8 wood, 4 stone, 3 leaves), purify one dirty water with one charcoal, then drink one **purified water** for up to 35 thirst. The balance file contains the two new recipes.

The component deliberately accepts inventory and elapsed-time inputs from its host. It returns structured success/reason results, does not own UI or persistence, caps drinking thirst at 100, and rolls back a failed output insertion. Run with Godot 4: `godot --headless --path . --script tests/test_water_purification.gd`.

## Integration limitation

This change supplies and tests the chain's model but does not yet wire the component into `scripts/game.gd` interactions, crafting menu, item shortcuts, quests, or save migration. Until a follow-up integrates those host-game hooks, the chain is not exposed as a playable in-game feature. Existing collector behavior remains unchanged. This is a scoped implementation step, not completion of the documented gameplay gap.
