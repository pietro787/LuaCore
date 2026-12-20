local Output = {}

const RunService = game:GetService("RunService")

const executionContext = RunService:IsServer() and "SERVER" or "CLIENT"
Output.Debug = false

local function GetBody(callerName:string, msg:string, logType:"warn"|"error"|"log"):string
    return (callerName and ((callerName or "") .." "..logType..", ") or "").. msg
end

function Output.Log(...)
    if not Output.Debug then return end
    print("[LUACORE-"..executionContext.."]", ...)
end

function Output.Warn(msg:string, callerName:string?)
    local body = GetBody(callerName, msg, "warn")
	warn("[LUACORE-"..executionContext.."] ".. body)
end

function Output.Error(msg:string, fake:boolean?, callerName:string?)
    local body = GetBody(callerName, msg, "error")
	
    if fake then
        task.spawn(function()
            error("[LUACORE-"..executionContext.."] ".. body)
        end)

        return
	end

   error("[LUACORE-"..executionContext.."] ".. body)
end

function Output.Assert(condition:boolean, msg:string, callername:string)
    if condition then return end
    Output.Error(msg, false, callername)
end

return Output