/// @description Parse Next Character/Command

if (parserPos >= string_length(text)) {
	completed = true;
	exit;
}

parserPos++;
var _char = string_char_at(text, parserPos);

if (_char == "[") {
	var _command_end = string_pos_ext("]", text, parserPos);
	var _is_handled = false;

	if (_command_end > 0) {
		var _cmd_str = string_copy(text, parserPos + 1, _command_end - parserPos - 1);
		var _command = _parse_extended_text_command(_cmd_str, 1, 1);
		_is_handled = _command.handled;

		if (_is_handled) {
			parserPos = _command_end;

			switch (_command.kind) {
				case "pause":
					holdTimer += _command.pause_seconds * game_get_speed(gamespeed_fps);
					break;
				case "event":
					global.writerEvent = _command.event_id;
					event_user(0);
					break;
				default:
					event_user(0);
					break;
			}
		}
	}

	if (!_is_handled) {
		visibleChars++;
	}
}
else if (_char == "\n" || _char == "\r") {
	event_user(0);
}
else {
	visibleChars++;

	if (_char != " ") {
		var _voice_count = array_length(voice);
		if (_voice_count > 0 && voiceCooldown <= 0) {
			var _sound_to_play = voice[irandom(_voice_count - 1)];
			audio_stop_sound(_sound_to_play);
			var _snd_inst = audio_play_sound(_sound_to_play, 1, false);
			audio_sound_gain(_snd_inst, voiceVolume, 0);
			audio_sound_pitch(_snd_inst, voicePitch);
			voiceCooldown = 0.05 * game_get_speed(gamespeed_fps);
		}
	}
}