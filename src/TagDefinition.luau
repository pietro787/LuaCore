local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Types = require("./Utils/Types")
local ComponentSetup = require("./Classes/ComponentSetup")
local Output = require("./Output")

type ComponentInfo = {
    Component:Types.Component<Instance, {}>,
    ComponentSetup:ComponentSetup.ClassType,
    Connections:{RBXScriptConnection}
}

local TagDefinition = {}

local cache:{[string]:ComponentInfo} = {}
local extensions = {}

local function IsA(classTypes:{string}, instance:Instance):boolean
    if next(classTypes) == nil then return true end
    local ok = false

    for _, className in classTypes do
        if instance:IsA(className) then
            ok = true
            break
        end
    end

    return ok
end

local function GetClass():Types.Component<Instance, {}>
    local protected = {"__extend", "__tag"}
    local data = {}

    return setmetatable({}, {
        __index = function(_, index)
            return data[index]
        end,

        __newindex = function(_, index, value)
            if table.find(protected, index) and data[index] ~= nil then return end
            data[index] = value
        end
    })::any
end

local function CallHook(component:Types.Component<Instance, {}>, hookName:string)
   local extend = component.__extend
   if extend then
        CallHook(extensions[extend], hookName)
   end

   local hook = component[hookName]
   if typeof(hook) ~= "function" then return end
   
   local sucess, erroMsg = pcall(hook, component)
   if not sucess then
        Output.Warn(hookName.." error on "..component.__tag.." component, "..erroMsg)
   end
end

function TagDefinition.register(tagName:string):ComponentSetup.ClassType
    if cache[tagName] then return cache[tagName].ComponentSetup end
    
    local CurrentSetup = ComponentSetup.new(tagName)
    local class = GetClass()

    CurrentSetup.__callback = function()
        local IsServer = CurrentSetup.Environment == "SERVER"
        local IsShared = CurrentSetup.Environment == "SHARED"

        if not IsShared then
            if IsServer and not RunService:IsServer() then return end
            if not IsServer and not RunService:IsClient() then return end
        end
        
        if CurrentSetup.ParentClass then
            class.__extend = CurrentSetup.ParentClass
        end

        if not CurrentSetup.IsExtension then
            local function OnInstance(instance:Instance)
                if not IsA(CurrentSetup.ClassTypes, instance) then return end

                local data = {}
                local newObject = setmetatable({}, {
                    __index = function(_, index)
                        return data[index] or class[index]
                    end,

                    __newindex = function(_, index, value)
                        data[index] = value
                    end
                })

                CallHook(newObject, "OnInit")
                CallHook(newObject, "OnStart")
                instance.Destroying:Once(function()
                    CallHook(newObject, "OnDestroy")
                    data = nil
                    newObject = nil
                end)
            end

            local C1 = CollectionService.GetInstanceAddedSignal(tagName):Connect(function(instance: Instance)
                OnInstance(instance)
            end)

            for _, instance in CollectionService:GetTagged(tagName) do
                OnInstance(instance)
            end

            cache[tagName] = {
                CurrentSetup = CurrentSetup,
                Component = class,
                Connections = {C1}
            }
        else
            extensions[tagName] = class
        end

        class.__tag = tagName
        CurrentSetup.__callback = nil

        return class
    end

    return CurrentSetup
end

function TagDefinition.Init()
    
end

return TagDefinition