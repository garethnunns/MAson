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

| grandMA3 | On | MAson | Tried |
| --- | --- | --- | --- |
| 2.2.1.1 | onPC on Mac | 0.5.0 and later | 2026-12-29 |
| 2.2.5.2 | onPC on Mac | 0.5.0 and later | 2026-12-29 |
| 2.3.2.0 | onPC on Mac | 0.5.0 and later | 2026-12-29 |
| 2.4.2.2 | onPC on Mac | 0.10.0 and later | 2026-12-31 |
| 2.5.1.1 | onPC on Mac | 0.5.0 and later | 2026-12-29 |


## Info

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /`](https://garethnunns.github.io/MAson/#/info/getwelcome) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /info`](https://garethnunns.github.io/MAson/#/info/getinfo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /system`](https://garethnunns.github.io/MAson/#/info/getsystem) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /log`](https://garethnunns.github.io/MAson/#/info/getlog) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Show

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /show`](https://garethnunns.github.io/MAson/#/show/getshowdata) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /show/{path}`](https://garethnunns.github.io/MAson/#/show/getshowobject) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /show/{path}`](https://garethnunns.github.io/MAson/#/show/updateshowobject) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /show/{path}`](https://garethnunns.github.io/MAson/#/show/addshowchild) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /show/{path}`](https://garethnunns.github.io/MAson/#/show/deleteshowobject) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Playback

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /sequences`](https://garethnunns.github.io/MAson/#/playback/listsequences) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences`](https://garethnunns.github.io/MAson/#/playback/addsequence) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /sequences/{no}`](https://garethnunns.github.io/MAson/#/playback/getsequence) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/cues`](https://garethnunns.github.io/MAson/#/playback/addcue) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /sequences/{no}/cues/{cue}`](https://garethnunns.github.io/MAson/#/playback/updatecue) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /sequences/{no}/cues/{cue}/parts/{part}`](https://garethnunns.github.io/MAson/#/playback/updatecuepart) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /playback`](https://garethnunns.github.io/MAson/#/playback/getplayback) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /pages`](https://garethnunns.github.io/MAson/#/playback/listpages) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /pages/{no}`](https://garethnunns.github.io/MAson/#/playback/getpage) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /masters`](https://garethnunns.github.io/MAson/#/playback/getmasters) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Timecodes

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /timecodes`](https://garethnunns.github.io/MAson/#/timecodes/listtimecodes) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes`](https://garethnunns.github.io/MAson/#/timecodes/addtimecode) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /timecodes/{no}`](https://garethnunns.github.io/MAson/#/timecodes/gettimecode) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /timecodes/{no}`](https://garethnunns.github.io/MAson/#/timecodes/updatetimecode) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/tracks`](https://garethnunns.github.io/MAson/#/timecodes/addtimecodetrack) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/MAson/#/timecodes/gettrackevents) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/MAson/#/timecodes/addtrackevent) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/MAson/#/timecodes/cleartrackevents) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /timecodes/{no}/tracks/{key}/events/{id}`](https://garethnunns.github.io/MAson/#/timecodes/updatetrackevent) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /timecodes/{no}/tracks/{key}/events/{id}`](https://garethnunns.github.io/MAson/#/timecodes/deletetrackevent) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Pools

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /appearances`](https://garethnunns.github.io/MAson/#/pools/listappearances) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /macros`](https://garethnunns.github.io/MAson/#/pools/listmacros) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /macros`](https://garethnunns.github.io/MAson/#/pools/addmacro) | - | - | - | ✓ | - |
| [`GET /macros/{no}`](https://garethnunns.github.io/MAson/#/pools/getmacro) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /groups`](https://garethnunns.github.io/MAson/#/pools/listgroups) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /groups/{no}`](https://garethnunns.github.io/MAson/#/pools/getgroup) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /presets`](https://garethnunns.github.io/MAson/#/pools/listpresetpools) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /presets/{pool}`](https://garethnunns.github.io/MAson/#/pools/getpresetpool) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /timers`](https://garethnunns.github.io/MAson/#/pools/listtimers) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Layouts

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /layouts`](https://garethnunns.github.io/MAson/#/layouts/listlayouts) | - | - | - | ✓ | - |
| [`POST /layouts`](https://garethnunns.github.io/MAson/#/layouts/addlayout) | - | - | - | ✓ | - |
| [`GET /layouts/{no}`](https://garethnunns.github.io/MAson/#/layouts/getlayout) | - | - | - | ✓ | - |
| [`PATCH /layouts/{no}`](https://garethnunns.github.io/MAson/#/layouts/updatelayout) | - | - | - | ✓ | - |
| [`PATCH /layouts/{no}/elements`](https://garethnunns.github.io/MAson/#/layouts/updatelayoutelements) | - | - | - | ✓ | - |
| [`POST /layouts/{no}/elements`](https://garethnunns.github.io/MAson/#/layouts/addlayoutelements) | - | - | - | ✓ | - |
| [`GET /layouts/{no}/elements/{element}`](https://garethnunns.github.io/MAson/#/layouts/getlayoutelement) | - | - | - | ✓ | - |
| [`PATCH /layouts/{no}/elements/{element}`](https://garethnunns.github.io/MAson/#/layouts/updatelayoutelement) | - | - | - | ✓ | - |
| [`DELETE /layouts/{no}/elements/{element}`](https://garethnunns.github.io/MAson/#/layouts/deletelayoutelement) | - | - | - | ✓ | - |

## Views

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /views`](https://garethnunns.github.io/MAson/#/views/listviews) | - | - | - | ✓ | - |
| [`GET /views/{no}`](https://garethnunns.github.io/MAson/#/views/getview) | - | - | - | ✓ | - |
| [`POST /views/{no}/call`](https://garethnunns.github.io/MAson/#/views/callview) | - | - | - | ✓ | - |

## Control

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`POST /sequences/{no}/go`](https://garethnunns.github.io/MAson/#/control/sequencego) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/goback`](https://garethnunns.github.io/MAson/#/control/sequencegoback) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/pause`](https://garethnunns.github.io/MAson/#/control/sequencepause) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/off`](https://garethnunns.github.io/MAson/#/control/sequenceoff) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/goto`](https://garethnunns.github.io/MAson/#/control/sequencegoto) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /sequences/{no}/fader`](https://garethnunns.github.io/MAson/#/control/sequencefader) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/go`](https://garethnunns.github.io/MAson/#/control/executorgo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/goback`](https://garethnunns.github.io/MAson/#/control/executorgoback) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/pause`](https://garethnunns.github.io/MAson/#/control/executorpause) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/off`](https://garethnunns.github.io/MAson/#/control/executoroff) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/press`](https://garethnunns.github.io/MAson/#/control/executorpress) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/release`](https://garethnunns.github.io/MAson/#/control/executorrelease) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /pages/{page}/executors/{executor}/fader`](https://garethnunns.github.io/MAson/#/control/executorfader) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /masters/{pool}/{no}/fader`](https://garethnunns.github.io/MAson/#/control/masterfader) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/go`](https://garethnunns.github.io/MAson/#/control/timecodego) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/pause`](https://garethnunns.github.io/MAson/#/control/timecodepause) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/goto`](https://garethnunns.github.io/MAson/#/control/timecodegoto) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timecodes/{no}/off`](https://garethnunns.github.io/MAson/#/control/timecodeoff) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timers/{no}/go`](https://garethnunns.github.io/MAson/#/control/timergo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timers/{no}/pause`](https://garethnunns.github.io/MAson/#/control/timerpause) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /timers/{no}/off`](https://garethnunns.github.io/MAson/#/control/timeroff) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /macros/{no}/go`](https://garethnunns.github.io/MAson/#/control/macrogo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /programmer/{mode}`](https://garethnunns.github.io/MAson/#/control/programmermode) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /programmer/clear`](https://garethnunns.github.io/MAson/#/control/programmerclear) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Media

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /images`](https://garethnunns.github.io/MAson/#/media/listimages) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /images/{no}`](https://garethnunns.github.io/MAson/#/media/getimage) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /gobos`](https://garethnunns.github.io/MAson/#/media/listgobos) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /gobos/{no}`](https://garethnunns.github.io/MAson/#/media/getgobo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /symbols`](https://garethnunns.github.io/MAson/#/media/listsymbols) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /symbols/{no}`](https://garethnunns.github.io/MAson/#/media/getsymbol) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /videos`](https://garethnunns.github.io/MAson/#/media/listvideos) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /videos/{no}`](https://garethnunns.github.io/MAson/#/media/getvideo) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /sounds`](https://garethnunns.github.io/MAson/#/media/listsounds) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /sounds/{no}`](https://garethnunns.github.io/MAson/#/media/getsound) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /meshes`](https://garethnunns.github.io/MAson/#/media/listmeshes) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /meshes/{no}`](https://garethnunns.github.io/MAson/#/media/getmesh) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Patch

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /patch`](https://garethnunns.github.io/MAson/#/patch/getpatch) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /fixturetypes`](https://garethnunns.github.io/MAson/#/patch/listfixturetypes) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /fixturetypes/{no}/modes/{mode}/pixels`](https://garethnunns.github.io/MAson/#/patch/getmodepixels) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Objects

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /object`](https://garethnunns.github.io/MAson/#/objects/getobject) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /object`](https://garethnunns.github.io/MAson/#/objects/updateobject) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /object`](https://garethnunns.github.io/MAson/#/objects/deleteobject) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /object/children`](https://garethnunns.github.io/MAson/#/objects/addobjectchild) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Commands

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`POST /command`](https://garethnunns.github.io/MAson/#/commands/runcommand) | ✓ | ✓ | ✓ | ✓ | ✓ |

## Network

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /network`](https://garethnunns.github.io/MAson/#/network/getnetwork) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /network`](https://garethnunns.github.io/MAson/#/network/updatenetwork) | - | - | - | - | - |

## InOut

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /inout`](https://garethnunns.github.io/MAson/#/inout/getinout) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/osc`](https://garethnunns.github.io/MAson/#/inout/getosc) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/osc`](https://garethnunns.github.io/MAson/#/inout/updateosc) | - | - | - | - | - |
| [`POST /inout/osc`](https://garethnunns.github.io/MAson/#/inout/addoscline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/osc/{no}`](https://garethnunns.github.io/MAson/#/inout/getoscline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/osc/{no}`](https://garethnunns.github.io/MAson/#/inout/updateoscline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /inout/osc/{no}`](https://garethnunns.github.io/MAson/#/inout/deleteoscline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/psn`](https://garethnunns.github.io/MAson/#/inout/getpsn) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/psn`](https://garethnunns.github.io/MAson/#/inout/updatepsn) | - | - | - | - | - |
| [`POST /inout/psn`](https://garethnunns.github.io/MAson/#/inout/addpsnsystem) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/psn/{no}`](https://garethnunns.github.io/MAson/#/inout/getpsnsystem) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/psn/{no}`](https://garethnunns.github.io/MAson/#/inout/updatepsnsystem) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /inout/psn/{no}`](https://garethnunns.github.io/MAson/#/inout/deletepsnsystem) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/mvrxchange`](https://garethnunns.github.io/MAson/#/inout/getmvrxchange) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/mvrxchange`](https://garethnunns.github.io/MAson/#/inout/updatemvrxchange) | - | - | - | - | - |
| [`GET /inout/remotes`](https://garethnunns.github.io/MAson/#/inout/listremotes) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/remotes/{kind}`](https://garethnunns.github.io/MAson/#/inout/getremotes) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/remotes/{kind}`](https://garethnunns.github.io/MAson/#/inout/updateremotes) | - | - | - | - | - |
| [`POST /inout/remotes/{kind}`](https://garethnunns.github.io/MAson/#/inout/addremote) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/MAson/#/inout/getremote) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/MAson/#/inout/updateremote) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/MAson/#/inout/deleteremote) | ✓ | ✓ | ✓ | ✓ | ✓ |

## DMXProtocols

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /dmxprotocols`](https://garethnunns.github.io/MAson/#/dmxprotocols/listdmxprotocols) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /dmxprotocols/artnet`](https://garethnunns.github.io/MAson/#/dmxprotocols/getartnet) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /dmxprotocols/artnet`](https://garethnunns.github.io/MAson/#/dmxprotocols/updateartnet) | - | - | - | - | - |
| [`POST /dmxprotocols/artnet`](https://garethnunns.github.io/MAson/#/dmxprotocols/addartnetline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/getartnetline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/updateartnetline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/deleteartnetline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /dmxprotocols/artnet/nodes`](https://garethnunns.github.io/MAson/#/dmxprotocols/forgetartnetnodes) | - | - | - | - | - |
| [`GET /dmxprotocols/sacn`](https://garethnunns.github.io/MAson/#/dmxprotocols/getsacn) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /dmxprotocols/sacn`](https://garethnunns.github.io/MAson/#/dmxprotocols/updatesacn) | - | - | - | - | - |
| [`POST /dmxprotocols/sacn`](https://garethnunns.github.io/MAson/#/dmxprotocols/addsacnline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/getsacnline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/updatesacnline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/MAson/#/dmxprotocols/deletesacnline) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`DELETE /dmxprotocols/sacn/nodes`](https://garethnunns.github.io/MAson/#/dmxprotocols/forgetsacnnodes) | - | - | - | - | - |

## Backup

| Route | 2.2.1.1 | 2.2.5.2 | 2.3.2.0 | 2.4.2.2 | 2.5.1.1 |
| --- | --- | --- | --- | --- | --- |
| [`GET /backup`](https://garethnunns.github.io/MAson/#/backup/getbackup) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`PATCH /backup`](https://garethnunns.github.io/MAson/#/backup/updatebackup) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`GET /backup/shows`](https://garethnunns.github.io/MAson/#/backup/listshowfiles) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [`POST /backup/shows`](https://garethnunns.github.io/MAson/#/backup/saveshow) | - | - | - | - | - |
| [`DELETE /backup/shows/{name}`](https://garethnunns.github.io/MAson/#/backup/deleteshowfile) | - | - | - | - | - |
| [`POST /backup/shows/{name}/load`](https://garethnunns.github.io/MAson/#/backup/loadshow) | - | - | - | - | - |
| [`POST /backup/newshow`](https://garethnunns.github.io/MAson/#/backup/newshow) | - | - | - | - | - |
