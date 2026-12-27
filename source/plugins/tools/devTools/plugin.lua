return {
    name = 'devTools',
    title = 'Developer tools',
    version = '1.0.0',
    description = 'The tool bar along the top of a scene (Console F1, Debug F4, Explorer, '
        .. 'Properties), the ImGui windows behind it and the in-scene Debug panel that replaces them '
        .. 'without the ImGui library. A pure tool provider: it adds no nodes.',
    requires = { 'imgui', 'profiler' },
    -- Modules the scene host installs where the runtime's module list says '@plugins'.
    sceneModules = { './editor', './debugMenu', './shadowProbe' },
    -- Descriptions of the engine's node properties, for the Inspector (plugins/extensions.lua).
    extensions = { propertyHints = './hints' },
}
