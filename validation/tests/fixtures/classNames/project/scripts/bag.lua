local Bag = {
    className = 'Bag',
}

-- Uses another project class as a global, not through require.
function Bag.new()
    return { items = { Item.new('apple') } }
end

return Bag
