local Door = {
    className = 'Door',
}

-- A scene class may use project classes and other scene classes as globals.
function Door.new()
    return { key = Item.new('key'), frame = Frame }
end

return Door
