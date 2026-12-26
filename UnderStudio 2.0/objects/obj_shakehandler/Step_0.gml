/// @description Update target shake offset

if (shake_active && instance_exists(shake_target)) {
	var _sx = 0;
	var _sy = 0;

	if (shake_curr_x > 0) {
		if (shake_random_x) {
			_sx = random_range(-shake_curr_x, shake_curr_x);
		}
		else {
			_sx = shake_dir_x * shake_curr_x;
			shake_dir_x *= -1;
		}
		shake_curr_x = max(0, shake_curr_x - shake_decrease_x);
	}

	if (shake_curr_y > 0) {
		if (shake_random_y) {
			_sy = random_range(-shake_curr_y, shake_curr_y);
		}
		else {
			_sy = shake_dir_y * shake_curr_y;
			shake_dir_y *= -1;
		}
		shake_curr_y = max(0, shake_curr_y - shake_decrease_y);
	}

	shake_target.x = target_init_x + _sx;
	shake_target.y = target_init_y + _sy;

	if (shake_curr_x <= 0 && shake_curr_y <= 0) {
		shake_active = false;
		shake_target.x = target_init_x;
		shake_target.y = target_init_y;
		instance_destroy();
	}
}