#version 330
// Green fog hides what is far away.

in vec2 fragTexCoord;                                   // place in the picture
in vec4 fragColor;                                      // light of the corner
uniform sampler2D texture0;                             // the picture
out vec4 finalColor;                                    // the result

void main() {
    vec4 p = texture(texture0, fragTexCoord);           // color of the picture
    float far = 1.0 / gl_FragCoord.w;                   // how far is it?
    float f = min(far / 900.0, 1.0);                    // how much fog, 0 to 1
    vec3 fog = vec3(0.10, 0.25, 0.18);                  // color of the fog
    vec3 c = p.rgb * fragColor.r;                       // color without fog
    finalColor = vec4(mix(c, fog, f), 1.0);             // mix both
}
