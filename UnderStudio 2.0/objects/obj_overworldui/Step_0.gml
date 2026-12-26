/// @description Functionality

var player = obj_player;
var playerExists = (instance_exists(player));
switch (state) {
	case -1:
		if (!dx_is_active() && playerExists)
			player.canMoveDialogue = true;
		break;
	case 0:
		stateExecutedOnce = false;
		prevState = 0;
		if (playerExists) player.canMoveDialogue = false;

		if (!instance_exists(dialogueBox)) {
			_openDialogueBox();
		}

		switch (subState) {
			case 0:
				dialogueTransitionTimer++;
				dialogueBox.transitionTimer = dialogueTransitionTimer;
				dialogueBox.transitionProgress = min(1, dialogueTransitionTimer / dialogueTransitionDuration);

				if (dialogueTransitionTimer >= dialogueTransitionDuration) {
					dialogueBox.transitionProgress = 1;
					subState = dialogueOpenIntoChoice ? 3 : 1;
				}
				break;

			case 1:
				var _is_legacy_choice = (dialogueChoiceActive && dialogueChoiceMode == CHOICE_MODE.LEGACY);

				if (!instance_exists(dialogueWriter)) {
					dialogueWriter = instance_create_depth(0, 0, 0, obj_textwriter);
					with (dialogueWriter) {
						voice = obj_overworldui.dialogueVoice;
						textSpeed = 0;
						drawText = false;
						linePrefix = obj_overworldui.dialogueLinePrefix;
						wrapWidth = obj_overworldui.dialogueBox.getTextWrapWidth();
						textArgs.font = obj_overworldui.dialogueFont;
						textArgs.letter_width = global.mainFontWidth;
						textArgs.letter_spacing = 0;
						setText(obj_overworldui.dialogueText);
					}
					break;
				}

				if (_is_legacy_choice) {
					if (legacyChoicePhase == 0) {
						if (dialogueWriter.completed) {
							if (instance_exists(global.dialogueInteractedTo))
								global.dialogueInteractedTo.image_index = 0;
							dialogueFaceIndex = 0;

							if (array_length(dialogueChoiceOptions) > 0) {
								legacyChoiceTimer = dialogueChoiceDelay1;
								legacyChoicePhase = 1;
							}
							else {
								legacyChoicePhase = 5;
							}
						}
						else {
							if (instance_exists(global.dialogueInteractedTo))
								global.dialogueInteractedTo.image_index += 0.25;
							dialogueFaceIndex += 0.25;

							if (BT_SHIFT_P) {
								_skipLegacyChoice();
							}
						}
					}
					else if (legacyChoicePhase == 1) {
						if (BT_SHIFT_P) {
							_skipLegacyChoice();
						}
						else if (legacyChoiceTimer > 0) {
							legacyChoiceTimer--;
						}
						else {
							dialogueChoiceWriters[0] = _createChoiceWriter(dialogueChoiceOptions[0]);
							legacyChoicePhase = 2;
						}
					}
					else if (legacyChoicePhase == 2) {
						if (BT_SHIFT_P) {
							_skipLegacyChoice();
						}
						else if (dialogueChoiceWriters[0].completed) {
							if (array_length(dialogueChoiceOptions) > 1) {
								legacyChoiceTimer = dialogueChoiceDelay2;
								legacyChoicePhase = 3;
							}
							else {
								legacyChoicePhase = 5;
							}
						}
					}
					else if (legacyChoicePhase == 3) {
						if (BT_SHIFT_P) {
							_skipLegacyChoice();
						}
						else if (legacyChoiceTimer > 0) {
							legacyChoiceTimer--;
						}
						else {
							dialogueChoiceWriters[1] = _createChoiceWriter(dialogueChoiceOptions[1]);
							legacyChoicePhase = 4;
						}
					}
					else if (legacyChoicePhase == 4) {
						if (BT_SHIFT_P) {
							_skipLegacyChoice();
						}
						else if (dialogueChoiceWriters[1].completed) {
							legacyChoicePhase = 5;
						}
					}
					else if (legacyChoicePhase == 5) {
						dialogueCompleted = true;
						var _choice_count = array_length(dialogueChoiceOptions);
						var _prev_selection = dialogueChoiceSelection;

						if (BT_LEFT_P) dialogueChoiceSelection = number_sub_wrap(dialogueChoiceSelection, 0, _choice_count);
						if (BT_RIGHT_P) dialogueChoiceSelection = number_add_wrap(dialogueChoiceSelection, 0, _choice_count);

						if (_prev_selection != dialogueChoiceSelection && _choice_count > 1) {
							sfx_play(snd_menumove);
						}

						if (BT_ENTER_P) {
							var _selected = dialogueChoiceSelection;
							sfx_play(snd_menuselect);
							_destroyDialogueWriters();
							dialogueCompleted = false;
							dialogueFace = undefined;
							dialogueChoiceActive = false;
							dialogueChoiceOptions = [];
							dialogueChoiceSelection = 0;
							legacyChoicePhase = 0;
							legacyChoiceTimer = 0;

							global.dxInterpreter.selectChoice(_selected);
							_handlePostResume();
						}
					}
					break;
				}

				if (dialogueWriter.completed) {
					if (instance_exists(global.dialogueInteractedTo))
						global.dialogueInteractedTo.image_index = 0;

					dialogueFaceIndex = 0;

					if (BT_ENTER_P) {
						_destroyDialogueWriters();
						dialogueCompleted = false;
						dialogueFace = undefined;

						if (!dialogueBox.keepOpenOnContinue) {
							_closeDialogueBox(true, false);
						}
						else {
							global.dxInterpreter.resumeScene();
							_handlePostResume();
						}
					}
					else {
						dialogueCompleted = true;
					}
				}
				else {
					if (instance_exists(global.dialogueInteractedTo))
						global.dialogueInteractedTo.image_index += 0.25;

					dialogueFaceIndex += 0.25;

					if (BT_SHIFT_P) {
						dialogueWriter.skipText = true;
					}
				}
				break;

			case 2:
				dialogueTransitionTimer++;
				dialogueBox.transitionTimer = dialogueTransitionTimer;
				dialogueBox.transitionProgress = max(0, 1 - (dialogueTransitionTimer / dialogueTransitionDuration));

				if (dialogueTransitionTimer >= dialogueTransitionDuration) {
					dialogueBox.transitionProgress = 0;
					_finishCloseDialogueBox();
				}
				break;

			case 3:
				var _choice_count = array_length(dialogueChoiceOptions);
				if (_choice_count <= 0) {
					break;
				}

				var _prev_selection = dialogueChoiceSelection;
				if (_choice_count <= 2) {
					if (BT_LEFT_P) dialogueChoiceSelection = number_sub_wrap(dialogueChoiceSelection, 0, _choice_count);
					if (BT_RIGHT_P) dialogueChoiceSelection = number_add_wrap(dialogueChoiceSelection, 0, _choice_count);
				}
				else {
					var _col = dialogueChoiceSelection mod 2;
					var _row = dialogueChoiceSelection div 2;
					var _total_rows = ceil(_choice_count / 2);

					if (BT_UP_P) _row = number_sub_wrap(_row, 0, _total_rows);
					if (BT_DOWN_P) _row = number_add_wrap(_row, 0, _total_rows);
					if (BT_LEFT_P || BT_RIGHT_P) _col = 1 - _col;

					var _next_selection = (_row * 2) + _col;
					if (_next_selection >= _choice_count) {
						_col = 0;
						_next_selection = _row * 2;
					}
					dialogueChoiceSelection = _next_selection;
				}

				if (_prev_selection != dialogueChoiceSelection) {
					sfx_play(snd_menumove);
				}

				if (BT_ENTER_P) {
					var _selected = dialogueChoiceSelection;
					sfx_play(snd_menuselect);
					dialogueChoiceActive = false;
					dialogueChoiceOptions = [];
					dialogueChoiceSelection = 0;

					global.dxInterpreter.selectChoice(_selected);
					_handlePostResume();
				}
				break;
		}
}