# Changelogs

## [v0.0.1] Container mechanic migration + Readme | 2026/05/14

Migrated to [ContainerMechanic](https://github.com/MarioChao/container-mechanic).
- Removed the internal `onObjectTagged()` and `onObjectRemoved()` functions.
- Replaced `CollectionService` tag functions with `ContainerMechanic`.
- Reduced a total of 45 lines.

Renamed `eventTable` to `eventSignals` in the test script `ContainerEventTest`.

Added more content to [README.md](README.md):
- Usage section, with subsections for creating and connecting to a container event.
- Credits section for dependencies ([ContainerMechanic](https://github.com/MarioChao/container-mechanic)) and inspirations ([ZonePlus](https://github.com/1ForeverHD/ZonePlus)).

## [v0.0.0] Part & player & tool interactions | 2026/05/12

Created `ContainerEvent` for setting up container-based interaction events:
- A container can be any `Instance`, but most commonly a `BasePart`, `Folder`, or `Model`.
- Containers are configured through a child instance with tag `ContainerEventConfig`.
    - Part interaction attribute: `Part_ByTouch`.
    - Player interaction attributes: `Player_ByClick`, `Player_ByProximityPrompt`, `Player_ByTouch`.
    - Tool interaction attribute: `Tool_ByTouch`.
- Other required instances:
    - If `Player_ByClick` is true, then there must be a `ClickDetector` under the container.
    - If `Player_ByProximityPrompt` is true, then there must be a `ProximityPrompt` under the container.

Created test place scripts with an example `ContainerEventConfig` instance.
