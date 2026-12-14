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

To select Huix's Icedove explicitly when Guix also provides the package, run
from this repository's root:

```sh
guix build -L . -e '(@ (huix packages icedove) icedove)'
```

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
