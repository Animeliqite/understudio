/// @description Menu State Machine and Input Handling

switch (state) {
	case 0:
		if (hasSave) {
			if (selection < 2) {
				if (BT_LEFT_P || BT_RIGHT_P) {
					selection = 1 - selection;
				}
				if (BT_DOWN_P) {
					selection = 2;
				}
			}
			else if (BT_UP_P) {
				selection = 0;
			}

			if (BT_ENTER_P) {
				switch (selection) {
					case 0:
						song_stop(musicFile);
						load_game(saveSlot);
						break;
					case 1:
						state = 1;
						subState = 0;
						selection = 0;
						namingName = "";
						break;
					case 2:
						state = 0.5;
						subState = 0;
						selection = 0;
						break;
				}
			}
		}
		else {
			if (BT_UP_P) selection = number_sub(selection, 0, 1);
			if (BT_DOWN_P) selection = number_add(selection, 1, 1);

			if (BT_ENTER_P) {
				switch (selection) {
					case 0:
						state = 1;
						subState = 0;
						selection = 0;
						break;
					case 1:
						state = 0.5;
						subState = 0;
						selection = 0;
						break;
				}
			}
		}

		prevSelection = selection;
		break;

	case 0.5:
		if (BT_SHIFT_P) {
			state = 0;
			subState = 0;
			selection = hasSave ? 2 : 1;
		}
		break;

	case 1:
		var _char_length = string_length(namingLetters);
		var _last_row = ceil(_char_length / namingRows) - 1;

		if (subState == 0 || subState == 1) {
			var _local = (subState == 0) ? selection : (selection - _char_length);
			var _col = _local mod namingRows;
			var _row = _local div namingRows;
			var _row_len = min(namingRows, _char_length - (_row * namingRows));

			if (BT_ENTER_P) {
				var _alphabet = (subState == 0) ? string_upper(namingLetters) : string_lower(namingLetters);
				if (string_length(namingName) >= 6) {
					namingName = string_delete(namingName, 6, 1);
				}
				namingName += string_char_at(_alphabet, _local + 1);
			}
			else if (BT_SHIFT_P) {
				if (string_length(namingName) > 0) {
					namingName = string_delete(namingName, string_length(namingName), 1);
				}
				else {
					state = 0;
					subState = 0;
					selection = 0;
					exit;
				}
			}
			else if (BT_LEFT_P) {
				_col = (_col - 1 + _row_len) mod _row_len;
				selection = (subState == 0 ? 0 : _char_length) + (_row * namingRows) + _col;
			}
			else if (BT_RIGHT_P) {
				_col = (_col + 1) mod _row_len;
				selection = (subState == 0 ? 0 : _char_length) + (_row * namingRows) + _col;
			}
			else if (BT_UP_P) {
				if (_row > 0) {
					selection -= namingRows;
				}
				else if (subState == 0) {
					subState = 2;
					selection = (_col <= 1) ? 0 : ((_col <= 4) ? 1 : 2);
				}
				else {
					var _up_target = (_last_row * namingRows) + _col;
					if (_up_target >= _char_length) {
						_up_target -= namingRows;
					}
					subState = 0;
					selection = _up_target;
				}
			}
			else if (BT_DOWN_P) {
				var _next_local = _local + namingRows;
				if (_next_local < _char_length) {
					selection += namingRows;
				}
				else if (subState == 0) {
					subState = 1;
					selection = _char_length + _col;
				}
				else {
					subState = 2;
					selection = (_col <= 1) ? 0 : ((_col <= 4) ? 1 : 2);
				}
			}

			prevSelection = selection;
		}
		else if (subState == 2) {
			if (BT_LEFT_P) {
				selection = (selection + 2) mod 3;
			}
			else if (BT_RIGHT_P) {
				selection = (selection + 1) mod 3;
			}
			else if (BT_UP_P) {
				var _target_col = 0;
				if (selection == 1) _target_col = 2;
				else if (selection == 2) _target_col = 5;

				var _bottom_local = (_last_row * namingRows) + _target_col;
				if (_bottom_local >= _char_length) {
					_bottom_local -= namingRows;
				}
				selection = _char_length + _bottom_local;
				subState = 1;
			}
			else if (BT_DOWN_P) {
				if (selection == 0) selection = 0;
				else if (selection == 1) selection = 3;
				else selection = 5;
				subState = 0;
			}
			else if (BT_SHIFT_P) {
				if (string_length(namingName) > 0) {
					namingName = string_delete(namingName, string_length(namingName), 1);
				}
				else {
					state = 0;
					subState = 0;
					selection = 0;
				}
			}
			else if (BT_ENTER_P) {
				switch (selection) {
					case 0:
						state = 0;
						subState = 0;
						selection = 0;
						break;
					case 1:
						if (string_length(namingName) > 0) {
							namingName = string_delete(namingName, string_length(namingName), 1);
						}
						break;
					case 2:
						if (string_length(namingName) > 0) {
							state = 2;
							subState = 0;
							selection = 0;
							tweenExecutedOnce = false;
							namingNameXOffset = 0;
							namingNameYOffset = 0;
							namingNameScale = 0;
						}
						break;
				}
			}
		}
		break;

	case 2:
		if (BT_LEFT_P) selection = number_sub(selection, 0);
		if (BT_RIGHT_P) selection = number_add(selection, 1);

		if (BT_SHIFT_P) {
			state = 1;
			subState = 0;
			selection = 0;
			tweenExecutedOnce = false;
		}
		else if (BT_ENTER_P) {
			switch (selection) {
				case 0:
					state = 1;
					subState = 0;
					selection = 0;
					tweenExecutedOnce = false;
					break;
				case 1:
					state = 3;
					subState = 0;
					selection = 1;
					break;
			}
		}

		if (!tweenExecutedOnce) {
			execute_tween(id, "namingNameXOffset", -40, "linear", 90, false);
			execute_tween(id, "namingNameYOffset", 60, "linear", 90, false);
			execute_tween(id, "namingNameScale", 3, "linear", 90, false);
			tweenExecutedOnce = true;
		}
		break;

	case 3:
		if (subState == 0) {
			song_stop(musicFile);
			musicFile = song_load("cymbal");
			song_play(musicFile);

			var _duration_frames = audio_sound_length(musicFile) * game_get_speed(gamespeed_fps);
			cymbalFader = screen_fade(0, 1, _duration_frames, c_white);
			if (alarm[0] < 0) {
				alarm[0] = _duration_frames;
			}
			subState = 1;
		}
		break;
}