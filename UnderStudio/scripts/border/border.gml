#macro BORDER_BASE_WIDTH 960
#macro BORDER_BASE_HEIGHT 540
#macro GAME_BASE_WIDTH 640
#macro GAME_BASE_HEIGHT 480

/// @description Enables or disables console borders and persists the choice to settings.ini.
/// @param {Bool} _enabled True to enable borders, false to disable them.
function border_set_enabled(_enabled) {
	global.gameSettings.border = _enabled;
	global.border = _enabled;
	settings_save();
}

/// @description Toggles console borders on or off and saves the setting.
/// @returns {Bool} The updated border enabled state.
function border_toggle() {
	border_set_enabled(!global.border);
	return global.border;
}

/// @description Changes the active border sprite immediately or with a fade/crossfade.
/// @param {Asset.GMSprite|Undefined} _sprite Border sprite asset, or undefined to clear the border.
/// @param {Real} [_fade_frames] Transition duration in frames (0 for an instant switch).
function border_set_sprite(_sprite, _fade_frames = 0) {
	if (_sprite == global.borderSprites.current && !global.borderFadingOut && global.borderSprites.next == undefined) {
		return;
	}

	if (_fade_frames <= 0) {
		global.borderSprites.current = _sprite;
		global.borderSprites.next = undefined;
		global.borderOpacities.current = (_sprite != undefined) ? 1 : 0;
		global.borderOpacities.next = 0;
		global.borderFadeSpeed = 0;
		global.borderFadingOut = false;
		return;
	}

	if (_sprite == undefined) {
		if (global.borderSprites.current == undefined) {
			return;
		}
		global.borderSprites.next = undefined;
		global.borderOpacities.next = 0;
		global.borderFadeSpeed = 1 / _fade_frames;
		global.borderFadingOut = true;
		return;
	}

	if (global.borderSprites.current == undefined) {
		global.borderSprites.current = _sprite;
		global.borderSprites.next = undefined;
		global.borderOpacities.current = 0;
		global.borderOpacities.next = 0;
		global.borderFadeSpeed = 1 / _fade_frames;
		global.borderFadingOut = false;
		return;
	}

	global.borderSprites.next = _sprite;
	global.borderOpacities.current = 1;
	global.borderOpacities.next = 0;
	global.borderFadeSpeed = 1 / _fade_frames;
	global.borderFadingOut = false;
}

/// @description Advances any active border fade or crossfade transition.
function border_update() {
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
	if (!global.border) {
		return;
	}

	if (global.borderSprites.current != undefined && global.borderOpacities.current > 0) {
		draw_sprite_stretched_ext(global.borderSprites.current, 0, _x, _y, _width, _height, c_white, global.borderOpacities.current);
	}

	if (global.borderSprites.next != undefined && global.borderOpacities.next > 0) {
		draw_sprite_stretched_ext(global.borderSprites.next, 0, _x, _y, _width, _height, c_white, global.borderOpacities.next);
	}
}