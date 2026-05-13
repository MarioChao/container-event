--!strict

-- Container Event


---------- Imports ----------

local MainSystem = require(script:WaitForChild("MainSystem"))


---------- Types ----------

export type ContainerEventConfig = MainSystem.ContainerEventConfig
export type ContainerEventObjectTable = MainSystem.ContainerEventObjectTable
export type ContainerEventSignalTable = MainSystem.ContainerEventSignalTable


---------- Module ----------

local Module = {}


----- Module fields -----

function Module.getEventSignalTableFromContainer(container: Instance, timeout: number)
    return MainSystem.getEventSignalTableFromContainer(container, timeout)
end


---------- Return module ----------

table.freeze(Module)
return Module

