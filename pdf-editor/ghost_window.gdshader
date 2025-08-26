shader_type canvas_item;
uniform float scale_factor = 10.;
uniform float move_speed = 10.;
uniform vec4 colour_a = vec4(0,0,0,0);
uniform vec4 colour_b = vec4(1,1,1,1);

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}


void fragment() {
	vec2 centre_gravity = vec2(0.5f-SCREEN_UV.x, 0.5f-SCREEN_UV.y);
	//centre_gravity = normalize(centre_gravity);
	vec2 move_factor = (sin(TIME/ 10.)+1.)*5. * centre_gravity * move_speed;
	float horizontal = floor((SCREEN_UV.x /SCREEN_PIXEL_SIZE.x / scale_factor) + move_factor.x);
	float vertical = floor((SCREEN_UV.y/SCREEN_PIXEL_SIZE.y /  scale_factor) + move_factor.y);
	float checker = horizontal + vertical;
	checker = fract(checker*0.5);
	
	COLOR = vec4(checker * 1.5);
	COLOR *= modulate;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
