/// @description Enemy Events

var _obj = id;
switch (enemyEvent) {
	case ENEMY_EVENT.PLAYER_FIGHT:
		break;
	case ENEMY_EVENT.PLAYER_SPARE:
		if (enemySpareable) {
			battle_accumulate_rewards(0, enemyGold);
			var _enemy_index = array_get_index(obj_battlehandler.battleEnemies, id);
			if (_enemy_index != -1) {
				battle_remove_enemy(_enemy_index);
			}
			instance_destroy();
		}
		break;
	case ENEMY_EVENT.ENEMY_DAMAGE:
		break;
	case ENEMY_EVENT.ENEMY_DAMAGE_AFTERMATH:
		timer_set(function() {
			battle_set_state(battle_get_next_state());
		}, 30, []);
		break;
	case ENEMY_EVENT.TURN_PREPARATION:
		break;
}