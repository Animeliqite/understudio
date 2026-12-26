function camera_is_on_top() {
	var cam = obj_camerahandler;
	return cam.posCenterY > cam.currTarget.y ? true : false;
}

function camera_set_target(target = noone) {
	obj_camerahandler.currTarget = target;
}

function camera_set_scale(_scaleX, _scaleY) {
	obj_camerahandler.camScaleX = _scaleX;
	obj_camerahandler.camScaleY = _scaleY;
}

function camera_set_pos(_posX, _posY) {
	obj_camerahandler.posX = _posX;
	obj_camerahandler.posY = _posY;
}

function camera_move_pos_to(posXTo, posYTo, tween = "linear", seconds = 1, relative = false, delay = 0) {
	obj_camerahandler.currTarget = noone;
	execute_tween(obj_camerahandler, "posCenterX", posXTo, "linear", seconds, relative, delay);
	execute_tween(obj_camerahandler, "posCenterY", posYTo, "linear", seconds, relative, delay);
}