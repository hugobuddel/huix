The famous TODO that will be updated for a while and then go stale.

- Add authentication. See Section 6.5 [Channel Authentication], page 76, and
  Section 6.10 [Specifying Channel Authorizations], page 79, for info on how
  to do it.
- Self-host on vps?
- Test graphical gameplay for the SDL3 VVVVVV build.

Temporary packages to retire:

- Remove `huix/packages/faudio.scm` when Guix pull request
  https://codeberg.org/guix/guix/pulls/13355 (or an equivalent FAudio 26.12
  SDL3 update) is merged and the Guix revision used with Huix includes it.
- Remove `huix/packages/icedove.scm` when the Guix revision used with Huix
  includes https://codeberg.org/guix/guix/pulls/13096 or an equivalent fix.
- Remove `huix/packages/prismlauncher.scm` when the games channel used with
  Huix includes the Minecraft 26.3 mouse-capture fix tracked at
  https://gitlab.com/guix-gaming-channels/games/-/issues/83. Also remove the
  games dependency from `.guix-channel` if no other module needs it.

Packages to add:

- Hermes.
