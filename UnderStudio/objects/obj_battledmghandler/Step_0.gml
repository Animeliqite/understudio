/// @description Functionality

if (!jumped) {
	if (dmgY <= 0) {
		jumpAmount += 12 / game_get_speed(gamespeed_fps);
		dmgY += jumpAmount;
	}
	else {
		alarm[0] = 1;
		jumped = true;
	}
}