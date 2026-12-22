local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Types = require("./Utils/Types")
local ComponentSetup = require("./Classes/ComponentSetup")
local Output = require("./Output")

type ComponentInfo = {
    Component:Types.Component<Instance>,
    ComponentSetup:ComponentSetup.ClassType,
    Connections:{RBXScriptConnection}
}

local TagDefinition = {}

local cache:{[string]:ComponentInfo} = {}
local extensions = {}

local function GetClass():Types.Component<Instance>
    local protected = {"__extend", "__tag"}
    local data = {}

    return (setmetatable({}, {
        __index = function(_, index)
            return data[index]
        end,

        __newindex = function(_, index, value)
            if table.find(protected, index) and data[index] ~= nil then return end
            data[index] = value
        end
    })::any)::Types.Component<Instance>
end

local function CallHook(component:Types.Component<Instance>, hookName:string)
   local extend = component.__extend
   if extend then
        CallHook(extensions[extend], hookName)
   end

   local hook = component[hookName]
   if typeof(hook) ~= "function" then return end
   
   local sucess, erroMsg = pcall(hook)
   if not sucess then
        Output.Warn(hookName.." error on "..component.__tag.." component, "..erroMsg)
   end
end

function TagDefinition.register(tagName:string):ComponentSetup.ClassType
    if cache[tagName] then return cache[tagName].ComponentSetup end
    
    local ComponentSetup = ComponentSetup.new(tagName)
    local class = GetClass()

    ComponentSetup.__callback = function()
        local IsServer = ComponentSetup.Environment == "SERVER"
        local IsShared = ComponentSetup.Environment == "SHARED"

        if not IsShared then
            if IsServer and not RunService:IsServer() then return end
            if not IsServer and not RunService:IsClient() then return end
        end
        
        if ComponentSetup.ParentClass then
            class.__extend = ComponentSetup.ParentClass
        end

        if not ComponentSetup.IsExtension then
            local C1 = CollectionService.GetInstanceAddedSignal(tagName):Connect(function(instance: Instance)
                local ok = next(ComponentSetup.ClassTypes) == nil

                for _, className in ComponentSetup.ClassTypes do
                    if instance:IsA(className) then
                        ok = true
                        break
                    end
                end

                if not ok then
                    return
                end

                instance.Destroying:Once(function()
                    CallHook(class, "OnDestroy")
                end)
            end)

            cache[tagName] = {
                ComponentSetup = ComponentSetup,
                Component = class,
                Connections = {C1}
            }
        else
            extensions[tagName] = class
        end

        class.__tag = tagName
        ComponentSetup.__callback = nil

        return class :: Types.Component<keyof<typeof(ComponentSetup.ClassTypes)>>
    end

    return ComponentSetup
end

function TagDefinition.Init()
    
end

return TagDefinition