local Bootstrap = require('source.engine.scenes.startup.bootstrap')

-- A game folder supplies its own main.lua; this one runs the engine alone (or a project or scene
-- over it). The settings come from the conf.lua the program started with; its `startup` names the
-- project module that decides how scenes are opened.
Bootstrap.install(require('source.engine.scenes.startup').create())
