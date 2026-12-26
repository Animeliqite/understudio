/// @description Initializes the EXP threshold table and syncs global.playerNEXT.
function player_level_init() {
	global.playerExpThresholds = [
		0,     // Unused (index 0)
		0,     // LV 1
		10,    // LV 2
		30,    // LV 3
		70,    // LV 4
		120,   // LV 5
		200,   // LV 6
		300,   // LV 7
		500,   // LV 8
		800,   // LV 9
		1200,  // LV 10
		1700,  // LV 11
		2500,  // LV 12
		3500,  // LV 13
		5000,  // LV 14
		7000,  // LV 15
		10000, // LV 16
		15000, // LV 17
		25000, // LV 18
		50000, // LV 19
		99999  // LV 20
	];

	global.playerNEXT = player_get_next_exp();
}

/// @description Returns the total EXP required to reach the next level, or 0 at max LV.
/// @param {Real} _level Current player level.
/// @returns {Real} EXP threshold for the next level.
function player_get_next_exp_threshold(_level) {
	var _next_level = _level + 1;
	if (_next_level >= array_length(global.playerExpThresholds)) {
		return 0;
	}
	return global.playerExpThresholds[_next_level];
}

/// @description Returns the remaining EXP needed to reach the next level.
/// @returns {Real} Remaining EXP required, clamped to 0.
function player_get_next_exp() {
	var _threshold = player_get_next_exp_threshold(global.playerLV);
	if (_threshold <= 0) {
		return 0;
	}
	return max(0, _threshold - global.playerEXP);
}

/// @description Updates max HP, AT, and DF based on global.playerLV.
function player_apply_level_stats() {
	var _lv = global.playerLV;
	global.playerHP._max = (_lv >= 20) ? 99 : 16 + (_lv * 4);
	global.playerAT = 8 + (_lv * 2);
	global.playerDF = 9 + ceil(_lv / 4);
	global.playerHP._curr = min(global.playerHP._curr, global.playerHP._max);
}

/// @description Adds EXP, updates global.playerNEXT, and processes level ups.
/// @param {Real} _amount EXP amount to award.
/// @returns {Bool} True if the player gained at least one level.
function player_add_exp(_amount) {
	global.playerEXP += _amount;

	var _leveled_up = false;
	var _max_level = array_length(global.playerExpThresholds) - 1;

	while (global.playerLV < _max_level) {
		var _needed = global.playerExpThresholds[global.playerLV + 1];
		if (global.playerEXP >= _needed) {
			global.playerLV++;
			_leveled_up = true;
		}
		else {
			break;
		}
	}

	global.playerNEXT = player_get_next_exp();

	if (_leveled_up) {
		player_apply_level_stats();
	}

	return _leveled_up;
}