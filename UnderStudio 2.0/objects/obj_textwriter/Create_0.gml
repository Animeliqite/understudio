/// @description Initialize Typewriter

text = "";
visibleChars = 0;
textSpeed = 1;
holdTimer = 0;
voice = [snd_defaultvoice];
voicePitch = 1;
voiceVolume = 1;
voiceCooldown = 0;

drawText = true;
skipText = false;
skippable = true;
completed = false;

formatText = true;
rawText = "";
parserPos = 0;

textArgs = {
	halign: fa_left,
	valign: fa_top,
	size: 1,
	visible: 0,
	font: fnt_main,
	alpha: 1,
	color: c_white,
	effect: "none",
	letter_width: -1,
	letter_height: -1,
	letter_spacing: 1,
	line_spacing: 1.2,
	line_break: -1,
	text_style: "default"
};

/// @description Inserts [pause:0.25] tags after punctuation while preserving existing bracket tags.
/// @param {String} _text Input text string to format.
/// @returns {String} Formatted text string with pause tags.
formatTextWithPauses = function(_text) {
	var _result = "";
	var _len = string_length(_text);
	var _punct = ",.:;!?";
	var _trailing = " \"')]}\n\r\t";
	var _tag = "[pause:0.25]";

	var _i = 1;
	while (_i <= _len) {
		var _char = string_char_at(_text, _i);

		if (_char == "[") {
			while (_i <= _len) {
				var _tag_char = string_char_at(_text, _i);
				_result += _tag_char;
				_i++;
				if (_tag_char == "]") {
					break;
				}
			}
			continue;
		}

		if (string_pos(_char, _punct) > 0) {
			while (_i <= _len && string_pos(string_char_at(_text, _i), _punct) > 0) {
				_result += string_char_at(_text, _i);
				_i++;
			}

			var _lookahead = _i;
			var _has_more_text = false;
			while (_lookahead <= _len) {
				if (string_pos(string_char_at(_text, _lookahead), _trailing) == 0) {
					_has_more_text = true;
					break;
				}
				_lookahead++;
			}

			if (_has_more_text && string_copy(_text, _i, 7) != "[pause:") {
				_result += _tag;
			}
			continue;
		}

		_result += _char;
		_i++;
	}

	return _result;
}

wrapWidth = -1;
linePrefix = "  ";

/// @description Measures the visual pixel width of a string, ignoring inline bracket tags.
/// @param {String} _str String whose rendered width should be measured.
/// @returns {Real} Width in pixels.
_measureTextWidth = function(_str) {
	var _stripped = "";
	var _len = string_length(_str);
	var _i = 1;

	while (_i <= _len) {
		var _char = string_char_at(_str, _i);
		if (_char == "[") {
			var _tag_end = string_pos_ext("]", _str, _i);
			if (_tag_end > 0) {
				_i = _tag_end + 1;
				continue;
			}
		}
		_stripped += _char;
		_i++;
	}

	if (textArgs.letter_width > 0) {
		return string_length(_stripped) * (textArgs.letter_width + textArgs.letter_spacing) * textArgs.size;
	}

	var _prev_font = draw_get_font();
	draw_set_font(textArgs.font);
	var _width = string_width(_stripped) * textArgs.size;
	draw_set_font(_prev_font);
	return _width;
}

/// @description Wraps text to wrapWidth and inserts linePrefix on auto-wrapped line breaks.
/// @param {String} _text Input text string to wrap.
/// @returns {String} Wrapped text string with line breaks and prefixes.
wrapText = function(_text) {
	if (wrapWidth <= 0) {
		return _text;
	}

	var _result = "";
	var _len = string_length(_text);
	var _line_width = 0;
	var _line_has_content = false;
	var _pending_spaces = "";
	var _prefix_width = _measureTextWidth(linePrefix);

	var _i = 1;
	while (_i <= _len) {
		var _char = string_char_at(_text, _i);

		if (_char == "\r") {
			_i++;
			continue;
		}

		if (_char == "\n") {
			_pending_spaces = "";
			_result += "\n";
			_line_width = 0;
			_line_has_content = false;
			_i++;
			continue;
		}

		if (_char == " ") {
			_pending_spaces += " ";
			_i++;
			continue;
		}

		var _word = "";
		while (_i <= _len) {
			_char = string_char_at(_text, _i);
			if (_char == " " || _char == "\n" || _char == "\r") {
				break;
			}
			if (_char == "[") {
				var _tag_end = string_pos_ext("]", _text, _i);
				if (_tag_end > 0) {
					_word += string_copy(_text, _i, _tag_end - _i + 1);
					_i = _tag_end + 1;
					continue;
				}
			}
			_word += _char;
			_i++;
		}

		var _spaces_width = _measureTextWidth(_pending_spaces);
		var _word_width = _measureTextWidth(_word);

		if (_line_has_content && _word_width > 0 && (_line_width + _spaces_width + _word_width > wrapWidth)) {
			_result += "\n" + linePrefix + _word;
			_line_width = _prefix_width + _word_width;
		}
		else {
			_result += _pending_spaces + _word;
			_line_width += _spaces_width + _word_width;
			if (_word_width > 0) {
				_line_has_content = true;
			}
		}

		_pending_spaces = "";
	}

	return _result + _pending_spaces;
}

/// @description Configures the writer with a new string, wraps if enabled, and resets playback state.
/// @param {String} _text Text to display.
setText = function(_text) {
	rawText = (wrapWidth > 0) ? wrapText(_text) : _text;
	text = formatText ? formatTextWithPauses(rawText) : rawText;

	visibleChars = 0;
	parserPos = 0;
	completed = false;
	skipText = false;
	holdTimer = max(0, textSpeed);
	voiceCooldown = 0;
}