-- Sends a finished writer to the server over the given channel.
return function(self, writer, channel)
    self.link:send(writer:finish(), channel)
end
