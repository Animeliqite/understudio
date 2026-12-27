/// @description Set Heart Go To positions

heartX = encounterObject.x - obj_camerahandler.x;
heartY = encounterObject.y - obj_camerahandler.y;
encounterObject.canMove = false;

// Opening the menu at the same time this object is created would break the game
// It's fixed by the following code
if (obj_overworldmenu.active)
	obj_overworldmenu.active = false;

switch (encounterStyle) {
	case "normal":
		heartGoToX = 16;
		heartGoToY = 220;
		break;
	case "center":
		heartGoToX = 320;
		heartGoToY = 240;
		break;
}