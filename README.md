# MacXTCore

## License and attribution

**MacXT is based on Previous NeXT Emulator.** This package is part of the
MacXT project and is distributed under **GPL-2.0-or-later**; see [LICENSE](LICENSE).
Previous is by Andreas Grabher, Simon Schubiger, Gilles Fétis and its contributors.
See [Previous](https://previous.nextcommunity.net/) and its
[source](https://sourceforge.net/projects/previous/).

The separate M68K package retains its existing MIT license and is not relicensed.
Existing third-party copyright and license notices remain applicable.
No NeXT ROM or operating-system license is granted by this project.

The app-facing Swift package used by MacXT: the emulation worker, session setup,
window and input handling, windowless runner, networking adapters, and disk tools.
The emulated machine is supplied by MacXTMachine.

## Repository and access

This repository is public. No private-repository credentials are required to
resolve MacXTCore or its dependencies.

Extracted from MacXT commit `d258b040c240dd8a0ecf9d75b84e1788cea31724`, directory
`Packages/MacXTCore`. Source and existing tests were copied unchanged. The package
manifest replaces the two local processor paths with pinned GitHub revisions.
The original extraction retained the then-current MacXT license. The project
is now GPL-2.0-or-later; extraction does not establish independent or clean-room origin.

## Build and test

Requires macOS 14 or later and Swift tools version 6.0 or later.

```sh
swift build -c release
swift test -c release
```

All direct dependencies use pinned remote revisions, including M68K and i860Xp.
The package exports the `MacXTCore` library. MacXT supplies its executable entry
point and the broader integration tests; those remain in the MacXT repository.

## Comparison

`Documentation/COMPARISON.md` records the expanded source review against Previous
SVN revision 1897 and MacXT_pre2, including limitations and unresolved findings.
This is a behavioral comparison, not certification of compatibility or provenance.

For the original application specification and integration tests, see MacXT's
`Documentation/CLEANROOM_SPEC.md` and `Tests/MacXTTests` at the extraction commit.

