/// @description Draws text with inline [key:value] commands, word wrapping, and full alignment.
/// @param {Real} _x Starting X coordinate.
/// @param {Real} _y Starting Y coordinate.
/// @param {String} _text Text to draw, supporting [color:...], [effect:...], and [size:...].
/// @param {Struct} _args Drawing configuration struct.
function draw_text_extended(_x, _y, _text, _args) {
	_text = input_resolve_tags(_text);
	
	var _font = struct_exists(_args, "font") ? struct_get(_args, "font") : fnt_main;
	var _halign = struct_exists(_args, "halign") ? struct_get(_args, "halign") : fa_left;
	var _valign = struct_exists(_args, "valign") ? struct_get(_args, "valign") : fa_top;
	var _size = struct_exists(_args, "size") ? struct_get(_args, "size") : 1;
	var _visible = struct_exists(_args, "visible") ? struct_get(_args, "visible") : string_length(_text);
	var _alpha = struct_exists(_args, "alpha") ? struct_get(_args, "alpha") : 1;
	var _color = struct_exists(_args, "color") ? struct_get(_args, "color") : c_white;
	var _effect = struct_exists(_args, "effect") ? struct_get(_args, "effect") : "none";
	var _letter_width = struct_exists(_args, "letter_width") ? struct_get(_args, "letter_width") : -1;
	var _letter_height = struct_exists(_args, "letter_height") ? struct_get(_args, "letter_height") : -1;
	var _letter_spacing = struct_exists(_args, "letter_spacing") ? struct_get(_args, "letter_spacing") : 0;
	var _line_spacing = struct_exists(_args, "line_spacing") ? struct_get(_args, "line_spacing") : 1;
	var _line_break = struct_exists(_args, "line_break") ? struct_get(_args, "line_break") : -1;
	var _text_style = struct_exists(_args, "text_style") ? struct_get(_args, "text_style") : "default";
	var _outline_size = struct_exists(_args, "outline_size") ? struct_get(_args, "outline_size") : 2;
	var _shadow_size = struct_exists(_args, "shadow_size") ? struct_get(_args, "shadow_size") : 1;

	draw_set_font(_font);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);

	var _dimensions = _calculate_text_dimensions(_text, _args);
	var _line_metas = _dimensions.lines;
	var _total_height = _dimensions.total_height;

	var _draw_y = _y;
	if (_valign == fa_middle) {
		_draw_y -= _total_height / 2;
	}
	else if (_valign == fa_bottom) {
		_draw_y -= _total_height;
	}

	var _draw_x = _x;
	var _line_index = 0;
	if (array_length(_line_metas) > 0) {
		if (_halign == fa_center) {
			_draw_x = _x - (_line_metas[0].width / 2);
		}
		else if (_halign == fa_right) {
			_draw_x = _x - _line_metas[0].width;
		}
	}
	var _line_start_x = _draw_x;

	var _current_color = _color;
	var _current_size = _size;
	var _current_effect = _effect;
	var _has_line_break = _line_break > 0;
	var _chars_drawn = 0;
	var _text_len = string_length(_text);

	var _i = 1;
	while (_i <= _text_len) {
		if (_chars_drawn >= _visible) break;

		var _char = string_char_at(_text, _i);

		if (_char == "\n") {
			_draw_y += _line_metas[_line_index].height;
			_line_index++;
			_draw_x = _x;
			if (array_length(_line_metas) > _line_index) {
				if (_halign == fa_center) {
					_draw_x = _x - (_line_metas[_line_index].width / 2);
				}
				else if (_halign == fa_right) {
					_draw_x = _x - _line_metas[_line_index].width;
				}
			}
			_line_start_x = _draw_x;
			_i++;
			continue;
		}

		if (_char == " ") {
			var _space_width = (_letter_width != -1 ? _letter_width : string_width(" "));
			_draw_x += _space_width * _current_size;
			_chars_drawn++;
			_i++;
			continue;
		}

		var _word_end = string_pos_ext(" ", _text, _i);
		var _newline_pos = string_pos_ext("\n", _text, _i);
		if (_word_end == 0) _word_end = _text_len + 1;
		if (_newline_pos > 0 && _newline_pos < _word_end) _word_end = _newline_pos;

		var _word = string_copy(_text, _i, _word_end - _i);
		var _word_width = _calculate_word_dimensions(_word, _current_size, _args).width;

		if (_has_line_break && (_draw_x + _word_width) > (_line_start_x + _line_break) && _draw_x > _line_start_x) {
			_draw_y += _line_metas[_line_index].height;
			_line_index++;
			_draw_x = _x;
			if (array_length(_line_metas) > _line_index) {
				if (_halign == fa_center) {
					_draw_x = _x - (_line_metas[_line_index].width / 2);
				}
				else if (_halign == fa_right) {
					_draw_x = _x - _line_metas[_line_index].width;
				}
			}
			_line_start_x = _draw_x;
		}

		var _j = 1;
		var _word_len = string_length(_word);
		while (_j <= _word_len) {
			if (_chars_drawn >= _visible) break;

			var _word_char = string_char_at(_word, _j);

			if (_word_char == "[") {
				var _command_end = string_pos_ext("]", _word, _j);
				if (_command_end > 0) {
					var _command_str = string_copy(_word, _j + 1, _command_end - _j - 1);
					var _command = _parse_extended_text_command(_command_str, _current_size, _size);
					if (_command.handled) {
						switch (_command.kind) {
							case "color": _current_color = _command.color; break;
							case "effect": _current_effect = _command.effect; break;
							case "size": _current_size = _command.size; break;
						}
						_j = _command_end + 1;
						continue;
					}
				}
			}

			var _char_width = (_letter_width != -1 ? _letter_width : string_width(_word_char));
			var _x_offset = 0;
			var _y_offset = 0;

			switch (_current_effect) {
				case "shaky":
					_x_offset = random_range(-1, 1) * _current_size;
					_y_offset = random_range(-1, 1) * _current_size;
					break;
				case "part_shaky":
					if (random(100) > 98) {
						_x_offset = random_range(-1, 1) * _current_size;
						_y_offset = random_range(-1, 1) * _current_size;
					}
					break;
				case "wavy":
					_x_offset = cos((current_time / 250) + (_draw_x / 20)) * 2 * _current_size;
					_y_offset = sin((current_time / 250) + (_draw_x / 20)) * 2 * _current_size;
					break;
			}

			switch (_text_style) {
				case "outline":
					draw_ftext_outline(_draw_x + _x_offset, _draw_y + _y_offset, _word_char, _font, _current_color, _alpha, _current_size, _current_size, 0, fa_left, fa_top, _outline_size);
					break;
				case "shadow":
					draw_ftext_shadow(_draw_x + _x_offset, _draw_y + _y_offset, _word_char, _font, _current_color, _alpha, _current_size, _current_size, 0, fa_left, fa_top, _shadow_size);
					break;
				default:
					draw_ftext(_draw_x + _x_offset, _draw_y + _y_offset, _word_char, _font, _current_color, _alpha, _current_size, _current_size, 0);
					break;
			}

			_draw_x += (_char_width * _current_size) + _letter_spacing;
			_chars_drawn++;
			_j++;
		}

		_i = _word_end;
	}

	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	draw_set_alpha(1);
	draw_set_color(c_white);
}

/// @description Calculates line widths, line heights, and total block height for draw_text_extended.
/// @param {String} _text Input text string.
/// @param {Struct} _args Drawing configuration struct.
/// @returns {Struct} Struct containing lines metadata array and total_height.
function _calculate_text_dimensions(_text, _args) {
	var _font = struct_exists(_args, "font") ? struct_get(_args, "font") : fnt_main;
	var _base_size = struct_exists(_args, "size") ? struct_get(_args, "size") : 1;
	var _letter_width = struct_exists(_args, "letter_width") ? struct_get(_args, "letter_width") : -1;
	var _letter_height = struct_exists(_args, "letter_height") ? struct_get(_args, "letter_height") : -1;
	var _line_spacing = max(0, struct_exists(_args, "line_spacing") ? struct_get(_args, "line_spacing") : 1);
	var _line_break = struct_exists(_args, "line_break") ? struct_get(_args, "line_break") : -1;

	draw_set_font(_font);
	var _base_line_height = (_letter_height != -1 ? _letter_height : string_height(" "));
	var _lines = [];
	var _total_height = 0;
	var _line_width = 0;
	var _current_size = _base_size;
	var _line_content_height = _base_line_height * _base_size;
	var _has_line_break = _line_break > 0;
	var _text_len = string_length(_text);

	var _i = 1;
	while (_i <= _text_len) {
		var _char = string_char_at(_text, _i);

		if (_char == "\n") {
			var _line_h = _line_content_height * _line_spacing;
			array_push(_lines, { width: _line_width, height: _line_h });
			_total_height += _line_h;
			_line_width = 0;
			_line_content_height = _base_line_height * _base_size;
			_i++;
			continue;
		}

		if (_char == " ") {
			var _space_width = (_letter_width != -1 ? _letter_width : string_width(" "));
			_line_width += _space_width * _current_size;
			_i++;
			continue;
		}

		var _word_end = string_pos_ext(" ", _text, _i);
		var _newline_pos = string_pos_ext("\n", _text, _i);
		if (_word_end == 0) _word_end = _text_len + 1;
		if (_newline_pos > 0 && _newline_pos < _word_end) _word_end = _newline_pos;

		var _word = string_copy(_text, _i, _word_end - _i);
		var _word_dims = _calculate_word_dimensions(_word, _current_size, _args);

		if (_has_line_break && (_line_width + _word_dims.width) > _line_break && _line_width > 0) {
			var _wrap_h = _line_content_height * _line_spacing;
			array_push(_lines, { width: _line_width, height: _wrap_h });
			_total_height += _wrap_h;
			_line_width = 0;
			_line_content_height = _base_line_height * _base_size;
		}

		_line_content_height = max(_line_content_height, _word_dims.max_height);
		_line_width += _word_dims.width;
		_current_size = _word_dims.final_size;
		_i = _word_end;
	}

	var _final_h = _line_content_height * _line_spacing;
	array_push(_lines, { width: _line_width, height: _final_h });
	_total_height += _final_h;

	return { lines: _lines, total_height: _total_height };
}

/// @description Measures a single word excluding recognized inline commands.
/// @param {String} _word Word slice to measure.
/// @param {Real} _start_size Active text scale entering the word.
/// @param {Struct} _args Drawing configuration struct.
/// @returns {Struct} Measured width, max_height, and final_size.
function _calculate_word_dimensions(_word, _start_size, _args) {
	var _base_size = struct_exists(_args, "size") ? struct_get(_args, "size") : 1;
	var _letter_width = struct_exists(_args, "letter_width") ? struct_get(_args, "letter_width") : -1;
	var _letter_height = struct_exists(_args, "letter_height") ? struct_get(_args, "letter_height") : -1;
	var _letter_spacing = struct_exists(_args, "letter_spacing") ? struct_get(_args, "letter_spacing") : 0;
	var _base_line_height = (_letter_height != -1 ? _letter_height : string_height(" "));

	var _width = 0;
	var _size = _start_size;
	var _max_height = _base_line_height * _start_size;
	var _word_len = string_length(_word);

	var _i = 1;
	while (_i <= _word_len) {
		var _char = string_char_at(_word, _i);
		if (_char == "[") {
			var _cmd_end = string_pos_ext("]", _word, _i);
			if (_cmd_end > 0) {
				var _cmd_str = string_copy(_word, _i + 1, _cmd_end - _i - 1);
				var _command = _parse_extended_text_command(_cmd_str, _size, _base_size);
				if (_command.handled) {
					if (_command.kind == "size") {
						_size = _command.size;
						_max_height = max(_max_height, _base_line_height * _size);
					}
					_i = _cmd_end + 1;
					continue;
				}
			}
		}

		var _char_width = (_letter_width != -1 ? _letter_width : string_width(_char));
		_width += (_char_width * _size) + _letter_spacing;
		_max_height = max(_max_height, _base_line_height * _size);
		_i++;
	}

	return { width: _width, max_height: _max_height, final_size: _size };
}

/// @description Parses a bracketed inline text command into a structured result.
/// @param {String} _command_str Inner text inside square brackets.
/// @param {Real} _current_size Active scale multiplier.
/// @param {Real} _base_size Base text scale multiplier from _args.
/// @returns {Struct} Parsed command metadata.
function _parse_extended_text_command(_command_str, _current_size, _base_size) {
	var _colon_pos = string_pos(":", _command_str);
	if (_colon_pos <= 0) {
		return {
			handled: false,
			kind: "",
			color: c_white,
			effect: "none",
			size: _current_size,
			pause_seconds: 0,
			event_id: 0
		};
	}

	var _key = string_lower(string_copy(_command_str, 1, _colon_pos - 1));
	var _value = string_copy(_command_str, _colon_pos + 1, string_length(_command_str));
	var _result = {
		handled: false,
		kind: _key,
		color: c_white,
		effect: "none",
		size: _current_size,
		pause_seconds: 0,
		event_id: 0
	};

	switch (_key) {
		case "color":
			_result.handled = true;
			_result.color = get_color_from_string(string_lower(_value));
			break;
		case "effect":
			_result.handled = true;
			_result.effect = string_lower(_value);
			break;
		case "size":
			_result.handled = true;
			_result.size = real(_value) * _base_size;
			break;
		case "pause":
			_result.handled = true;
			_result.pause_seconds = max(0, real(_value));
			break;
		case "event":
			_result.handled = true;
			_result.event_id = round(real(_value));
			break;
	}

	return _result;
}

/// @description Converts a lowercase color name into a GameMaker color constant.
/// @param {String} _color_string Color name such as "yellow" or "white".
/// @returns {Constant.Color} Corresponding color constant, defaulting to c_white.
function get_color_from_string(_color_string) {
	switch (_color_string) {
		case "white": return c_white;
		case "black": return c_black;
		case "red": return c_red;
		case "green": return c_green;
		case "blue": return c_blue;
		case "yellow": return c_yellow;
		case "aqua": return c_aqua;
		case "fuchsia": return c_fuchsia;
		case "orange": return c_orange;
		case "purple": return c_purple;
		case "lime": return c_lime;
		case "maroon": return c_maroon;
		case "navy": return c_navy;
		case "olive": return c_olive;
		case "teal": return c_teal;
		case "gray": return c_gray;
		case "silver": return c_silver;
		default: return c_white;
	}
}

/// @description Draws a filled pie/sector wedge starting from 12 o'clock.
/// @param {Real} _x Center X coordinate.
/// @param {Real} _y Center Y coordinate.
/// @param {Real} _value Current progress value.
/// @param {Real} _max Maximum progress value.
/// @param {Constant.Color} _colour Fill color.
/// @param {Real} _radius Wedge radius in pixels.
/// @param {Real} _alpha Draw transparency (0-1).
function draw_pie(_x, _y, _value, _max, _colour, _radius, _alpha) {
	if (_value <= 0 || _max <= 0) return;

	_x = floor(_x);
	_y = floor(_y);

	var _segments = 60;
	var _percentage = clamp(_value / _max, 0, 1);
	var _angle_step = 360 / _segments;
	var _total_steps = floor(_segments * _percentage);

	draw_set_alpha(_alpha);
	draw_primitive_begin(pr_trianglefan);
	draw_vertex_color(_x, _y, _colour, _alpha);

	for (var _i = 0; _i <= _total_steps; _i++) {
		var _angle = (_i * _angle_step) - 90;
		draw_vertex_color(_x + lengthdir_x(_radius, _angle), _y + lengthdir_y(_radius, _angle), _colour, _alpha);
	}

	if (_percentage < 1) {
		var _final_angle = (360 * _percentage) - 90;
		draw_vertex_color(_x + lengthdir_x(_radius, _final_angle), _y + lengthdir_y(_radius, _final_angle), _colour, _alpha);
	}

	draw_primitive_end();
	draw_set_alpha(1);
}

/// @description Draws formatted text while preserving prior draw state.
/// @param {Real} _x Draw X coordinate.
/// @param {Real} _y Draw Y coordinate.
/// @param {String} _text Text string to render.
/// @param {Asset.GMFont} [_font] Font asset.
/// @param {Constant.Color} [_color] Text color.
/// @param {Real} [_alpha] Transparency (0-1).
/// @param {Real} [_xscale] Horizontal scale.
/// @param {Real} [_yscale] Vertical scale.
/// @param {Real} [_angle] Rotation angle in degrees.
/// @param {Constant.HAlign} [_halign] Horizontal alignment.
/// @param {Constant.VAlign} [_valign] Vertical alignment.
/// @param {Real} [_sep] Line separation (-1 for default).
/// @param {Real} [_w] Wrap width in pixels.
/// @returns {Struct} Rendered text width, height, and character length.
function draw_ftext(_x, _y, _text, _font = fnt_main, _color = c_white, _alpha = 1, _xscale = 1, _yscale = 1, _angle = 0, _halign = fa_left, _valign = fa_top, _sep = -1, _w = 9999) {
	var _prev_font = draw_get_font();
	var _prev_alpha = draw_get_alpha();
	var _prev_color = draw_get_color();
	var _prev_halign = draw_get_halign();
	var _prev_valign = draw_get_valign();

	draw_set_font(_font);
	draw_set_halign(_halign);
	draw_set_valign(_valign);
	draw_set_alpha(_alpha);
	draw_set_color(_color);

	draw_text_ext_transformed(_x, _y, _text, _sep, _w, _xscale, _yscale, _angle);

	var _details = {
		w: string_width(_text),
		h: string_height(_text),
		len: string_length(_text)
	};

	draw_set_font(_prev_font);
	draw_set_halign(_prev_halign);
	draw_set_valign(_prev_valign);
	draw_set_alpha(_prev_alpha);
	draw_set_color(_prev_color);

	return _details;
}

/// @description Draws text with a drop shadow.
/// @param {Real} _x Draw X coordinate.
/// @param {Real} _y Draw Y coordinate.
/// @param {String} _text Text string to render.
/// @param {Asset.GMFont} [_font] Font asset.
/// @param {Constant.Color} [_color] Foreground color.
/// @param {Real} [_alpha] Transparency (0-1).
/// @param {Real} [_xscale] Horizontal scale.
/// @param {Real} [_yscale] Vertical scale.
/// @param {Real} [_angle] Rotation angle in degrees.
/// @param {Constant.HAlign} [_halign] Horizontal alignment.
/// @param {Constant.VAlign} [_valign] Vertical alignment.
/// @param {Real} [_shadow_size] Shadow pixel offset.
/// @returns {Struct} Rendered text dimensions.
function draw_ftext_shadow(_x, _y, _text, _font = fnt_main, _color = c_white, _alpha = 1, _xscale = 1, _yscale = 1, _angle = 0, _halign = fa_left, _valign = fa_top, _shadow_size = 1) {
	draw_ftext(_x + _shadow_size, _y + _shadow_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	return draw_ftext(_x, _y, _text, _font, _color, _alpha, _xscale, _yscale, _angle, _halign, _valign);
}

/// @description Draws text with an 8-directional black outline.
/// @param {Real} _x Draw X coordinate.
/// @param {Real} _y Draw Y coordinate.
/// @param {String} _text Text string to render.
/// @param {Asset.GMFont} [_font] Font asset.
/// @param {Constant.Color} [_color] Foreground color.
/// @param {Real} [_alpha] Transparency (0-1).
/// @param {Real} [_xscale] Horizontal scale.
/// @param {Real} [_yscale] Vertical scale.
/// @param {Real} [_angle] Rotation angle in degrees.
/// @param {Constant.HAlign} [_halign] Horizontal alignment.
/// @param {Constant.VAlign} [_valign] Vertical alignment.
/// @param {Real} [_outline_size] Outline thickness in pixels.
/// @returns {Struct} Rendered text dimensions.
function draw_ftext_outline(_x, _y, _text, _font = fnt_main, _color = c_white, _alpha = 1, _xscale = 1, _yscale = 1, _angle = 0, _halign = fa_left, _valign = fa_top, _outline_size = 2) {
	draw_ftext(_x - _outline_size, _y, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x - _outline_size, _y - _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x - _outline_size, _y + _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x, _y - _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x + _outline_size, _y, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x + _outline_size, _y + _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x + _outline_size, _y - _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	draw_ftext(_x, _y + _outline_size, _text, _font, c_black, _alpha, _xscale, _yscale, _angle, _halign, _valign);
	return draw_ftext(_x, _y, _text, _font, _color, _alpha, _xscale, _yscale, _angle, _halign, _valign);
}

/// @description Draws text scaled horizontally if needed to fit within max_w.
/// @param {Real} _x Draw X coordinate.
/// @param {Real} _y Draw Y coordinate.
/// @param {String} _text Text string to render.
/// @param {Asset.GMFont} [_font] Font asset.
/// @param {Constant.Color} [_color] Foreground color.
/// @param {Real} [_alpha] Transparency (0-1).
/// @param {Real} [_xscale] Base horizontal scale.
/// @param {Real} [_yscale] Vertical scale.
/// @param {Real} [_angle] Rotation angle in degrees.
/// @param {Constant.HAlign} [_halign] Horizontal alignment.
/// @param {Constant.VAlign} [_valign] Vertical alignment.
/// @param {Real} [_max_w] Maximum width in pixels.
/// @returns {Struct} Rendered text dimensions.
function draw_ftext_fit(_x, _y, _text, _font = fnt_main, _color = c_white, _alpha = 1, _xscale = 1, _yscale = 1, _angle = 0, _halign = fa_left, _valign = fa_top, _max_w = 200) {
	var _prev_font = draw_get_font();
	draw_set_font(_font);

	var _sw = string_width(_text);
	var _final_xscale = (_sw * _xscale > _max_w && _sw > 0) ? (_max_w / _sw) : _xscale;

	draw_set_font(_prev_font);
	return draw_ftext(_x, _y, _text, _font, _color, _alpha, _final_xscale, _yscale, _angle, _halign, _valign, -1, 9999);
}

/// @description Draws a bordered box or stretched sprite panel.
/// @param {Real} _x1 Left edge.
/// @param {Real} _y1 Top edge.
/// @param {Real} _x2 Right edge.
/// @param {Real} _y2 Bottom edge.
/// @param {Real} [_outline_length] Border thickness when drawing rectangles.
/// @param {Struct} [_func] Style struct with sprite, borderColor, and bgColor.
function draw_box(_x1, _y1, _x2, _y2, _outline_length = 6, _func = { sprite: undefined, borderColor: c_white, bgColor: c_black }) {
	var _prev_color = draw_get_color();

	if (is_undefined(_func.sprite)) {
		draw_set_color(_func.borderColor);
		draw_rectangle(_x1, _y1, _x2, _y2, false);
		draw_set_color(_func.bgColor);
		draw_rectangle(_x1 + _outline_length, _y1 + _outline_length, _x2 - _outline_length, _y2 - _outline_length, false);
	}
	else {
		draw_sprite_stretched_ext(_func.sprite, 0, _x1, _y1, _x2 - _x1, _y2 - _y1, c_white, 1);
	}

	draw_set_color(_prev_color);
}