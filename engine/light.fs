#version 330
// Light of the engine. The card runs this for every point of the window.

in vec2 fragTexCoord;
in vec4 fragColor;
uniform sampler2D texture0;
out vec4 finalColor;

void main() {
    vec4 paint = texture(texture0, fragTexCoord);
    if (paint.a < 0.5) discard;
    float far = 1.0 / gl_FragCoord.w;
    float shade = fragColor.r * (0.5 + 1.8 / (1.0 + far / 400.0));
    finalColor = vec4(pow(paint.rgb * shade, vec3(0.75)), 1.0);
}
