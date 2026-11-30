shader_type canvas_item;
// GlowDissolve by hjm1fb, gl-transitions. Adapted to dissolve the actual art silhouette onto the live card.
/*
MIT License

Copyright (c) 2017-present gl-transitions contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

Note: Individual transitions in the transitions/ directory may have their own
license specified in their file header comments. When no license is specified,
the transition is covered by this MIT license.
*/
uniform float reveal : hint_range(0, 1);
uniform vec4 metal : source_color;
vec4 transition(vec4 art, vec3 shadow, float progress) {
  vec4 from = vec4(shadow, 1.0);
  vec4 to = vec4(0.0);
  vec4 outColor;
  float burn;
  burn = 0.5 + 0.5 * (0.299 * art.r + 0.587 * art.g + 0.114 * art.b);

  float show = burn - progress;
  if (show < 0.001) {
    outColor = to;
  } else {
    float factor = 1.0 - smoothstep(0.0, 0.09, show);
    vec3 burnColor = mix(metal.rgb * 0.75, vec3(1.0, 0.98, 0.91), factor);
    burnColor = pow(burnColor, vec3(1.2));
    vec3 finalRGB = mix(from.rgb, burnColor, factor * step(0.0001, progress));
    outColor = vec4(finalRGB, from.a); // straight alpha, like the images
  }
  return outColor;
}

void fragment() {
    vec4 art = texture(TEXTURE, UV);
    float light = dot(art.rgb, vec3(0.299, 0.587, 0.114));
    vec3 shadow = mix(vec3(0.034, 0.047, 0.065), metal.rgb * 0.62, smoothstep(0.33, 0.58, light));
    COLOR = transition(art, shadow, reveal * 0.58 + 0.44);
    if (reveal <= 0.0) { COLOR = vec4(shadow, 1.0); }
}
