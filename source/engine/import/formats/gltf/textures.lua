local Timing = require('../../timing')
local Uri = require('./uri')

local Textures = {}

function Textures.create(document, binary, path, resources)
    local images = {}
    local directory = path:match('^(.*[/])') or ''

    local function texture(index)
        local definition = document.textures and document.textures[index + 1]
        if not definition then
            error(('texture %d does not exist'):format(index), 0)
        end
        local source = definition.source
        local image = images[index]
        if not image then
            local sourceImage = source and document.images and document.images[source + 1]
            if not sourceImage then
                error(('texture %d: image %s does not exist'):format(index, tostring(source)), 0)
            end
            if sourceImage.bufferView then
                if
                    not (
                        sourceImage.mimeType == 'image/png'
                        or sourceImage.mimeType == 'image/jpeg'
                    )
                then
                    error(
                        ('image %d ("%s") is %s; embedded images must be PNG or JPEG'):format(
                            source,
                            tostring(sourceImage.name),
                            tostring(sourceImage.mimeType)
                        ),
                        0
                    )
                end
                local view = document.bufferViews[sourceImage.bufferView + 1]
                local bytes =
                    binary:sub((view.byteOffset or 0) + 1, (view.byteOffset or 0) + view.byteLength)
                local file = katsa.filesystem.newFileData(
                    bytes,
                    'embedded.' .. (sourceImage.mimeType == 'image/png' and 'png' or 'jpg')
                )
                local started = Timing.start()
                image = resources:loadImage(file, path .. '#image' .. tostring(definition.source))
                Timing.stop(
                    'glb: texture decode and upload',
                    started,
                    path .. '#image' .. tostring(definition.source)
                )
                file:release()
            else
                if not sourceImage.uri or sourceImage.uri:match('^data:') then
                    error(
                        ('image %d ("%s") is a data URI; export a .glb (images in bufferViews) or separate image files'):format(
                            source,
                            tostring(sourceImage.name)
                        ),
                        0
                    )
                end
                image = resources:image(Uri.path(directory, sourceImage.uri))
            end
            local sampler = definition.sampler and document.samplers[definition.sampler + 1] or {}
            image:setFilter(
                (
                    sampler.minFilter == 9728
                    or sampler.minFilter == 9984
                    or sampler.minFilter == 9986
                )
                        and 'nearest'
                    or 'linear',
                sampler.magFilter == 9728 and 'nearest' or 'linear'
            )
            local wraps = { [33071] = 'clamp', [33648] = 'mirroredrepeat', [10497] = 'repeat' }
            image:setWrap(wraps[sampler.wrapS] or 'repeat', wraps[sampler.wrapT] or 'repeat')
            images[index] = image
        end
        return image
    end
    return texture
end

return Textures
