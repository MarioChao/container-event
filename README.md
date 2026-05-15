# container-event

Create custom interaction events from basic configs.

> [!NOTE]
> The module uses constant configs (not function-based).
> Changes in attribute values during run time won't have an effect.

## Usage

### Creating Container Event

A container can be any `Instance`, but most commonly a `BasePart`, `Folder`, or `Model`.

To create a `ContainerEvent` for a container:
- Add a child instance with tag `ContainerEventConfig`.
    > [!TIP]
    > Preferably, make it a `Configuration` instance named `ContainerEventConfig`.
- Add these boolean attributes to the child instance:
    - Part interaction attribute: `Part_ByTouch`.
    - Player interaction attributes: `Player_ByClick`, `Player_ByProximityPrompt`, `Player_ByTouch`.
    - Tool interaction attribute: `Tool_ByTouch`.
- Other required instances:
    - If `Player_ByClick` is true, then there must be a `ClickDetector` under the container.
    - If `Player_ByProximityPrompt` is true, then there must be a `ProximityPrompt` under the container.

Example:

<img src="doc-assets/example-config.png" alt="example configuration image" width="400">

### Connecting to Container Event

To access a container's event signals, use `getEventSignalTableFromContainer()`.

Example script for connecting to a container event
(also see [ContainerEventTest](src/TestPlace/ServerScriptService/Scripts/ContainerEventTest.server.luau)):

```luau
local container = PATH_TO_CONTAINER
local eventSignals = ContainerEvent.getEventSignalTableFromContainer(container, 5) -- 5 seconds timeout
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
    warn("Event signal table not found!")
end
```

## Credits

Dependencies:
- [ContainerMechanic](https://github.com/MarioChao/container-mechanic) to simplify `CollectionService` operations.

Inspirations:
- [ZonePlus](https://github.com/1ForeverHD/ZonePlus) for similar interactions / trigger types.
