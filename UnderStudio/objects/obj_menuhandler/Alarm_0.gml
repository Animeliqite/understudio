/// @description Proceed to the next room

if (instance_exists(cymbalFader)) {
	instance_destroy(cymbalFader);
}
global.playerName = namingName;
song_stop(musicFile);
room_goto_next();