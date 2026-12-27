-- Inspector descriptions of animators, tracks, trees, bones and ramps.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    Bone3D = {
        restPosition = 'Rest-pose position.',
        restRotation = 'Rest-pose rotation.',
        restScale = 'Rest-pose scale.',
        transformPosition = 'Offset of the bone from its animated pose, in the bone frame (model '
            .. 'units). It bends the skin. Zero together with the rotation costs nothing.',
        transformRotation = 'Rotation offset of the bone from its animated pose, in degrees, in '
            .. 'the bone frame. It bends the skin.',
    },
    AnimationTree = {
        definition = 'The graph table (see `engine/animation/tree`); used instead of '
            .. '`definitionFile` when set.',
        definitionFile = 'File that defines the graph.',
        active = 'Drives the Animator when on. Turn off to freeze the blend weights.',
        liveEdit = 'When the graph is built from AnimationGraphNode children, rebuild it as soon '
            .. 'as they are edited.',
        animator = 'The Animator of the model to drive. Empty uses the model this node sits under.',
        state = 'Active state of the first state machine in the graph.',
    },
    AnimationGraphNode = {
        type = 'Kind of graph node. The children are its inputs, in order (Blend: a, b; Add2: '
            .. 'base, add; OneShot: input, shot).',
        clip = 'Animation clip of the model this tree drives.',
        speed = 'Playback speed of the clip.',
        stretch = 'Extra speed factor of the played part of the clip.',
        playMode = 'Forward, or Backward from the end of the part.',
        loopMode = 'None plays once, Linear loops, PingPong turns around at the ends.',
        startTime = 'Seconds where the played part starts (0 = clip start).',
        endTime = 'Seconds where the played part ends (0 = clip end).',
        order = 'Layer of the clip; higher layers play over lower ones.',
        param = 'Name of the tree parameter that drives this node (set with tree:set). Empty '
            .. 'uses Value.',
        paramY = 'Name of the parameter for the second axis.',
        value = 'Fixed amount or scale, used when Param is empty.',
        blendMode = 'Interpolated mixes the neighbours, Discrete plays the nearest clip, Carry '
            .. 'also keeps the phase.',
        sync = 'Keep the clips of this node in one shared phase.',
        filter = 'Bone names (comma separated) this node affects; empty affects all bones.',
        filterChildren = 'Include the bones below the filtered ones.',
        reference = 'Pose the additive clips are measured against: their first frame, or the '
            .. 'rest pose.',
        request = 'Trigger name that starts the shot (tree:trigger).',
        abort = 'Trigger name that fades the shot out early.',
        fadeIn = 'Seconds the shot takes to fade in.',
        fadeOut = 'Seconds the shot takes to fade out.',
        restartOnRequest = 'Restart the shot when it is requested while playing.',
        shotMode = 'Blend replaces the pose, Add adds the shot on top.',
        fade = 'Crossfade seconds when the active input or state changes.',
        curve = 'Shape of the crossfade; Default is linear.',
        reset = 'Restart the chosen input when it becomes active.',
        startState = 'State the machine starts in (a child node name); empty uses the first by '
            .. 'name.',
        pointX = 'Position of this input on the first axis of the blend space.',
        pointY = 'Position of this input on the second axis of the blend space.',
    },
    AnimationTransition = {
        from = 'State the transition leaves; * is any state.',
        to = 'State the transition enters; End finishes the machine.',
        param = 'Parameter or trigger name that must be set for the transition to fire.',
        expression = 'Condition over the parameters, for example speed > 0.5 and not grounded.',
        onFinish = 'Fire when the current state has finished playing.',
        switch = 'Immediate, Sync (new state continues at the same phase) or AtEnd (wait for the '
            .. 'clip end).',
        advance = 'Auto fires by itself; Disabled is only used by travel.',
        priority = 'Lower numbers are tried first.',
        fade = 'Crossfade seconds; -1 uses the state machine fade.',
        curve = 'Shape of the crossfade; Default uses the state machine curve.',
        reset = 'Restart the target state when entering it.',
    },
    AnimationTrack = {
        clip = 'The animation clip this track plays (the animator sets it when it loads the clip).',
        additive = 'Adds the track on top of other tracks.',
        additiveReference = 'Reference pose used by additive tracks.',
        boneMask = 'Bones the track affects. Empty means all.',
        endTime = 'End of the played part of the clip, in seconds.',
        fadeIn = 'Seconds to fade the track in.',
        fadeOut = 'Seconds to fade the track out.',
        loopMode = 'How the track loops.',
        looped = 'Restart at the end.',
        order = 'Sort order of the track; larger is applied later.',
        playing = 'Whether it is playing.',
        speed = 'Speed.',
        startTime = 'Start of the played part of the clip, in seconds.',
        subtract = 'Subtracts the reference pose from the track.',
        timePosition = 'Playback position in seconds.',
        weight = 'Blend weight of the track.',
    },
    Ramp = {
        colorStops = 'Creation only: { time, color, transparency } stops the Ramp makes its gradient from.',
        adornee = 'Node whose properties the ramp changes. Empty uses the Parent.',
        goals = 'Property values to reach.',
        mode = 'Static: the ramp only supplies values (a gradient, a lifetime curve). Animated: '
            .. 'it plays and moves its target properties.',
        offset = 'Spatial gradient only: shifts the gradient over its UI parent, as a UDim2 '
            .. '(share of the content area plus pixels).',
        points = 'Progress keys over the pass: each point has a time (0..1) and a value; '
            .. 'a colour ramp holds colours instead of numbers.',
        rotation = 'Spatial gradient only: rotates the gradient, in degrees.',
        target = 'Colour ramp under a UI node: Background drives backgroundColor, Text drives '
            .. 'textColor.',
        transparency = 'Spatial gradient only: 0 is opaque, 1 is invisible.',
    },
    Animator = {
        model = 'The model instance this animator drives.',
    },
}
