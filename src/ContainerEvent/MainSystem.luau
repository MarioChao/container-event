--!strict

-- Main System


---------- Services ----------

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")


---------- Types ----------

export type ContainerEventConfig = {
    part_byTouch: boolean,
    player_byClick: boolean,
    player_byProximityPrompt: boolean,
    player_byTouch: boolean,
    tool_byTouch: boolean,
}

export type ContainerEventObjectTable = {
    partInteracted: BindableEvent,
    playerInteracted: BindableEvent,
    toolInteracted: BindableEvent,
}

export type ContainerEventSignalTable = {
    partInteracted: RBXScriptSignal,
    playerInteracted: RBXScriptSignal,
    toolInteracted: RBXScriptSignal,
}


---------- Constants ----------

local Constants = {}

Constants.eventConfigTagName = "ContainerEventConfig"

table.freeze(Constants)


---------- Globals ----------

local Globals = {}

Globals.configInstance_container = {} :: {[Instance]: Instance}
Globals.configInstance_parentChangedConnection = {} :: {[Instance]: RBXScriptConnection}

Globals.container_eventType_event = {} :: {[Instance]: ContainerEventObjectTable}
Globals.container_eventSignalTable = {} :: {[Instance]: ContainerEventSignalTable}
Globals.container_playerClickConnection = {} :: {[Instance]: RBXScriptConnection}
Globals.container_playerProximityPromptConnection = {} :: {[Instance]: RBXScriptConnection}
Globals.container_part_touchedConnection = {} :: {[Instance]: {[BasePart]: RBXScriptConnection}}
Globals.container_descendentAddedConnection = {} :: {[Instance]: RBXScriptConnection}
Globals.container_descendentRemovingConnection = {} :: {[Instance]: RBXScriptConnection}


---------- Local functions ----------

local getAttributeAssertType

local getConfigFromConfigInstance
local createEventsFromConfig
local createEventObject
local setUpPlayerActionEvents
local setUpTouchEvents

local getEventSignalTableFromContainer

local onObjectTagged

local onObjectRemoved
local cleanUpContainer


----- Attributes -----

getAttributeAssertType = function(object: Instance, attributeName: string, expectedTypeOf: string)
    local attributeValue = object:GetAttribute(attributeName)
    local actualTypeOf = typeof(attributeValue)
    if actualTypeOf ~= expectedTypeOf then
        warn(
            `[Container Event]: Attribute '{attributeName}' of '{object}' is type '{actualTypeOf}', ` ..
            `but expected '{expectedTypeOf}'.`
        )
    end
    return attributeValue
end


----- Events -----

getConfigFromConfigInstance = function(configInstance: Instance): ContainerEventConfig
    local result = {
        part_byTouch = getAttributeAssertType(configInstance, "Part_ByTouch", "boolean") == true,
        player_byClick = getAttributeAssertType(configInstance, "Player_ByClick", "boolean") == true,
        player_byProximityPrompt = getAttributeAssertType(configInstance, "Player_ByProximityPrompt", "boolean") == true,
        player_byTouch = getAttributeAssertType(configInstance, "Player_ByTouch", "boolean") == true,
        tool_byTouch = getAttributeAssertType(configInstance, "Tool_ByTouch", "boolean") == true,
    }
    return result
end

createEventsFromConfig = function(config: ContainerEventConfig, configContainer: Instance)
    -- Create event instances
    local eventType_event = {
        partInteracted = createEventObject(),
        playerInteracted = createEventObject(),
        toolInteracted = createEventObject(),
    }

    -- Store event instances and signals
    Globals.container_eventType_event[configContainer] = eventType_event
    Globals.container_eventSignalTable[configContainer] = {
        partInteracted = eventType_event.partInteracted.Event,
        playerInteracted = eventType_event.playerInteracted.Event,
        toolInteracted = eventType_event.toolInteracted.Event,
    }

    -- Set up events
    setUpPlayerActionEvents(config, configContainer, eventType_event.playerInteracted)
    setUpTouchEvents(config, configContainer, eventType_event)
end

createEventObject = function()
    return Instance.new("BindableEvent")
end

setUpPlayerActionEvents = function(config: ContainerEventConfig, configContainer: Instance, playerInteractedEvent: BindableEvent)
    -- Click
    if config.player_byClick then
        local clickDetector = configContainer:FindFirstChildWhichIsA("ClickDetector")
        if not clickDetector then
            warn(`[Container Event]: No click detector found under container '{configContainer}'!`)
        else
            if Globals.container_playerClickConnection[configContainer] then
                Globals.container_playerClickConnection[configContainer]:Disconnect()
            end
            Globals.container_playerClickConnection[configContainer] = (
                clickDetector.MouseClick:Connect(function(player: Player)
                    playerInteractedEvent:Fire(player)
                end)
            )
        end
    end

    -- Proximity prompt
    if config.player_byProximityPrompt then
        local proximityPrompt = configContainer:FindFirstChildWhichIsA("ProximityPrompt")
        if not proximityPrompt then
            warn(`[Container Event]: No proximity prompt found under container '{configContainer}'!`)
        else
            if Globals.container_playerProximityPromptConnection[configContainer] then
                Globals.container_playerProximityPromptConnection[configContainer]:Disconnect()
            end
            Globals.container_playerProximityPromptConnection[configContainer] = (
                proximityPrompt.Triggered:Connect(function(player: Player)
                    playerInteractedEvent:Fire(player)
                end)
            )
        end
    end
end

setUpTouchEvents = function(config: ContainerEventConfig, configContainer: Instance, eventType_event: ContainerEventObjectTable)
    -- Touched event
    local function onTouched(part: BasePart)
        -- Check player
        if config.player_byTouch then
            local character = part.Parent
            local player = Players:GetPlayerFromCharacter(character)
            if player then
                eventType_event.playerInteracted:Fire(player)
            end
        end

        -- Check part
        if config.part_byTouch then
            eventType_event.partInteracted:Fire(part)
        end

        -- Check tool
        if config.tool_byTouch then
            local tool = part:FindFirstAncestorWhichIsA("Tool")
            if tool then
                eventType_event.toolInteracted:Fire(tool)
            end
        end
    end

    -- Clear existing connections
    if Globals.container_part_touchedConnection[configContainer] then
        for _, connection in Globals.container_part_touchedConnection[configContainer] do
            connection:Disconnect()
        end
    end
    if Globals.container_descendentAddedConnection[configContainer] then
        Globals.container_descendentAddedConnection[configContainer]:Disconnect()
    end
    if Globals.container_descendentRemovingConnection[configContainer] then
        Globals.container_descendentRemovingConnection[configContainer]:Disconnect()
    end

    -- Initialize new connections
    local part_connection = {}
    Globals.container_part_touchedConnection[configContainer] = part_connection

    -- Descendant part events
    local function onDescendantAdded(part: BasePart)    
        part_connection[part] = part.Touched:Connect(onTouched)
    end
    local function onDescendantRemoved(part: BasePart)
        if part_connection[part] then
            part_connection[part]:Disconnect()
        end
        part_connection[part] = nil
    end

    -- Connect events
    local descendants = configContainer:GetDescendants()
    table.insert(descendants, configContainer)
    for _, object in descendants do
        if object:IsA("BasePart") then
            onDescendantAdded(object)
        end
    end
    Globals.container_descendentAddedConnection[configContainer] = (
        configContainer.DescendantAdded:Connect(function(object: Instance)
            if object:IsA("BasePart") then
                onDescendantAdded(object)
            end
        end)
    )
    Globals.container_descendentRemovingConnection[configContainer] = (
        configContainer.DescendantRemoving:Connect(function(object: Instance)
            if object:IsA("BasePart") then
                onDescendantRemoved(object)
            end
        end)
    )
end


----- Getters -----

getEventSignalTableFromContainer = function(container: Instance, timeout: number): ContainerEventSignalTable?
    local result = Globals.container_eventSignalTable[container]
    local startTime = time()
    while not result do
        if time() - startTime > timeout then
            break
        end
        task.wait()
        result = Globals.container_eventSignalTable[container]
    end
    return result
end


----- Tagged objects -----

onObjectTagged = function(object: Instance)
    -- Validate parent container
    local configContainer = object.Parent
    if not configContainer then
        warn(`[Container Event]: Unable to find parent container for config instance '{object}'.`)
        return
    end

    -- Clean up existing container
    if Globals.configInstance_container[object] then
        cleanUpContainer(Globals.configInstance_container[object])
    end
    Globals.configInstance_container[object] = configContainer

    -- Create events
    local config = getConfigFromConfigInstance(object)
    createEventsFromConfig(config, configContainer)

    -- Parent changed
    if Globals.configInstance_parentChangedConnection[object] then
        Globals.configInstance_parentChangedConnection[object]:Disconnect()
    end
    Globals.configInstance_parentChangedConnection[object] = (
        object:GetPropertyChangedSignal("Parent"):Connect(function()
            cleanUpContainer(configContainer)
            configContainer = object.Parent
            if configContainer then
                createEventsFromConfig(config, configContainer)
            end
        end)
    )
end


----- Removed objects -----

onObjectRemoved = function(object: Instance)
    local configContainer = Globals.configInstance_container[object]
    if configContainer then
        cleanUpContainer(configContainer)
    end
    Globals.configInstance_container[object] = nil
    if Globals.configInstance_parentChangedConnection[object] then
        Globals.configInstance_parentChangedConnection[object]:Disconnect()
    end
    Globals.configInstance_parentChangedConnection[object] = nil
end

cleanUpContainer = function(container: Instance)
    -- Clear bindable events
    if Globals.container_eventType_event[container] then
        for _, eventObject in Globals.container_eventType_event[container] do
            if typeof(eventObject) == "Instance" then
                eventObject:Destroy()
            end
        end
    end
    Globals.container_eventType_event[container] = nil

    -- Clear signals
    Globals.container_eventSignalTable[container] = nil

    -- Disconnect player actions
    if Globals.container_playerClickConnection[container] then
        Globals.container_playerClickConnection[container]:Disconnect()
    end
    if Globals.container_playerProximityPromptConnection[container] then
        Globals.container_playerProximityPromptConnection[container]:Disconnect()
    end
    Globals.container_playerClickConnection[container] = nil
    Globals.container_playerProximityPromptConnection[container] = nil

    -- Disconnect touched
    if Globals.container_part_touchedConnection[container] then
        for _, connection in Globals.container_part_touchedConnection[container] do
            connection:Disconnect()
        end
    end
    Globals.container_part_touchedConnection[container] = nil

    -- Disconnect descendent added
    if Globals.container_descendentAddedConnection[container] then
        Globals.container_descendentAddedConnection[container]:Disconnect()
    end
    if Globals.container_descendentRemovingConnection[container] then
        Globals.container_descendentRemovingConnection[container]:Disconnect()
    end
    Globals.container_descendentAddedConnection[container] = nil
    Globals.container_descendentRemovingConnection[container] = nil
end


----- Main -----

local function main()
    local initialTagged = CollectionService:GetTagged(Constants.eventConfigTagName)
    task.defer(function()
        for _, object in initialTagged do
            task.defer(onObjectTagged, object)
        end
    end)
    CollectionService:GetInstanceAddedSignal(Constants.eventConfigTagName):Connect(onObjectTagged)
    CollectionService:GetInstanceRemovedSignal(Constants.eventConfigTagName):Connect(onObjectRemoved)
end


---------- Calling function ----------

main()


---------- Module ----------

local Module = {}


----- Module fields -----

Module.getEventSignalTableFromContainer = getEventSignalTableFromContainer


---------- Return module ----------

table.freeze(Module)
return Module
