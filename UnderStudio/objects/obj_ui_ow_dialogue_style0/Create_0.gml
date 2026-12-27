/// @description Initialize Default Dialogue Box Style

event_inherited();

// Deltarune neo choicer soul state
neoChoiceInit = false;
neoHeartX = 312;
neoHeartY = 76;
neoLerpStrength = 0.8;

/// @description Returns available text width inside the default dialogue box.
/// @returns {Real} Wrap width in pixels.
getTextWrapWidth = function() {
	var _text_x = (ui.dialogueFace != undefined) ? 178 : 60;
	return 608 - _text_x - 28;
}

/// @description Draws Undertale-style inline choices on row 3 using fixed 2x viewport X positions.
/// @param {Real} _text_x X origin of the main dialogue text.
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawLegacyChoices = function(_text_x, _y_offset) {
	var _choice_y = 30 + _y_offset + 72;
	var _heart_x = [178, 370];
	var _option_offset_x = 24;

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
			draw_text_extended(_heart_x[_i] + _option_offset_x, _choice_y, _opt_writer.rawText, _draw_args);
		}
	}

	if (ui.legacyChoicePhase == 5 && array_length(ui.dialogueChoiceOptions) > 0) {
		var _sel = clamp(ui.dialogueChoiceSelection, 0, array_length(_heart_x) - 1);
		draw_sprite_ext(spr_heartsmall, 0, _heart_x[_sel], _choice_y + 8, 2, 2, 0, c_white, 1);
	}
}

/// @description Draws Deltarune neo-style post-dialogue choices (centered, yellow highlight, lerping soul).
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawDeltaruneChoices = function(_y_offset) {
	var _count = min(4, array_length(ui.dialogueChoiceOptions));
	if (_count <= 0) {
		return;
	}

	var _text_x = [155, 487, 321, 327];
	var _text_y = [83 + _y_offset, 83 + _y_offset, 43 + _y_offset, 122 + _y_offset];
	var _heart_x = [0, 0, 0, 0];
	var _heart_y = [0, 0, 0, 0];

	var _prev_font = draw_get_font();
	draw_set_font(ui.dialogueFont);

	for (var _i = 0; _i < _count; _i++) {
		var _lines = string_split(ui.dialogueChoiceOptions[_i], "\n", true);
		var _biggest = 0;
		for (var _w = 0; _w < array_length(_lines); _w++) {
			_biggest = max(_biggest, string_width(_lines[_w]));
		}

		if (_i == 2 && array_length(_lines) > 1) {
			_text_y[_i] += 4;
		}

		_heart_x[_i] = _text_x[_i] - (round(_biggest * 0.5) + 22);
		_heart_y[_i] = _text_y[_i] - 8;
	}

	draw_set_font(_prev_font);

	if (!neoChoiceInit) {
		neoHeartX = 312;
		neoHeartY = 76 + _y_offset;
		neoChoiceInit = true;
	}

	var _sel = ui.dialogueChoiceSelection;
	if (_sel >= 0 && _sel < _count) {
		neoHeartX = lerp(neoHeartX, _heart_x[_sel], neoLerpStrength);
		neoHeartY = lerp(neoHeartY, _heart_y[_sel], neoLerpStrength);
	}

	var _draw_args = {
		halign: fa_center,
		valign: fa_middle,
		size: 1,
		visible: -1,
		font: ui.dialogueFont,
		alpha: 1,
		color: c_white,
		effect: "none",
		letter_width: -1,
		letter_height: -1,
		letter_spacing: 0,
		line_spacing: 1,
		line_break: -1
	};

	for (var _i = 0; _i < _count; _i++) {
		_draw_args.color = (_sel == _i) ? c_yellow : c_white;
		_draw_args.visible = string_length(ui.dialogueChoiceOptions[_i]);
		draw_text_extended(_text_x[_i], _text_y[_i], ui.dialogueChoiceOptions[_i], _draw_args);
	}

	draw_sprite_ext(spr_heartsmall, 0, neoHeartX, neoHeartY, 2, 2, 0, c_white, 1);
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
	else {
		neoChoiceInit = false;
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