--!strict
local Types = require("../Utils/Types")
type Context = "SERVER"|"CLIENT"
type Configs = {
    ParentClass:string,
    ClassTypes:{string},
    Environment:Context,
    IsExtension:true
}

export type ClassType = {
    new:() -> (ClassType),
    IsA:(ClassType, className:string) -> (ClassType),
    Context:(ClassType, side:Context) -> (ClassType),
    Extend:(ClassType, class:string) -> (ClassType),
    Create:(ClassType) -> (Types.Component<Instance>),
    Extension:(ClassType) -> (ClassType),

    __finished:boolean,
    __callback:(() -> (Types.Component<Instance>))?,
    __index:ClassType
} & Configs

local ComponentSetup = {} :: ClassType
ComponentSetup.__index = ComponentSetup

local Output = require("../Output")

function ComponentSetup.new()
    local NewSetup = {}
    setmetatable(NewSetup, ComponentSetup)

    NewSetup.ParentClass = ""
    NewSetup.IsExtension = false
    NewSetup.ClassTypes = {}
    NewSetup.Environment = "SERVER"
    NewSetup.__finished = false
    NewSetup.__callback = nil

    return (NewSetup::any)::ClassType
end

function ComponentSetup:IsA(className)
    if self.__finished == true then return self end
    Output.Assert(typeof(className) == "string", "in 'IsA' #1 param must be a string", "COMPONENTSETUP")
    
    table.insert(self.ClassTypes, className)
    return self
end

function ComponentSetup:Create()
    if self.__finished == true then return {}::any end
    Output.Assert(typeof(self.__callback) == "function", "Internal error", "COMPONENTSETUP")
    self.__finished = true

    return (self.__callback :: () -> (any))()
end

function ComponentSetup:Extension()
    self.IsExtension = true
    return self
end

function ComponentSetup:Context(environment)
    if self.__finished == true then return self end
    Output.Assert(typeof(environment) == "string", "in 'Context' #1 param must be a string", "COMPONENTSETUP")

    self.Environment = environment:upper()
    return self
end

function ComponentSetup:Extend(name)
    if self.__finished == true then return self end
    Output.Assert(typeof(name) == "string", "in 'Extend' #1 param must be a string", "COMPONENTSETUP")

    self.ParentClass = name
    return self
end

return ComponentSetup