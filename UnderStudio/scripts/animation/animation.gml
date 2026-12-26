/// @description Creates a tween animation on an instance variable.
/// @param {Id.Instance} _instance Target instance to animate.
/// @param {String} _variable Name of the instance variable to tween.
/// @param {Real} _target_value Destination value (or delta if _relative is true).
/// @param {String} [_curve_sub_name] Curve identifier used by obj_animationhandler.
/// @param {Real} [_seconds] Duration passed to obj_animationhandler.
/// @param {Bool} [_relative] If true, treats _target_value as an offset from the current value.
/// @param {Real} [_delay] Delay before the tween starts.
function execute_tween(_instance, _variable, _target_value, _curve_sub_name = "linear", _seconds = 1, _relative = false, _delay = 0) {
	var _start_value = variable_instance_get(_instance, _variable);
	var _tween = instance_create_depth(0, 0, 0, obj_animationhandler);
	_tween.curveTimer = 0;
	_tween.curveName = _curve_sub_name;
	_tween.targetInstance = _instance;
	_tween.targetVariable = _variable;
	_tween.oldValue = _start_value;
	_tween.newValue = _target_value - (_relative ? 0 : _start_value);
	_tween.duration = _seconds;
	_tween.delay = _delay;
}

/// @description Checks whether an active tween exists for an instance and optional variable name.
/// @param {Id.Instance} _instance Target instance being tweened.
/// @param {String|Undefined} [_variable] Optional variable name to match.
/// @returns {Bool} True if a matching tween instance exists.
function tween_exists(_instance, _variable = undefined) {
	var _count = instance_number(obj_animationhandler);
	for (var _i = 0; _i < _count; _i++) {
		var _tween = instance_find(obj_animationhandler, _i);
		if (_tween.targetInstance == _instance && (_variable == undefined || _tween.targetVariable == _variable)) {
			return true;
		}
	}
	return false;
}

/// @description Destroys active tweens matching an instance and optional variable name.
/// @param {Id.Instance} _instance Target instance being tweened.
/// @param {String|Undefined} [_variable] Optional variable name to match.
/// @param {Bool} [_skip] If true, snaps the target variable to its final value before destroying the tween.
function tween_destroy(_instance, _variable = undefined, _skip = false) {
	for (var _i = instance_number(obj_animationhandler) - 1; _i >= 0; _i--) {
		var _tween = instance_find(obj_animationhandler, _i);
		if (_tween.targetInstance == _instance && (_variable == undefined || _tween.targetVariable == _variable)) {
			if (_skip) {
				variable_instance_set(_tween.targetInstance, _tween.targetVariable, _tween.oldValue + _tween.newValue);
			}
			instance_destroy(_tween);
		}
	}
}

// This script creates a fader object which fades in/out the screen.
function screen_fade(alphaBegin, alphaStop, duration = 15, fadingColor = c_black) {
	// If the fading handler exists, destroy it
	if (instance_exists(obj_fadinghandler))
		instance_destroy(obj_fadinghandler);
	
	// Set the values
	var faderInst = instance_create_depth(0, 0, -1000, obj_fadinghandler)
	with (faderInst) {
		faderAlpha = alphaBegin;
		faderAlphaTarget = alphaStop;
		faderDuration = duration;
		faderColor = fadingColor;
	}
	
	return faderInst;
}