/// @description Functionality

image_blend = colorBlend;

if (obj_battlehandler.state == BATTLE_STATE.IN_TURN) {
	switch (colorBlend) {
		case c_red:
			basicMovement();
			break;
		case c_blue:
			blueMovement();
			break;
	}

	move_and_collide(dirX, dirY, collideWith);
}
else {
	dirX = 0;
	dirY = 0;
}