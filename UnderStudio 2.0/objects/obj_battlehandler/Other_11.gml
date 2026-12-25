/// @description Initialize Everything

enum BATTLE_STATE {
	BUTTON,
	PLAYER_ACTION,
	DIALOGUE,
	TURN_PREPARATION,
	IN_TURN,
	TURN_END,
	RESULT,
	CUSTOM,
	CUTSCENE,
	NONE
}

enum BATTLE_STATE_CONDITION {
	TO_TURN
}

enum BATTLE_MENU {
	NONE,
	ENEMY_SELECTION,
	PLAYER_FIGHT,
	PLAYER_ACT,
	PLAYER_ITEM,
	PLAYER_MERCY,
	ACTION_RESULT,
	ENEMY_DAMAGE,
	ENEMY_DEATH
}

enum ENEMY_EVENT {
	PLAYER_FIGHT,
	PLAYER_ACT,
	PLAYER_SPARE,
	PLAYER_FLEE,
	ENEMY_DAMAGE,
	ENEMY_DAMAGE_AFTERMATH,
	TURN_PREPARATION,
	IN_TURN,
	TURN_END
}

enum BATTLE_BUTTON {
	FIGHT,
	ACT,
	ITEM,
	MERCY,
	_SIZE = 4
}

battleEnemies = battle_retrieve_enemies();

instance_create_depth(32, 432, 0, obj_battlebutton_fight);
instance_create_depth(185, 432, 0, obj_battlebutton_act);
instance_create_depth(345, 432, 0, obj_battlebutton_item);
instance_create_depth(500, 432, 0, obj_battlebutton_mercy);
instance_create_depth(500, 432, 0, obj_battleboardhandler);
instance_create_depth(500, 432, 0, obj_battleuihandler);
instance_create_depth(320, 240, -300, obj_battleheart);