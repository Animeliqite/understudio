/// @description Draw the fader

var colorOld = draw_get_color(), alphaOld = draw_get_alpha();
var w = GAME_BASE_WIDTH, h = GAME_BASE_HEIGHT;

draw_set_color(faderColor);
draw_set_alpha(faderAlpha);
draw_rectangle(0, 0, w, h, false);

draw_set_color(colorOld);
draw_set_alpha(alphaOld);