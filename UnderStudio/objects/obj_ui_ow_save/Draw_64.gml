/// @description Draw Save Menu

var _xx = offsetX;
var _yy = offsetY;

// Box bounds
draw_box(108 + _xx, 98 + _yy, 530 + _xx, 270 + _yy);

var _name = (slotInfo != undefined) ? slotInfo.name : dx_getdef("ui_save", "name_empty");
var _lv = (slotInfo != undefined) ? slotInfo.lv : 0;
var _total_seconds = (slotInfo != undefined) ? slotInfo.playTimeSeconds : 0;
var _room_name = (slotInfo != undefined) ? slotInfo.roomName : "";

var _minutes = floor(_total_seconds / 60);
var _seconds = floor(_total_seconds mod 60);
var _seconds_str = (_seconds < 10) ? $"0{_seconds}" : string(_seconds);

var _lv_text = $"{dx_getdef("ui_owmenu", "stat_lv")} {_lv}";
var _time_text = $"{_minutes}:{_seconds_str}";

var _prev_font = draw_get_font();
draw_set_font(fnt_main);

var _name_size = string_width(string_copy(_name, 1, 6));
var _lv_size = string_width(_lv_text);
var _time_size = string_width(_time_text);

draw_set_font(_prev_font);

var _x_center = _xx + 320;
var _name_pos = 140 + _xx;
var _time_pos = 500 + _xx;
var _lv_pos = round((_x_center + (_name_size * 0.5)) - (_time_size * 0.5) - (_lv_size * 0.5));

var _draw_args = {
	halign: fa_left,
	valign: fa_top,
	size: 1,
	visible: 999,
	font: fnt_main,
	alpha: 1,
	color: (menuCoord == 2) ? c_yellow : c_white,
	effect: "none",
	letter_width: -1,
	letter_height: -1,
	letter_spacing: 0,
	line_spacing: 1,
	line_break: -1
};

draw_text_extended(_name_pos, 120 + _yy, _name, _draw_args);
draw_text_extended(_lv_pos, 120 + _yy, _lv_text, _draw_args);
draw_text_extended(_time_pos - _time_size, 120 + _yy, _time_text, _draw_args);
draw_text_extended(_name_pos, 160 + _yy, _room_name, _draw_args);

var _save_pos = _xx + 142;
var _return_pos = _xx + 322;

if (menuCoord < 2) {
	var _heart_x = (menuCoord == 0) ? _save_pos : _return_pos;
	draw_sprite_ext(spr_heartsmall, 0, _heart_x, _yy + 226, 2, 2, 0, c_white, 1);

	draw_text_extended(_save_pos + 28, _yy + 220, dx_getdef("ui_save", "choice_save"), _draw_args);
	draw_text_extended(_return_pos + 28, _yy + 220, dx_getdef("ui_save", "choice_return"), _draw_args);
}
else {
	draw_text_extended(_xx + 170, _yy + 220, dx_getdef("ui_save", "msg_saved"), _draw_args);
}