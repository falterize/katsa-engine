-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        ImGuiLayer = {
            theme = 'Colour set of every ImGui window in this scene.',
            scale = 'Size of text and widgets (1 = normal; 2 for high-density screens).',
            showDemo = 'Open the Dear ImGui demo window: every widget with its code in the ImGui sources.',
        },
    },
}
