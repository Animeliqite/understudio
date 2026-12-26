/// @description Write Flavor Text

var _obj = id;

if (!instance_exists(flavorWriter)) {
	var _left_pad = (_obj.flavorFace != undefined) ? 146 : 28;
	var _right_pad = 28;
	var _wrap_width = instance_exists(obj_battleboardhandler)
		? (obj_battleboardhandler.width * 2) - _left_pad - _right_pad
		: -1;

	flavorWriter = instance_create_depth(0, 0, 0, obj_textwriter);
	with (flavorWriter) {
		voice = _obj.flavorVoice;
		textSpeed = 0;
		drawText = false;
		linePrefix = _obj.flavorLinePrefix;
		wrapWidth = _wrap_width;
		textArgs.font = _obj.flavorFont;
		textArgs.letter_width = global.mainFontWidth;
		textArgs.letter_spacing = 0;
		setText(_obj.flavorText);
	}
}
else {
	instance_destroy(flavorWriter);
	event_user(0);
}