/// @description Initialize Undertale-Style Overworld Save Menu

if (instance_exists(obj_player)) {
	obj_player.canMove = false;
}

// 0 = Save, 1 = Return, 2 = File saved.
menuCoord = 0;
offsetX = 0;
offsetY = 0;

// Load preview data from the active slot (falls back to current globals if empty)
slotInfo = save_get_slot_info(global.saveSlot);