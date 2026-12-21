shader_type canvas_item;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform float scan = 0.0;
uniform float veil = 0.0;
uniform vec2 title_ramp = vec2(.025,.55);
uniform float title = 0.0;
uniform float blink = 0.0;
void fragment() {
 vec2 uv=SCREEN_UV;
 vec2 p=uv-.5;
 float r=dot(p,p);
 vec3 c=textureLod(scene,uv,0.).rgb;
 float noise=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
 if(scan>0.0){
  float y=dot(c,vec3(.24,.64,.12));
  vec3 night=vec3(.048,.117,.109)+vec3(.69,1.0,.89)*pow(max(y,0.),.81);
  night+=.012*sin(FRAGCOORD.y*2.095);
  c=mix(c,night,scan*.88);
 }
 c*=1.-smoothstep(.08,.57,r)*.51;
 c=mix(c,c*vec3(.11,.14,.15),veil);
 c=mix(c,vec3(.019,.027,.034),title*(1.-smoothstep(title_ramp.x,title_ramp.y,uv.x))*.89);
 c+=vec3((noise-.5)*.028);
 COLOR=vec4(mix(c,vec3(.9,.99,.96),blink),1.);
}
