-- Sends a finished writer to one player over the given channel.
return function(player, writer, channel)
    return player.link:send(writer:finish(), channel)
end
