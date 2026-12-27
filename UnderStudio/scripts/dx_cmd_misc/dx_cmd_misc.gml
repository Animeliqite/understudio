function dx_cmd_misc(){
	global.dxInterpreter.registerFunction("wait", function (frames) {
		obj_gamehandler.dxWaitTimer = frames;
		global.dxInterpreter.pauseScene();
	});
	global.dxInterpreter.registerFunction("setChoiceMode", function (mode) {
		switch (mode) {
			case "legacy": choice_set_mode(CHOICE_MODE.LEGACY); break;
			case "deltarune": choice_set_mode(CHOICE_MODE.DELTARUNE); break;
		}
	});
	global.dxInterpreter.registerFunction("objectFaceTo", function (object, dir) {
		variable_instance_set(asset_get_index(object), "currDir", dir);
	});
	global.dxInterpreter.registerFunction("runIntroText", function (text) {
		if (instance_exists(obj_introhandler)) {
			with (obj_introhandler) {
				if (state == 0) {
					writer = instance_create_depth(0, 0, 0, obj_textwriter);
					writer.setText(text + "[pause:3]");
					writer.voice = [snd_alternatevoice];
					writer.textSpeed = 1;
					writer.drawText = false;
					writer.skippable = false;
					dx_pause();
				} else throw "Intro state is not zero";
			}
		} else throw "Intro instance doesn't exist.";
	});
	global.dxInterpreter.registerFunction("encounterStart", function (obj, encID, encExc = true, encAnim = true, encFast = false, encStyle = "normal") {
		encounter_start(obj, encID, encExc, encAnim, encFast, encStyle);
	});
}