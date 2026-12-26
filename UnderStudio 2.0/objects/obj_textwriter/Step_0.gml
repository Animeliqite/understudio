/// @description Update Typewriter State

if (completed) exit;

if (skipText && skippable) {
	visibleChars = string_length(rawText);
	parserPos = string_length(text);
	completed = true;
	exit;
}

if (voiceCooldown > 0) {
	voiceCooldown = max(0, voiceCooldown - 1);
}

if (holdTimer > 0) {
	holdTimer--;
}
else {
	var _base_hold = max(0, textSpeed);
	holdTimer = _base_hold;

	var _reveal_amount = (textSpeed < 0) ? -textSpeed + 1 : 1;

	repeat (_reveal_amount) {
		if (!completed) {
			event_user(0);
			if (holdTimer > _base_hold) {
				break;
			}
		}
		else {
			break;
		}
	}
}