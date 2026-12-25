/// @description Initialize

enemyName = "Test Monster";
enemyHP = 100;
enemyHPMax = 100;
enemyATK = 0;
enemyDEF = 0;
enemyXP = 5;
enemyGold = 5;
enemySpareable = false;
enemyIsSpared = false;
selectedActionID = 0;

enemyEvent = undefined;

enemyIdleSprite = undefined;
enemyHurtSprite = undefined;

enemyActions = {
	actionNames: ["Check", "Talk"],
	actionFuncIDs: [0, 1]
}

/// @description Triggers User Event 0 on this enemy for the given battle event.
/// @param {Enum.ENEMY_EVENT} _event Battle event to execute.
executeEnemyEvent = function(_event) {
	enemyEvent = _event;
	event_user(0);
}

/// @description Removes this enemy, spawns its spare vapor effect, and destroys the instance.
_completeSpare = function() {
	var _spared_index = array_get_index(obj_battlehandler.battleEnemies, id);
	if (_spared_index != -1) {
		battle_remove_enemy(_spared_index);
	}
	
	sfx_play(snd_battle_enemy_vaporize);
	battle_accumulate_rewards(0, enemyGold);

	repeat (5) {
		instance_create_depth(x - 32 + random(64), y - (sprite_height / 2) - 32 + random(64), depth, obj_battle_part_dustcloud);
	}
	
	enemyIsSpared = true;
}