-- The UI of billboards (BillboardUI) moves in wall time, like the HUD: it must not slow with
-- TimeScale. Host and Game call it each focused frame, so scenes need no update loop of their own.
local Billboards = {}

function Billboards.install(class)
    function class:updateBillboards(wallDt)
        for _, board in ipairs(self.world.billboards) do
            board.ui:update(wallDt)
        end
    end
end

return Billboards
