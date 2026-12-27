-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        Ragdoll3D = {
            active = 'On: the skeleton follows physical bodies. Off: the animation drives it.',
            rig = 'How the bones are grouped into segments.',
            source = 'Body whose velocity the ragdoll starts with (the character body).',
            density = 'Mass per volume of every segment.',
            friction = 'Surface friction of the segments.',
            damping = 'Linear and angular damping: higher settles sooner.',
            thickness = 'Capsule radius as a fraction of the segment length.',
            jointLimit = 'Swing and twist limit of the joints in degrees (scaled per joint).',
            priority = 'Order among the modifiers of one model; lower runs first.',
            status = 'Why the ragdoll could not start, if it could not.',
        },
    },
}
