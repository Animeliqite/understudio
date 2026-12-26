#region Numbers
function number_add(number, valMax = undefined, incrementAmount = 1) {
    var result = number + incrementAmount;
    return (valMax != undefined) ? min(result, valMax) : result;
}

function number_sub(number, valMin = undefined, decrementAmount = 1) {
    var result = number - decrementAmount;
    return (valMin != undefined) ? max(result, valMin) : result;
}

function number_add_wrap(number, valMin, valMax, incrementAmount = 1) {
    var range = valMax - valMin;
    return valMin + ((number - valMin + incrementAmount) mod range);
}

function number_sub_wrap(number, valMin, valMax, decrementAmount = 1) {
    var range = valMax - valMin;
    return valMin + ((number - valMin - decrementAmount + range) mod range);
}
#endregion

#region Animation
// Similar to lerp, but with linear interpolation
function approach(currValue, targetValue, incrementAmount) {
    if (currValue < targetValue)
        return min(currValue + incrementAmount, targetValue); 
    else
        return max(currValue - incrementAmount, targetValue);
}

function shake_object(_target, _x, _y, _rand_x, _rand_y, _dec_x, _dec_y) {
	if (!instance_exists(_target)) return;

	var inst = instance_create_depth(_target.x, _target.y, 0, obj_shakehandler);
	inst.shake_target = _target;
	inst.target_init_x = _target.x;
	inst.target_init_y = _target.y;
	inst.shake_x = _x;
	inst.shake_y = _y;
	inst.shake_random_x = _rand_x;
	inst.shake_random_y = _rand_y;
	inst.shake_decrease_x = _dec_x;
	inst.shake_decrease_y = _dec_y;

	inst.shake_curr_x = _x;
	inst.shake_curr_y = _y;
	inst.shake_dir_x = 1;
	inst.shake_dir_y = 1;
	inst.shake_active = true;
}
#endregion

#region Timers

function timer_set(callback, time_in_frames, args_array) {
    var t = time_source_create(time_source_global, time_in_frames, time_source_units_frames, callback, args_array);
    time_source_start(t);
    return t;
}

function timer_repeat(callback, interval_in_frames, args_array) {
    var t = time_source_create(time_source_global, interval_in_frames, time_source_units_frames, callback, args_array, -1, time_source_expire_after);
    time_source_start(t);
    return t;
}

function timer_stop_safe(timer_id) {
    if (time_source_exists(timer_id)) {
        time_source_stop(timer_id);
        time_source_destroy(timer_id);
    }
}

#endregion

#region Dialogue

enum CHOICE_MODE {
	LEGACY,
	DELTARUNE
}

function dialogue_simple(text) {
    with (obj_overworldui) {
        state = 0;
        dialogueText = text;
        dialogueFace = global.speakers.GetSpeakerData(global.currSpeaker, "Face");
        dialogueVoice = global.speakers.GetSpeakerData(global.currSpeaker, "Voice");
        dialogueFont = global.speakers.GetSpeakerData(global.currSpeaker, "Font");
    }
}

/// @description Switches between Undertale inline choices and Deltarune post-dialogue choices.
/// @param {Enum.CHOICE_MODE} _mode Choice presentation mode to use.
function choice_set_mode(_mode) {
	obj_overworldui.dialogueChoiceMode = _mode;
}

/// @description Stores choice options emitted by Diannex choicesel and opens the box if needed.
/// @param {Array<String>} _choices Option strings emitted by Diannex.
function dialogue_set_choices(_choices) {
	var _choice_count = array_length(_choices);

	with (obj_overworldui) {
		if (dialogueChoiceMode == CHOICE_MODE.LEGACY && _choice_count > 2) {
			show_error($"Legacy choice mode supports a maximum of 2 options (got {_choice_count}).", true);
		}

		dialogueChoiceOptions = _choices;
		dialogueChoiceSelection = 0;
		dialogueChoiceActive = true;
		legacyChoicePhase = 0;
		legacyChoiceTimer = 0;

		if (state != 0 || !instance_exists(dialogueBox)) {
			if (state != 0) {
				dialogueText = "";
			}
			state = 0;
			dialogueOpenIntoChoice = (dialogueChoiceMode == CHOICE_MODE.DELTARUNE);
			_openDialogueBox();
		}
		else if (dialogueChoiceMode == CHOICE_MODE.DELTARUNE) {
			subState = 3;
		}
	}
}

#endregion

#region Others
/// Smart-format text with grouped dots
function format_text_with_pauses(_txt) {
    var out = "";
    var i   = 1;
    var L   = string_length(_txt);
    
    while (i <= L) {
        var c = string_char_at(_txt, i);
        
        // if it’s a dot, grab the whole run
        if (c == ".") {
            var j = i;
            // find end of dot-run
            while (j <= L && string_char_at(_txt, j) == ".") {
                j++;
            }
            // copy the run (+ one pause)
            out += string_copy(_txt, i, j - i) + "`p1`";
            i = j;
            
        // else if any other punctuation, just do normal
        } else if (c == "," || c == ":" || c == ";" || c == "!" || c == "?") {
            out += c + "`p1`";
            i++;
            
        // otherwise copy char as-is
        } else {
            out += c;
            i++;
        }
    }
    
    return out;
}

/// @description Resolves a numeric/enum index or string key to its array index.
/// @param {Array<Struct>} _data_array Array of data structs, each containing a key string.
/// @param {Real|String} _id_or_key Numeric/enum index or string key to look up.
/// @returns {Real} Resolved array index.
function data_resolve_index(_data_array, _id_or_key) {
	if (is_string(_id_or_key)) {
		var _count = array_length(_data_array);
		for (var _i = 0; _i < _count; _i++) {
			var _entry = _data_array[_i];
			if (_entry != undefined && _entry.key == _id_or_key) {
				return _i;
			}
		}

		show_error($"Key '{_id_or_key}' was not found in data array.", true);
		return -1;
	}

	return real(_id_or_key);
}

function instance_find_equal_value(object, variable, value) {
	for (var i = 0; i < instance_number(object); i++) {
		if (variable_instance_get(instance_find(object, i), variable) == value) {
			return instance_find(object, i);
		}
	}
}

// Gets the array index from the value
function array_index_of(_array, _value) {
    for (var i = 0; i < array_length(_array); i++) {
        if (_array[i] == _value) return i;
    }
    return -1;
}
#endregion