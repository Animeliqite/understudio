#macro BORDER_BASE_WIDTH 960
#macro BORDER_BASE_HEIGHT 540
#macro GAME_BASE_WIDTH 640
#macro GAME_BASE_HEIGHT 480

/// @description Returns whether borders should currently be active in the present window mode.
/// @returns {Bool} True if borders are enabled and allowed in the current mode.
function border_is_active() {
	return global.border && (!global.borderFullscreenOnly || window_get_fullscreen());
}

/// @description Resizes the game window to match the active border state when windowed.
/// @param {Real} [_center_delay_frames] Frames to wait before calling window_center() (0 centers immediately).
function border_update_window_size(_center_delay_frames = 2) {
	if (window_get_fullscreen()) {
		return;
	}

	var _active = border_is_active();
	var _target_w = _active ? BORDER_BASE_WIDTH : GAME_BASE_WIDTH;
	var _target_h = _active ? BORDER_BASE_HEIGHT : GAME_BASE_HEIGHT;

	if (window_get_width() != _target_w || window_get_height() != _target_h) {
		window_set_size(_target_w, _target_h);
		if (_center_delay_frames > 0) {
			global.borderCenterTimer = _center_delay_frames;
		}
		else {
			window_center();
		}
	}
}

/// @description Enables or disables console borders, resizes the window if needed, and saves to settings.ini.
/// @param {Bool} _enabled True to enable borders, false to disable them.
function border_set_enabled(_enabled) {
	var _was_active = border_is_active();
	global.gameSettings.border = _enabled;
	global.border = _enabled;
	settings_save();

	if (_was_active != border_is_active()) {
		border_update_window_size(2);
	}
}

/// @description Toggles console borders on or off and saves the setting.
/// @returns {Bool} The updated border enabled state.
function border_toggle() {
	border_set_enabled(!global.border);
	return global.border;
}

/// @description Sets whether borders only appear in fullscreen, resizes the window if needed, and saves to settings.ini.
/// @param {Bool} _enabled True to restrict borders to fullscreen, false to allow them in windowed mode too.
function border_set_fullscreen_only(_enabled) {
	var _was_active = border_is_active();
	global.gameSettings.borderFullscreenOnly = _enabled;
	global.borderFullscreenOnly = _enabled;
	settings_save();

	if (_was_active != border_is_active()) {
		border_update_window_size(2);
	}
}

/// @description Toggles whether borders only appear in fullscreen and saves the setting.
/// @returns {Bool} The updated fullscreen-only state.
function border_toggle_fullscreen_only() {
	border_set_fullscreen_only(!global.borderFullscreenOnly);
	return global.borderFullscreenOnly;
}

/// @description Tracks fullscreen exits, centers resized windows, and advances border fade transitions.
function border_update() {
	var _is_fullscreen = window_get_fullscreen();
	if (_is_fullscreen != global.borderPrevFullscreen) {
		global.borderPrevFullscreen = _is_fullscreen;
		if (_is_fullscreen) {
			global.borderCenterTimer = -1;
		}
		else {
			border_update_window_size(10);
		}
	}

	if (global.borderCenterTimer > 0) {
		global.borderCenterTimer--;
		if (global.borderCenterTimer == 0) {
			global.borderCenterTimer = -1;
			if (!window_get_fullscreen()) {
				window_center();
			}
		}
	}

	if (global.borderFadeSpeed <= 0) {
		return;
	}

	if (global.borderFadingOut) {
		global.borderOpacities.current -= global.borderFadeSpeed;
		if (global.borderOpacities.current <= 0) {
			global.borderSprites.current = undefined;
			global.borderOpacities.current = 0;
			global.borderFadeSpeed = 0;
			global.borderFadingOut = false;
		}
	}
	else if (global.borderSprites.next != undefined) {
		global.borderOpacities.next += global.borderFadeSpeed;
		if (global.borderOpacities.next >= 1) {
			global.borderSprites.current = global.borderSprites.next;
			global.borderSprites.next = undefined;
			global.borderOpacities.current = 1;
			global.borderOpacities.next = 0;
			global.borderFadeSpeed = 0;
		}
	}
	else if (global.borderSprites.current != undefined && global.borderOpacities.current < 1) {
		global.borderOpacities.current += global.borderFadeSpeed;
		if (global.borderOpacities.current >= 1) {
			global.borderOpacities.current = 1;
			global.borderFadeSpeed = 0;
		}
	}
}

/// @description Draws the current and transitioning border sprites stretched to the fitted frame.
/// @param {Real} _x Left edge of the border rectangle.
/// @param {Real} _y Top edge of the border rectangle.
/// @param {Real} _width Width of the border rectangle in pixels.
/// @param {Real} _height Height of the border rectangle in pixels.
function border_draw(_x, _y, _width, _height) {
	if (!border_is_active()) {
		return;
	}

	if (global.borderSprites.current != undefined && global.borderOpacities.current > 0) {
		draw_sprite_stretched_ext(global.borderSprites.current, 0, _x, _y, _width, _height, c_white, global.borderOpacities.current);
	}

	if (global.borderSprites.next != undefined && global.borderOpacities.next > 0) {
		draw_sprite_stretched_ext(global.borderSprites.next, 0, _x, _y, _width, _height, c_white, global.borderOpacities.next);
	}
}