function dx_init_cmd(){
	dx_cmd_misc();
}

function dx_is_active() {
	return (global.dxInterpreter.state != DiannexInterpreterState.Inactive);
}

function dx_is_paused() {
	return (global.dxInterpreter.state == DiannexInterpreterState.Paused);
}

function dx_getdef(def, key) {
	var _result = global.dxInterpreter.getDefinition(string_concat(def, ".", key));
	
	if (_result == undefined)
		return "UNLOCALIZED";
	else
		return _result;
}

function dx_unpause() {
	global.dxInterpreter.resumeScene();
	
	return true;
}

function dx_pause() {
	global.dxInterpreter.pauseScene();
	
	return true;
}

function dx_runscene(scene) {
	if (instance_exists(obj_player))
		obj_player.canMoveCutscene = false;
	
    global.dxInterpreter.runScene(scene);
	
    return true;
}

function dx_endscene() {
	try {
		global.dxInterpreter.endScene();
		return true;
		
	}
	catch(error){
		show_error(error, false);
	}
}