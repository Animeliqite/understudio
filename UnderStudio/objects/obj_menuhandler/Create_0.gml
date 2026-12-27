/// @description Initialize Menu State, Save Data, and Naming Assets

state = 0;
subState = 0;
selection = 0;
prevSelection = 0;

existingSlots = save_list_slots();
hasSave = array_length(existingSlots) > 0;
saveSlot = hasSave ? existingSlots[0] : 0;
saveInfo = hasSave ? save_get_slot_info(saveSlot) : undefined;
if (is_struct(saveInfo)) {
	global.playerName = saveInfo.name;
}

namingName = "";
namingHeader = dx_getdef("ui_menu", "naming_title");
namingLetters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
namingOptions = [
	dx_getdef("ui_global", "choice_exit"),
	dx_getdef("ui_menu", "choice_backspace"),
	dx_getdef("ui_global", "choice_confirm")
];
namingRows = 7;

namingHeaderConfirm = dx_getdef("ui_menu", "naming_title_confirm");
namingOptionsConfirm = [
	dx_getdef("ui_global", "choice_no"),
	dx_getdef("ui_global", "choice_yes")
];
namingNameXOffset = 0;
namingNameYOffset = 0;
namingNameScale = 0;

musicFile = song_load("menu0");
menuMusic = song_play(musicFile, 1, 1);
tweenExecutedOnce = false;
cymbalFader = noone;

settingsCurtainX = [320, 320];