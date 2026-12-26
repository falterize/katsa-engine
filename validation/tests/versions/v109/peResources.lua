-- The .exe icon and version information are written by tools/build/peResources.py (pure Python).
local Module = {}

function Module.run(self)
    local ok = os.execute('python3 tools/build/testPeResources.py >/dev/null 2>&1')
    self:check(
        ok == 0 or ok == true,
        'PE resources: manifest kept, icon group, VERSIONINFO matches llvm-rc'
    )
    ok = os.execute('python3 tools/build/testPackageProject.py >/dev/null 2>&1')
    self:check(
        ok == 0 or ok == true,
        'packageProject --project names the .exe, writes its version and packs the files of the project'
    )
end

return Module
