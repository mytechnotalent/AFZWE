#version 330
// Only four steps for each color.

in vec2 fragTexCoord;                                   // place in the picture
in vec4 fragColor;                                      // light of the corner
uniform sampler2D texture0;                             // the picture
out vec4 finalColor;                                    // the result

void main() {
    vec4 p = texture(texture0, fragTexCoord);           // color of the picture
    vec3 c = floor(p.rgb * 6.0) / 4.0;                  // only a few steps
    finalColor = vec4(c * (fragColor.r + 0.3), 1.0);    // times the light
}
