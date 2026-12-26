/// @description Functionality

var u = BT_UP_P, d = BT_DOWN_P, l = BT_LEFT_P, r = BT_RIGHT_P; // Initialize the keys
itemEnabled = (ds_list_size(global.playerInventory) > 0);
cellEnabled = (ds_list_size(global.contactList) > 0);
 
// If the menu is not visible, then exit
if (!active) {
	mainState = 0;
	subState = 0;
	exit;
}

switch (mainState) {
	case 0: // ITEM, STAT and CELL
		// Selection functionality
		var prevSelection = selection;
		var maxSelection = (cellEnabled ? 2 : 1);
		
		if (u) selection = number_sub(selection, 0);
		if (d) selection = number_add(selection, maxSelection);
		
		// Play a sound upon choosing
		if (prevSelection != selection)
			sfx_play(snd_menumove);
		
		// Confirming and proceeding to the next state
		if (BT_ENTER_P) {
			switch (selection) {
				case 0:
					// Don't do anything if there are no items
					if (!itemEnabled)
						exit;
					
					mainState = 1;
					sfx_play(snd_menuselect);
					break;
				case 1:
					mainState = 2;
					sfx_play(snd_menuselect);
					break;
				case 2:
					mainState = 3;
					selection = 0;
					sfx_play(snd_menuselect);
					break;
			}
		}
		
		if (BT_SHIFT_P) {
			active = false;
			global.canmove = true;
		}
		break;
	case 1:
		switch (subState) {
			case 0:
				var prevSelection = selection;
				var maxSelection = ds_list_size(global.playerInventory) - 1;
				itemSelection = selection;
				
				// Selection functionality
				if (u) selection = number_sub(selection, 0);
				if (d) selection = number_add(selection, maxSelection);
				
				// Play a sound upon choosing
				if (prevSelection != selection) && (maxSelection > 0) {
					sfx_play(snd_menumove);
				}
				
				// Exiting to the main menu
				if (BT_SHIFT_P) {
					mainState = 0;
					selection = 0;
				}
				
				// Choosing an item
				if (BT_ENTER_P) {
					subState = 1;
					selection = 0;
					sfx_play(snd_menuselect);
				}
				break;
			case 1:
				var prevSelection = selection;
				var maxSelection = 2;
				
				if (l) selection = number_sub(selection, 0);
				if (r) selection = number_add(selection, maxSelection);
				
				// Play a sound upon choosing
				if (prevSelection != selection)
					sfx_play(snd_menumove);
				
				// Exiting from this sub state
				if (BT_SHIFT_P) {
					selection = itemSelection;
					subState = 0;
				}
				
				// Choosing an option
				if (BT_ENTER_P) {
					switch (selection) {
						case 0:
							item_use(itemSelection);
							break;
						case 1:
							item_info(itemSelection);
							break;
						case 2:
							item_destroy(itemSelection);
							break;
					}
					subState = 2;
				}
				break;
			case 2:
				if (obj_overworldui.state == 0) && (!global.inCutscene) {
					selection = 0;
					active = false;
					global.canmove = true;
				}
				break;
		}
		break;
	case 2:
		if (BT_SHIFT_P)
			mainState = 0;
		break;
	case 3:
		if (subState == 0) {
			var _prev_selection = selection;
			var _contact_count = ds_list_size(global.contactList);
			var _max_selection = _contact_count - 1;
	
			if (_contact_count > 0) {
				if (u) selection = number_sub(selection, 0);
				if (d) selection = number_add(selection, _max_selection);
	
				if (_prev_selection != selection && _max_selection > 0) {
					sfx_play(snd_menumove);
				}
			}
	
			if (BT_SHIFT_P) {
				mainState = 0;
				selection = 2;
			}
	
			if (BT_ENTER_P && _contact_count > 0) {
				var _call_id = ds_list_find_value(global.contactList, selection);
				call_execute(_call_id);
				subState = 1;
			}
		}
		else {
			if (obj_overworldui.state == 0 && !global.inCutscene) {
				selection = 2;
				active = false;
				global.canmove = true;
			}
		}
		break;
}