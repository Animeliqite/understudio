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
			encounterHandler.onButtonSelect(selectionButton);
		}
		break;

	case BATTLE_STATE.PLAYER_ACTION:
		switch (menu) {
			case BATTLE_MENU.ENEMY_SELECTION:
				encounterHandler.onMenuEnemySelection();
				break;

			case BATTLE_MENU.PLAYER_FIGHT:
				encounterHandler.onMenuFight();
				break;

			case BATTLE_MENU.PLAYER_ACT:
				encounterHandler.onMenuAct();
				break;

			case BATTLE_MENU.PLAYER_ITEM:
				encounterHandler.onMenuItem();
				break;

			case BATTLE_MENU.PLAYER_MERCY:
				encounterHandler.onMenuMercy();
				break;
			
			case BATTLE_MENU.BUTTON_OPTIONS:
				encounterHandler.onMenuButtonOptions();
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
			battle_increase_flee_chance();
		});
		
		if (state == BATTLE_STATE.TURN_END && !tween_exists(obj_battleboardhandler.id)) {
			battle_set_state(BATTLE_STATE.BUTTON);
		}
		break;

	case BATTLE_STATE.RESULT:
		if (!stateExecutedOnce) {
			var _end_text = "";
			var _is_instant = false;

			if (resultText != "") {
				_end_text = string_ext(resultText, [rewardXp, rewardGold]);
				_is_instant = true;

				if (rewardXp > 0 || rewardGold > 0) {
					global.playerGold += rewardGold;
					if (player_add_exp(rewardXp)) {
						_end_text += $"\n{dx_getdef("ui_battle", "battle_end_levelup")}";
						sfx_play(snd_levelup);
					}
				}

				resultText = "";
			}
			else {
				_end_text = battle_grant_rewards(rewardXp, rewardGold);
			}

			battle_set_menu_text(_end_text, _is_instant);
			song_stop(battleSong);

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