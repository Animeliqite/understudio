function enc_init() {
	global.encounterData = [];
	
	global.encounterData[0] = {
		key: "test_encounter",
		enemies: [
			{ object: obj_battle_enemy_test, spawnPos: undefined }
		],
		music: "battle",
		bgIndex: 0,
		isFleeable: true,
		initialFleeChance: 50,
		handler: obj_mgr_battleenc_parent
	};
}