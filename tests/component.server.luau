local LuaCore = require("../src")
local Torreta = LuaCore:Tag("Torreta")
-- Pq torreta é "never"?

--[[

function LuaCore:Tag(((folder: Folder?) -> ()) & EventsList & Network & PublicFunctions & { CreateUI: (*CYCLE*, callback: (() -> ()) -> GuiBase2d, vide: any) -> ClassType, Tag: (*CYCLE*, tagName: string) -> ComponentSetup }, tagName: string): ComponentSetup
]]