-- Shim handheld (Smok): el fork mezcla colores 0-255 y 0-1 de LÖVE 11.
-- Si algun componente pasa de 1, se interpreta la llamada como 0-255.
local _setColor = love.graphics.setColor
function love.graphics.setColor(r, g, b, a)
    if type(r) == "table" then r, g, b, a = r[1], r[2], r[3], r[4] end
    if a == nil and ((r or 0) > 1 or (g or 0) > 1 or (b or 0) > 1) then a = 255 end
    if a == nil and ((r or 0) > 1 or (g or 0) > 1 or (b or 0) > 1) then a = 255 end
    r, g, b, a = r or 1, g or 1, b or 1, a or 1
    if r > 1 or g > 1 or b > 1 or a > 1 then
        r, g, b, a = r/255, g/255, b/255, a/255
    end
    return _setColor(r, g, b, a)
end
print("[handheld] Duck Marines PortMaster v1, 640x480 letterbox")
for i, j in ipairs(love.joystick.getJoysticks()) do
    print("[handheld] joystick " .. i .. ": " .. tostring(j:getName())
        .. " buttons=" .. j:getButtonCount() .. " axes=" .. j:getAxisCount()
        .. " hats=" .. j:getHatCount())
end
return {}
