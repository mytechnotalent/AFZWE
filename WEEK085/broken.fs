#version 330
// The far end is as bright as the near one.

in vec2 fragTexCoord;                                   // place in the picture
in vec4 fragColor;                                      // light of the corner
uniform sampler2D texture0;                             // the picture
out vec4 finalColor;                                    // the result

void main() {
    vec4 p = texture(texture0, fragTexCoord);           // color of the picture
    float far = gl_FragCoord.w;                         // how far is it?
    float s = fragColor.r / (1.0 + far / 200.0);        // far things are darker
    finalColor = vec4(p.rgb * s * 2.0, 1.0);            // color times light
}
