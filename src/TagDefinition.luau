local Types = require("./Utils/Types")
local ComponentSetup = require("./Classes/ComponentSetup")
local Output = require("./Output")

type ComponentInfo = {
    Component:Types.Component<Instance>,
    ComponentSetup:ComponentSetup.ClassType
}

local TagDefinition = {}

local cache = {}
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

function TagDefinition.register(tagName:string)
    if cache[tagName] then return cache[tagName] end
    
    local ComponentSetup = ComponentSetup.new(tagName)
    local class = GetClass()

    ComponentSetup.__callback = function()
        if ComponentSetup.ParentClass then
            class.__extend = ComponentSetup.ParentClass
        end

        if not ComponentSetup.IsExtension then
            cache[tagName] = {
                ComponentSetup = ComponentSetup,
                Component = class
            }
        else
            extensions[tagName]  = class
        end

        class.__tag = tagName
        ComponentSetup.__callback = nil
        return class
    end


    return ComponentSetup
end

function TagDefinition.OnComponent(tagName:string)
    if not cache[tagName] then return end
    
    local info = cache[tagName]
    
end

function TagDefinition.Init()
    
end

return TagDefinition