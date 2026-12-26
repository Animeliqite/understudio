/// @description Default heal, remove, and cutscene callback for consumable items.
/// @param {Struct} _item_data Item data struct invoking this callback.
/// @param {Real} _item_pos Inventory list index to remove after use.
/// @param {Bool} [_in_battle] True when used inside the battle item menu.
function item_default_use(_item_data, _item_pos, _in_battle = false) {
	var _heal_amount = min(_item_data.hp, global.playerHP._max - global.playerHP._curr);
	global.playerHP._curr += _heal_amount;
	item_remove(_item_pos);

	if (_in_battle) {
		battle_run_cutscene("cutscene_placeholder_0", BATTLE_STATE.TURN_PREPARATION);
	}
	else {
		dx_runscene("cutscene_placeholder_0");
	}
}

/// @description Default inspect cutscene callback for items.
/// @param {Struct} _item_data Item data struct invoking this callback.
/// @param {Real} _item_pos Inventory list index of the item.
function item_default_info(_item_data, _item_pos) {
	dx_runscene("cutscene_placeholder_0");
}

/// @description Default discard callback that removes non-special items and plays a cutscene.
/// @param {Struct} _item_data Item data struct invoking this callback.
/// @param {Real} _item_pos Inventory list index to remove when discarded.
function item_default_destroy(_item_data, _item_pos) {
	if (!_item_data.special) {
		item_remove(_item_pos);
	}
	dx_runscene("cutscene_placeholder_0");
}

function item_init() {
	// ITEMS
	global.itemData = [];
	
	global.itemData[ITEM.MONSTER_CANDY] = {
		key: "monstercandy",
		name: "Monster Candy",
		shortName: "MnstrCndy",
		hp: 10,
		special: false,
		price: 3,
		use: function(_item_pos, _in_battle = false) {
			item_default_use(self, _item_pos, _in_battle);
		},
		info: function(_item_pos) {
			item_default_info(self, _item_pos);
		},
		destroy: function(_item_pos) {
			item_default_destroy(self, _item_pos);
		}
	};
	
	global.itemData[ITEM.BUTTERSCOTCH_PIE] = {
		key: "butterscotch_pie",
		name: "Butterscotch Pie",
		shortName: "ButtsPie",
		hp: 100,
		special: false,
		price: 10,
		use: function(_item_pos, _in_battle = false) {
			item_default_use(self, _item_pos, _in_battle);
		},
		info: function(_item_pos) {
			item_default_info(self, _item_pos);
		},
		destroy: function(_item_pos) {
			item_default_destroy(self, _item_pos);
		}
	};
	
	// WEAPONS
	global.weaponData = [];
	
	global.weaponData[WEAPON.STICK] = {
		key: "stick",
		name: "Stick",
		strength: 0,
		price: 3
	};
	
	global.weaponData[WEAPON.TOY_KNIFE] = {
		key: "toyknife",
		name: "Toy Knife",
		strength: 2,
		price: 5
	};
	
	global.armorData = [];
	global.armorData[ARMOR.BANDAGE] = {
		key: "bandage",
		name: "Bandage",
		strength: 0,
		price: 3
	};
	
	global.armorData[ARMOR.FADED_RIBBON] = {
		key: "faded_ribbon",
		name: "Faded Ribbon",
		strength: 2,
		price: 5
	};
}