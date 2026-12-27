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

	if (dirX != 0) {
		move_and_collide(dirX, 0, collideWith);
	}
	
	if (dirY != 0) {
		move_and_collide(0, dirY, collideWith);
	}
}
else {
	dirX = 0;
	dirY = 0;
}