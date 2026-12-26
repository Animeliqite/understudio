/// @description The target is not hit on time

var _battle = obj_battlehandler;
_battle.damageAccuracy = 0;

battle_set_menu(battle_get_next_menu());
instance_destroy();