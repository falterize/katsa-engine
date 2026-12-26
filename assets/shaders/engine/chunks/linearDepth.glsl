// The one place that turns a 0..1 depth value back into a view distance along the camera axis.
// `depthRange` is (projection[11], projection[12]) of the camera and `orthographic` its kind; both
// are sent by graphics/shaders/cameraUniforms.lua (CameraUniforms.sendDepth).
uniform highp vec2 depthRange;
uniform bool orthographic;

// linear_depth(raw): the user-shader name, for a value read from a hint_depth_texture sampler.
highp float linear_depth(highp float raw) {
    highp float ndc = raw * 2.0 - 1.0;
    if (orthographic) {
        return (ndc - depthRange.y) / depthRange.x;
    }
    return depthRange.y / (ndc - depthRange.x);
}
