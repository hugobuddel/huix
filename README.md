# Hugo's Guix Channel

This channel contains experimental packages.
Do not rely on this channel; it can change at any moment.

The packages here are either:

- Submitted to Guix proper but not yet merged/accepted.
- Experiments that might at some point end up in Guix.
- Non-free software that will not be in Guix.

Some package definitions might be maintained by agents, so please be aware of that in case that is important to you.

## Temporary packages

Each temporary package and its related variants live in a separate module so
they can be removed together when the upstream fix becomes available.

- [Icedove 153.9.0](huix/packages/icedove.scm): Ada Stevenson's update from
  [Guix PR #13096](https://codeberg.org/guix/guix/pulls/13096), commit
  `4ca759d2d727c8bb518b5fc2bd9eea8bd62ead71` in
  `gnu/packages/gnuzilla.scm`. The module preserves the Guix notices and credits
  Ada's update. It exports `icedove`, `icedove-minimal`, and `icedove-l10n`, and
  requires Guix's matching IceCat `153.9.0-gnu1` source. Remove it once the Guix
  revision used with Huix includes that PR or an equivalent fix for the
  mismatched Icedove sources.
- [Prism Launcher](huix/packages/prismlauncher.scm): Hugo Buddelmeijer's SDL3
  workaround for Minecraft 26.3 mouse capture, from
  [commit 40635b3](https://gitlab.com/hugobuddel/guix-games/-/commit/40635b358e4707e7554b2edefffa0c892baa3857)
  on `fix-mouse-in-minecraft-26.3`, tracked by
  [games issue #83](https://gitlab.com/guix-gaming-channels/games/-/issues/83).
  It inherits the games channel's package and adds the SDL3 preload while
  preserving the source, licenses, and other build phases. Remove the module
  when the games channel used with Huix includes an equivalent fix.

To select Huix's packages explicitly when another channel also provides them,
run from this repository's root:

```sh
guix build -L . -e '(@ (huix packages icedove) icedove)'
guix build -L . -e '(@ (huix packages prismlauncher) prismlauncher)'
```

## VVVVVV

[vvvvvv.scm](huix/packages/vvvvvv.scm) provides two packages:

- `vvvvvv` builds the SDL3 version of VVVVVV from upstream master, without
  fetching submodules. A source snippet removes `third_party`
  entirely, and an accompanying patch replaces its private libraries with
  independent package inputs.
  The patch's original VVVVVV license is retained alongside it. The game
  uses the temporary Huix FAudio 26.12 package, updated for SDL3 while the
  Guix update is pending. The recipe copies FAudio's matching `stb_vorbis.h`
  from the pinned FAudio source input into the game source tree for compilation.
- `vvvvvv-data` downloads the unmodified `data.zip` from the official Make
  and Play site. The game depends on it and finds it automatically. Upstream
  does not version the archive, so this package uses version `0` and pins its
  contents by SHA256.

The compiled game and asset package outputs disable substitutes. The asset
download also disables substitutes and is forced to run locally. The game
source uses ordinary `git-fetch`. The source and assets have separate nonfree
terms: see the
[source license](https://github.com/TerryCavanagh/VVVVVV/blob/master/LICENSE.md)
and [asset download page](https://thelettervsixtim.es/makeandplay/). These
settings do not grant redistribution rights; keep the game and assets for
personal use unless you have the required permission. The installed game
identifies itself as an unofficial Huix build and retains upstream credits,
license notices, language files, and fonts.

Upstream provides no install rules. Huix installs the executable in its
post-install phase, alongside the data symlink, fonts, language files, and
credits. Shared libraries carry notices in their own packages.
The upstream FAudio source retains the notices for its stb_vorbis implementation.

SDL3, PhysicsFS, TinyXML2, `lodepng/c`, and `physfs-sdl3` come from Guix.
FAudio 26.12 is temporarily packaged in Huix from the update proposed in
[Guix pull request 13355](https://codeberg.org/guix/guix/pulls/13355). Huix
also defines two other free software dependencies:

| Component | Package | Definition |
| --- | --- | --- |
| PNG codec with a C ABI | `lodepng/c` | Guix `(gnu packages image)` |
| Bidirectional text | `sheenbidi` 2.9.0 | [sheenbidi.scm](huix/packages/sheenbidi.scm) |
| C hash map | `c-hashmap` at `dedf70e` | [c-hashmap.scm](huix/packages/c-hashmap.scm) |
| SDL3 PhysicsFS integration | Guix `physfs-sdl3` | Guix `(gnu packages game-development)` |
| SDL3 XAudio implementation | `faudio` 26.12 | [faudio.scm](huix/packages/faudio.scm), pending Guix PR 13355 |

The Huix recipes fetch their sources from the original upstream projects,
record the pinned commit and checksum provenance, and preserve the original
licenses. The C-HashMap snapshot keeps the API used by VVVVVV. These free
dependencies remain substitutable; the game and data do not.

```sh
guix build -L . vvvvvv vvvvvv-data
guix shell -L . -e '(@ (huix packages vvvvvv) vvvvvv)' -- vvvvvv
```

The asset checksum agrees between MacPorts and FreeBSD; their reference URLs
are recorded in the module. It was independently recomputed against the cached
archive on 2026-12-14. The game and new dependencies use `git-fetch`.
VVVVVV master resolves to
`2a4e1c1b15576adf9c1e2944393a7842baba7be7`, with checkout hash
`13m29vn6p056hkbw625yc89wwaf40fp8ppn5x66jvkjblm6fqv01`. VVVVVV takes
`stb_vorbis.h` from the exact FAudio source revision used by Huix FAudio, without
adding the internal header to FAudio's installed interface. C-HashMap and
SheenBidi use clean, nonrecursive checkout hashes recorded in their package
files.

The game has now built and passed RUNPATH validation with its declared SDL3
dependencies. C-HashMap and SheenBidi also passed local recipe checks. A full
graphical gameplay check remains to be done.

## Channel dependencies

`.guix-channel` declares the upstream `guix-gaming-games` channel as a
dependency, using its published introduction for signature verification.
Guix resolves its `nonguix` and `guix-past` dependencies transitively.
`nonguix` is also declared directly because VVVVVV uses its nonfree license
descriptors and download method. Guix itself already provides the base
Icedove definitions used by this channel.

The commands above use the channels in your current Guix. A local `-L .`
does not fetch dependencies; they must already be available. When Huix is
used as a channel, Guix resolves its declared dependencies during `guix pull`.
If the Prism Launcher override is removed and no other module uses the games
channel, remove its dependency from `.guix-channel` as well.

## Editing in Emacs

`.dir-locals.el` provides Guix's Scheme indentation rules, including package
definitions and build phases. Accept the directory-local settings when Emacs
prompts. For an already open Scheme buffer, run `M-x normal-mode` to load them,
then use `C-x h` followed by `M-x indent-region` to indent the whole buffer.

## License

Huix's original code and documentation are free software: you can redistribute
them and/or modify them under the terms of the GNU General Public License as
published by the Free Software Foundation, either version 3 of the License, or
(at your option) any later version (`GPL-3.0-or-later`).

Huix is distributed in the hope that it will be useful, but WITHOUT ANY
WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
A PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with
Huix; see [COPYING](COPYING). If not, see <https://www.gnu.org/licenses/>.

Third-party material retains its applicable copyright and license notices.
The software packaged by this channel is licensed separately, as indicated
by each package definition's `license` field.
