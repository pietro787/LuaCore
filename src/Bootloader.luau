--!strict
type ValidPath = Folder
export type PublicFunctions = {
    GetStatus:() -> ({string}),
    SetModuleOrder:(moduleName:string, priority:number) -> (),
    AddIgnoredPath:(path:Folder|ModuleScript|string, timeout:number?) -> (),
    SetRoot:(root:Folder) -> ()
}

type LifeCycleFunction = {
    RunAsync:boolean,
    Priority:number,
    Name:string
}

type LoadedModule = {
    LoadFailed:boolean,
    Module:{[any]:any},
    Name:string,
    Priority:number
}

type ModuleInfo = {
    Name:string,
    Module:ModuleScript,
    Priority:number,
}

local Bootloader = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Output = require("./Output")
local Interface = require("./Classes/Interface")
local Vide = require("./libs/vide") :: Interface.Vide
local WaitForDescendant = require("./Utils/WaitForDescendant")
local WaitFor = require("./Utils/WaitFor")
local Network = require("./Network")
local AllowList = require("./Utils/AllowList")
local ThreadKiller = require("./Utils/ThreadKiller")

local started = false
local uiStarted = false

local bootOrder:{[string]:number} = {}
local excludedPaths:{[string]:Folder|ModuleScript} = {}
local lifecycleFunctions:{LifeCycleFunction} = {
    {
        RunAsync = false,
        Name = "Load",
        Priority = 1
    }, 

    {
        RunAsync = false,
        Name = "Init",
        Priority = 2
    },

    {
        RunAsync = true,
        Name = "Start",
        Priority = 3
    }
}

local root:Folder?

local function GetLocalPlayer():Player?
    return RunService:IsClient() and Players.LocalPlayer or nil
end

function Bootloader.AddIgnoredPath(path:Folder|ModuleScript|string, timeout:number?)
    local function CheckPathType(instance:Instance):boolean
        if not instance:IsA("Folder") and not instance:IsA("ModuleScript") then
            Output.Warn("path must be a 'Folder' or 'ModuleScript' in 'AddIgnoredPath'", "Bootloader")
            return false
        end

        return true
    end
    
    if typeof(path) == "string" then
        if not root then
            Output.Warn("(AddIgnoredPath) root must be set", "Bootloader")
            return
        end

        local instance = (root:IsDescendantOf(ReplicatedStorage) or RunService:IsServer()) and root:FindFirstChild(path, true) or WaitForDescendant(root, path, timeout)
        if not instance then
            Output.Warn(path.." not found in 'AddIgnoredPath'.", "Bootloader")
            return
        end

        if not CheckPathType(instance) then return end
        excludedPaths[path] = instance :: ValidPath
        return
    elseif typeof(path) == "Instance" then
        if CheckPathType(path) then
            excludedPaths[path.Name] = path
            return
        end
    end
end

function Bootloader.GetStatus():{string}
    return {""}
end

function Bootloader.CheckMap(map:{ModuleInfo})
    if not next(bootOrder) then return end
    
    for name, _ in bootOrder do
        local found = false
        for _, info in map do
            if info.Name ~= name then continue end
            found = true
            break
        end

        if not found then
            Output.Warn(name.." not found", "Bootloader")
        end
    end
end

function Bootloader.MapModules():{ModuleInfo}
    local function IsExcluded(module:ModuleScript):boolean
        local target = excludedPaths[module.Name]
        if target and target:IsA("ModuleScript") then
            return true
        end

        for name, instance in excludedPaths do
            if instance:IsA("Folder") then
                if not module:IsDescendantOf(instance) then continue end
                return true
            end

            if instance == module then
                return true
            end
        end

        return false
    end

    if not root then 
        Output.Warn("(Start) Root must be set", "Bootloader")
        return {}
    end

    local modules:{ModuleInfo} = {}
    for _, module in root:GetDescendants() do
        local name = module.Name
        if module and module:IsA("ModuleScript") then
            if module:IsDescendantOf(script.Parent::Instance) then continue end
            if IsExcluded(module) then continue end
            
            table.insert(modules, {
                Name = name,
                Priority = math.max(bootOrder[name] or 1, 1),
                Module = module
            })
        end
    end

    --Bootloader.CheckMap(modules)
    table.sort(modules, function(a0:ModuleInfo, a1:ModuleInfo): boolean  
        return a0.Priority > a1.Priority
    end)

    return table.freeze(modules)
end

function Bootloader.SetRoot(folder:Folder)
    root = folder
end

function Bootloader.SetModuleOrder(moduleName:string, priority:number)
    if typeof(priority) ~= "number" then Output.Warn("(SetModuleOrder) priority must be a number"); return end
    if typeof(moduleName) ~= "string" then Output.Warn("(SetModuleOrder) moduleName must be a string"); return end
    if not bootOrder then
        bootOrder = {}
    end

    bootOrder[moduleName] = math.max(priority, 1)
end

function Bootloader.Start(folder:Folder?)
    if not root and folder then Bootloader.SetRoot(folder) end
    if not RunService:IsRunning() then return end
    if started then return end
    started = true

    const modules = Bootloader.MapModules()
    local loadedModules:{LoadedModule} = {}
    local UIs = {}
    
    local function LoadModules()
        local LoadReport = "\n"

        for _, info in modules do
            local sucess, module = pcall(require, info.Module)
            table.insert(loadedModules, {
                LoadFailed = sucess,
                Module = module,
                Priority = info.Priority,
                Name = info.Name
            })

            if not sucess then
                Output.Error(module, true, info.Name.." require")
            elseif RunService:IsClient() then
                table.insert(UIs, module)
            end

            LoadReport ..= "["..info.Name.."] ".. (sucess and "LOADED ✅" or "FAILED ❌").."\n"
        end

        Output.Log("Requires report:"..LoadReport)
        table.sort(loadedModules, function(a0:LoadedModule, a1:LoadedModule): boolean  
            return a0.Priority > a1.Priority
        end)
    end
    
    local function Execute(funcName:string, runAsync:boolean?)
        local DiagnosticReport = "\n"
        local modulesCount = 0
        local executed = 0
        local loadedAll = false
        local reported = false

        local function LogAsync()
            if not runAsync then return end
            if reported then return end
            if executed == modulesCount and DiagnosticReport ~= "\n" then
                Output.Log("'"..funcName.."' report:"..DiagnosticReport)
                reported = true
            end
        end

        for _, info in loadedModules do
            if typeof(info.Module) ~= "table" then continue end
            if typeof(info.Module[funcName]) ~= "function" then continue end
            if info.LoadFailed == false then return end

            if runAsync then
                modulesCount += 1
                local thread:thread?

                task.spawn(function()
                    local sucess, errorMessage = pcall(info.Module[funcName])
                    
                    if not sucess then
                        Output.Warn(errorMessage, info.Name.." '"..funcName.."'")
                    end

                    DiagnosticReport ..= "["..info.Name.."] ".. (sucess and "SUCESS ✅" or "FAILED ❌").."\n"
                    executed += 1

                    if thread then
                        ThreadKiller(thread)
                    end

                    if modulesCount == executed and loadedAll and not reported then
                        reported = true
                        Output.Log("'"..funcName.."' report:"..DiagnosticReport)
                    end
                end)

                thread = task.delay(5, function()
                    DiagnosticReport ..= "["..info.Name.."] ".. "TOOK TOO LONG ❗\n"
                    executed += 1
                    thread = nil
                    LogAsync()
                end)
                
                continue
            end

            local sucess, errorMessage = pcall(info.Module[funcName])
            if not sucess then
                Output.Warn(errorMessage, info.Name.." '"..funcName.."'")
            end

            DiagnosticReport ..= "["..info.Name.."] ".. (sucess and "SUCESS ✅" or "FAILED ❌").."\n"
        end

        loadedAll = true
        LogAsync()
        if DiagnosticReport ~= "\n" and not runAsync then
            Output.Log("'"..funcName.."' report:"..DiagnosticReport)
        end
    end
    
    Network.Origin.Init()
    LoadModules()
    for _, info in lifecycleFunctions do
        Execute(info.Name, info.RunAsync)
    end
   
    Bootloader.StartUIs(UIs::any)
end

function Bootloader.StartUIs(uiModules:{{Build:Interface.ClassType, Name:string?}})
    if RunService:IsServer() then return end
    if not RunService:IsRunning() then return end
    if uiStarted then return end
    uiStarted = true

    local Player = GetLocalPlayer()
    if not Player then
        Output.Error("'LocalPlayer' not found.", true, "Bootloader")
        return
    end

    local _root = Vide.root
    local create = Vide.create
    local action = Vide.action

    create "ScreenGui" {
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        Parent = Player:WaitForChild("PlayerGui"),
        Name = "LuaCore_ScreenGui",

        action(function(screeGui)
            local AllInterfaces = {}

            for _, module in uiModules do
                if not module.Build then continue end
                local moduleInterface = module.Build
                local gui = moduleInterface._Instance
                moduleInterface:Execute()

                if not gui then
                    WaitFor(function(instance)
                        if typeof(moduleInterface._Instance) ~= "Instance" then return end
                        gui = moduleInterface._Instance
                        gui.Name = module.Name or gui.ClassName
                        gui.Parent = screeGui
                    end, moduleInterface._Instance, 2)
                    :OnTimeout(function()
                        Output.Warn("the interface took too long to load", "Bootloader")
                    end)

                    continue
                end
                
                if gui:IsA("GuiBase2d") then
                    gui.Name = module.Name or gui.ClassName
                    table.insert(AllInterfaces, gui)
                end
            end
        
            for _, interface in AllInterfaces do
                interface.Parent = screeGui
            end
        end)
    }
    
end

return AllowList.Expose(Bootloader, false, {
    "Start",
    "SetModuleOrder",
    "GetStatus",
    "SetRoot",
    "AddIgnoredPath"
}) :: AllowList.Exposed<typeof(Bootloader), any>