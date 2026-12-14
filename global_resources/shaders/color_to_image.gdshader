shader_type canvas_item;
uniform sampler2D image: filter_nearest;
uniform vec4 target_color;

void fragment(){
	vec2 local_uv = (UV - REGION_RECT.xy) / REGION_RECT.zw;
	if (COLOR==target_color)
 		COLOR = texture(image, local_uv);
}
