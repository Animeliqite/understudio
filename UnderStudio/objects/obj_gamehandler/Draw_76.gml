/// @description Border functionality

// Initialize the variables
var dw = display_get_width(), dh = display_get_height();
var ww = window_get_width(), wh = window_get_height();
var f = window_get_fullscreen();

var _canvas_w = f ? dw : ww;
var _canvas_h = f ? dh : wh;

if (_canvas_w <= 0 || _canvas_h <= 0) {
	exit;
}

// Border functionality
if (border_is_active()) {
	var _border_scale = min(_canvas_w / BORDER_BASE_WIDTH, _canvas_h / BORDER_BASE_HEIGHT);
	borderDrawWidth = BORDER_BASE_WIDTH * _border_scale;
	borderDrawHeight = BORDER_BASE_HEIGHT * _border_scale;
	borderOffsetX = floor((_canvas_w - borderDrawWidth) * 0.5);
	borderOffsetY = floor((_canvas_h - borderDrawHeight) * 0.5);

	screenOffsetX = floor(borderOffsetX + (160 * borderWidth * _border_scale));
	screenOffsetY = floor(borderOffsetY + (30 * borderHeight * _border_scale));
	screenWidth = (borderDrawWidth - (320 * borderWidth * _border_scale)) / GAME_BASE_WIDTH;
	screenHeight = (borderDrawHeight - (60 * borderHeight * _border_scale)) / GAME_BASE_HEIGHT;
}
else {
	var _game_scale = min(_canvas_w / GAME_BASE_WIDTH, _canvas_h / GAME_BASE_HEIGHT);
	screenWidth = _game_scale;
	screenHeight = _game_scale;
	screenOffsetX = floor((_canvas_w - (GAME_BASE_WIDTH * _game_scale)) * 0.5);
	screenOffsetY = floor((_canvas_h - (GAME_BASE_HEIGHT * _game_scale)) * 0.5);
}

// Draw GUI settings
display_set_gui_maximize(screenWidth, screenHeight, screenOffsetX, screenOffsetY);