export type Exposed<T, R> = {
    Origin:T,
    Public:R
} & R

local AllowList = {}

function AllowList.Expose<T>(module:T, exclude:boolean, list:{string}):Exposed<T, T>
    if typeof(list) ~= "table" then return end
    if typeof(module) ~= "table" then return end

    return setmetatable({
        Origin = module,
        Public = setmetatable({}, {
            __index = function(_, index)
                if typeof(index) ~= "string" then return end
                if exclude and table.find(list, index) then return end
                if not exclude and not table.find(list, index) then return end

                return module[index]
            end
        })
    }, {
        __index = function(tbl, index)
            if typeof(index) ~= "string" then return end
            
            return tbl.Public[index]
        end
    })
end

return AllowList