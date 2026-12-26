/// @description Initialize Default Encounter Handler

bt = obj_battlehandler;
defaultEnemyY = 240;
defaultScreenWidth = 640;

buttonOptions = [];
buttonOptions[BATTLE_BUTTON.FIGHT] = undefined;
buttonOptions[BATTLE_BUTTON.ACT] = undefined;
buttonOptions[BATTLE_BUTTON.ITEM] = undefined;
buttonOptions[BATTLE_BUTTON.MERCY] = [
	{
		name: function() {
			var _color = battle_has_spareable_enemy() ? "[color:yellow]" : "[color:white]";
			return $"{_color}* Spare[color:white]";
		},
		callback: method(id, function() {
			onSpareConfirm();
		})
	},
	{
		name: "* Flee",
		callback: method(id, function() {
			onFleeConfirm();
		})
	}
];

/// @description Spawns enemies from encounter data, auto-spacing any with undefined spawnPos.
/// @param {Struct} _encounter_data Encounter data struct from global.encounterData.
/// @returns {Array<Id.Instance>} Array of spawned enemy instances.
spawnEnemies = function(_encounter_data) {
	var _entries = _encounter_data.enemies;
	var _count = array_length(_entries);
	var _enemies = [];

	for (var _i = 0; _i < _count; _i++) {
		var _entry = _entries[_i];
		var _spawn_x = (_entry.spawnPos != undefined)
			? _entry.spawnPos[0]
			: (defaultScreenWidth / (_count + 1)) * (_i + 1);
		var _spawn_y = (_entry.spawnPos != undefined)
			? _entry.spawnPos[1]
			: defaultEnemyY;

		array_push(_enemies, instance_create_depth(_spawn_x, _spawn_y, 0, _entry.object));
	}

	return _enemies;
}

/// @description Creates default battle buttons and UI objects. Override for custom intros or UI.
onBattleStart = function() {
	instance_create_depth(32, 432, 0, obj_battlebutton_fight);
	instance_create_depth(185, 432, 0, obj_battlebutton_act);
	instance_create_depth(345, 432, 0, obj_battlebutton_item);
	instance_create_depth(500, 432, 0, obj_battlebutton_mercy);
	instance_create_depth(500, 432, 0, obj_battleboardhandler);
	instance_create_depth(500, 432, 0, obj_battleuihandler);
	instance_create_depth(320, 240, -300, obj_battleheart);
	
	var _bg = instance_create_depth(0, 0, 50, obj_mgr_battlebg);
	_bg.idx = bt.encounterData.bgIndex;
}

/// @description Resolves a menu option label from a string or callable returning a string.
/// @param {String|Function} _name Option label string or callback returning a label string.
/// @returns {String} Resolved display string.
_resolveOptionName = function(_name) {
	if (is_callable(_name)) {
		return _name();
	}
	return _name;
}

/// @description Handles confirming one of the four main battle buttons.
/// @param {Enum.BATTLE_BUTTON} _button_index Selected button index.
onButtonSelect = function(_button_index) {
	var _options = buttonOptions[_button_index];

	with (bt) {
		sfx_play(snd_menuselect);
		if (instance_exists(flavorWriter)) {
			instance_destroy(flavorWriter);
		}

		activeButton = _button_index;
		battle_set_state(BATTLE_STATE.PLAYER_ACTION);

		if (_options != undefined && array_length(_options) > 0) {
			selectionOption = 0;
			selectionOptionPage = 0;
			battle_set_menu(BATTLE_MENU.BUTTON_OPTIONS);
			exit;
		}

		switch (_button_index) {
			case BATTLE_BUTTON.FIGHT:
				battle_set_menu(BATTLE_MENU.ENEMY_SELECTION);
				battle_set_next_menu(BATTLE_MENU.PLAYER_FIGHT);
				break;
			case BATTLE_BUTTON.ACT:
				battle_set_menu(BATTLE_MENU.ENEMY_SELECTION);
				battle_set_next_menu(BATTLE_MENU.PLAYER_ACT);
				break;
			case BATTLE_BUTTON.ITEM:
				battle_set_menu(BATTLE_MENU.PLAYER_ITEM);
				break;
			case BATTLE_BUTTON.MERCY:
				battle_set_menu(BATTLE_MENU.PLAYER_MERCY);
				break;
		}
	}
}

/// @description Runs the modular option menu (1 column for 1-3 options, 2-column 4-item pages for 4+).
/// @param {Array<Struct>|Undefined} [_options] Explicit option list; defaults to buttonOptions[activeButton].
onMenuButtonOptions = function(_options = undefined) {
	var _handler = id;
	var _active_options = (_options != undefined) ? _options : buttonOptions[bt.activeButton];

	with (bt) {
		battle_get_soul().visible = true;

		if (_active_options == undefined || array_length(_active_options) == 0) {
			selectionOption = 0;
			selectionOptionPage = 0;
			drawMenuText("    * Nothing");
			if (BT_ENTER_P || BT_SHIFT_P) {
				battle_set_state(BATTLE_STATE.BUTTON);
				battle_set_menu(BATTLE_MENU.NONE);
				drawMenuText("");
			}
			exit;
		}

		var _option_count = array_length(_active_options);
		var _board = obj_battleboardhandler;
		var _left_text = "";
		var _right_text = "";
		var _soul_x = _board._x - _board.width + 40;
		var _soul_y = _board._y - _board.height + 36;
		var _selected_option = 0;
		var _moved = false;

		if (_option_count <= 3) {
			selectionOption = clamp(selectionOption, 0, _option_count - 1);
			var _prev_option = selectionOption;

			if (BT_UP_P) selectionOption = number_sub_wrap(selectionOption, 0, _option_count);
			if (BT_DOWN_P) selectionOption = number_add_wrap(selectionOption, 0, _option_count);

			for (var _i = 0; _i < _option_count; _i++) {
				if (_i > 0) {
					_left_text += "\n";
				}
				_left_text += "    " + _handler._resolveOptionName(_active_options[_i].name);
			}

			_soul_y += selectionOption * 38;
			_selected_option = selectionOption;
			_moved = (_prev_option != selectionOption);
		}
		else {
			var _options_per_page = 4;
			var _total_pages = ceil(_option_count / _options_per_page);
			selectionOptionPage = clamp(selectionOptionPage, 0, _total_pages - 1);

			var _prev_page = selectionOptionPage;
			var _prev_local_index = clamp(selectionOption, 0, _options_per_page - 1);
			var _page_start = selectionOptionPage * _options_per_page;
			var _page_count = min(_options_per_page, _option_count - _page_start);
			var _rows = max(1, ceil(_page_count / 2));

			var _col = _prev_local_index mod 2;
			var _row = clamp(_prev_local_index div 2, 0, _rows - 1);

			if (BT_UP_P) _row = number_sub_wrap(_row, 0, _rows);
			if (BT_DOWN_P) _row = number_add_wrap(_row, 0, _rows);

			if (BT_RIGHT_P) {
				var _right_neighbor = (_row * 2) + 1;
				if (_col == 0 && _right_neighbor < _page_count) {
					_col = 1;
				}
				else if (_total_pages > 1) {
					selectionOptionPage = number_add_wrap(selectionOptionPage, 0, _total_pages);
					_col = 0;
				}
				else {
					_col = 0;
				}
			}
			else if (BT_LEFT_P) {
				if (_col == 1) {
					_col = 0;
				}
				else if (_total_pages > 1) {
					selectionOptionPage = number_sub_wrap(selectionOptionPage, 0, _total_pages);
					_col = 1;
				}
				else {
					_col = 1;
				}
			}

			_page_start = selectionOptionPage * _options_per_page;
			_page_count = min(_options_per_page, _option_count - _page_start);
			_rows = max(1, ceil(_page_count / 2));
			_row = clamp(_row, 0, _rows - 1);

			var _local_index = (_row * 2) + _col;
			if (_local_index >= _page_count) {
				_col = 0;
				_local_index = _row * 2;
			}

			selectionOption = _local_index;
			_selected_option = _page_start + _local_index;

			for (var _r = 0; _r < 2; _r++) {
				var _left_local = _r * 2;
				var _right_local = _left_local + 1;

				if (_r > 0) {
					if (_left_local < _page_count) {
						_left_text += "\n";
					}
					_right_text += "\n";
				}

				if (_left_local < _page_count) {
					_left_text += "    " + _handler._resolveOptionName(_active_options[_page_start + _left_local].name);
				}
				if (_right_local < _page_count) {
					_right_text += "    " + _handler._resolveOptionName(_active_options[_page_start + _right_local].name);
				}
			}

			if (_total_pages > 1) {
				_right_text += $"\n    PAGE {selectionOptionPage + 1}";
			}

			_soul_x += _col * 260;
			_soul_y += _row * 38;
			_moved = (_prev_page != selectionOptionPage || _prev_local_index != _local_index);
		}

		drawMenuText(_left_text, _right_text);

		with (battle_get_soul()) {
			x = _soul_x;
			y = _soul_y;
		}

		if (_moved) sfx_play(snd_menumove);

		if (BT_ENTER_P) {
			var _selected_callback = _active_options[_selected_option].callback;
			sfx_play(snd_menuselect);
			_selected_callback();
		}

		if (BT_SHIFT_P) {
			battle_set_state(BATTLE_STATE.BUTTON);
			battle_set_menu(BATTLE_MENU.NONE);
			drawMenuText("");
		}
	}
}

/// @description Runs default Spare logic across all active enemies.
onSpareConfirm = function() {
	with (bt) {
		for (var _i = array_length(battleEnemies) - 1; _i >= 0; _i--) {
			if (_i < array_length(battleEnemies)) {
				battle_execute_enemy_event(_i, ENEMY_EVENT.PLAYER_SPARE);
			}
		}

		if (state == BATTLE_STATE.PLAYER_ACTION && (menu == BATTLE_MENU.PLAYER_MERCY || menu == BATTLE_MENU.BUTTON_OPTIONS)) {
			drawMenuText("");
			highlightButtons = false;
			battle_get_soul().visible = false;

			if (battle_enemy_exists()) {
				battle_set_state(BATTLE_STATE.TURN_PREPARATION);
			}
			else {
				battleEnded = true;
				battle_set_state(BATTLE_STATE.RESULT);
			}
		}
	}
}

/// @description Rolls flee chance and either flees or advances to the enemy turn.
onFleeConfirm = function() {
	with (bt) {
		if (battle_try_flee()) {
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.PLAYER_FLEE);
			if (state == BATTLE_STATE.PLAYER_ACTION && (menu == BATTLE_MENU.PLAYER_MERCY || menu == BATTLE_MENU.BUTTON_OPTIONS)) {
				drawMenuText("");
				highlightButtons = false;
				battle_get_soul().flee();
				battle_end_with_text(battle_get_flee_text());
			}
		}
		else {
			drawMenuText("");
			highlightButtons = false;
			battle_get_soul().visible = false;
			battle_set_state(BATTLE_STATE.TURN_PREPARATION);
		}
	}
}

/// @description Handles confirming one of the four main battle buttons.
/// @param {Enum.BATTLE_BUTTON} _button_index Selected button index.
onButtonSelect = function(_button_index) {
	with (bt) {
		sfx_play(snd_menuselect);
		if (instance_exists(flavorWriter)) {
			instance_destroy(flavorWriter);
		}

		battle_set_state(BATTLE_STATE.PLAYER_ACTION);

		switch (_button_index) {
			case BATTLE_BUTTON.FIGHT:
				battle_set_menu(BATTLE_MENU.ENEMY_SELECTION);
				battle_set_next_menu(BATTLE_MENU.PLAYER_FIGHT);
				break;
			case BATTLE_BUTTON.ACT:
				battle_set_menu(BATTLE_MENU.ENEMY_SELECTION);
				battle_set_next_menu(BATTLE_MENU.PLAYER_ACT);
				break;
			case BATTLE_BUTTON.ITEM:
				battle_set_menu(BATTLE_MENU.PLAYER_ITEM);
				break;
			case BATTLE_BUTTON.MERCY:
				battle_set_menu(BATTLE_MENU.PLAYER_MERCY);
				break;
		}
	}
}

/// @description Runs each frame during BATTLE_MENU.ENEMY_SELECTION.
onMenuEnemySelection = function() {
	with (bt) {
		var _selection_size = array_length(battleEnemies) - 1;
		var _prev_enemy_selection = selectionEnemy;

		battle_get_soul().visible = true;

		var _enemy_board = obj_battleboardhandler;
		var _heart_x = _enemy_board._x - _enemy_board.width + 40;
		var _heart_y = _enemy_board._y - _enemy_board.height + 36 + (selectionEnemy * 38);
		with (obj_battleheart) {
			x = _heart_x;
			y = _heart_y;
		}

		var _str = "";
		for (var _i = 0; _i <= _selection_size; _i++) {
			if (_i > 0) {
				_str += "\n";
			}
			var _enemy_entry = battleEnemies[_i];
			var _color_tag = _enemy_entry.enemySpareable ? "[color:yellow]" : "[color:white]";
			_str += $"    {_color_tag}* {_enemy_entry.enemyName}[color:white]";
		}
		drawMenuText(_str);

		if (BT_UP_P) selectionEnemy = max(0, selectionEnemy - 1);
		if (BT_DOWN_P) selectionEnemy = min(_selection_size, selectionEnemy + 1);

		if (_prev_enemy_selection != selectionEnemy) {
			sfx_play(snd_menumove);
		}

		if (BT_ENTER_P) {
			battle_set_menu(battle_get_next_menu());
			battle_set_next_menu(BATTLE_MENU.ENEMY_DAMAGE);
			sfx_play(snd_menuselect);
			highlightButtons = false;
			drawMenuText("");
		}

		if (BT_SHIFT_P) {
			battle_set_state(BATTLE_STATE.BUTTON);
			battle_set_menu(BATTLE_MENU.NONE);
			drawMenuText("");
		}
	}
}

/// @description Runs once when entering BATTLE_MENU.PLAYER_FIGHT.
onMenuFight = function() {
	with (bt) {
		battle_execute_once_in_menu(function() {
			battle_get_soul().visible = false;
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.PLAYER_FIGHT);
		});
	}
}

/// @description Runs each frame during BATTLE_MENU.PLAYER_ACT.
onMenuAct = function() {
	with (bt) {
		var _enemy = battleEnemies[selectionEnemy];
		var _action_count = array_length(_enemy.enemyActions.actionNames);
		var _action_rows = max(1, ceil(_action_count / 2));
		var _prev_action_index = (selectionAct[1] * 2) + selectionAct[0];
		var _act_board = obj_battleboardhandler;

		battle_get_soul().visible = true;

		var _act_left_text = "";
		var _act_right_text = "";
		for (var _act_row = 0; _act_row < _action_rows; _act_row++) {
			var _left_action = _act_row * 2;
			var _right_action = _left_action + 1;

			if (_act_row > 0) {
				_act_left_text += "\n";
				if (_right_action < _action_count) {
					_act_right_text += "\n";
				}
			}

			if (_left_action < _action_count) {
				_act_left_text += "    * " + _enemy.enemyActions.actionNames[_left_action];
			}
			if (_right_action < _action_count) {
				_act_right_text += "    * " + _enemy.enemyActions.actionNames[_right_action];
			}
		}
		drawMenuText(_act_left_text, _act_right_text);

		if (BT_UP_P) selectionAct[1] = number_sub_wrap(selectionAct[1], 0, _action_rows);
		if (BT_DOWN_P) selectionAct[1] = number_add_wrap(selectionAct[1], 0, _action_rows);
		if (BT_LEFT_P || BT_RIGHT_P) {
			selectionAct[0] = 1 - selectionAct[0];
		}

		var _selected_action = (selectionAct[1] * 2) + selectionAct[0];
		if (_selected_action >= _action_count) {
			selectionAct[0] = 0;
			_selected_action = selectionAct[1] * 2;
		}

		with (battle_get_soul()) {
			x = _act_board._x - _act_board.width + 40 + (other.selectionAct[0] * 260);
			y = _act_board._y - _act_board.height + 36 + (other.selectionAct[1] * 38);
		}

		if (_prev_action_index != _selected_action) sfx_play(snd_menumove);

		if (BT_ENTER_P && _action_count > 0) {
			_enemy.selectedActionID = _enemy.enemyActions.actionFuncIDs[_selected_action];
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.PLAYER_ACT);
			if (state == BATTLE_STATE.PLAYER_ACTION && menu == BATTLE_MENU.PLAYER_ACT) {
				battle_set_action_result("* The action had no effect.");
			}
			sfx_play(snd_menuselect);
		}
		else if (BT_ENTER_P) {
			battle_set_action_result("* This monster has no available actions.");
		}

		if (BT_SHIFT_P) {
			battle_set_menu(BATTLE_MENU.ENEMY_SELECTION);
			drawMenuText("");
		}
	}
}

/// @description Runs each frame during BATTLE_MENU.PLAYER_ITEM with 4-item pagination.
onMenuItem = function() {
	with (bt) {
		var _items_per_page = 4;
		var _item_count = ds_list_size(global.playerInventory);

		battle_get_soul().visible = true;

		if (_item_count == 0) {
			selectionItem = [0, 0];
			selectionItemPage = 0;
			drawMenuText("    * Nothing");
			if (BT_ENTER_P || BT_SHIFT_P) {
				battle_set_state(BATTLE_STATE.BUTTON);
				battle_set_menu(BATTLE_MENU.NONE);
				drawMenuText("");
			}
			exit;
		}

		var _total_pages = ceil(_item_count / _items_per_page);
		selectionItemPage = clamp(selectionItemPage, 0, _total_pages - 1);

		var _prev_page = selectionItemPage;
		var _prev_local_index = (selectionItem[1] * 2) + selectionItem[0];

		var _page_start = selectionItemPage * _items_per_page;
		var _page_item_count = min(_items_per_page, _item_count - _page_start);
		var _item_rows = max(1, ceil(_page_item_count / 2));

		selectionItem[1] = clamp(selectionItem[1], 0, _item_rows - 1);

		if (BT_UP_P) selectionItem[1] = number_sub_wrap(selectionItem[1], 0, _item_rows);
		if (BT_DOWN_P) selectionItem[1] = number_add_wrap(selectionItem[1], 0, _item_rows);

		if (BT_RIGHT_P) {
			var _right_neighbor = (selectionItem[1] * 2) + 1;
			if (selectionItem[0] == 0 && _right_neighbor < _page_item_count) {
				selectionItem[0] = 1;
			}
			else if (_total_pages > 1) {
				selectionItemPage = number_add_wrap(selectionItemPage, 0, _total_pages);
				selectionItem[0] = 0;
			}
			else {
				selectionItem[0] = 0;
			}
		}
		else if (BT_LEFT_P) {
			if (selectionItem[0] == 1) {
				selectionItem[0] = 0;
			}
			else if (_total_pages > 1) {
				selectionItemPage = number_sub_wrap(selectionItemPage, 0, _total_pages);
				selectionItem[0] = 1;
			}
			else {
				selectionItem[0] = 1;
			}
		}

		_page_start = selectionItemPage * _items_per_page;
		_page_item_count = min(_items_per_page, _item_count - _page_start);
		_item_rows = max(1, ceil(_page_item_count / 2));

		selectionItem[1] = clamp(selectionItem[1], 0, _item_rows - 1);
		var _local_index = (selectionItem[1] * 2) + selectionItem[0];
		if (_local_index >= _page_item_count) {
			selectionItem[0] = 0;
			_local_index = selectionItem[1] * 2;
		}
		var _selected_item = _page_start + _local_index;

		var _item_left_text = "";
		var _item_right_text = "";
		for (var _item_row = 0; _item_row < 2; _item_row++) {
			var _left_local = _item_row * 2;
			var _right_local = _left_local + 1;

			if (_item_row > 0) {
				if (_left_local < _page_item_count) {
					_item_left_text += "\n";
				}
				_item_right_text += "\n";
			}

			if (_left_local < _page_item_count) {
				_item_left_text += "    * " + item_get_short_name(item_get_id(_page_start + _left_local));
			}
			if (_right_local < _page_item_count) {
				_item_right_text += "    * " + item_get_short_name(item_get_id(_page_start + _right_local));
			}
		}

		if (_total_pages > 1) {
			_item_right_text += $"\n    PAGE {selectionItemPage + 1}";
		}
		drawMenuText(_item_left_text, _item_right_text);

		var _item_board = obj_battleboardhandler;
		with (battle_get_soul()) {
			x = _item_board._x - _item_board.width + 40 + (other.selectionItem[0] * 260);
			y = _item_board._y - _item_board.height + 36 + (other.selectionItem[1] * 38);
		}

		if (_prev_page != selectionItemPage || _prev_local_index != _local_index) {
			sfx_play(snd_menumove);
		}

		if (BT_ENTER_P) {
			item_use(_selected_item, true);
			sfx_play(snd_menuselect);
		}

		if (BT_SHIFT_P) {
			battle_set_state(BATTLE_STATE.BUTTON);
			battle_set_menu(BATTLE_MENU.NONE);
			drawMenuText("");
		}
	}
}

/// @description Delegates BATTLE_MENU.PLAYER_MERCY to the MERCY button options list.
onMenuMercy = function() {
	onMenuButtonOptions(buttonOptions[BATTLE_BUTTON.MERCY]);
}

/// @description Handles confirming Spare (0) or Flee (1) in the Mercy menu.
/// @param {Real} _selection_spare 0 for Spare, 1 for Flee.
onMercyConfirm = function(_selection_spare) {
	with (bt) {
		if (_selection_spare == 0) {
			for (var _i = array_length(battleEnemies) - 1; _i >= 0; _i--) {
				if (_i < array_length(battleEnemies)) {
					battle_execute_enemy_event(_i, ENEMY_EVENT.PLAYER_SPARE);
				}
			}

			if (state == BATTLE_STATE.PLAYER_ACTION && menu == BATTLE_MENU.PLAYER_MERCY) {
				drawMenuText("");
				highlightButtons = false;
				battle_get_soul().visible = false;

				if (battle_enemy_exists()) {
					battle_set_state(BATTLE_STATE.TURN_PREPARATION);
				}
				else {
					battleEnded = true;
					battle_set_state(BATTLE_STATE.RESULT);
				}
			}
		}
		else {
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.PLAYER_FLEE);
			if (state == BATTLE_STATE.PLAYER_ACTION && menu == BATTLE_MENU.PLAYER_MERCY) {
				drawMenuText("");
				highlightButtons = false;
				battle_get_soul().flee();
				battle_end_with_text(battle_get_flee_text());
			}
		}
	}
}