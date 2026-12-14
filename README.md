# vlc-jumpskip-qt

VLC 3.0 Qt integration for [vlc-jumpskip](https://github.com/Noreat/vlc-jumpskip):
colored intro/recap/outro segments directly on VLC's own seek bar, plus
right-click skip, "reload segments" and an optional automatic skip mode.

VLC's extension API cannot paint on the timeline, so this project is a small
patch for the VLC source tree. It reads the segments from the existing
`jumpskipctl show --json` command, which means cache format, title resolution
and provider access stay in one place.

## What the patch adds

- **Colored seek bar**: a slim bar inside the groove with one color per segment
  kind (intro = amber, recap = blue, outro = red, preview = green,
  post-credits = violet).
- **Seek bar context menu**:
  - "Aktuelles Segment überspringen"
  - "Automatisch überspringen" (toggle, off by default)
  - "Segmente neu laden"
- **Per-input loading**: when the input changes, `jumpskipctl show --json <uri>`
  runs asynchronously; the interface never blocks. The binary is taken from
  `$JUMPSKIPCTL` or from `PATH`.

Files touched:

| File | Change |
|---|---|
| `modules/gui/qt/util/jumpskip.{hpp,cpp}` | new: async loader, JSON parsing |
| `modules/gui/qt/util/input_slider.{hpp,cpp}` | overlay painting, context menu, auto-skip |
| `modules/gui/qt/Makefile.am` | build the new files and their moc output |

## Requirements

- VLC 3.0.x sources (patch is generated against `3.0.20`)
- Qt 5 development packages
- `jumpskipctl` installed and able to resolve the media
  (see [vlc-jumpskip](https://github.com/Noreat/vlc-jumpskip))

## Apply and build VLC

```sh
git clone --branch 3.0.20 --depth 1 https://github.com/videolan/vlc.git
cd vlc
/path/to/vlc-jumpskip-qt/scripts/apply.sh .
./bootstrap
./configure --enable-qt          # add your usual options
make -j"$(nproc)"
```

`scripts/apply.sh` runs `git apply --check` first, so a patch that does not
match the checked out VLC version fails before touching files.

Run the patched VLC:

```sh
./vlc --no-plugins-cache
```

## Using it

1. Cache the media once: `jumpskipctl fetch "/path/to/episode.mkv"` (or use
   "Alle Intros laden" from the VLC extension).
2. Play the file. The seek bar shows the colored segments.
3. Right-click the seek bar for skip, auto-skip and reload.

Segments are loaded per input, so an empty bar usually means "not cached yet";
use "Segmente neu laden" after fetching.

## Tests / CI

`scripts/check.sh` clones VLC 3.0.20 into a temporary directory and verifies
that the patch applies. The GitHub workflow additionally compiles
`jumpskip.cpp` and its moc output against Qt 5, which catches API and moc
errors without a full VLC build.

A full VLC build is not performed in this repository: it needs the complete
VLC dependency set and takes a long time. If you build it, please report the
VLC/Qt versions in an issue.

## Limitations

- Requires rebuilding VLC; it is not a plugin you can drop into an installed
  player.
- The seek bar overlay follows the groove of the current style; unusual custom
  styles may need a different rectangle.
- Auto-skip only reacts to position updates and skips once per segment.
- Segment data still comes from `jumpskipctl`, so resolution needs network
  access on first use unless the cache is already populated.

## License

GPL-2.0-or-later, matching VLC. The new files carry the same license header.

## Related

- [vlc-jumpskip](https://github.com/Noreat/vlc-jumpskip) — cache, CLI,
  daemon, providers and the VLC Lua extension.
