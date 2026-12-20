local Events = {}

local EventBuilder = require("./Classes/Event")
local Output = require("./Output")

local EventsList = {}

function Events.GetList()
    return EventsList
end

-- Test
function Events.Fire(eventName:string, ...)
    local event = EventsList[eventName]
    if not event then return end

    for _, callback in event.__callbacks do
        if typeof(callback) ~= "function" then continue end
        local sucess, errMsg = xpcall(callback, debug.traceback, ...)
    
        if not sucess then
            Output.Error(errMsg, true, eventName.." callback")
        end
    end

    Output.Log(eventName.." callbacks fired")
end

EventsList.PlayerReady = EventBuilder.new() :: EventBuilder.ClassType<(player:Player, timestamp:number) -> ()>

return Events