/// @description Returns the display name for a contact entry.
/// @param {Real} _call_id Index into global.callData.
/// @returns {String} Contact name shown in the CELL menu.
function call_get_name(_call_id) {
	return global.callData[_call_id].name;
}

/// @description Executes the callback associated with a contact entry.
/// @param {Real} _call_id Index into global.callData.
function call_execute(_call_id) {
	global.callData[_call_id].callback();
}

/// @description Adds a contact call ID to global.contactList if it isn't already listed.
/// @param {Real} _call_id Index into global.callData.
function call_add(_call_id) {
	if (ds_list_find_index(global.contactList, _call_id) == -1) {
		ds_list_add(global.contactList, _call_id);
	}
}

/// @description Removes a contact call ID from global.contactList.
/// @param {Real} _call_id Index into global.callData.
function call_remove(_call_id) {
	var _index = ds_list_find_index(global.contactList, _call_id);
	if (_index != -1) {
		ds_list_delete(global.contactList, _index);
	}
}

function call_init() {
	global.contactList = ds_list_create();
	global.callData = [];
	
	global.callData[0] = {
		name: "Call Placeholder",
		callback: function() {
			dx_runscene("cutscene_placeholder_0");
		}
	};
}