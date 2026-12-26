local ipairs = require('../../math.array').ipairs
local bodyOf = require('../../physics.bodyOf')
local Describe = require('../../core.util.describe')
-- Validate the proposed tree before unlinking anything. Traversal occurs only
-- during parenting, never in the render or simulation frame loop.
local Parenting = {}

-- A parenting failure names the node being placed (or the descendant that fails) and its parent.
local function check(node, parent, condition, message)
    if not condition then
        error(
            ('Cannot place %s under %s: %s'):format(
                Describe.node(node),
                Describe.node(parent),
                message
            ),
            3
        )
    end
end

local function destinationWorld(parent)
    while parent do
        if parent._world or parent._sceneWorld then
            return parent._world or parent._sceneWorld
        end
        parent = parent.parent
    end
end

local function validateSubtree(node, parent, world, screenHierarchy, uiAnchor)
    check(
        node,
        parent,
        not node.destroyed and not node._destroying,
        'Cannot move a destroying subtree'
    )
    if node:isA('World3D') and node._worldBoundary then
        check(
            node,
            parent,
            parent and (parent:isA('ViewportFrame') or parent:isA('Root')),
            'An independent World3D must belong to ViewportFrame or the Root node'
        )
        if parent:isA('Root') then
            return
        end
        check(
            node,
            parent,
            not world or world == node._world.hostWorld,
            'Viewport worlds cannot move between scene scopes'
        )
        check(
            node,
            parent,
            not parent:getWorld() or parent:getWorld() == node._world,
            'ViewportFrame already owns a World3D'
        )
        return
    end
    if node:isA('Environment') then
        check(
            node,
            parent,
            parent and parent == node._environmentOwner,
            'Environment must stay inside its owning world'
        )
    end
    check(
        node,
        parent,
        not world
            or (not node._world or node._world == world)
                and (not node._sceneWorld or node._sceneWorld == world),
        'Resource-owned nodes cannot move between Worlds; recreate them in the destination scene'
    )
    if node:isA('SurfaceUI') or node:isA('Decal3D') then
        check(
            node,
            parent,
            (node.adornee or parent)
                and (node.adornee or parent):isA('Node3D')
                and not (node.adornee or parent):isA('BillboardUI'),
            'Surfaces require a Mesh3D, Attachment3D or Node3D parent'
        )
    end
    if node:isA('Button3D') then
        local target = node.adornee or node._requestedAdornee or parent
        check(
            node,
            parent,
            target and target:isA('Node3D'),
            'Button3D requires a Node3D (a Mesh3D or a group of them) as Parent or Adornee'
        )
    end
    if node:isA('Collider2D') then
        check(node, parent, parent and parent:isA('Body2D'), 'Collider2D requires a Body2D parent')
    end
    if node:isA('Node2D') or node:isA('Constraint2D') then
        local owner = parent
        while owner and not owner:isA('World2D') do
            check(
                node,
                parent,
                not owner:isA('UINode'),
                'Spatial 2D nodes cannot belong to widgets'
            )
            owner = owner.parent
        end
        check(
            node,
            parent,
            owner and (not node._plane or node._plane == owner),
            '2D nodes must retain their World2D owner'
        )
        check(
            node,
            parent,
            not node.physics or node.physics == owner.physics,
            'Constraints cannot cross 2D worlds'
        )
    end
    if node:isA('Collider3D') then
        check(node, parent, parent and parent:isA('Body3D'), 'Collider3D requires a Body3D parent')
    end
    if node:isA('SurfaceAppearance3D') then
        check(
            node,
            parent,
            parent and parent:isA('Mesh3D'),
            'SurfaceAppearance3D must remain inside Mesh3D'
        )
    end
    if node:isA('SoundEffect') then
        check(
            node,
            parent,
            parent and (parent:isA('Sound') or parent:isA('SoundGroup')),
            'Sound effects require a Sound or SoundGroup parent'
        )
    end
    if node._audio then
        local owner = parent
        while owner do
            check(
                node,
                parent,
                not owner._audio or owner._audio == node._audio,
                'Audio nodes cannot cross scene scopes'
            )
            owner = owner.parent
        end
    end
    if node.ui and node:isA('UINode') then
        node.ui:validateParent(node, parent)
        check(
            node,
            parent,
            uiAnchor
                and (
                    uiAnchor == node.ui
                    or uiAnchor == node.ui.owner
                    or uiAnchor.ui == node.ui
                    or uiAnchor._plane == node.ui
                ),
            'UI descendants must retain their UI owner in the proposed hierarchy'
        )
    end
    if node:isA('World2D') and not (node.owner and parent == node.owner) then
        -- Any node may hold a World2D; it belongs to the first World3D above it.
        local owner = parent
        while owner and not owner:isA('World3D') do
            check(
                node,
                parent,
                not owner:isA('UINode') and not owner:isA('World2D'),
                'World2D cannot belong to a widget or to another World2D'
            )
            owner = owner.parent
        end
        check(node, parent, owner, 'World2D requires a World3D above it')
    end
    if node:isA('Node3D') and not node:isA('BillboardUI') then
        check(
            node,
            parent,
            not screenHierarchy,
            'Spatial nodes cannot belong to a screen widget hierarchy'
        )
        local owner = parent
        while owner do
            if owner:isA('World3D') then
                break
            end
            check(
                node,
                parent,
                not owner:isA('UINode') and not owner:isA('World2D'),
                'Spatial nodes cannot belong to a screen widget hierarchy'
            )
            owner = owner.parent
        end
    end
    if node:isA('Shader3D') and parent then
        -- 3D shaders affect descendants of their parent inside one World3D; interface
        -- hierarchies use Shader2D.
        local owner = parent
        while owner and not owner:isA('World3D') do
            check(
                node,
                parent,
                not owner:isA('UINode') and not owner:isA('World2D'),
                'Shader3D belongs to World3D space; use Shader2D in interface hierarchies'
            )
            owner = owner.parent
        end
        check(node, parent, owner, 'Shader3D must be a descendant of a World3D')
    end
    if bodyOf(node) and not node._independentBody then
        local owner = parent
        while owner and owner:isA('Folder') do
            owner = owner.parent
        end
        check(
            node,
            parent,
            not owner or owner:isA('World3D'),
            'Rigid bodies require World3D space; organizational Folders are allowed'
        )
    end
    if
        node:isA('CanvasGroup')
        or node:isA('BillboardUI')
        or node:isA('World2D')
        or node:isA('Node2D')
    then
        uiAnchor = node
    end
    for _, child in ipairs(node.children) do
        validateSubtree(child, node, world, screenHierarchy, uiAnchor)
    end
end

function Parenting.validate(node, parent)
    local current = node
    while current do
        check(node, parent, not current._destroying, 'Cannot reparent a closing subtree')
        current = current.parent
    end
    check(
        node,
        parent,
        not node:isA('World3D')
            or parent == nil
            or node._worldBoundary and (parent:isA('ViewportFrame') or parent:isA('Root')),
        'World3D is a root, a ViewportFrame child or a child of the Root node'
    )
    local owner = parent
    while owner do
        check(node, parent, owner ~= node, 'Node hierarchy cannot contain a cycle')
        check(node, parent, not owner._destroying, 'Parent must not be destroying')
        owner = owner.parent
    end
    -- A body's Folder ancestors are evaluated against the proposed chain.
    -- Check them without mutating the live parent pointers.
    local function checkBodies(item, foldersOnly)
        if bodyOf(item) and not item._independentBody and foldersOnly then
            local ancestor = parent
            while ancestor and ancestor:isA('Folder') do
                ancestor = ancestor.parent
            end
            check(
                node,
                parent,
                not ancestor or ancestor:isA('World3D'),
                'Rigid bodies require World3D space; organizational Folders are allowed'
            )
        end
        for _, child in ipairs(item.children) do
            checkBodies(child, foldersOnly and item:isA('Folder'))
        end
    end
    checkBodies(node, true)
    local screenHierarchy = false
    owner = parent
    while owner do
        if owner:isA('World3D') then
            break
        end
        screenHierarchy = screenHierarchy or owner:isA('UINode') or owner:isA('World2D')
        owner = owner.parent
    end
    local uiAnchor
    owner = parent
    while owner do
        if
            owner:isA('CanvasGroup')
            or owner:isA('BillboardUI')
            or owner:isA('World2D')
            or owner:isA('Node2D')
        then
            uiAnchor = owner
            break
        end
        owner = owner.parent
    end
    validateSubtree(node, parent, destinationWorld(parent), screenHierarchy, uiAnchor)
end

return Parenting
