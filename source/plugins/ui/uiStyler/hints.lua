-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        UIStyler = {
            theme = 'Token set the style rules read through $name values. Changing it restyles the UI.',
            stylesFolder = 'Folder of style files (scene://styles). A file returns { selector = { property = value } }.',
        },
    },
}
