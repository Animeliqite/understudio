/// @description Battle System Logic

if (instance_exists(flavorWriter) && BT_SHIFT_P && !flavorWriter.completed) {
	flavorWriter.skipText = true;
}

if (!battle_enemy_exists() && !battleEnded) {
	battle_set_state(BATTLE_STATE.RESULT);
	battleEnded = true;
}

switch (state) {
	case BATTLE_STATE.BUTTON:
		var _prev_button_selection = selectionButton;
		battle_get_soul().visible = true;
		highlightButtons = true;

		if (!stateExecutedOnce) {
			battle_set_menu_text(defaultFlavorText);
			stateExecutedOnce = true;
		}

		if (BT_RIGHT_P) selectionButton = number_add_wrap(selectionButton, 0, 4);
		if (BT_LEFT_P) selectionButton = number_sub_wrap(selectionButton, 0, 4);

		if (_prev_button_selection != selectionButton) {
			sfx_play(snd_menumove);
		}

		if (BT_ENTER_P) {
			sfx_play(snd_menuselect);
			if (instance_exists(flavorWriter)) {
				instance_destroy(flavorWriter);
			}

			battle_set_state(BATTLE_STATE.PLAYER_ACTION);

			switch (selectionButton) {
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
		break;

	case BATTLE_STATE.PLAYER_ACTION:
		switch (menu) {
			case BATTLE_MENU.ENEMY_SELECTION:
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
				break;

			case BATTLE_MENU.PLAYER_FIGHT:
				battle_execute_once_in_menu(function() {
					battle_get_soul().visible = false;
					battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.PLAYER_FIGHT);
				});
				break;

			case BATTLE_MENU.PLAYER_ACT:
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
				break;

			case BATTLE_MENU.PLAYER_ITEM:
				var _item_count = min(ds_list_size(global.playerInventory), 8);
				var _item_rows = max(1, ceil(_item_count / 2));
				var _prev_item_index = (selectionItem[1] * 2) + selectionItem[0];

				battle_get_soul().visible = true;

				if (_item_count == 0) {
					drawMenuText("    * Nothing");
					if (BT_ENTER_P || BT_SHIFT_P) {
						battle_set_state(BATTLE_STATE.BUTTON);
						battle_set_menu(BATTLE_MENU.NONE);
						drawMenuText("");
					}
					break;
				}

				var _item_left_text = "";
				var _item_right_text = "";
				for (var _item_row = 0; _item_row < _item_rows; _item_row++) {
					var _left_item = _item_row * 2;
					var _right_item = _left_item + 1;

					if (_item_row > 0) {
						_item_left_text += "\n";
						if (_right_item < _item_count) {
							_item_right_text += "\n";
						}
					}

					if (_left_item < _item_count) {
						_item_left_text += "    * " + item_get_short_name(item_get_id(_left_item));
					}
					
					if (_right_item < _item_count) {
						_item_right_text += "    * " + item_get_short_name(item_get_id(_right_item));
					}
				}
				drawMenuText(_item_left_text, _item_right_text);

				if (BT_UP_P) selectionItem[1] = number_sub_wrap(selectionItem[1], 0, _item_rows);
				if (BT_DOWN_P) selectionItem[1] = number_add_wrap(selectionItem[1], 0, _item_rows);
				if (BT_LEFT_P || BT_RIGHT_P) {
					selectionItem[0] = 1 - selectionItem[0];
				}

				var _selected_item = (selectionItem[1] * 2) + selectionItem[0];
				if (_selected_item >= _item_count) {
					selectionItem[0] = 0;
					_selected_item = selectionItem[1] * 2;
				}

				var _item_board = obj_battleboardhandler;
				with (battle_get_soul()) {
					x = _item_board._x - _item_board.width + 40 + (other.selectionItem[0] * 260);
					y = _item_board._y - _item_board.height + 36 + (other.selectionItem[1] * 38);
				}

				if (_prev_item_index != _selected_item) sfx_play(snd_menumove);

				if (BT_ENTER_P) {
					item_use(_selected_item, true);
				}

				if (BT_SHIFT_P) {
					battle_set_state(BATTLE_STATE.BUTTON);
					battle_set_menu(BATTLE_MENU.NONE);
					drawMenuText("");
				}
				break;

			case BATTLE_MENU.PLAYER_MERCY:
				var _prev_mercy_selection = selectionSpare;
				var _mercy_board = obj_battleboardhandler;
			
				battle_get_soul().visible = true;
				var _spare_color = battle_has_spareable_enemy() ? "[color:yellow]" : "[color:white]";
				drawMenuText($"    {_spare_color}* Spare[color:white]\n    * Flee");
			
				if (BT_UP_P) selectionSpare = number_sub_wrap(selectionSpare, 0, 2);
				if (BT_DOWN_P) selectionSpare = number_add_wrap(selectionSpare, 0, 2);
			
				with (battle_get_soul()) {
					x = _mercy_board._x - _mercy_board.width + 40;
					y = _mercy_board._y - _mercy_board.height + 36 + (other.selectionSpare * 38);
				}
			
				if (BT_ENTER_P) {
					if (selectionSpare == 0) {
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
							battle_get_soul().visible = false;
							battle_end_with_text(battle_get_flee_text());
						}
					}
					sfx_play(snd_menuselect);
				}
			
				if (BT_SHIFT_P) {
					battle_set_state(BATTLE_STATE.BUTTON);
					battle_set_menu(BATTLE_MENU.NONE);
					drawMenuText("");
				}
			
				if (_prev_mercy_selection != selectionSpare) sfx_play(snd_menumove);
				break;

			case BATTLE_MENU.ACTION_RESULT:
				battle_get_soul().visible = false;
				if ((!instance_exists(flavorWriter) || flavorWriter.completed) && BT_ENTER_P) {
					battle_complete_action_result();
				}
				break;

			case BATTLE_MENU.ENEMY_DAMAGE:
				battle_execute_once_in_menu(function() {
					battle_get_soul().visible = false;
					battle_set_next_menu(BATTLE_MENU.ENEMY_DEATH);
					battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.ENEMY_DAMAGE);
				});
				break;

			case BATTLE_MENU.ENEMY_DEATH:
				battle_execute_once_in_menu(function() {
					battle_get_soul().visible = false;
					battle_set_state(BATTLE_STATE.TURN_PREPARATION);
					battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.ENEMY_DAMAGE_AFTERMATH);
				});
				break;
		}
		break;

	case BATTLE_STATE.TURN_PREPARATION:
		battle_execute_once_in_state(function() {
			battle_get_soul().visible = true;
			battle_set_next_state(BATTLE_STATE.IN_TURN);
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.TURN_PREPARATION);
		});

		if (method_call(stateConditionToTurn, stateConditionToTurnArgs)) {
			battle_set_state(battle_get_next_state());
		}
		break;

	case BATTLE_STATE.IN_TURN:
		battle_execute_once_in_state(function() {
			battle_get_soul().visible = true;
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.IN_TURN);
		});
		break;

	case BATTLE_STATE.TURN_END:
		battle_execute_once_in_state(function() {
			battle_get_soul().visible = false;
			battle_execute_enemy_event(selectionEnemy, ENEMY_EVENT.TURN_END);
		});
		
		if (state == BATTLE_STATE.TURN_END && !tween_exists(obj_battleboardhandler.id)) {
			battle_set_state(BATTLE_STATE.BUTTON);
		}
		break;

	case BATTLE_STATE.RESULT:
		if (!stateExecutedOnce) {
			battle_set_menu_text(string_ext(resultText, [rewardXp, rewardGold]));
			song_stop(battleSong);

			global.playerEXP += rewardXp;
			global.playerGold += rewardGold;

			battleEnded = true;
			stateExecutedOnce = true;
		}
		else if (instance_exists(flavorWriter) && BT_ENTER_P && flavorWriter.completed) {
			screen_fade(0, 1, 10);
			timer_set(function() { room_goto(global.prevRoom); }, 10, []);
			timer_set(function() { screen_fade(1, 0, 10); }, 11, []);

			battle_set_state(BATTLE_STATE.NONE);
		}
		break;
	case BATTLE_STATE.CUTSCENE:
		if (dx_is_active()) {
			cutsceneStarted = true;

			if (instance_exists(flavorWriter)) {
				if (!flavorWriter.completed && BT_SHIFT_P) {
					flavorWriter.skipText = true;
				}
				else if (flavorWriter.completed && BT_ENTER_P) {
					dx_unpause();
				}
			}
		}
		else if (cutsceneStarted) {
			cutsceneStarted = false;
			if (instance_exists(flavorWriter)) {
				instance_destroy(flavorWriter);
			}
			battle_set_state(battle_get_next_state());
		}
		break;
}