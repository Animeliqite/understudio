/// @description Initialize

moveSpeed = 3;
collideWith = obj_solidparent;

// Blue soul physics
gravityForce = 0.25;
jumpSpeed = -6;
maxFallSpeed = 7;

dirX = 0;
dirY = 0;
colorBlend = c_red;
image_index = 0;
image_speed = 0;
image_blend = colorBlend;

/// @description Handles 4-directional red soul movement.
basicMovement = function() {
	var _modifier = (BT_SHIFT ? 0.5 : 1);

	dirX = moveSpeed * (BT_RIGHT ? 1 : -1) * _modifier;
	dirY = moveSpeed * (BT_UP ? -1 : 1) * _modifier;

	if (!BT_LEFT && !BT_RIGHT) dirX = 0;
	if (!BT_UP && !BT_DOWN) dirY = 0;
}

/// @description Handles blue soul horizontal movement, gravity, and variable-height jumping.
blueMovement = function() {
	var _modifier = (BT_SHIFT ? 0.5 : 1);

	dirX = moveSpeed * (BT_RIGHT ? 1 : -1) * _modifier;
	if (!BT_LEFT && !BT_RIGHT) dirX = 0;

	var _on_ground = place_meeting(x, y + 1, collideWith);

	if (_on_ground) {
		if (dirY > 0) dirY = 0;
		if (BT_UP) dirY = jumpSpeed;
	}
	else {
		if (dirY < 0 && !BT_UP) {
			dirY *= 0.5;
		}
		dirY = min(dirY + gravityForce, maxFallSpeed);
	}
}

/// @description Gives the soul a pair of long legs with heels and moves it towards the left edge of the screen.
flee = function () {
	sfx_play(snd_escaped);
	instance_create_depth(x, y, depth, obj_battleheart_gtfo);
	visible = false;
}