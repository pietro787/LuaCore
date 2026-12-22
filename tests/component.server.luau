local LuaCore = require("../src")

local Torreta = LuaCore:Tag("Torreta"):IsA("Part"):Create()
Torreate.FireRate = 15
Torreta = Torreta :: LuaCore.Component<Part> & typeof(Torreta)

function Torreta.OnStart()

end
