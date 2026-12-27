-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        InverseKinematics3D = {
            type = 'TwoBone: arm or leg. CCD / FABRIK / Jacobian: chains. Spline: chain follows a '
                .. 'curve. LookAt: aim bones at a target. FK: pose bones by angles.',
            influence = 'Blend between the animation (0) and the solved pose (1).',
            priority = 'Order among the modifiers of one model; lower runs first.',
            debug = 'Draw the chain, target and pole over the 3D view.',
            rootBone = 'First bone of the chain (TwoBone: the upper arm or thigh).',
            midBone = 'Middle bone (elbow, knee). Empty = the parent of the tip bone.',
            tipBone = 'Last bone of the chain: the hand, foot, head or end effector.',
            target = 'Node the end of the chain reaches for or looks at.',
            pole = 'Node the elbow / knee bends toward.',
            softness = 'Model units over which the limb eases into full extension.',
            iterations = 'Solver passes per pose evaluation.',
            tolerance = 'Stop when the tip is this close to the target (model units).',
            maxStep = 'Largest rotation of one joint per iteration, in degrees (0 = unlimited for CCD).',
            jointLimit = 'How far a joint may leave the animated pose, in degrees (0 = unlimited).',
            damping = 'Jacobian damping relative to the chain length; higher is steadier but slower.',
            splineOffset = 'Slides the chain along the curve (model units). The curve goes through the '
                .. 'Node3D children of this node, in order.',
            forward = 'Bone-local axis that should face the target.',
            maxAngle = 'Largest turn away from the animated facing, in degrees (0 = unlimited).',
            smoothing = 'Follow speed in 1/second; 0 turns instantly.',
            rotation = 'Euler degrees (Z * Y * X) applied to every bone of the chain.',
            falloff = 'Scale of the rotation per joint along the chain (0.8 curls a finger).',
            fkMode = 'Additive turns the animated pose; FromRest ignores the animation.',
        },
    },
}
