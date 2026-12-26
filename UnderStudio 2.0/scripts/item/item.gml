/// @description Returns the item ID stored at the given inventory slot.
/// @param {Real} _item_pos Inventory list index.
/// @returns {Enum.ITEM} Item enum ID at that position.
function item_get_id(_item_pos) {
	return ds_list_find_value(global.playerInventory, _item_pos);
}

/// @description Adds an item to the player's inventory by enum/numeric ID or string key.
/// @param {Enum.ITEM|String} _item_id Item enum ID or string key.
function item_add(_item_id) {
	var _index = data_resolve_index(global.itemData, _item_id);
	ds_list_add(global.playerInventory, _index);
}

/// @description Removes the item at the given inventory slot.
/// @param {Real} _item_pos Inventory list index to delete.
function item_remove(_item_pos) {
	ds_list_delete(global.playerInventory, _item_pos);
}

/// @description Returns the display name of an item.
/// @param {Enum.ITEM|String} _item_id Item enum ID or string key.
/// @returns {String} Item display name.
function item_get_name(_item_id) {
	var _index = data_resolve_index(global.itemData, _item_id);
	return global.itemData[_index].name;
}

/// @description Returns the abbreviated display name of an item for compact menus.
/// @param {Enum.ITEM|String} _item_id Item enum ID or string key.
/// @returns {String} Short item display name.
function item_get_short_name(_item_id) {
	var _index = data_resolve_index(global.itemData, _item_id);
	return global.itemData[_index].shortName;
}

/// @description Returns the full data struct for an item.
/// @param {Enum.ITEM|String} _item_id Item enum ID or string key.
/// @returns {Struct} Item data struct including stats and callbacks.
function item_get_info(_item_id) {
	var _index = data_resolve_index(global.itemData, _item_id);
	return global.itemData[_index];
}

/// @description Executes an item's use callback.
/// @param {Real} _item_pos Inventory list index of the item.
/// @param {Bool} [_in_battle] True when used inside the battle item menu.
function item_use(_item_pos, _in_battle = false) {
	var _item_id = item_get_id(_item_pos);
	global.itemData[_item_id].use(_item_pos, _in_battle);
}

/// @description Executes an item's info callback.
/// @param {Real} _item_pos Inventory list index of the item.
function item_info(_item_pos) {
	var _item_id = item_get_id(_item_pos);
	global.itemData[_item_id].info(_item_pos);
}

/// @description Executes an item's destroy/discard callback.
/// @param {Real} _item_pos Inventory list index of the item.
function item_destroy(_item_pos) {
	var _item_id = item_get_id(_item_pos);
	global.itemData[_item_id].destroy(_item_pos);
}

/// @description Equips a weapon by enum/numeric ID or string key.
/// @param {Enum.WEAPON|String} _weapon_id Weapon enum ID or string key to equip.
function weapon_set(_weapon_id) {
	global.playerWeapon = data_resolve_index(global.weaponData, _weapon_id);
}

/// @description Unequips the currently equipped weapon.
function weapon_remove() {
	global.playerWeapon = undefined;
}

/// @description Returns the display name of a weapon.
/// @param {Enum.WEAPON|String|Undefined} _weapon_id Weapon enum ID, string key, or undefined.
/// @returns {String} Weapon display name, or "Nothing" if unequipped.
function weapon_get_name(_weapon_id) {
	if (_weapon_id == undefined) return "Nothing";
	var _index = data_resolve_index(global.weaponData, _weapon_id);
	return global.weaponData[_index].name;
}

/// @description Returns the data struct for a weapon.
/// @param {Enum.WEAPON|String|Undefined} _weapon_id Weapon enum ID, string key, or undefined.
/// @returns {Struct} Weapon data struct, or a default zero-stat struct if unequipped.
function weapon_get_info(_weapon_id) {
	if (_weapon_id == undefined) return { key: undefined, name: "Nothing", strength: 0, price: 0 };
	var _index = data_resolve_index(global.weaponData, _weapon_id);
	return global.weaponData[_index];
}

/// @description Equips an armor piece by enum/numeric ID or string key.
/// @param {Enum.ARMOR|String} _armor_id Armor enum ID or string key to equip.
function armor_set(_armor_id) {
	global.playerArmor = data_resolve_index(global.armorData, _armor_id);
}

/// @description Unequips the currently equipped armor.
function armor_remove() {
	global.playerArmor = undefined;
}

/// @description Returns the display name of an armor piece.
/// @param {Enum.ARMOR|String|Undefined} _armor_id Armor enum ID, string key, or undefined.
/// @returns {String} Armor display name, or "Nothing" if unequipped.
function armor_get_name(_armor_id) {
	if (_armor_id == undefined) return "Nothing";
	var _index = data_resolve_index(global.armorData, _armor_id);
	return global.armorData[_index].name;
}

/// @description Returns the data struct for an armor piece.
/// @param {Enum.ARMOR|String|Undefined} _armor_id Armor enum ID, string key, or undefined.
/// @returns {Struct} Armor data struct, or a default zero-stat struct if unequipped.
function armor_get_info(_armor_id) {
	if (_armor_id == undefined) return { key: undefined, name: "Nothing", strength: 0, price: 0 };
	var _index = data_resolve_index(global.armorData, _armor_id);
	return global.armorData[_index];
}