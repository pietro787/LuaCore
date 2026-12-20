local LuaCore = {}

local Bootloader = require("@self/Bootloader")
local Interface = require("@self/Classes/Interface")
local Network = require("@self/Network")
local Types = require("@self/Utils/Types")
local Output = require("@self/Output")
local Events = require("@self/Events")

type LuaCoreType = {
    CreateUI:(LuaCoreType, callback:Interface.BuildFunction, vide:any) -> (Interface.ClassType),
    Tag:(LuaCoreType, tagName:string) -> (),
} 
& Types.Network 
& Bootloader.PublicFunctions 
& typeof(Events.GetList())
& (folder:Folder?) -> ()

local function CreateLuaCore() : LuaCoreType
    return setmetatable(LuaCore, {
        __index = function(_, index)
            if typeof(index) ~= "string" then return end
            if index == "Init" then return end

            local modules = {Bootloader, Network, Events}
            local result:any

            for _, module in modules do
                if typeof(module) ~= "table" then continue end
                if not module[index] then continue end

                result = module[index]
                break
            end

            return result
        end,

        __call = function(_, param)
            Bootloader.Start(param)
        end
    }) :: LuaCoreType
end

function LuaCore:CreateUI(callback, vide)
    return Interface.new(vide):Create(callback)
end

function LuaCore:ToggleDebug()
    Output.Debug = not Output.Debug
end

-- Bootloade vai dar require nos modules de UI
-- Dps de dar os requires eles vão chamar "NewInterface"
-- Dps começa a criar as UIs

return CreateLuaCore()