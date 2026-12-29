# What's been tried on which grandMA3

Each route, and whether it worked when `tests/live.lua` asked a running grandMA3. This page is written by that test, so change `docs/compatibility/intro.md` or run the test again rather than editing it.

- **✓** worked, **✗** didn't, **-** wasn't tried. A route isn't tried when the show has nothing for it to read, or when trying it could cut off the console's output or network, or replace the show that's open. That leaves out the settings of the Network, In & Out and DMX Protocols menus, forgetting nodes, and saving, loading, making and deleting shows.
- A version that isn't here may well work: it hasn't been tried.

The whole test also passed on onPC 2.5.1 with MAson 0.5.0 or earlier, before results were kept for each route. Run it there again to add its column.

## Differences between versions

- **2.1** isn't supported. On 2.1.1.5 most reading worked, but cue times came back wrong and cues couldn't be added.
- **2.2 to 2.4** run Lua 5.4, and **2.5** runs Lua 5.5. MAson runs on both.
- **2.2** doesn't say which executor a key's custom command is for, so pressing one through the API is refused there. Other keys work.
- **2.3.2** shows a new timecode's time in seconds rather than frames. MAson reads both since 0.5.0.
- **2.5.1.1** crashed when a time range was given a plain sub-track with events in it. MAson never adds one now. Other versions haven't been tried.

## Versions

