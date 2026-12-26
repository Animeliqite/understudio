if (speed > 0)
	speed -= 0.4;
else {
	if (image_alpha > 0)
		image_alpha -= 0.4;
	else
		instance_destroy();
}