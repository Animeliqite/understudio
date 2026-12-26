/// @description Initialize Default Dialogue Box Style

event_inherited();

/// @description Returns available text width inside the default dialogue box.
/// @returns {Real} Wrap width in pixels.
getTextWrapWidth = function() {
	var _text_x = (ui.dialogueFace != undefined) ? 178 : 60;
	return 608 - _text_x - 28;
}

/// @description Draws Undertale-style inline choices on row 3 using separate typewriter instances.
/// @param {Real} _text_x X origin of the main dialogue text.
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawLegacyChoices = function(_text_x, _y_offset) {
	var _choice_y = 30 + _y_offset + 72;
	var _option_x = [
		_text_x + 48,
		(ui.dialogueFace != undefined) ? 416 : 352
	];

	var _draw_args = {
		halign: fa_left,
		valign: fa_top,
		size: 1,
		visible: 0,
		font: ui.dialogueFont,
		alpha: 1,
		color: c_white,
		effect: "none",
		letter_width: global.mainFontWidth,
		letter_height: global.mainFontHeight,
		letter_spacing: 0,
		line_spacing: 1,
		line_break: -1
	};

	for (var _i = 0; _i < array_length(ui.dialogueChoiceWriters); _i++) {
		var _opt_writer = ui.dialogueChoiceWriters[_i];
		if (instance_exists(_opt_writer)) {
			_draw_args.visible = _opt_writer.visibleChars;
			draw_text_extended(_option_x[_i], _choice_y, _opt_writer.rawText, _draw_args);
		}
	}

	if (ui.legacyChoicePhase == 5 && array_length(ui.dialogueChoiceOptions) > 0) {
		draw_sprite_ext(spr_heartsmall, 0, _option_x[ui.dialogueChoiceSelection] - 24, _choice_y + 8, 2, 2, 0, c_white, 1);
	}
}

/// @description Draws Deltarune-style post-dialogue choices (horizontal for 2, 2-column grid for 3+).
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawDeltaruneChoices = function(_y_offset) {
	var _count = array_length(ui.dialogueChoiceOptions);
	var _draw_args = {
		halign: fa_left,
		valign: fa_top,
		size: 1,
		visible: -1,
		font: ui.dialogueFont,
		alpha: 1,
		color: c_white,
		effect: "none",
		letter_width: global.mainFontWidth,
		letter_height: global.mainFontHeight,
		letter_spacing: 0,
		line_spacing: 1,
		line_break: -1
	};

	if (_count <= 2) {
		var _option_x = [120, 376];
		var _option_y = 70 + _y_offset;
		for (var _i = 0; _i < _count; _i++) {
			_draw_args.visible = string_length(ui.dialogueChoiceOptions[_i]);
			draw_text_extended(_option_x[_i], _option_y, ui.dialogueChoiceOptions[_i], _draw_args);
		}
		draw_sprite_ext(spr_heartsmall, 0, _option_x[ui.dialogueChoiceSelection] - 24, _option_y + 8, 2, 2, 0, c_white, 1);
		return;
	}

	var _col_x = [104, 356];
	var _row_height = 38;
	var _total_rows = ceil(_count / 2);
	var _visible_rows = min(3, _total_rows);
	var _selected_row = ui.dialogueChoiceSelection div 2;
	var _scroll_row = clamp(_selected_row - 1, 0, max(0, _total_rows - _visible_rows));
	var _start_y = 85 + _y_offset - ((_visible_rows - 1) * (_row_height * 0.5)) - 14;

	for (var _r = 0; _r < _visible_rows; _r++) {
		var _actual_row = _scroll_row + _r;
		var _draw_y = _start_y + (_r * _row_height);
		for (var _c = 0; _c < 2; _c++) {
			var _idx = (_actual_row * 2) + _c;
			if (_idx >= _count) {
				break;
			}
			_draw_args.visible = string_length(ui.dialogueChoiceOptions[_idx]);
			draw_text_extended(_col_x[_c], _draw_y, ui.dialogueChoiceOptions[_idx], _draw_args);

			if (_idx == ui.dialogueChoiceSelection) {
				draw_sprite_ext(spr_heartsmall, 0, _col_x[_c] - 24, _draw_y + 8, 2, 2, 0, c_white, 1);
			}
		}
	}
}

/// @description Draws the default overworld dialogue box, face portrait, text, and choices.
drawDialogue = function() {
	var _h = display_get_gui_height();
	var _on_top = getIsOnTop();
	var _y_offset = _on_top ? 0 : 310;
	var _text_x = (ui.dialogueFace != undefined) ? 178 : 60;

	draw_box(32, 10 + _y_offset, 608, 160 + _y_offset);

	if (ui.subState == 3) {
		drawDeltaruneChoices(_y_offset);
		return;
	}

	if (ui.dialogueFace != undefined) {
		draw_sprite_ext(
			struct_get(ui.dialogueFace, global.faceEmotion),
			ui.dialogueFaceIndex,
			100,
			_on_top ? 75 : _h - 95,
			2,
			2,
			0,
			c_white,
			ui.dialogueAlpha
		);
	}

	if (instance_exists(ui.dialogueWriter)) {
		draw_text_extended(
			_text_x,
			30 + _y_offset,
			ui.dialogueWriter.rawText,
			{
				halign: fa_left,
				valign: fa_top,
				size: 1,
				visible: ui.dialogueWriter.visibleChars,
				font: ui.dialogueFont,
				alpha: 1,
				color: c_white,
				effect: "none",
				letter_width: global.mainFontWidth,
				letter_height: global.mainFontHeight,
				letter_spacing: 0,
				line_spacing: 1,
				line_break: -1
			}
		);
	}

	if (ui.dialogueChoiceActive && ui.dialogueChoiceMode == CHOICE_MODE.LEGACY) {
		drawLegacyChoices(_text_x, _y_offset);
	}
}