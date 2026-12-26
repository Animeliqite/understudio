/// @description Returns the encounter data struct for a numeric ID or string key.
/// @param {Real|String} [_encounter_id] Encounter index or string key; defaults to global.encounterID.
/// @returns {Struct} Encounter configuration struct.
function battle_get_encounter_data(_encounter_id = global.encounterID) {
	var _index = data_resolve_index(global.encounterData, _encounter_id);
	return global.encounterData[_index];
}

/// @description Spawns the encounter's enemies using its encounter handler.
/// @returns {Array<Id.Instance>} Array of spawned enemy instances.
function battle_retrieve_enemies() {
	return obj_battlehandler.encounterHandler.spawnEnemies(battle_get_encounter_data());
}

/// @description Displays text in the battle text box using the current speaker settings.
/// @param {String} _text Text to display.
/// @param {Bool} [_instant] If true, skips the typewriter animation and shows all text immediately.
function battle_set_menu_text(_text, _instant = false) {
	with (obj_battlehandler) {
		flavorText = _text;
		flavorFace = global.speakers.GetSpeakerData(flavorSpeaker, "Face");
		flavorVoice = global.speakers.GetSpeakerData(flavorSpeaker, "Voice");
		flavorFont = global.speakers.GetSpeakerData(flavorSpeaker, "Font");

		event_user(0);

		if (_instant && instance_exists(flavorWriter)) {
			with (flavorWriter) {
				skipText = true;
			}
		}
	}
}

/// @description Sets the base flavor text restored whenever control returns to the battle buttons.
/// @param {String} _text Flavor text to show on subsequent player turns.
/// @param {Bool} [_update_now] If true, immediately updates the text currently shown in the box.
function battle_set_flavor_text(_text, _update_now = false) {
	with (obj_battlehandler) {
		defaultFlavorText = _text;
		if (_update_now) {
			battle_set_menu_text(_text);
		}
	}
}

/// @description Runs a callback once for the current battle state.
/// @param {Function} _function Callback to execute once.
function battle_execute_once_in_state(_function) {
	var _bt = obj_battlehandler;

	if (!_bt.stateExecutedOnce) {
		_bt.stateExecutedOnce = true;
		_function();
	}
}

/// @description Runs a callback once for the current battle menu state.
/// @param {Function} _function Callback to execute once.
function battle_execute_once_in_menu(_function) {
	var _bt = obj_battlehandler;

	if (!_bt.menuExecutedOnce) {
		_bt.menuExecutedOnce = true;
		_function();
	}
}

/// @description Triggers an event on a specific enemy in the encounter.
/// @param {Real} _enemy_no Index of the enemy in battleEnemies.
/// @param {Enum.ENEMY_EVENT} _event Enemy event to execute.
function battle_execute_enemy_event(_enemy_no, _event) {
	var _enemy = obj_battlehandler.battleEnemies[_enemy_no];

	if (instance_exists(_enemy)) {
		_enemy.executeEnemyEvent(_event);
	}
}

/// @description Creates and configures an enemy speech bubble instance.
/// @param {Real} _x Horizontal position.
/// @param {Real} _y Vertical position.
/// @param {String} _text Text to display in the bubble.
/// @param {Real} _width Bubble width.
/// @param {Real} _height Bubble height.
/// @returns {Id.Instance} The created speech bubble instance.
function battle_create_speechbubble(_x, _y, _text, _width, _height) {
	var _speech_bubble = instance_create_depth(_x, _y, 0, obj_battlespeechbubblehandler);
	_speech_bubble.writer_text = _text;
	_speech_bubble.width = _width;
	_speech_bubble.height = _height;

	return _speech_bubble;
}

/// @description Adds EXP and GOLD to the pending encounter rewards.
/// @param {Real} _xp EXP to add.
/// @param {Real} _gold GOLD to add.
function battle_accumulate_rewards(_xp, _gold) {
	with (obj_battlehandler) {
		rewardXp += _xp;
		rewardGold += _gold;
	}
}

/// @description Rolls against the encounter's fleeability and current flee chance.
/// @returns {Bool} True if fleeing succeeds, false otherwise.
function battle_try_flee() {
	var _bt = obj_battlehandler;
	if (!_bt.isFleeable) {
		return false;
	}
	return random(100) < _bt.fleeChance;
}

/// @description Increases the current battle flee chance up to 100%.
/// @param {Real} [_amount] Percentage points to add.
function battle_increase_flee_chance(_amount = obj_battlehandler.fleeChanceIncrement) {
	obj_battlehandler.fleeChance = clamp(obj_battlehandler.fleeChance + _amount, 0, 100);
}

/// @description Removes an enemy from the active encounter list and clamps selectionEnemy.
/// @param {Real} _enemy_no Index of the enemy to remove.
function battle_remove_enemy(_enemy_no) {
	with (obj_battlehandler) {
		array_delete(battleEnemies, _enemy_no, 1);
		var _remaining = array_length(battleEnemies);
		selectionEnemy = (_remaining > 0) ? clamp(selectionEnemy, 0, _remaining - 1) : 0;
	}
}

/// @description Checks whether at least one enemy remains in battle.
/// @returns {Bool} True if battleEnemies is not empty.
function battle_enemy_exists() {
	return array_length(obj_battlehandler.battleEnemies) != 0;
}

/// @description Gets the index of the currently selected enemy.
/// @returns {Real} Selected enemy index.
function battle_get_selected_enemy() {
	return obj_battlehandler.selectionEnemy;
}

/// @description Switches the battle state and resets its one-shot guard.
/// @param {Enum.BATTLE_STATE} _state Target battle state.
function battle_set_state(_state) {
	with (obj_battlehandler) {
		self.state = _state;
		stateExecutedOnce = false;
	}
}

/// @description Stores the next battle state to transition into.
/// @param {Enum.BATTLE_STATE} _state Upcoming battle state.
function battle_set_next_state(_state) {
	with (obj_battlehandler) {
		stateNext = _state;
	}
}

/// @description Retrieves the queued next battle state.
/// @returns {Enum.BATTLE_STATE|Undefined} Queued battle state.
function battle_get_next_state() {
	return obj_battlehandler.stateNext;
}

/// @description Switches the battle menu state and resets its one-shot guard.
/// @param {Enum.BATTLE_MENU} _menu Target battle menu.
function battle_set_menu(_menu) {
	with (obj_battlehandler) {
		self.menu = _menu;
		menuExecutedOnce = false;
	}
}

/// @description Freezes battle UI and input by clearing menu text and switching to BATTLE_STATE.NONE.
function battle_lock_none() {
	with (obj_battlehandler) {
		drawMenuText("");
		highlightButtons = false;
		battle_get_soul().visible = false;
		if (instance_exists(flavorWriter)) {
			instance_destroy(flavorWriter);
		}
		battle_set_menu(BATTLE_MENU.NONE);
		battle_set_state(BATTLE_STATE.NONE);
	}
}

/// @description Locks the battle UI, runs a cutscene, and queues the state to enter afterward.
/// @param {String} _scene_name Cutscene identifier passed to dx_runscene.
/// @param {Enum.BATTLE_STATE} [_next_state] State to transition into once the cutscene ends.
function battle_run_cutscene(_scene_name, _next_state = BATTLE_STATE.TURN_PREPARATION) {
	with (obj_battlehandler) {
		drawMenuText("");
		highlightButtons = false;
		battle_get_soul().visible = false;
		if (instance_exists(flavorWriter)) {
			instance_destroy(flavorWriter);
		}
		cutsceneStarted = false;
		battle_set_next_state(_next_state);
		battle_set_menu(BATTLE_MENU.NONE);
		battle_set_state(BATTLE_STATE.CUTSCENE);
	}
	dx_runscene(_scene_name);
}

/// @description Displays post-action result text and optionally runs a callback when confirmed.
/// @param {String} _text Action result text to display.
/// @param {Function|Undefined} [_completion] Optional callback invoked when the player confirms the text.
function battle_set_action_result(_text, _completion = undefined) {
	with (obj_battlehandler) {
		drawMenuText("");
		highlightButtons = false;
		battle_get_soul().visible = false;
		actionResultCompletion = _completion;
		battle_set_menu(BATTLE_MENU.ACTION_RESULT);
		battle_set_menu_text(_text);
	}
}

/// @description Finishes the current action result text and advances to the callback or enemy turn.
function battle_complete_action_result() {
	with (obj_battlehandler) {
		if (instance_exists(flavorWriter)) {
			instance_destroy(flavorWriter);
		}

		var _completion = actionResultCompletion;
		actionResultCompletion = undefined;
		if (_completion != undefined) {
			method_call(_completion, []);
		}
		else {
			battle_set_state(BATTLE_STATE.TURN_PREPARATION);
		}
	}
}

/// @description Awards battle EXP/GOLD and returns the victory reward string.
/// @param {Real} _exp EXP earned in this battle.
/// @param {Real} _gold Gold earned in this battle.
/// @returns {String} Formatted battle victory text.
function battle_grant_rewards(_exp, _gold) {
	global.playerGold += _gold;
	var _leveled_up = player_add_exp(_exp);

	var _reward_text = string_ext(dx_getdef("ui_battle", "battle_end_won"), [_exp, _gold]);
	if (_leveled_up) {
		_reward_text += $"\n{dx_getdef("ui_battle", "battle_end_levelup")}";
		sfx_play(snd_levelup);
	}

	return _reward_text;
}

/// @description Returns an Undertale flee message, or the reward summary if EXP or GOLD were earned.
/// @returns {String} Flee result text with optional string_ext placeholders.
function battle_get_flee_text() {
	if (obj_battlehandler.rewardXp > 0 || obj_battlehandler.rewardGold > 0) {
		return dx_getdef("ui_battle", "battle_end_won_fled");
	}

	var _roll = round(random(20));
	if (_roll == 0 || _roll == 1) return dx_getdef("ui_battle", "flee_msg_0");
	if (_roll == 2) return dx_getdef("ui_battle", "flee_msg_1");
	if (_roll == 3) return dx_getdef("ui_battle", "flee_msg_2");
	return dx_getdef("ui_battle", "flee_msg_3");
}

/// @description Checks whether at least one active enemy can be spared.
/// @returns {Bool} True if any enemy in battleEnemies has enemySpareable set to true.
function battle_has_spareable_enemy() {
	var _enemies = obj_battlehandler.battleEnemies;
	for (var _i = 0; _i < array_length(_enemies); _i++) {
		if (instance_exists(_enemies[_i]) && _enemies[_i].enemySpareable) {
			return true;
		}
	}
	return false;
}

/// @description Ends the encounter with a custom result message.
/// @param {String} _text Result message displayed in BATTLE_STATE.RESULT.
function battle_end_with_text(_text) {
	with (obj_battlehandler) {
		resultText = _text;
		battleEnded = true;
		battle_set_state(BATTLE_STATE.RESULT);
	}
}

/// @description Stores the next battle menu to transition into.
/// @param {Enum.BATTLE_MENU} _menu Upcoming battle menu.
function battle_set_next_menu(_menu) {
	with (obj_battlehandler) {
		menuNext = _menu;
	}
}

/// @description Retrieves the queued next battle menu.
/// @returns {Enum.BATTLE_MENU|Undefined} Queued battle menu.
function battle_get_next_menu() {
	return obj_battlehandler.menuNext;
}

/// @description Updates the battle board position and dimensions.
/// @param {Real} _x Center X position.
/// @param {Real} _y Center Y position.
/// @param {Real} _w Half-width.
/// @param {Real} _h Half-height.
/// @returns {Any} Return value from obj_battleboardhandler.updatePosition.
function battle_update_board(_x, _y, _w, _h) {
	return obj_battleboardhandler.updatePosition(_x, _y, _w, _h);
}

/// @description Updates the battle board position and dimensions to their original ones.
function battle_reset_board() {
	return battle_update_board(320, 320, 283, 65);
}

/// @description Gets the battle soul object asset.
/// @returns {Asset.GMObject} The obj_battleheart object.
function battle_get_soul() {
	return obj_battleheart;
}

/// @description Moves the battle soul to the center of the battle board.
function battle_center_soul_pos() {
	if (instance_exists(battle_get_soul())) {
		obj_battleheart.x = obj_battleboardhandler._x;
		obj_battleheart.y = obj_battleboardhandler._y;
	}
}

/// @description Assigns a predicate function and arguments for a battle state transition condition.
/// @param {Enum.BATTLE_STATE_CONDITION} _condition_type Condition slot to configure.
/// @param {Function} _func Predicate returning a boolean.
/// @param {Array} _func_args Arguments passed to _func via method_call.
function battle_set_state_condition(_condition_type, _func, _func_args) {
	switch (_condition_type) {
		case BATTLE_STATE_CONDITION.TO_TURN:
			obj_battlehandler.stateConditionToTurn = _func;
			obj_battlehandler.stateConditionToTurnArgs = _func_args;
			break;
	}
}

/// @description Calculates battle damage based on current player stats.
/// @param {Real} _dmg Base damage multiplier.
/// @returns {Real} Calculated integer damage.
function battle_calculate_dmg(_dmg) {
	return floor((global.playerAT + global.playerATWeapon + floor(median(10, global.playerHP._max, 90) - 10) / 10) * _dmg);
}