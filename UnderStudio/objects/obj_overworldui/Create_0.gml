/// @description Initialize

state = -1;							// Current state
stateExecutedOnce = false;			// Is the state executed once?
prevState = state;					// The previous state
subState = 0;						// The sub state

dialogueText = "";					// The text the writer is going to show to the screen
dialogueFace = undefined;			// The face the dialogue box is going to show
dialogueFaceIndex = 0;				// The dialogue face image index
dialogueVoice = snd_defaultvoice;	// The voice that's going to play
dialogueCompleted = false;			// Is the dialogue completed?
dialogueFont = fnt_main;			// The current dialogue font
dialogueWriter = noone;				// The dialogue writer
dialogueIsOnTop = undefined;		// Is the dialogue box on top?
dialogueAlignY = 0;					// Dialogue align in the Y axis
dialogueArgs = {};
dialogueAlpha = 1;
dialogueBox = noone;
dialogueTransitionTimer = 0;
dialogueTransitionDuration = 0;
dialoguePendingResume = false;
dialogueRestartAfterEnd = false;

dialogueLinePrefix = "  ";
dialogueChoiceMode = CHOICE_MODE.DELTARUNE;
dialogueChoiceActive = false;
dialogueChoiceOptions = [];
dialogueChoiceSelection = 0;
dialogueChoiceWriters = [];
dialogueChoiceVoice = undefined;
dialogueChoiceDelay1 = 15;
dialogueChoiceDelay2 = 15;
legacyChoicePhase = 0;
legacyChoiceTimer = 0;
dialogueOpenIntoChoice = false;

/// @description Destroys the main prompt writer and any legacy choice option writers.
_destroyDialogueWriters = function() {
	if (instance_exists(dialogueWriter)) {
		instance_destroy(dialogueWriter);
	}
	dialogueWriter = noone;

	for (var _i = 0; _i < array_length(dialogueChoiceWriters); _i++) {
		if (instance_exists(dialogueChoiceWriters[_i])) {
			instance_destroy(dialogueChoiceWriters[_i]);
		}
	}
	dialogueChoiceWriters = [];
}

/// @description Creates a typewriter instance for a legacy inline choice option.
/// @param {String} _text Choice option string to typewrite.
/// @returns {Id.Instance} Created obj_textwriter instance.
_createChoiceWriter = function(_text) {
	var _writer = instance_create_depth(0, 0, 0, obj_textwriter);
	var _choice_voice = (dialogueChoiceVoice != undefined) ? dialogueChoiceVoice : dialogueVoice;
	with (_writer) {
		voice = _choice_voice;
		textSpeed = 0;
		formatText = false;
		wrapWidth = -1;
		drawText = false;
		setText(_text);
	}
	return _writer;
}

/// @description Immediately completes the prompt and all legacy choice option writers.
_skipLegacyChoice = function() {
	if (instance_exists(dialogueWriter)) {
		dialogueWriter.skipText = true;
		dialogueWriter.visibleChars = string_length(dialogueWriter.rawText);
		dialogueWriter.parserPos = string_length(dialogueWriter.text);
		dialogueWriter.completed = true;
	}

	var _choice_count = array_length(dialogueChoiceOptions);
	for (var _i = 0; _i < _choice_count; _i++) {
		if (_i >= array_length(dialogueChoiceWriters) || !instance_exists(dialogueChoiceWriters[_i])) {
			dialogueChoiceWriters[_i] = _createChoiceWriter(dialogueChoiceOptions[_i]);
		}
		var _opt_writer = dialogueChoiceWriters[_i];
		_opt_writer.skipText = true;
		_opt_writer.visibleChars = string_length(_opt_writer.rawText);
		_opt_writer.parserPos = string_length(_opt_writer.text);
		_opt_writer.completed = true;
	}

	legacyChoiceTimer = 0;
	legacyChoicePhase = 5;
}

/// @description Routes dialogue box state after resumeScene() or selectChoice() returns.
_handlePostResume = function() {
	var _dx_state = global.dxInterpreter.state;

	if (_dx_state == DiannexInterpreterState.InText) {
		dialogueOpenIntoChoice = false;
		if (instance_exists(dialogueBox) && dialogueBox.object_index != global.dialogueStyle) {
			_closeDialogueBox(false, true);
		}
		else if (instance_exists(dialogueBox)) {
			if (subState != 0) {
				subState = 1;
			}
		}
		else {
			state = 0;
			_openDialogueBox();
		}
	}
	else if (_dx_state == DiannexInterpreterState.InChoice) {
		var _open_choice_menu = (dialogueChoiceMode == CHOICE_MODE.DELTARUNE);
		dialogueOpenIntoChoice = _open_choice_menu;
		if (instance_exists(dialogueBox) && dialogueBox.object_index != global.dialogueStyle) {
			_closeDialogueBox(false, true);
		}
		else if (instance_exists(dialogueBox)) {
			if (subState != 0) {
				subState = _open_choice_menu ? 3 : 1;
			}
		}
		else {
			state = 0;
			_openDialogueBox();
		}
	}
	else if (instance_exists(dialogueBox)) {
		dialogueOpenIntoChoice = false;
		_closeDialogueBox(false, false);
	}
	else {
		dialogueOpenIntoChoice = false;
		if (!dx_is_active() || dx_is_paused()) {
			state = -1;
		}
		subState = 0;
	}
}

/// @description Instantiates the active dialogue style object and starts its opening transition.
_openDialogueBox = function() {
	dialogueBox = instance_create_depth(0, 0, depth, global.dialogueStyle);
	var _transition = dialogueBox.onDialogueBegin();
	dialogueTransitionDuration = max(0, _transition.duration);
	dialogueTransitionTimer = 0;
	dialogueBox.transitionDuration = dialogueTransitionDuration;
	dialogueBox.transitionTimer = 0;

	if (dialogueTransitionDuration <= 0) {
		dialogueBox.transitionProgress = 1;
		subState = dialogueOpenIntoChoice ? 3 : 1;
	}
	else {
		dialogueBox.transitionProgress = 0;
		subState = 0;
	}
}

/// @description Starts the closing transition on the active dialogue box.
/// @param {Bool} _pending_resume True to call resumeScene() after the box finishes closing.
/// @param {Bool} _restart_after_end True to immediately open a new dialogue box after closing.
_closeDialogueBox = function(_pending_resume, _restart_after_end) {
	dialoguePendingResume = _pending_resume;
	dialogueRestartAfterEnd = _restart_after_end;

	var _transition = dialogueBox.onDialogueEnd();
	dialogueTransitionDuration = max(0, _transition.duration);
	dialogueTransitionTimer = 0;
	dialogueBox.transitionDuration = dialogueTransitionDuration;
	dialogueBox.transitionTimer = 0;

	if (dialogueTransitionDuration <= 0) {
		dialogueBox.transitionProgress = 0;
		_finishCloseDialogueBox();
	}
	else {
		dialogueBox.transitionProgress = 1;
		subState = 2;
	}
}

/// @description Destroys the dialogue box and resumes, restarts with a new style, or exits dialogue.
_finishCloseDialogueBox = function() {
	if (instance_exists(dialogueBox)) {
		instance_destroy(dialogueBox);
	}
	dialogueBox = noone;

	var _should_resume = dialoguePendingResume;
	var _should_restart = dialogueRestartAfterEnd;
	dialoguePendingResume = false;
	dialogueRestartAfterEnd = false;

	if (_should_resume) {
		state = -1;
		subState = 0;
		dialogueText = "";
		global.dxInterpreter.resumeScene();
		_handlePostResume();
		return;
	}

	if (_should_restart) {
		state = 0;
		_openDialogueBox();
		return;
	}

	dialogueText = "";
	dialogueOpenIntoChoice = false;
	if (!dx_is_active() || dx_is_paused()) {
		state = -1;
	}
	subState = 0;
}