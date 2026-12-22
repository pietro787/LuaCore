local LuaCore = {}

local Bootloader = require("@self/Bootloader")
local Interface = require("@self/Classes/Interface")
local Network = require("@self/Network")
local Types = require("@self/Utils/Types")
local Output = require("@self/Output")
local Events = require("@self/Events")
local TagDefinition = require("@self/TagDefinition")

export type Component<T, P> = Types.Component<T, P>
type Call = { __call: (self: any, folder: Folder?) -> () }
type LuaCoreType = setmetatable<typeof(LuaCore) & Types.Network & Bootloader.PublicFunctions & typeof(Events.GetList()), Call>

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

function LuaCore:CreateUI(callback:Interface.BuildFunction, vide:any):Interface.ClassType
    return Interface.new(vide):Create(callback)
end

function LuaCore:ToggleDebug()
    Output.Debug = not Output.Debug
end

function LuaCore:Tag(tagName:string)
    return TagDefinition.register(tagName)
end

return CreateLuaCore()