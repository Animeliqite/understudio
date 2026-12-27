/// @description Write text

if (!instance_exists(writer)) exit;

var _draw_args = {
	halign: fa_left,
	valign: fa_top,
	size: 1,
	visible: writer.visibleChars,
	font: fnt_main,
	alpha: 1,
	color: c_white,
	effect: "none",
	letter_width: global.mainFontWidth + 2,
	letter_height: global.mainFontHeight,
	letter_spacing: 0,
	line_spacing: 1,
	line_break: -1
};

draw_text_extended(textX, textY, writer.text, _draw_args);