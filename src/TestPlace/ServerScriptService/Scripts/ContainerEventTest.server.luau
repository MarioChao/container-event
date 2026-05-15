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
    local eventSignals = ContainerEvent.getEventSignalTableFromContainer(workspace._Instances.ContainerWithEvent, 5)
    if eventSignals then
        eventSignals.partInteracted:Connect(function(part: BasePart)
            print(`Part interacted: {part}`)
        end)
        eventSignals.playerInteracted:Connect(function(player: Player)
            print(`Player interacted: {player}`)
        end)
        eventSignals.toolInteracted:Connect(function(tool: Tool)
            print(`Tool interacted: {tool}`)
        end)
    else
        warn("[Container Event Test]: Event signal table not found!")
    end
end


---------- Calling function ----------

main()
