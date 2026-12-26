/// @description Initialize

state = BATTLE_STATE.BUTTON;
stateNext = undefined;
stateExecutedOnce = false;

stateConditionToTurnArgs = [];

/// @description Default condition evaluated before entering an enemy turn.
/// @returns {Bool} True when ready to enter the turn.
stateConditionToTurn = function() {
	return true;
}

encounterData = battle_get_encounter_data();
encounterHandler = noone;

menu = BATTLE_MENU.NONE;
menuNext = undefined;
menuExecutedOnce = false;

selectionButton = 0;
selectionEnemy = 0;
selectionAct = [0, 0];
selectionItem = [0, 0];
selectionItemPage = 0;
selectionSpare = 0;
actionResultCompletion = undefined;

flavorWriter = noone;
flavorText = "* Monsters block the way!";
defaultFlavorText = flavorText;
flavorSpeaker = "none_alt";
resultText = "* YOU WON!\n* You earned {0} EXP and {1} GOLD.";

rewardXp = 0;
rewardGold = 0;

isFleeable = encounterData.isFleeable;
fleeChance = encounterData.initialFleeChance;
fleeChanceIncrement = 10;

activeButton = BATTLE_BUTTON.FIGHT;
selectionOption = 0;
selectionOptionPage = 0;

highlightButtons = false;
battleEnded = false;
damageAccuracy = 0;
cutsceneStarted = false;
battleSong = song_load(encounterData.music);

flavorFace = undefined;
flavorVoice = undefined;
flavorFont = fnt_main;

flavorActionText = "";
flavorActionTextRight = "";

battleEnemies = [];

screen_fade(1, 0, 15);
song_play(battleSong);
battle_set_menu_text(flavorText);

event_user(1);

/// @description Sets the text drawn in the left and optional right columns of the battle box.
/// @param {String} _text Left column menu text.
/// @param {String} [_right_text] Right column menu text.
drawMenuText = function(_text, _right_text = "") {
	flavorActionText = _text;
	flavorActionTextRight = _right_text;
}