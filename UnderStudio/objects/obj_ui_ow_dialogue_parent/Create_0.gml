/// @description Initialize Base Overworld Dialogue Box

ui = obj_overworldui;
keepOpenOnContinue = true;
transitionTimer = 0;
transitionDuration = 0;
transitionProgress = 1;

/// @description Runs when a dialogue box opens. Override to animate and return a frame duration.
/// @returns {Struct} Transition settings struct containing duration in frames.
onDialogueBegin = function() {
	return { duration: 0 };
}

/// @description Runs when a dialogue box closes. Override to animate and return a frame duration.
/// @returns {Struct} Transition settings struct containing duration in frames.
onDialogueEnd = function() {
	return { duration: 0 };
}

/// @description Returns whether the dialogue box should draw at the top of the screen.
/// @returns {Bool} True when positioned on top, false when on the bottom.
getIsOnTop = function() {
	var _cam = obj_camerahandler;
	if (ui.dialogueIsOnTop == undefined && instance_exists(_cam.currTarget)) {
		return (_cam.posCenterY < _cam.currTarget.y);
	}
	return bool(ui.dialogueIsOnTop);
}

/// @description Returns the maximum pixel width for wrapped dialogue text (-1 disables wrapping).
/// @returns {Real} Wrap width in pixels.
getTextWrapWidth = function() {
	return -1;
}

/// @description Draws Undertale-style inline choices inside the dialogue box.
/// @param {Real} _text_x X origin of the main dialogue text.
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawLegacyChoices = function(_text_x, _y_offset) {
	
}

/// @description Draws Deltarune-style post-dialogue choices inside the dialogue box.
/// @param {Real} _y_offset Vertical offset for top vs bottom box placement.
drawDeltaruneChoices = function(_y_offset) {
	
}

/// @description Draws the dialogue box. Override in child style objects.
drawDialogue = function() {
	
}