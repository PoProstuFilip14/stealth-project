shader_type canvas_item;

void fragment() {
	bool is_changed = false;
	for(int y = -1; y <= 1; y++)
	for(int x = -1; x <= 1; x++)
	{
	    vec2 pixel_off = vec2(float(x), float(y));
	    vec4 tex = texture(TEXTURE, UV + pixel_off * TEXTURE_PIXEL_SIZE);
	    if(COLOR.a == 1.0 && (tex.a == 0.0 || UV.x < TEXTURE_PIXEL_SIZE.x || UV.x > 1.0 - TEXTURE_PIXEL_SIZE.x || UV.y < TEXTURE_PIXEL_SIZE.y || UV.y > 1.0 - TEXTURE_PIXEL_SIZE.y))
	    {
	        COLOR = vec4(1.0, 1.0, 1.0, 0.8);
			is_changed = true;
	        break;
	    }
	}
	
	if (!is_changed){
		COLOR = vec4(1.0, 1.0, 1.0, 0.0);
	}
}
