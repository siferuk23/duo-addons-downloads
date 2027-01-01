-- Kept under the old folder name so WoW can load each character's file.
-- The new HUD operates on a copy. Never change the original settings.
local function copy(value,seen)
    if type(value)~="table" then return value end
    if seen[value] then return seen[value] end
    local result={}
    seen[value]=result
    for k,v in pairs(value) do result[k]=copy(v,seen) end
    return result
end
function DuoHUDImportSettings()
    if type(DruidBuffCheckDB)=="table" then return copy(DruidBuffCheckDB,{}) end
end
