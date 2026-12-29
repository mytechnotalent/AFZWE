#version 330
// Everything looks as through a night scope.

in vec2 fragTexCoord;                                   // place in the picture
in vec4 fragColor;                                      // light of the corner
uniform sampler2D texture0;                             // the picture
out vec4 finalColor;                                    // the result

void main() {
    vec4 p = texture(texture0, fragTexCoord);           // color of the picture
    float g = (p.r + p.g + p.b) / 3.0;                  // how bright is it?
    finalColor = vec4(g*0.2, g*1.6, g*0.3, 1.0);        // only green
}
