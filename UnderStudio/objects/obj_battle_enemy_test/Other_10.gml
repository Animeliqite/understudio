/// @description Enemy Events

var _obj = id;
var bt = obj_battlehandler;

switch (enemyEvent) {
	case ENEMY_EVENT.PLAYER_FIGHT:
		instance_create_depth(0, 0, -2000, global.battleFightTargetObj);
		break;
	case ENEMY_EVENT.PLAYER_ACT:
		switch (selectedActionID) {
			case 0:
				battle_set_action_result($"* {enemyName} - ATK {enemyATK} DEF {enemyDEF}\n* Doesn't look dangerous.");
				break;
			case 1:
				enemySpareable = true;
				battle_set_action_result($"* You talk to {enemyName}.\n* It seems ready to listen.");
				break;
		}
		break;
	case ENEMY_EVENT.PLAYER_SPARE:
		if (enemySpareable)
			_completeSpare();
		break;
	case ENEMY_EVENT.ENEMY_DAMAGE:
		var dmg_taken = battle_calculate_dmg(bt.damageAccuracy);
		
		if (dmg_taken > 0) {
			shake_object(id, 16, 0, false, false, 1, 1);
			sfx_play(snd_battle_enemy_hurt);
			sprite_index = _obj.enemyHurtSprite;
		}
		
		with (instance_create_depth(x, y - (sprite_height / 2), -2000, obj_battledmghandler)) {
			barWidth = 140;
			dmgAmount = dmg_taken;
			hpOld = _obj.enemyHP;
			hpMax = _obj.enemyHPMax;
		}
		
		enemyHP -= dmg_taken;
		break;
	case ENEMY_EVENT.ENEMY_DAMAGE_AFTERMATH:
		sprite_index = _obj.enemyIdleSprite;
		
		if (enemyHP < 0) {
			sfx_play(snd_battle_enemy_vaporize);
			battle_remove_enemy(battle_get_selected_enemy());
			battle_accumulate_rewards(enemyXP, enemyGold);
			
			with (instance_create_depth(x, y, depth, obj_battlevaporhandler)) {
				sprite = _obj.enemyHurtSprite;
				dust_alt = false;
				xscale = 2;
				yscale = 2;
			}
			
			instance_destroy();
		}
		break;
	case ENEMY_EVENT.TURN_PREPARATION:
		var _choice = dx_getdef("bt_placeholder", $"test_monster_speech_{irandom(2)}");
		var _speech = battle_create_speechbubble(x + 80, y - 180, _choice, 200, 80);
		battle_update_board(320, 320, 120, 50);
		battle_center_soul_pos();
		
		// If the monster's speech is finished, we'll be inside a turn
		battle_set_state_condition(BATTLE_STATE_CONDITION.TO_TURN, function (speech) {
			if (!instance_exists(speech))
				return true;
		}, [_speech]);
		break;
	case ENEMY_EVENT.IN_TURN:
		timer_set(function () {
			if (obj_battlehandler.state == BATTLE_STATE.IN_TURN) {
				battle_set_state(BATTLE_STATE.TURN_END);
			}
		}, 90, []);
		break;
	case ENEMY_EVENT.TURN_END:
		var _choice = dx_getdef("bt_placeholder", $"flavor_text_rand_{irandom(2)}");
		battle_set_flavor_text(_choice);
		battle_reset_board();
		break;
}