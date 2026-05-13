--!strict

-- Container Event Test


---------- Services ----------

local ReplicatedStorage = game:GetService("ReplicatedStorage")


---------- Imports ----------

local _Modules = ReplicatedStorage:WaitForChild("Modules")
local ContainerEvent = require(_Modules:WaitForChild("ContainerEvent"))


---------- Local functions ----------


----- Main -----

local function main()
    local eventTable = ContainerEvent.getEventSignalTableFromContainer(workspace._Instances.ContainerWithEvent, 5)
    if eventTable then
        eventTable.partInteracted:Connect(function(part: BasePart)
            print(`Part interacted: {part}`)
        end)
        eventTable.playerInteracted:Connect(function(player: Player)
            print(`Part interacted: {player}`)
        end)
        eventTable.toolInteracted:Connect(function(tool: Tool)
            print(`Tool interacted: {tool}`)
        end)
    else
        warn("[Container Event Test]: Event table not found!")
    end
end


---------- Calling function ----------

main()
