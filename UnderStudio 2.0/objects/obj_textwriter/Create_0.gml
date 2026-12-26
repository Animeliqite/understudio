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

/// @description Configures the writer with a new string and resets playback state.
/// @param {String} _text Text to display.
setText = function(_text) {
	rawText = _text;
	text = formatText ? formatTextWithPauses(rawText) : rawText;

	visibleChars = 0;
	parserPos = 0;
	completed = false;
	skipText = false;
	holdTimer = max(0, textSpeed);
	voiceCooldown = 0;
}