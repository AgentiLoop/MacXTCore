# MacXTCore comparison and private extraction

## Scope, references, and method

All 24 Swift production files in `Sources/MacXTCore` were inspected in three
read-only review groups. This expands the earlier pause/reset/pacing review; it is
not an exhaustive comparison of every function in either reference, a runtime
compatibility certification, or a clean-room/provenance determination.

- Core source: extracted unchanged from MacXT `d258b040c240dd8a0ecf9d75b84e1788cea31724`.
- Previous: actual `svn export -r 1897` of `trunk/src@1897`, not a URL query parameter.
  Export held locally at `/tmp/macxt-core-extraction/previous-r1897-src`.
- Preferred behavioral reference: MacXT_pre2 `c31a12b85dff24fa62e060590020d7450330c795`.
- Existing behavior is preserved during extraction. No production corrections are
  included in this comparison-only task. Findings below are follow-up work, not fixes.
- Source inspection is distinguished from reproduction. Unit-test passes do not
  establish guest boot success or exercise all AppKit, networking, audio, or disk paths.

Paths below: `C/` means this repository's `Sources/MacXTCore/`; `P/` means the
Previous export; `R/` means the pre2 repository. `MacXT/` means the parent app at
the extraction commit. Line references describe those snapshots.

## Coverage matrix

| Core file | Compared behavior and reference evidence | Assessment |
| --- | --- | --- |
| `Emulator.swift` | Condition wait, request consumption, 1 ms slices, 0.25 ms network slices (`C/Emulator.swift:69–87,187–279`); Previous pause/polling (`P/main.c:109–162,213–249`); pre2 16 ms slices and 1.6 ms network exchange (`R/Sources/MacXT2/EmulationSession.swift:51–53,202–211`). | Intentional scheduling architecture. Reset dispatch reviewed, not all device effects. |
| `GuestPace.swift` | Free/exact/disk scheduling and capped debt (`C/GuestPace.swift:35–38,61–104`); Previous sleeps for guest lead (`P/timing.c:110–121`); pre2 adaptive instruction timing and deadline reset (`R/Sources/MacXT2/ProcessorPace.swift:49–57`, `EmulationSession.swift:245–250`). | Policies differ. Real guest-clock drift not measured. |
| `EmulatorSession.swift` | Start/stop, media, NVRAM, network (`C/EmulatorSession.swift:681–709,751–831,921–1006`); pre2 synchronous stop (`R/Sources/MacXT2/EmulationSession.swift:76–83`), duplicate media checks (`R/Sources/MacXT2/main.swift:112–124`); Previous quit join (`P/main.c:361–367`), media warnings (`P/gui-sdl/dlgSCSI.c:206–210`). | Several follow-up findings below. |
| `MachineSetup.swift` | Four boards, CPU selections, saved machines (`C/MachineSetup.swift:15–139,182`); pre2 model/memory/SCSI settings (`R/Sources/MacXT2/SettingsWindow.swift:6–22,102–117`); Previous broader machine configuration (`P/change.c:47–230`). | Scope differs; malformed saved-entry handling deserves a test. |
| `SwitchingOff.swift` | Power-key errands and 120 s wait (`C/SwitchingOff.swift:55–100`); pre2 quit stops directly (`R/Sources/MacXT2/main.swift:265–267,326`); Previous quit confirmation (`P/main.c:189–207`). | Core-specific policy, not direct equivalence. |
| `SessionDiskActions.swift` | Image creation and insertion (`C/SessionDiskActions.swift:59–163`); pre2 optical sizing (`R/Sources/NeXTHardware/Devices/OpticalDiskImage.swift:18–33`); Previous floppy sizes (`P/floppy.c:1132–1145`). | Different supported formats/sizes; attached-output safety needs testing. |
| `SessionDisplayWatch.swift` | Hidden versus frozen display checks (`C/SessionDisplayWatch.swift:67–102`). | No equivalent found in reference files inspected; Core diagnostics. |
| `DisplayWatchdog.swift` | Bounded sampling and heartbeat (`C/DisplayWatchdog.swift:19–135`); Previous speed/status reporting (`P/main.c:66–93`). | No equivalent hang sampler found; dependency logic and actual sampling not revalidated. |
| `MetalDisplay.swift` | CPU pixel formats (`C/MetalDisplay.swift:96–100`, `P/gui-sdl/sdlscreen.c:69–128`, `R/Sources/NeXTHardware/DisplayFrame.swift:84–129`); capture policy (`C/MetalDisplay.swift:280–284,319–331,555–582`, `P/gui-sdl/sdlevent.c:333–346`, `R/Sources/MacXT2/DisplayView.swift:59–64,80–113`). | Pixel-layout agreement by inspection; capture, blanking, and special-key policies differ. |
| `NeXTScroller.swift` | Picture-based control detection (`C/NeXTScroller.swift:18–30,71–88,109–154`); references use arrow keys (`P/gui-sdl/sdlkeymap.c:543–564`, `R/Sources/MacXT2/DisplayView.swift:122–127`). | Core extension tied to specific control artwork. |
| `ScrollHand.swift` | Knob dragging/arrow clicking (`C/ScrollHand.swift:52–87`); same arrow-key reference paths as above. | Core extension; no equivalent picture-driven scroll implementation found. |
| `PictureWatch.swift` | Finished/overdue drawing and write-count tracking (`C/PictureWatch.swift:9–94`); Previous timer repaint (`P/video.c:69–86`, `P/gui-sdl/sdlscreen.c:283–293`); pre2 memory comparison (`R/Sources/NeXTHardware/DisplayFrame.swift:38–51`). | Intentional publication policy; palette-only redraw remains a dependency concern. |
| `SoundRecording.swift` | Buffered WAV recording (`C/SoundRecording.swift:9–32`); Previous streamed AIFF (`P/grab.c:659–731,786–802`); pre2 buffered WAV (`R/Sources/MacXT2Headless/main.swift:413–424,702–705`). | Different storage policy; late errors/large recordings need tests. |
| `MacXTApp.swift` | Mode dispatch and ROM probe (`C/MacXTApp.swift:47–198`); pre2 AppKit menus (`R/Sources/MacXT2/main.swift:424–487`); Previous argv entry (`P/main.c:485–516`). | Probe has no exact counterpart; CPU option inconsistency below. |
| `Windowless.swift` | Arguments, scripts, execution, output (`C/Windowless.swift:67–437`); pre2 headless runner (`R/Sources/MacXT2Headless/main.swift:67–375,567–655`); Previous screenshots (`P/grab.c:376–434,589–603`). | No equivalent Previous headless runner found; parser/output findings below. |
| `WindowlessDiagnostics.swift` | Stop/log options, access failures, bounded history (`C/WindowlessDiagnostics.swift:33–117`); pre2 headless diagnostics (`R/Sources/MacXT2Headless/main.swift:536–559,656–682`). | Different report size and option coverage; Previous debuggers not audited. |
| `DiskFirstAid.swift` | Label offsets, partition start, UFS superblock (`C/DiskFirstAid.swift:38–64`); Previous packed label/reader (`P/ditool/im.h:35–99`, `part.c:48,65–67`, `ufs.c:23–25`); pre2 reader (`R/Tools/next_disk_reader.py:20–22,60–64`). | Partial reader counterparts, but no repair workflow found. Checksum finding below. |
| `SSDConverter.swift` | Readable source, clone/copy, guest-kernel replacement (`C/SSDConverter.swift:13–81`); references only read/extract files (`P/ditool/ufs.c:147–202`, `R/Tools/next_disk_reader.py:154–169`). | No conversion counterpart found; copied-file permissions need reproduction. |
| `SystemInfo.swift` | Guest-facing report (`C/SystemInfo.swift:17–45`); Previous settings overview and speed text (`P/gui-sdl/dlgSystem.c:94–167`, `P/main.c:84–93`). | Partial host-side counterpart, no equivalent guest report found. Several model/timing strings are fixed text. |
| `LANBridgeIntegration.swift` | Adapter conformance (`C/LANBridgeIntegration.swift:5`); Previous pcap hookup (`P/ethernet.c:781–786`, `P/enet_pcap.c:94–102,146–177`). | Mechanism differs; no pre2 BPF/pcap counterpart found. Backend not exhaustively audited. |
| `N11ClockIntegration.swift` | XP model/trace setup (`C/N11ClockIntegration.swift:7–10`); Previous XR identification and 33 MHz (`P/dimension/i860dec.cpp:3997–4000`, `i860.cpp:48–49`); pre2 XP/reset/default clock (`R/Sources/NeXTHardware/Devices/NeXTdimensionBoard.swift:24–25,310–335`). | Intentional model/clock difference, not a hardware-accuracy claim. |
| `PlusNetworkIntegration.swift` | Printing/clipboard service adapters (`C/PlusNetworkIntegration.swift:11–25`); Previous physical printer (`P/printer.c:37–66`); pre2 printer and rsh clipboard (`R/Sources/NeXTHardware/NeXTMotherboard+Printer.swift:31–40`, `R/Sources/NeXTNetwork/ClipboardServer.swift:131,215–230`). | Different transports; no equivalent browser/System Info conformances found. |
| `SharedFolderIntegration.swift` | Result translation, UDP NFS v2 and mount v1 (`C/SharedFolderIntegration.swift:14–28`); Previous RPC registrations (`P/slirp/rpc/rpc.c:49–51,344–348`); pre2 FileServer (`R/Sources/NeXTNetwork/FileServer.swift:22–25,116–129`). | Programs/versions agree; mount ports, errors, retries differ. No NFS-over-TCP adapter here. |
| `UserNetworkAttachment.swift` | Adapter conformance (`C/UserNetworkAttachment.swift:5`); Previous slirp hookup (`P/ethernet.c:790–794`, `P/enet_slirp.c:132–152`); pre2 frame exchange (`R/Sources/NeXTNetwork/VirtualNetwork.swift:114–130`, `R/Sources/MacXT2/EmulationSession.swift:256–260`). | No defect identified in this adapter; underlying TCP/UDP implementation not audited. |

## Findings requiring follow-up — not fixed here

### Clear source-level inconsistencies

1. **Windowless output errors do not change the exit status.** PNG, NVRAM, and
   recording failures are printed, but the previous ending is returned
   (`C/Windowless.swift:47–50,321,363–376,408–437`). pre2 exits nonzero for output
   failures (`R/Sources/MacXT2Headless/main.swift:400–423`). Reproduce a late-write
   failure, then test each output kind before changing the error contract.
2. **ROM probe accepts 68060 but constructs/reports 68040.** CPU validation accepts
   both models, while the probe hard-codes 68040 (`C/MacXTApp.swift:39–42,122,130,169–172`).
   Test subprocess output and selected model for both supported CPU arguments.
3. **Some CLI errors are silently ignored.** Lookup-based parsing does not reject
   unknown flags (`C/Windowless.swift:68–78`); missing `--screen`, `--startup`,
   `--boot-command`, or `--efficiency` values take default paths (`:112–124,201,241`).
   A trailing `--probe-rom` falls through to the GUI (`C/MacXTApp.swift:184–197`).
   pre2 headless rejects unknown options (`R/Sources/MacXT2Headless/main.swift:371–373`).
4. **Forwarded-port error state can survive a later non-private-network start.**
   `portProblem` is cleared when building a private network, but checked after every
   successful start (`C/EmulatorSession.swift:831,921`). Test failed forwarding,
   disable networking, restart, and assert no stale notice.
5. **Disk-label checksum folding can discard an end-around carry.** The single
   fold/mask at `C/DiskFirstAid.swift:41–44` maps a total of `0x1ffff` to zero rather
   than one. Previous describes the label checksum as ones' complement
   (`P/ditool/im.h:98`), but its reader and pre2's reader do not validate it
   (`P/ditool/im.c:21–23,47`, `R/Tools/next_disk_reader.py:60–62`). Existing MacXT
   fixtures repeat the same fold (`MacXT/Tests/MacXTTests/DiskFirstAidTests.swift:23–24`,
   `SSDConverterTests.swift:24–25`). Add an independently computed valid carry-edge
   fixture; this task did not reproduce rejection of a complete affected image.

### Source-traced risks needing reproduction or a product decision

- **Start/restart versus media release:** Start requests asynchronous switch-off,
  then first aid takes an exclusive disk lock (`C/EmulatorSession.swift:751,763–770,939`,
  `C/Emulator.swift:167,212`, `C/DiskFirstAid.swift:80–82`). pre2 waits for its worker
  (`R/Sources/MacXT2/EmulationSession.swift:76–83`). A one-shot restart with a disk,
  sound, and SSD needs a deterministic test; the baseline lock-test failure below
  does not exercise this session path and therefore does not prove this race.
- **Halted guest cannot eject CD/optical media:** host changes are permitted only
  for the special power-down failure (`C/EmulatorSession.swift:685–694`). pre2
  returns to settings after halt (`R/Sources/MacXT2/main.swift:155–159`); Previous
  permits warned ejection (`P/gui-sdl/dlgSCSI.c:206–210`). Test non-power-down halt.
- **Blank image overwrite:** creation writes/truncates before insertion checks
  (`C/SessionDiskActions.swift:136–162`). pre2 checks an attached optical target
  (`R/Sources/MacXT2/main.swift:301–304`). Verify save-panel behavior and reject
  attached destinations before writing if a reproducer confirms the risk.
- **Read-only sources:** first aid opens for updating before checking cleanliness
  (`C/DiskFirstAid.swift:73,83`). SSD conversion checks readability then clones/copies
  before later writes (`C/SSDConverter.swift:24,53,72,81`). Reproduce mode-0444 source
  handling as an ordinary user; no complete conversion was run during this review.
- **Drag re-entry:** `mouseEntered` resets pointer position without the held-button
  guard used elsewhere (`C/MetalDisplay.swift:419,435–445,529–538,589–591`). Runtime
  AppKit event order is unverified; test re-entry with a held button before changing it.
- **Saved setups/reset errands:** whole-array decode can discard all entries on one
  failure (`C/MachineSetup.swift:135–139,182`); Reset does not clear a queued shutdown
  errand (`C/EmulatorSession.swift:989–992`, `C/SwitchingOff.swift:55,87–99`). Establish
  intended behavior and test it; neither was reproduced.
- **Recording limits:** buffering grows with duration and the WAV size conversion
  uses UInt32 (`C/SoundRecording.swift:9,20,32`). Long recordings need a size-limit test.

## Intentional differences and deferred compatibility work

Core keeps releases across pause rather than using Previous's GUI-key reset.
Pre2's synchronous stop is relevant to media ownership, but its scheduling policy
is not a drop-in replacement for Core's pacing (`C/Emulator.swift:69–87`,
`P/main.c:155`, `R/Sources/MacXT2/EmulationSession.swift:76–83`).

Caps Lock maps to Shift in Core and Previous, but is ignored by pre2
(`C/MetalDisplay.swift:180`, `P/gui-sdl/sdlkeymap.c:517–519`,
`R/Sources/MacXT2/MacKeyMap.swift:30–39`). Pre2 adds four volume/brightness keys,
with a different layout from Previous (`C/MetalDisplay.swift:146–158`,
`R/Sources/MacXT2/MacKeyMap.swift:25–26`, `P/gui-sdl/sdlkeymap.c:262–271`).
These require a product decision, not cosmetic matching.

Core and Previous display raw NeXTdimension pixels while pre2 applies its palette
(`C/MetalDisplay.swift:103–106`, `P/gui-sdl/sdlscreen.c:133–151`,
`R/Sources/NeXTHardware/DisplayFrame.swift:139–152`). Core also does not consult the
CPU-board blanking state in that display path (`C/MetalDisplay.swift:96–100`;
compare `P/video.c:53–63`). These cross-package effects remain follow-up work;
this extraction does not modify the machine or display dependencies.

## Validation and limitations

- Pre-extraction MacXT: 500 tests, 10 issues. Nine are KMS/turbo expectations;
  one is `firstAidAndWritableMediaExcludeOneAnother` reporting a disk-in-use error.
  Log: `/tmp/macxt-core-extraction/root-baseline.log`.
- Extracted Core with remote pins: all 16 tests passed; Release build passed.
  Log: `/tmp/macxt-core-extraction/standalone-initial.log`.
- Production source and existing tests are unchanged by extraction. Dependency
  paths, packaging documentation, and repository ownership are the changes.
- Not exercised: guest boots, real disks, audio content/pause, bridge privileges,
  GUI dialogs/event ordering, real display sleep, long recordings, actual hangs,
  full dependency protocol semantics, and Previous's debuggers/front ends.
- A no-counterpart result means none was located in the inspected files/searches,
  not proof that neither reference contains such a feature anywhere.
