-- Inspector descriptions of bodies, colliders and constraints.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    Collider2D = {
        alphaThreshold = 'Image shape: pixels with alpha above this value count as solid (0..1).',
        collisionLevel = 'Image shape quality. Simple: one outline of the opaque area; Convex: '
            .. 'convex pieces; Detailed: keeps transparent holes, within maxFixtures.',
        imageResolution = 'Image shape: the image is sampled on a grid of at most this many '
            .. 'pixels along its longest side before the outline is built.',
        maxFixtures = 'Upper bound of Box2D fixtures one image or polygon shape may create.',
        loop = 'Chain shape: join the last vertex to the first so the chain is closed.',
        vertices = 'Polygon, Edge and Chain shapes: local points {x, y} in world units, '
            .. 'counterclockwise for a polygon.',
        density = 'Mass per area (2D) or volume (3D).',
        friction = 'Friction coefficient.',
        image = 'Path of the image.',
        isTrigger = 'Reports overlaps but does not collide.',
        points = 'Polygon points in local coordinates.',
        shape = 'Shape of the collider or emitter.',
        enabled = 'Off: the body ignores this collider (no collision, query or trigger).',
        radius = 'Radius of the Circle shape, in world units.',
    },
    Body3D = {
        angularVelocity = 'Angular velocity.',
        autoSleep = 'Allow the solver to put the body to sleep when it rests.',
        bodyType = 'Static, Kinematic or Dynamic.',
        bullet = 'Continuous collision detection against fast-moving bodies.',
        density = 'Mass per area (2D) or volume (3D).',
        friction = 'Friction coefficient.',
        gravityScale = 'Multiplier of the world gravity for this body.',
        isSleeping = 'Read-only: the solver has put the body to sleep.',
        rotationFactor = 'Per-axis factor on the rotation the solver may apply.',
        velocity = 'Linear velocity.',
        mass = 'Mass in kg. Shows density-derived mass until an explicit override is authored; '
            .. 'effective only for dynamic bodies.',
    },
    Collider3D = {
        canCollide = 'Whether the body takes part in collisions.',
        canQuery = 'Whether ray casts and overlap queries can hit it.',
        collisionGroup = 'Collision group name; groups decide which bodies collide.',
        isTrigger = 'Reports overlaps but does not collide.',
        position = 'Position in the parent space (Y up). For UI nodes see the UDim2 position of '
            .. 'the layout.',
        rotation = 'Rotation in degrees.',
        shape = 'Shape of the collider or emitter.',
        size = 'Size in world units, like a Mesh3D. Box: edge lengths. Sphere: the diameter (the '
            .. 'largest of X, Y, Z is used). Cylinder and Cone: the diameter (the larger of X and '
            .. 'Z) and the height Y. Capsule: the diameter (the larger of X and Z) and the total '
            .. 'height Y. Geometry sources use it as a local scale.',
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
        enabled = 'Off: the body ignores this collider (no collision, query or trigger).',
        collisionLevel = 'Trimesh: exact triangles (static bodies). Single Convex: one hull for '
            .. 'the whole source. Simplified Convex: one hull with few vertices. Multiple Convex: '
            .. 'several hulls that follow a concave model (cars, rooms, arches). Bounding Box: '
            .. 'one box.',
        concavity = 'How much of the model volume a piece may leave empty inside its hull before '
            .. 'it is cut again (0.02 = 2%). Lower values fit tighter and make more pieces.',
        geometrySource = 'Select a Node3D / Mesh3D or enter an OBJ, GLB or glTF model path. File '
            .. 'sources use Size as local scale.',
        hullPoints = 'Most vertices of each convex hull.',
        maxHulls = 'Most convex pieces the model is cut into.',
        resolution = 'Voxels along the longest side used to find concave regions. Higher is '
            .. 'slower.',
    },
    Body2D = {
        angularVelocity = 'Angular velocity.',
        autoSleep = 'Allow the solver to put the body to sleep when it rests.',
        bodyType = 'Static, Kinematic or Dynamic.',
        bullet = 'Continuous collision detection against fast-moving bodies.',
        canCollide = 'Whether the body takes part in collisions.',
        canQuery = 'Whether ray casts and overlap queries can hit it.',
        collisionGroup = 'Collision group name; groups decide which bodies collide.',
        density = 'Mass per area (2D) or volume (3D).',
        fixedRotation = 'Prevents the body from rotating.',
        friction = 'Friction coefficient.',
        gravityScale = 'Multiplier of the world gravity for this body.',
        isSleeping = 'Read-only: the solver has put the body to sleep.',
        isTrigger = 'Reports overlaps but does not collide.',
        mass = 'Mass of the body.',
        velocity = 'Linear velocity.',
        enabled = 'Off: the body is deactivated in the simulation.',
    },
    Constraint2D = {
        allowCollision = 'Whether the two connected bodies may still collide with each other.',
        angularOffset = 'Target angular offset between the bodies in degrees.',
        attachment0 = 'First endpoint attachment.',
        attachment1 = 'Second endpoint attachment.',
        breakForce = 'Force above which the constraint breaks. 0 never breaks.',
        breakTorque = 'Torque above which the constraint breaks. 0 never breaks.',
        correctionFactor = 'How quickly the position error is corrected, 0..1.',
        dampingRatio = 'Damping of a soft constraint, 0 = undamped, 1 = critically damped.',
        frequency = 'Stiffness of a soft constraint in hertz. 0 makes it rigid.',
        groundAnchor0 = 'Fixed anchor above the first body.',
        groundAnchor1 = 'Fixed anchor above the second body.',
        joint0 = 'First joint of the coupling.',
        joint1 = 'Second joint of the coupling.',
        length = 'Rest length in world units.',
        limitsEnabled = 'Turns the lower/upper limits on.',
        linearOffset = 'Target linear offset between the bodies.',
        lowerLimit = 'Lower limit of the constraint motion (degrees for rotation, units for '
            .. 'translation).',
        maxForce = 'Largest force the constraint applies.',
        maxLength = 'Largest allowed length in world units.',
        maxTorque = 'Largest torque the constraint applies.',
        motorEnabled = 'Turns the motor on.',
        motorForce = 'Maximum force or torque the motor may apply.',
        motorSpeed = 'Target speed of the motor.',
        ratio = 'Coupling ratio.',
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
        target = 'Mouse constraint: the world point {x, y} the body is dragged toward, in world '
            .. 'units.',
        upperLimit = 'Upper limit of the constraint motion (degrees for rotation, units for '
            .. 'translation).',
        enabled = 'Off: the joint is not simulated.',
    },
    Constraint3D = {
        allowCollision = 'Whether the two connected bodies may still collide with each other.',
        attachment0 = 'First endpoint attachment.',
        attachment1 = 'Second endpoint attachment.',
        breakForce = 'Force above which the constraint breaks. 0 never breaks.',
        breakTorque = 'Torque above which the constraint breaks. 0 never breaks.',
        dampingRatio = 'Damping of a soft constraint, 0 = undamped, 1 = critically damped.',
        frequency = 'Stiffness of a soft constraint in hertz. 0 makes it rigid.',
        lowerLimit = 'Lower limit of the constraint motion (degrees for rotation, units for '
            .. 'translation).',
        motorForce = 'Maximum force or torque the motor may apply.',
        motorSpeed = 'Target speed of the motor.',
        status = 'Read-only text describing the current state of the node (for example why it is '
            .. 'not working).',
        upperLimit = 'Upper limit of the constraint motion (degrees for rotation, units for '
            .. 'translation).',
        enabled = 'Off: the joint is released and not simulated (status reads Disabled).',
    },
    SpringConstraint3D = {
        damping = 'Velocity damping of the spring, in force per unit of speed. Higher settles '
            .. 'faster.',
        length = 'Rest length of the spring, in world units.',
        stiffness = 'Spring constant: force per world unit of stretch away from the rest length.',
    },
    RopeConstraint3D = {
        length = 'Maximum distance between the two attachments, in world units; the rope is '
            .. 'slack below it.',
    },
    GenericConstraint3D = {
        rotationLower = 'Lower rotation limit per axis {x, y, z}, in degrees, in the first '
            .. "attachment's frame. Equal lower and upper values lock the axis.",
        rotationUpper = 'Upper rotation limit per axis {x, y, z}, in degrees.',
        translationLower = 'Lower slide limit per axis {x, y, z}, in world units, in the first '
            .. "attachment's frame. Equal lower and upper values lock the axis.",
        translationUpper = 'Upper slide limit per axis {x, y, z}, in world units.',
    },
}
