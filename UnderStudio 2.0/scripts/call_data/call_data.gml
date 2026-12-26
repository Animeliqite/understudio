/// @description Returns the display name for a contact entry.
/// @param {Real|String} _call_id Index into global.callData or string key.
/// @returns {String} Contact name shown in the CELL menu.
function call_get_name(_call_id) {
	var _index = data_resolve_index(global.callData, _call_id);
	return global.callData[_index].name;
}

/// @description Executes the callback associated with a contact entry.
/// @param {Real|String} _call_id Index into global.callData or string key.
function call_execute(_call_id) {
	var _index = data_resolve_index(global.callData, _call_id);
	global.callData[_index].callback();
}

/// @description Adds a contact call entry to global.contactList if it isn't already listed.
/// @param {Real|String} _call_id Index into global.callData or string key.
function call_add(_call_id) {
	var _index = data_resolve_index(global.callData, _call_id);
	if (ds_list_find_index(global.contactList, _index) == -1) {
		ds_list_add(global.contactList, _index);
	}
}

/// @description Removes a contact call entry from global.contactList.
/// @param {Real|String} _call_id Index into global.callData or string key.
function call_remove(_call_id) {
	var _index = data_resolve_index(global.callData, _call_id);
	var _list_pos = ds_list_find_index(global.contactList, _index);
	if (_list_pos != -1) {
		ds_list_delete(global.contactList, _list_pos);
	}
}
function call_init() {
	global.contactList = ds_list_create();
	global.callData = [];
	
	global.callData[0] = {
		key: "placeholder",
		name: "Call Placeholder",
		callback: function() {
			dx_runscene("cutscene_placeholder_0");
		}
	};
}