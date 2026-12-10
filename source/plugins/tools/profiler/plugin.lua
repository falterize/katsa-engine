return {
    name = 'profiler',
    title = 'CPU profiler',
    version = '1.0.0',
    description = 'The opt-in CPU wall-clock profiler: frame stages, percentiles, load phases and '
        .. 'session recordings (JSON/CSV). Without it the engine keeps a null profiler that costs '
        .. 'nothing. The ImGui Profiler window and the diagnostics panel show its data.',
    -- Replaces the manager's null profiler (see Plugins.installServices).
    services = { profiler = './profiler' },
    -- Samples the renderer's per-frame statistics into the profiler.
    sceneModules = { './stages' },
}
