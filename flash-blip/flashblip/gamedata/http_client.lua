-- PortMaster (Smok): version offline.
-- El original hablaba con un backend de records/actualizaciones
-- (IP placeholder en product.env) via LuaSocket. En la consola el
-- port va sin red: toda peticion responde "offline" al instante,
-- los records locales y el progreso se quedan como estaban y el
-- teclado virtual de record global nunca se dispara.
local HttpClient = {}

function HttpClient.post(endpoint, body, headers, callback)
  if callback then
    callback(false, 0, "offline")
  end
end

function HttpClient.get(endpoint, callback, opts)
  if callback then
    callback(false, 0, "offline")
  end
end

function HttpClient.get_via_channel(endpoint, channel_name)
  love.thread.getChannel(channel_name):push({ success = false, error = "offline" })
end

function HttpClient.sync_get(endpoint)
  return false, ""
end

function HttpClient.update() end

return HttpClient
