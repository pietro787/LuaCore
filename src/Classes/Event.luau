--!strict
type Connection = {
    Disconnect:(Connection) -> ()
}

export type ClassType<T> ={
    new:() -> (ClassType<T>),
    Connect:(ClassType<T>, T) -> (Connection),
    Once:(ClassType<T>, T) -> (Connection),

    __callbacks:{T},
    __index:ClassType<T>
}

local Event = {} :: ClassType<any>
Event.__index = Event

function Event.new()
    local NewEvent = {}
    setmetatable(NewEvent, Event)

    Event.__callbacks = {}

    return (NewEvent::any)::ClassType<any>
end

function Event:Connect(callback)
    
    return {
        Disconnect = function()
            
        end
    }
end

function Event:Once(callback)
    
    return {
        Disconnect = function()
            
        end
    }
end

return Event