# What grandMA3 does

What grandMA3 has been seen to do that its documentation doesn't say, or says differently. Add to it whenever grandMA3 surprises you, with the version it was seen on. The harness's fake show follows what's here.

Seen on grandMA3 onPC 2.5.1 unless it says otherwise; the routes all answered the same on 2.5.1.1, on onPC 2.4.2.2 and on onPC 2.3.2.0 (`tests/live.lua` all passed, none slow).

## Plugins

- Each call of a plugin is a fresh run of its `Main`, but the file's upvalues are shared between calls. That's how a second call (`Plugin "MAson" "stop"`) reaches the running server.
- grandMA3 keeps the copy of the Lua it imported, not the file: a change to the file needs the plugin imported again.
- `coroutine.yield(seconds)` hands control back to grandMA3 for that long. A plugin that loops without yielding freezes the console.
- LuaSocket is there, as `require 'socket'`. With `settimeout(0)` on the server, `accept()` answers at once, so the loop can yield between checks.
- A plugin isn't running after a show is loaded or grandMA3 restarts: it has to be started again.
- Importing over the plugin while its window is open leaves it unable to start: `Plugin 7` answers `OK` and nothing runs. Close the window first, or delete the pool item and import it again (its settings are kept). Seen on 2.5.1.1.
- `Import Plugin <no>` into an empty slot, while a plugin of the same name is still in the pool, names the new one `<name>#2`, and `Plugin "<name>"` won't find it until it is labelled back (`Label Plugin <no> "<name>"`). Seen on 2.4.2.2.
- grandMA3 2.5 runs Lua 5.5, where a `for` loop's variable is read-only: assigning to one won't compile there, though it does in the Lua 5.4 the tests use.
- grandMA3 2.1 (2.1.1.5) runs Lua 5.4, but isn't supported: a sequence has no `Acquire`, so cues can't be added, and a cue's times read in ticks, 2^24 a second (2.5 s is `41943040`), though they're set in seconds. `tests/live.lua` stops there, so what's after it hasn't been tried.
- grandMA3 2.4 runs Lua 5.4 (seen on 2.4.2.2), as the tests do.
- What MAson allows can be set without its window, for a test show it's new to: `Plugin "MAson" "stop"`, `SetGlobalVariable "MAson_create" "1"` (and `MAson_update`, `MAson_delete` and `MAson_playback`), then `Plugin "MAson" "start"`, as it reads them when it starts. They're saved in the show. Gareth is happy for Claude to do this in a test show, and only there: in any other they're for whoever is at the console.
- A Lua function, the plugin's main chunk included, holds only 200 locals at once (`too many local variables`): the plugin is at that limit, so a new section's locals go inside a function of its own, which answers what the rest needs.
- grandMA3 2.3 runs Lua 5.4 (seen on onPC 2.3.2.0). The routes all answered there as on 2.5.1 (`tests/live.lua --playback` all passed, none slow), once a timecode's cursor was read in seconds as well (below).
- A plugin stops when another show is loaded or a new one made, the mailbox too: from outside, typing `Plugin "ClaudeMailbox"` into grandMA3's command line (System Events keystrokes, then Return) starts it again. A new show has no plugins: `Import Plugin 1 /File "ClaudeMailbox.xml" /NoConfirm` first.
- Lua runs about a hundred times slower in grandMA3 than on its own: a million additions take 640 ms, a hundred thousand `string.format`s 190 ms. Encoding JSON is most of what a big answer costs (about 1 ms per 1.4 KB), so answers that list everything stay lean, and the detail is in the route for one.

## The plugin's window

- `MessageBox` shows its tick boxes (`states`) sorted by name, in a grid of its own: their order and layout can't be set. A window built from UI objects can: a `BaseInput` on `GetFocusDisplay().ScreenOverlay`, with a `TitleBar`, a `DialogFrame` and `UILayoutGrid`s of `CheckBox`es, `LineEdit`s and `Button`s. A control's `PluginComponent` is the plugin's component (`select(4, ...)`) and its `Clicked` a name in the plugin's signal table (`select(3, ...)`). A `CheckBox` doesn't tick itself: its handler flips `State`. Closing it with its ✕ removes it from the overlay, which is how the plugin sees it was closed.
- A row sized `Content` crops text over two lines: size it `Fixed` to the lines it holds.
- Colours are the theme's, `Root().ColorTheme.ColorGroups.<group>.<name>`, given as handles: `Button.BackgroundPlease` is the green of Please, `Button.BackgroundClear` red, `Global.SuccessText` green, `Global.LabelText` grey, `Global.Bright` white.
- A `Button`'s `Icon` is centred under its text unless `IconAlignmentH` is `Left`; then `IconOffsetH` moves it in from the edge, and the text stays put. The window isn't the same width on all displays (930 on one, 620 on another), so nothing is placed by an assumed width: `AbsRect` gives what was drawn. Fonts are `Regular9` to `Regular32`, `console8` to `console32` and one `Medium20`, the nearest to bold.
- A ticked `CheckBox` is drawn in its `ActiveBackColor` and `ActiveTextColor` (yellow), not its `BackColor` and `TextColor`, and its tick in `SelectedIconColor` (yellow too; `ActiveIconColor` does nothing to it).
- A picture in the UI is a texture from `Root().GraphicsRoot.TextureCollect.Textures`. An Image from the show's pool isn't drawn as a `Texture` or `Icon`. A `Texture` appended while grandMA3 runs does load, if its `FileName` is a TGA under `GetPath(Enums.PathType.Textures)` (grandMA3's own `shared/resource/textures`, per version; a subfolder is fine): a PNG there draws nothing. Textures added that way are gone when grandMA3 restarts.
- `Root().Interfaces` lists the computer's network interfaces, each with `Link` (`Yes` or `No`) and `NetworkIP` children with their `IP`: what the window lists it as running on.

## Show data

- Reading a property an object doesn't have can throw, rather than answer nil: all reads go through `pcall`.
- Properties come back as grandMA3 displays them, units and padding included: `"  30.00°"`, `"1.00m"`, `"-7.676"`.
- An object with no name of its own comes back with one made up, in angle brackets: `"<Sequence 3>"`. A cue without one is just `Cue 1`.
- `Get(name)` without the display role answers grandMA3's own value: a cue part's `CueInFade` is `0.5`, where the displayed one is `"0.50"`.
- A pool holds only what's in it: `Children()` of the Sequences pool gives the sequences that exist, though `Count()` and the pool's `NO` say 9999. A child's place is not its number, so `DataPools.2` is the Preview pool, number 128. `no` is the number; `addr` uses it too (`14.14.128`).
- A patch address is `"<universe>.<address>"`, the address padded to three places: `"40.001"`.
- A fixture can hold grouped fixtures as well as its own subfixtures.
- A geometry's name, as a channel gives it, is the path through the geometries, the last one last: `"Geometry 6 'Body'.Beam 1 'Main Module'"`.
- Most pixel fixtures use one geometry through many geometry references. Each reference is a pixel of its own, its channels moved on by the reference's break offset, and placed by its grid position. The references' footprint can reach past the template's channels.

## Sequences and playback

- A sequence starts with `OffCue` (no number) and `CueZero` (number 0); the cues after them are numbered in thousandths: cue 1 is `no` 1000, cue 1.5 is 1500.
- A cue's timing, command and note are on its parts, part 0 first. A part's `no` is its part number (0, 10, 15), not its place.
- A cue's name is its part 0's: `Set('Name', ...)` on the cue is ignored without an error, so set it on `cue:Children()[1]`. (0.5.0 set it on the cue, so renaming one did nothing.) `Set('Note', ...)` on the cue does work.
- Cues can be added without storing, which would take what's in the programmer: `sequence:Acquire('Cue')` at the end, or `sequence:Insert(place, 'Cue')` before the child at that place, then `Set('No', '1.5')`. A number that isn't between its neighbours' is changed without a word to follow the one before, and one over 9999.999 becomes 9999.999. The sequence isn't started. Seen on 2.5.1.1.
- A cue added that way has no part until the plugin has yielded (`coroutine.yield(0)` is enough), or, in a sequence made in the same request, one with no methods (`part.Set` is nil).
- `sequence:IsRunningPlayback()` says whether it's running. `HasActivePlayback()` does too, but on 2.5.1.1 writes `LUA API function "HasActivePlayback" is deprecated` to the System Monitor each time, so listing all the sequences floods it. `sequence.CurrentCue` is its current cue, as an object, whether it's running or not. `sequence:GetFader({})` is its master level, 0 to 100.
- `SelectedSequence()` and `CurrentExecPage()` are the selected sequence and the executor page in use.
- `object:ToAddr()` is its command-line address: `Sequence 7`, `Page 30.101`, `Macro 1`, `Timecode 1`, `Timer 1`, `Master 2.1` (the grand master). A cue's is `Sequence 1.1000`, its `no`, so a cue is addressed by hand: `Sequence 1 Cue 1`.
- `GetFader({token = ...})` and `SetFader({value, token, faderEnabled})` take `FaderMaster`, `FaderX`, `FaderTemp`, `FaderRate`, `FaderSpeed`, `FaderCrossFade`; an unknown token is read as the master, without an error. Masters answer `GetFader` too.
- `Cmd` answers `OK` on 2.5.1.1 (not `Ok`), `Failed` for a `Go+` past the last cue, and `Object not found` for what isn't there.
- What a command or `SetFader` does shows only once the Lua that ran it hands control back to grandMA3: read straight after, in the same request, a sequence is still where it was and a fader still says its old value.
- `Go+`, `Go-`, `Goto Sequence 7 Cue 3`, `Pause` and `Off` on a sequence, `Go+ Page 1.101` and `Off Page 1.101` on an executor, all do what they say. `Off` puts its rate fader back to 50. Storing a cue starts the sequence running.
- `SetFader` without a token sets the master; an executor's fader is its sequence's master. What it reads back is a float a little under what was set (`59.999996`).
- On grandMA3 2.2 (2.2.1.1 and 2.2.5.2) an executor's key is `Key` (`Top`, `Flash`, `Swap`: there's no `Swop`), and `KeyCommand` what it runs, the same but for `SelectFixtures`, which runs `Selfix`. There's no `KeyPress`, `KeyUnpress` or `KeyUseCustomCommand`: with a custom command `Key` is empty and `KeyCommand` is as it was typed (`Goto Cue 2`), without the executor in it. 2.3 on is as below.
- An executor's key: `KeyPress` is its function (`Top`, `Go+`, `Flash`), `KeyUnpress` what it does on release, and with `KeyUseCustomCommand` `Yes`, `KeyCommand` is run instead: read back with the executor in it already (`Goto Cue 3` reads `Goto Page 9001.101 Cue 3`), as `KeyAddExecutor` is `Yes`. On the command line, `Flash`, `Temp` and `Black` take `On` and `Off` (`Flash Page 1.101` alone latches it on), and `Swop` is `Swap` (`Swop On` isn't found). `Select Page 1.101` makes it the selected sequence.
- `Highlight`, `Solo`, `Freeze`, `Preview` and `Blind` each toggle alone and take `On` and `Off`. grandMA3 adds the default object to a keyword that can take one: `Highlight On` runs as `Highlight On Selection`, `Solo On` as `Solo On Selection`, `Freeze On` as `Freeze On Executor`. Which are on can't be read from Lua: only the command line's status bar shows them, as `StatusIcon`s (`Highlight`, `Solo`, `Blind`, `Preview`) whose `Visible` follows a redraw or more late, on the focused display; Freeze has no icon. `Clear` clears as the key does (selection, then active values, then all); `ClearSelection`, `ClearActive` and `ClearAll` each do one.
- A timer: `Go+` starts it, `Pause` holds it, `Off` resets it to `0.00`. `HasActivePlayback()` and `IsRunningPlayback()` answer nothing at all on one.
- A page's children are its `Executor`s, numbered as on the console (101 and up), each with the `Object` assigned to it and `GetFader({})`.

## Timecodes

- A timecode holds track groups, each of tracks: a marker track (no target) and those driving a `Target` (a sequence, say). A track holds time ranges, each of `CmdSubTrack`s, each of `CmdEvent`s.
- An event's `time` is seconds from the timecode's start, and set as seconds (`'5.5'`). Its `Token` is what it fires: a number natively, `Go+` shown; setting it (`'Goto'`, `'Off'`) renames the event to match. Its `CueDestination` is the cue, as an object, and has to be set as one (`event.CueDestination = cue`): given as text, `'3'` is read as Root's third child (Interfaces) and `'Cue 3'` as nothing. Events aren't always in time order.
- `Acquire()` on a `CmdSubTrack` adds an event (`Go+`, no cue), and on the `MarkerTrack` a `Marker`. A marker holds `Start` (ticks natively, seconds shown and set) and `Duration` (seconds); a new one's duration is `57595d15h36m12.00`, grandMA3's no length, and it won't take `0` or `0.0` back, only `0.01` and up.
- A cue part's `CueInFade`, `CueOutFade`, `CueInDelay` and `CueOutDelay` are set as seconds (`'2.5'`).
- `RawOffsetTCSlot` is the offset in ticks, 2^24 a second. `Duration` can be nonsense (`57595d15h36m12:00`).
- Fader moves are `FaderEvent`s in a `FaderSubTrack`, beside the `CmdSubTrack` in a track's time range: `timeRange:Acquire('FaderSubTrack')`, its `FaderToken` set to `'Master'`, `'Temp'`, `'X'`, `'Rate'`, `'Speed'` or `'Time'` (the cross-fades are ignored without an error), then a plain `Acquire()` for each event. An event's `Time` is in seconds, as a cue's is, and its `FaderValue` 0 to 100: shown and kept to hundredths, but natively a whole number rounded down (20 reads 19), so it's read as displayed. Played, the target's master fader goes in a straight line from each to the next and stays at the last (sampled three times a second, within a percent, on 2.4.2.2). An off sequence's master moves too, but doesn't turn it on.
- **Never call a plain `Acquire()` on a `TimeRange`.** It adds a generic `SubTrack`, not a `CmdSubTrack`, and `Acquire()` on that a generic `Event`, whose `CueDestination` and `Token` read as nil after being set. onPC 2.5.1.1 on a Mac crashed (`EXC_BAD_ACCESS` in `MainTask`) within a second of a request that made one with two such events, and restarted itself. `Acquire('CmdSubTrack')` is right, and a plain `Acquire()` on that adds `CmdEvent`s: the same timecode built that way was fine, played, and fired its cues. The plugin's `acquire` sees to it for any route that adds a child.
- Making a timecode from nothing (2.5.1.1): `DataPool().Timecodes:Create(9001)` gives one with no children, `Acquire()` on it a `TrackGroup`, and `Acquire()` on that a `Track`. Its `Target` has to be set as the sequence itself (`track.Target = sequence`): `Set('Target', 'Sequence 9001')` is ignored. grandMA3 adds a `MarkerTrack` and an empty `Track 1` to a new group itself, and an empty `TimeRange` to a new track.
- `TCSlot` is `-1` for grandMA3's own clock (a new one's default) and `0` for the selected slot, where `Go+` alone doesn't move it.
- `Set('OffsetTCSlot', '3600')`, `TCSlot`, `Duration` and `FrameReadout` (`25 fps`, `Seconds`) set a timecode's. There's no 29.97: anything but 24, 25, 30, 60 and Seconds is ignored without an error. An event's time is kept to a millionth of a second.
- Adding 500 events with their cues in one request takes about 0.5 s, and a sequence with 200 cues 0.25 s (onPC 2.5.1.1 on an M1 Max).
- Oops passes over what Lua adds or deletes, and undoes whatever came before it, unless it's given a handle: `CreateUndo('MAson')`, passed as the last argument of `Acquire(class, undo)`, `Create(no, class, undo)`, `Insert(place, class, undo)` and `Remove(place, undo)`, then `CloseUndo(undo)`. All of it is then one Oops, whatever was set on the new objects included, and a yield in between is fine. `Delete(place, undo)` isn't undone even so: use `Remove`. Seen on 2.5.1.1.
- `Remove(place, undo)` on a pool (macros, sequences, timecodes, layouts, views) moves what's after it up one, so sequence 6 becomes 5. MAson 0.6.0 and 0.7.0 deleted that way. `Delete(place)` leaves the gap but can't be undone; `Cmd('Delete Sequence 5 /NoConfirm', undo)` leaves it and one Oops brings it back. Lists (cues, events, layout elements, OSC lines) close up whichever is used. Seen on 2.4.2.2.
- grandMA3's help window (`Help SendOSC`) is another program, `web_daemon`, and keeps hold of the ports grandMA3 had open when it started. Stop the plugin with one open and start it again, and requests go to the help window, which never answers. Close the window (or that process) first. Seen on 2.4.2.2.
- `SendOSC` takes the line's name as well as its number: `SendOSC "Markery" "/markery/play,i,1"`. Seen on 2.4.2.2.
- `Set` from Lua takes no handle, and isn't undone. A command is: `Cmd('Set Sequence 7 Property "Name" "x"', undo)`. grandMA3 remembers the whole object when it's given one, so what Lua sets on it after that, before the undo is closed, is undone too, an event's `CueDestination` included. `Set <address> Property "Lock" ""` does it and changes nothing (it answers `Not allowed`); one for a property that isn't there (`Illegal property`) doesn't. That's `Undo.keep`.
- grandMA3 2.2 to 2.4 (seen on 2.2.1.1, 2.3.2.0 and 2.4.2.2) refuse a cue's `ToAddr()` in a command, and a part's: `Set Sequence 7.1 Property "Lock" ""` answers `Illegal object`, remembers nothing, and Oops then passes over the change and undoes whatever came before. `Sequence 7 Cue 1` is taken, but only brings back what's the cue's own (`TrigType`); `Sequence 7 Cue 1 Part 0` brings back the name, times, command and note. A change to a cue needs both. Macro lines, executors, presets, tracks and the rest take their `ToAddr()`.
- A value in a command loses its `$ & * , . ; ? \ ^ { | } ~` or ends at a `"` when it's a name, and `$x` is read as a variable. Never build one from what a request sends.
- **A command can open a window that waits for someone, and the plugin that sent it stops until it's closed.** `Set Timecode 1.1.2.1.1.1 Property "CueDestination" "Sequence 7 Cue 2"` opens the Assignment Editor, full screen. If a plugin has gone quiet and onPC hasn't crashed, look at its screen. To close it, press Escape there, or from another plugin that still answers: `Keyboard(1, 'press', 'Escape') Keyboard(1, 'release', 'Escape')`, again for each window. With ClaudeMailbox stuck, MAson's `POST /command` can: `{"command": "Lua \"Keyboard(1,[[press]],[[Escape]]) Keyboard(1,[[release]],[[Escape]])\""}`. Removing what's on `ScreenOverlay` didn't close it.
- What grandMA3 adds itself can't be used straight away: in the same request `Children()` has it as `<invalid>`, with `IsObjectValid()` false and no methods. By the next request it's there.
- A cue's `Release` is on for any word it's set to, `No` and `false` included: only `0` turns it off, and `1` on. It reads `Yes`, or nothing. A cue with it on releases what the cues before it left on, even if it's empty, over its own `CueOutFade`: its `CueInFade` and the fades of the cue before make no difference. An empty cue without it leaves everything up. The first cue of a new sequence reads `Yes` without being set, as the sequence's `ReleaseFirstCue` is on. Seen on 2.4.2.2.
- `SelectedTimecode()` is the timecode selected by the user running the plugin.
- With a timecode's `FrameReadout` `<Seconds>` (2.3.2's default for a new one), its `Cursor` reads in seconds and hundredths, with no frames: `12.50`, `1m02.50`.
- `Cursor` is where a timecode is, as it shows it (`4m14:28`: minutes, seconds and frames at its readout's rate; `12:15` is 12.5 s at 30 fps), with or without the display role. Setting it to seconds (`'12.5'`) moves it, playing or not, but 0 is ignored however it's written: `'0.001'` goes to the start (2.4.2.2); `Goto Timecode 1 Time 20` answers `OK` but doesn't. `Go+` and `Off` start and stop one (its `HasActivePlayback()`), but an empty one has no length, so its cursor can't move until it has a `Duration`.

## Other pools

- An appearance's `Color` is `"r,g,b,a"`, each 0 to 1; `ImageRGBA` and `BackRGBA` are hex (`FFFFFFFF`), or `None`. `Image` is the image, as an object.
- `Get(name)` without the display role gives a setting with a list of choices as a number that means nothing on its own (`PresetMode` 1 for "Selective"): read those displayed.
- A timer's own numbers aren't always seconds: one counting down from `2:00.00` says `2`, another showing `10.00` says `10`. Its times are read as displayed.
- A group's fixtures are in `group.selectiondata`, a plain Lua table, one entry for each fixture in the group's order: `sf_index`, its subfixture index, and `grid` (`x`, `y`, `z`, `inv`, `x_inv`, `y_inv`, `z_inv`). `GetSubfixture(sf_index)` gives the fixture, or the pixel subfixture (no `fid`, named like `[Instance4#3]`). It doesn't change the selection. `Get('SelectionData')` gives an empty string, `GetReferences()` and `GetDependencies()` empty tables, so only the property itself has them. A group of pixels can hold 11,000: listing 2000 of them, `href`s and all, took 0.8 s.
- A master's `NormedValue` is its level, 0 to 100. Masters are in pools by kind (`Grand`, `Speed`, `Playback`, `Timing`, `Selected`).

## Media

- `ShowData().MediaPools` holds Gobos (`GoboImages`, 811 of grandMA3's own), Symbols, Images, `MeshImagePool` (mesh textures), Videos and Sounds; the 3D meshes are in `ShowData().Meshes`. Each item has `FileName`, `FilePath`, `FileSize` (`14kB`), `Source` (`Showfile`, `Resource`, `NDI`) and `IsResource`; an NDI video's `FileName` is its source's.
- `FileContent` is there, but stops at the file's first zero byte however it's read (`Get`, the display role, the field): 8 bytes of a 14 kB PNG. A file can't be served from it.

## Settings and the menus

Seen on onPC 2.3.2.0 and 2.4.2.2, in the Network, In & Out, DMX Protocols and Backup menus.

- `Set` with a value grandMA3 can't take does nothing, and says nothing: `'Maybe'` for a Yes/No, `'Bogus'` for an OSC line's `Mode`, `'abc'` for a `Port`, `'Output Broadcast'` for an Art-Net line in `Auto`. So a change is only known to have taken by reading it back. What is taken can read back differently (`5.1` as `5.001`, a name as `OSCData 2 'Test OSC'`).
- A Yes/No property is set as `'Yes'` or `'No'` and reads natively as a boolean; `Set(name, true)` is ignored as well.
- `Get(name, Enums.Roles.Display)` can answer nothing at all, not even nil (a `System`'s `DMXPriority`, an Art-Net line's `DestinationIP` in `Auto`): `tostring()` of that throws.
- A property that is another object (a remote's `Target`, an OSC line's `Page`) set as text is cleared: `Set('Target', 'Sequence 1')` leaves none. It has to be the object, `remote.Target = handle`, found from a command-line address with `ObjectList('Sequence 1')[1]` (an empty list for nothing there); `remote.Target = nil` clears it. Read natively it's the object.
- A layout is `DataPool().Layouts`' child, and its elements its children, numbered by place: delete one and those after it move down. `Layouts:Create(9001, 'Layout', undo)` adds one, and one Oops takes it away with its elements. (Once it answered nothing and made nothing, just after a script had crashed part way through adding one: not seen since.) `layout:Acquire('Element', undo)` adds an element, 1 by 1 at 0, 0 with no target.
- An element's `PosX`, `PosY` is its bottom left corner, and `y` goes up. Both are whole numbers, kept from -7000 to 7000 less its size, so how far it goes depends on its size and the other way about. `Get('PosX')` without the display role is unsigned: -21 is 65515.
- An element's `Object` is set as a handle (`element.Object = sequence`, or nil), which puts its `Action` back to the default. Its `Visibility...` properties take `Visible` and `Hidden`, not Yes and No, but most stay `Hidden` with no target.
- An element's `Appearance` can't be set from Lua, as a name or a handle: `Assign Appearance 7 At Layout 4.1` can, and `Set('Appearance', '<Default>')` gives back its target's, which reads `<Its name>`. A layout's `CanvasAppearance` does take a handle.
- What an element can't take isn't always ignored: a colour that isn't 8 hex digits turns white, and an `Action` that isn't one becomes `<Object: PoolDefault>`.
- 500 elements take 0.45 s to list, 0.37 s to add and 0.51 s to move (onPC 2.4.2.2 on an M1 Max).
- PSN's `Interface` is `0.0` until PSN is first used, then grandMA3 picks the one that fits `PreferredIP` (`3.1`, as Art-Net and sACN had). Set back to `0.0` it reads as that for the rest of the request, and is `3.1` again by the next. Seen on 2.2.1.1 to 2.5.1.1, after `tests/live.lua` added a PSN system.
- `SendOSC` only goes out on an OSC line with `SendCommand` on (`Send` alone isn't enough), and only with a type and value: `SendOSC 2 "/play"` answers `OK` and sends nothing, `SendOSC 2 "/play,i,1"` sends. While the station's MA-Net interface has no link (`PrimaryIP` is `No Cable`) it answers `Failed`, whatever OSC's own interface is, even to 127.0.0.1. Seen on 2.4.2.2.
- MA-Net's `Interface` reads as it was for a moment after it's set, and then as the new one. One with no link isn't taken, so once it has been changed away from that it can't be put back.
- `Acquire()` adds one to any list here, numbered after the last: an OSC line (`OSCData`, under `ShowData().OSCBase`), a remote (`DmxRemote`, `MIDIRemote`, `DCRemote` under `ShowData().Remotes.DmxRemotes` and the others), a PSN `System` (under `ShowData().PSNProtocol`), an Art-Net line (`Art-Net-Data`, under `Root().DeviceConfigurations.DMXProtocols.ArtNet`'s first child) and an sACN line (`sACNData`). `Delete(index)` on the list takes it away.
- Property names with dashes are read and set as listed: `Art-NetSub-Net`, `Art-NetAbsolute` (the absolute universe, worked out from net, sub-net and universe).
- The DMX protocols aren't show data: they're `Root().DeviceConfigurations.DMXProtocols` (`ArtNet`, `sACN`), each with its lines and its found nodes as its two children. Output stations are beside them, in `DeviceConfigurations.OutputStations`.
- Leaving a session (`LeaveSession`) turns the MA-Net socket's `EnableNetwork` off, and the Network menu's big button then reads Create. `JoinSession`, by name or number, with `/NoConfirm` or by `CmdIndirect`, answers `OK` and does nothing from a plugin. Setting `Session` and turning `EnableNetwork` on joins that session, or makes it.
- Saving to a new name (`SaveShow "name"`) answers `User Canceled Command` from a plugin, as it asks to confirm; with `/NoConfirm` it saves (0.7 s for a 180 MB show), and the new name becomes the show loaded. `SaveShow` alone saves it as it is.
- `LoadShow` of a changed show asks whether to save it first, on screen, even by `CmdIndirect`: `/NoConfirm` loads without saving, so save first. `NewShow "name" /NoConfirm` makes an empty one.
- `DeleteShow` answers `Illegal object` for a show file: the Backup menu deletes through its file grid. `os.remove` on the file works.
- `DirList(path, '*.show')` lists a folder: each entry's `name`, `size` (bytes) and `time`, in seconds on the console's own clock counted as if UTC (with grandMA3's time zone UTC+1 and the computer on GMT, a file saved at 16:02 reads 17:02). `GetPathOverrideFor(Enums.PathType.Showfiles, '')` is the internal drive's shows folder, as the Backup menu finds it; for another drive, its `Path` in place of `''`. `Backupfiles`, `DemoShowfiles` and `TemplateShowfiles` are its other folders.
- The Backup menu's settings are `ShowData().ShowSettings.GlobalSettings` (`AutosaveInterval`: `Off`, `5 Minutes`, `15 Minutes`, `30 Minutes`...) and its `ShowMetaData` (`Description`).

## Variables

- `GetVar` answers nothing at all, not even `nil`, for a variable that isn't set, so pass its answer on with care: `tonumber(GetVar(...) or '')`.

## Images

- An Image's `FileSize` is how to tell it loaded: empty or `0` means it didn't. Setting `FilePath` and `FileName` isn't relied on to load it: if it hasn't, the plugin falls back to `Import Image ... /File ... /Path ... /NoConfirm`.

## The network

- Chrome asks a page from elsewhere on the network (a Disguise Designer plugin, say) for `Access-Control-Allow-Private-Network: true` before it lets it reach the console.

## What it's running on

- `HostType()` is `onPC` on onPC and `HostOS()` `Windows`; `HostSubType()` is `Undefined` there (on a console it names the model). Seen on onPC 2.5.1.1.
- `GetPath(Enums.PathType.Library)` is `C:/ProgramData/MALightingTechnology/gma3_library` on onPC; a media item's `FilePath` is its folder (`.../gma3_library/media/images`), with `FileName` separate. Not all the `PathType` names exist: `Images`, `Shows`, `Plugins` and `Media` are nil.
- A console's SFTP (user and password `madata`) shows grandMA3's own folder, the one `gma3_library` is in, as `/`. onPC doesn't serve SFTP.
- The Command Line History and System Monitor draw nothing for characters their font hasn't got: a line of block characters (`█`, `▀`) prints as a blank line. `#` and `@` draw.
- The System Monitor can't be opened from Lua on 2.4.2.2: `Menu "WindowSystemMonitor"` fails, though it's in `Root().Menus`, and `ScreenOverlay:Append('WindowSystemMonitor')` answers nothing. A view with it in can be called, though: `Call View 17 /Screen "1"`.
- Views are `CurrentProfile().Views` (not in the data pool), and a view's children are its windows, each a `ViewWidget` named after its kind (`WindowSystemMonitor`), with `X`, `Y`, `W` and `H` in half squares: a pool filling 18 by 10 is 36 by 20. `Set('W', '22')` on one takes, and shows when the view's called. To borrow a screen: `Store View 9001 /Screen "1" /NoConfirm`, call the other, then call 9001 and delete it. `Call View` with an undo handle is one Oops, which puts back what was on the screen. A `/Screen` there isn't (`"9"`) is passed over: it answers `OK` and calls the view on the displays it was stored on, as with none. What's on each screen is `CurrentProfile().ScreenConfigurations`, a configuration's `ScreenContents`.
- Adding or renaming something makes grandMA3 write about 40 lines on its reference update to the System Monitor. `Undo.keep`'s command writes a `Not allowed` line there too, for each object changed; on 2.2 to 2.4 a cue's own address was a red `Illegal object` as well, so it isn't tried there.
- `Printf` and `ErrPrintf` (red) write to the command line history and the System Monitor; `Echo` and `ErrEcho` to the System Monitor alone.
- A mailbox script's `_ENV` isn't a plugin's: to change a global a plugin sees (to make it fail on purpose, say), set it on `_G`, and put it back.

## System Info

What the System Info window shows, read from Lua (onPC 2.5.1.1):
- `BuildDetails()` is a table: `BigVersion`, `CodeType`, `CompileDate` (`Oct  6 2026`, two spaces before a single-digit day), `CompileTime`, `GitHash`, `GitDate` (`2026-10-06 09:55:15 +0200`). `SerialNumber()`, `ReleaseType()` and `HostRevision()` (`Rev1`) are functions too.
- Parameters used is the LivePatch's `CountUIChannels` (with `CountFixtures`, `CountSubFixtures`); ShowData's `ParameterCount` is the Available figure (0 on onPC).
- Memory is `MemoryFootprint` and `MemoryLimit` in bytes, on ShowData and on its MediaPools.
- Drives are `Root().Temp.DriveCollect`'s children: `Name`, `DriveType` (`Internal`, `Removeable`, spelt so), and `FreeSpace`/`TotalSpace` rounded to GB; the methods `GetMBFreeSpace()` and `GetMBTotalSpace()` give MB. `SelectedDrive()` is the one selected.
- The network is `Root().MAnetSocket`: `HostName`, `Session`, `Status`, `PrimaryIP` (`No Cable` without one), `EnableSFTP` (Yes on onPC too), and `HostTypes`, one child per kind of station (`Console`, `onPC`, `PU`, `NetworkNode` and more) whose children are the stations in the session. System Info's bracketed counts (`0(8)`) aren't among them.

## GitHub Pages

- The docs' address has the repository's name in it, capitals and all: https://garethnunns.github.io/MAson/. Renaming the repository from `mason` broke the old one, as Pages doesn't redirect and is case-sensitive, though GitHub's own links do. 0.5.0 and before answer `GET /` with the old address.
