# What's been tried on which grandMA3

Each route, and whether it worked when `tests/live.lua` asked a running grandMA3. This page is written by that test, so change `docs/compatibility/intro.md` or run the test again rather than editing it.

- **✓** worked, **✗** didn't, **-** wasn't tried. A route isn't tried when the show has nothing for it to read, or when it would load another show.
- A version that isn't here may well work: it hasn't been tried.

The whole test also passed on onPC 2.3.2.0, 2.4.2.2 and 2.5.1 with MAson 0.5.0 or earlier, before results were kept for each route. Run it there again to add their columns.

## Differences between versions

- **2.3 and 2.4** run Lua 5.4, and **2.5** runs Lua 5.5. MAson runs on both.
- **2.3.2** shows a new timecode's time in seconds rather than frames. MAson reads both since 0.5.0.
- **2.5.1.1** crashed when a time range was given a plain sub-track with events in it. MAson never adds one now. Other versions haven't been tried.

## Versions

| grandMA3 | On | MAson | Tried |
| --- | --- | --- | --- |
| 2.5.1.1 | onPC on Mac | 0.5.0 and later | 2026-12-29 |


## Info

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /`](https://garethnunns.github.io/mason/#/info/getwelcome) | ✓ |
| [`GET /info`](https://garethnunns.github.io/mason/#/info/getinfo) | ✓ |
| [`GET /system`](https://garethnunns.github.io/mason/#/info/getsystem) | ✓ |
| [`GET /log`](https://garethnunns.github.io/mason/#/info/getlog) | ✓ |

## Show

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /show`](https://garethnunns.github.io/mason/#/show/getshowdata) | ✓ |
| [`GET /show/{path}`](https://garethnunns.github.io/mason/#/show/getshowobject) | ✓ |
| [`PATCH /show/{path}`](https://garethnunns.github.io/mason/#/show/updateshowobject) | ✓ |
| [`POST /show/{path}`](https://garethnunns.github.io/mason/#/show/addshowchild) | - |
| [`DELETE /show/{path}`](https://garethnunns.github.io/mason/#/show/deleteshowobject) | ✓ |

## Playback

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /sequences`](https://garethnunns.github.io/mason/#/playback/listsequences) | ✓ |
| [`POST /sequences`](https://garethnunns.github.io/mason/#/playback/addsequence) | ✓ |
| [`GET /sequences/{no}`](https://garethnunns.github.io/mason/#/playback/getsequence) | ✓ |
| [`POST /sequences/{no}/cues`](https://garethnunns.github.io/mason/#/playback/addcue) | ✓ |
| [`PATCH /sequences/{no}/cues/{cue}`](https://garethnunns.github.io/mason/#/playback/updatecue) | ✓ |
| [`PATCH /sequences/{no}/cues/{cue}/parts/{part}`](https://garethnunns.github.io/mason/#/playback/updatecuepart) | ✓ |
| [`GET /playback`](https://garethnunns.github.io/mason/#/playback/getplayback) | ✓ |
| [`GET /pages`](https://garethnunns.github.io/mason/#/playback/listpages) | ✓ |
| [`GET /pages/{no}`](https://garethnunns.github.io/mason/#/playback/getpage) | ✓ |
| [`GET /masters`](https://garethnunns.github.io/mason/#/playback/getmasters) | ✓ |

## Timecodes

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /timecodes`](https://garethnunns.github.io/mason/#/timecodes/listtimecodes) | ✓ |
| [`POST /timecodes`](https://garethnunns.github.io/mason/#/timecodes/addtimecode) | ✓ |
| [`GET /timecodes/{no}`](https://garethnunns.github.io/mason/#/timecodes/gettimecode) | ✓ |
| [`PATCH /timecodes/{no}`](https://garethnunns.github.io/mason/#/timecodes/updatetimecode) | ✓ |
| [`POST /timecodes/{no}/tracks`](https://garethnunns.github.io/mason/#/timecodes/addtimecodetrack) | ✓ |
| [`GET /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/mason/#/timecodes/gettrackevents) | ✓ |
| [`POST /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/mason/#/timecodes/addtrackevent) | ✓ |
| [`DELETE /timecodes/{no}/tracks/{key}/events`](https://garethnunns.github.io/mason/#/timecodes/cleartrackevents) | ✓ |
| [`PATCH /timecodes/{no}/tracks/{key}/events/{id}`](https://garethnunns.github.io/mason/#/timecodes/updatetrackevent) | ✓ |
| [`DELETE /timecodes/{no}/tracks/{key}/events/{id}`](https://garethnunns.github.io/mason/#/timecodes/deletetrackevent) | ✓ |

## Pools

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /appearances`](https://garethnunns.github.io/mason/#/pools/listappearances) | ✓ |
| [`GET /macros`](https://garethnunns.github.io/mason/#/pools/listmacros) | ✓ |
| [`GET /macros/{no}`](https://garethnunns.github.io/mason/#/pools/getmacro) | ✓ |
| [`GET /groups`](https://garethnunns.github.io/mason/#/pools/listgroups) | ✓ |
| [`GET /groups/{no}`](https://garethnunns.github.io/mason/#/pools/getgroup) | ✓ |
| [`GET /presets`](https://garethnunns.github.io/mason/#/pools/listpresetpools) | ✓ |
| [`GET /presets/{pool}`](https://garethnunns.github.io/mason/#/pools/getpresetpool) | ✓ |
| [`GET /timers`](https://garethnunns.github.io/mason/#/pools/listtimers) | ✓ |

## Control

| Route | 2.5.1.1 |
| --- | --- |
| [`POST /sequences/{no}/go`](https://garethnunns.github.io/mason/#/control/sequencego) | ✓ |
| [`POST /sequences/{no}/goback`](https://garethnunns.github.io/mason/#/control/sequencegoback) | ✓ |
| [`POST /sequences/{no}/pause`](https://garethnunns.github.io/mason/#/control/sequencepause) | ✓ |
| [`POST /sequences/{no}/off`](https://garethnunns.github.io/mason/#/control/sequenceoff) | ✓ |
| [`POST /sequences/{no}/goto`](https://garethnunns.github.io/mason/#/control/sequencegoto) | ✓ |
| [`POST /sequences/{no}/fader`](https://garethnunns.github.io/mason/#/control/sequencefader) | ✓ |
| [`POST /pages/{page}/executors/{executor}/go`](https://garethnunns.github.io/mason/#/control/executorgo) | ✓ |
| [`POST /pages/{page}/executors/{executor}/goback`](https://garethnunns.github.io/mason/#/control/executorgoback) | - |
| [`POST /pages/{page}/executors/{executor}/pause`](https://garethnunns.github.io/mason/#/control/executorpause) | - |
| [`POST /pages/{page}/executors/{executor}/off`](https://garethnunns.github.io/mason/#/control/executoroff) | ✓ |
| [`POST /pages/{page}/executors/{executor}/press`](https://garethnunns.github.io/mason/#/control/executorpress) | ✓ |
| [`POST /pages/{page}/executors/{executor}/release`](https://garethnunns.github.io/mason/#/control/executorrelease) | ✓ |
| [`POST /pages/{page}/executors/{executor}/fader`](https://garethnunns.github.io/mason/#/control/executorfader) | ✓ |
| [`POST /masters/{pool}/{no}/fader`](https://garethnunns.github.io/mason/#/control/masterfader) | ✓ |
| [`POST /timecodes/{no}/go`](https://garethnunns.github.io/mason/#/control/timecodego) | ✓ |
| [`POST /timecodes/{no}/pause`](https://garethnunns.github.io/mason/#/control/timecodepause) | ✓ |
| [`POST /timecodes/{no}/goto`](https://garethnunns.github.io/mason/#/control/timecodegoto) | ✓ |
| [`POST /timecodes/{no}/off`](https://garethnunns.github.io/mason/#/control/timecodeoff) | ✓ |
| [`POST /timers/{no}/go`](https://garethnunns.github.io/mason/#/control/timergo) | ✓ |
| [`POST /timers/{no}/pause`](https://garethnunns.github.io/mason/#/control/timerpause) | ✓ |
| [`POST /timers/{no}/off`](https://garethnunns.github.io/mason/#/control/timeroff) | ✓ |
| [`POST /macros/{no}/go`](https://garethnunns.github.io/mason/#/control/macrogo) | ✓ |
| [`POST /programmer/{mode}`](https://garethnunns.github.io/mason/#/control/programmermode) | ✓ |
| [`POST /programmer/clear`](https://garethnunns.github.io/mason/#/control/programmerclear) | ✓ |

## Media

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /images`](https://garethnunns.github.io/mason/#/media/listimages) | ✓ |
| [`GET /images/{no}`](https://garethnunns.github.io/mason/#/media/getimage) | ✓ |
| [`GET /gobos`](https://garethnunns.github.io/mason/#/media/listgobos) | ✓ |
| [`GET /gobos/{no}`](https://garethnunns.github.io/mason/#/media/getgobo) | ✓ |
| [`GET /symbols`](https://garethnunns.github.io/mason/#/media/listsymbols) | ✓ |
| [`GET /symbols/{no}`](https://garethnunns.github.io/mason/#/media/getsymbol) | ✓ |
| [`GET /videos`](https://garethnunns.github.io/mason/#/media/listvideos) | ✓ |
| [`GET /videos/{no}`](https://garethnunns.github.io/mason/#/media/getvideo) | ✓ |
| [`GET /sounds`](https://garethnunns.github.io/mason/#/media/listsounds) | ✓ |
| [`GET /sounds/{no}`](https://garethnunns.github.io/mason/#/media/getsound) | ✓ |
| [`GET /meshes`](https://garethnunns.github.io/mason/#/media/listmeshes) | ✓ |
| [`GET /meshes/{no}`](https://garethnunns.github.io/mason/#/media/getmesh) | ✓ |

## Patch

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /patch`](https://garethnunns.github.io/mason/#/patch/getpatch) | ✓ |
| [`GET /fixturetypes`](https://garethnunns.github.io/mason/#/patch/listfixturetypes) | ✓ |
| [`GET /fixturetypes/{no}/modes/{mode}/pixels`](https://garethnunns.github.io/mason/#/patch/getmodepixels) | ✓ |

## Objects

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /object`](https://garethnunns.github.io/mason/#/objects/getobject) | ✓ |
| [`PATCH /object`](https://garethnunns.github.io/mason/#/objects/updateobject) | - |
| [`DELETE /object`](https://garethnunns.github.io/mason/#/objects/deleteobject) | - |
| [`POST /object/children`](https://garethnunns.github.io/mason/#/objects/addobjectchild) | - |

## Commands

| Route | 2.5.1.1 |
| --- | --- |
| [`POST /command`](https://garethnunns.github.io/mason/#/commands/runcommand) | ✓ |

## Network

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /network`](https://garethnunns.github.io/mason/#/network/getnetwork) | ✓ |
| [`PATCH /network`](https://garethnunns.github.io/mason/#/network/updatenetwork) | - |

## InOut

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /inout`](https://garethnunns.github.io/mason/#/inout/getinout) | ✓ |
| [`GET /inout/osc`](https://garethnunns.github.io/mason/#/inout/getosc) | ✓ |
| [`PATCH /inout/osc`](https://garethnunns.github.io/mason/#/inout/updateosc) | - |
| [`POST /inout/osc`](https://garethnunns.github.io/mason/#/inout/addoscline) | ✓ |
| [`GET /inout/osc/{no}`](https://garethnunns.github.io/mason/#/inout/getoscline) | ✓ |
| [`PATCH /inout/osc/{no}`](https://garethnunns.github.io/mason/#/inout/updateoscline) | ✓ |
| [`DELETE /inout/osc/{no}`](https://garethnunns.github.io/mason/#/inout/deleteoscline) | ✓ |
| [`GET /inout/psn`](https://garethnunns.github.io/mason/#/inout/getpsn) | ✓ |
| [`PATCH /inout/psn`](https://garethnunns.github.io/mason/#/inout/updatepsn) | - |
| [`POST /inout/psn`](https://garethnunns.github.io/mason/#/inout/addpsnsystem) | - |
| [`GET /inout/psn/{no}`](https://garethnunns.github.io/mason/#/inout/getpsnsystem) | - |
| [`PATCH /inout/psn/{no}`](https://garethnunns.github.io/mason/#/inout/updatepsnsystem) | - |
| [`DELETE /inout/psn/{no}`](https://garethnunns.github.io/mason/#/inout/deletepsnsystem) | - |
| [`GET /inout/mvrxchange`](https://garethnunns.github.io/mason/#/inout/getmvrxchange) | ✓ |
| [`PATCH /inout/mvrxchange`](https://garethnunns.github.io/mason/#/inout/updatemvrxchange) | - |
| [`GET /inout/remotes`](https://garethnunns.github.io/mason/#/inout/listremotes) | ✓ |
| [`GET /inout/remotes/{kind}`](https://garethnunns.github.io/mason/#/inout/getremotes) | ✓ |
| [`PATCH /inout/remotes/{kind}`](https://garethnunns.github.io/mason/#/inout/updateremotes) | - |
| [`POST /inout/remotes/{kind}`](https://garethnunns.github.io/mason/#/inout/addremote) | ✓ |
| [`GET /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/mason/#/inout/getremote) | - |
| [`PATCH /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/mason/#/inout/updateremote) | ✓ |
| [`DELETE /inout/remotes/{kind}/{no}`](https://garethnunns.github.io/mason/#/inout/deleteremote) | ✓ |

## DMXProtocols

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /dmxprotocols`](https://garethnunns.github.io/mason/#/dmxprotocols/listdmxprotocols) | ✓ |
| [`GET /dmxprotocols/artnet`](https://garethnunns.github.io/mason/#/dmxprotocols/getartnet) | ✓ |
| [`PATCH /dmxprotocols/artnet`](https://garethnunns.github.io/mason/#/dmxprotocols/updateartnet) | - |
| [`POST /dmxprotocols/artnet`](https://garethnunns.github.io/mason/#/dmxprotocols/addartnetline) | ✓ |
| [`GET /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/getartnetline) | ✓ |
| [`PATCH /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/updateartnetline) | - |
| [`DELETE /dmxprotocols/artnet/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/deleteartnetline) | ✓ |
| [`DELETE /dmxprotocols/artnet/nodes`](https://garethnunns.github.io/mason/#/dmxprotocols/forgetartnetnodes) | - |
| [`GET /dmxprotocols/sacn`](https://garethnunns.github.io/mason/#/dmxprotocols/getsacn) | ✓ |
| [`PATCH /dmxprotocols/sacn`](https://garethnunns.github.io/mason/#/dmxprotocols/updatesacn) | - |
| [`POST /dmxprotocols/sacn`](https://garethnunns.github.io/mason/#/dmxprotocols/addsacnline) | - |
| [`GET /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/getsacnline) | ✓ |
| [`PATCH /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/updatesacnline) | - |
| [`DELETE /dmxprotocols/sacn/{no}`](https://garethnunns.github.io/mason/#/dmxprotocols/deletesacnline) | - |
| [`DELETE /dmxprotocols/sacn/nodes`](https://garethnunns.github.io/mason/#/dmxprotocols/forgetsacnnodes) | - |

## Backup

| Route | 2.5.1.1 |
| --- | --- |
| [`GET /backup`](https://garethnunns.github.io/mason/#/backup/getbackup) | ✓ |
| [`PATCH /backup`](https://garethnunns.github.io/mason/#/backup/updatebackup) | ✓ |
| [`GET /backup/shows`](https://garethnunns.github.io/mason/#/backup/listshowfiles) | ✓ |
| [`POST /backup/shows`](https://garethnunns.github.io/mason/#/backup/saveshow) | - |
| [`DELETE /backup/shows/{name}`](https://garethnunns.github.io/mason/#/backup/deleteshowfile) | - |
| [`POST /backup/shows/{name}/load`](https://garethnunns.github.io/mason/#/backup/loadshow) | - |
| [`POST /backup/newshow`](https://garethnunns.github.io/mason/#/backup/newshow) | - |
