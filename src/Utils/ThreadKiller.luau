return function(thread)
    if typeof(thread) ~= "thread" then return end
    if table.find({"dead"}, coroutine.status(thread)) then return end
    
    task.cancel(thread)
end