# Working on Huix

Huix is Hugo's experimental Guix channel. Read `README.md` and `TODO.md`
before making changes. Packages may be awaiting acceptance into Guix,
experiments, or non-free software; preserve that scope.

## Scope

- Work only inside this `huix/` repository. The sibling directories are
  separate Guix-related repositories and are outside the authorized scope.
  Do not inspect or modify them without an explicit request from the user.
- Preserve existing user changes and keep edits focused on the requested task.
- Do not change the user's Guix channels, profiles, or system configuration as
  part of maintaining this repository.

## Authorship, licensing, and provenance

- Before copying or adapting a package definition, patch, build phase, or
  other material, identify its source, authorship, and license. This applies
  to work from upstream Guix and other channels as well as other projects.
- Preserve applicable copyright notices, author credits, license notices,
  and required attribution. Reformatting, renaming, or adapting code does
  not remove these obligations. Do not claim authorship of borrowed work.
- Record provenance alongside adapted material: the source repository URL,
  file path, and commit or revision, with a brief explanation of the local
  changes. Keep required notices in the files or accompanying license files;
  a commit message alone is not a substitute.
- Distinguish the license of the package definition from the license of the
  packaged software. A package's `(license ...)` field describes the software
  and does not license this channel's Scheme code.
- Check that the source license permits the intended reuse and that its
  conditions are satisfied. If authorship or permission cannot be established,
  leave that material out and explain the unresolved issue to the user.
- Huix's original code and documentation are licensed under GPLv3 or later
  (`GPL-3.0-or-later`); see `COPYING` and the notice in `README.md`. Preserve
  applicable licenses and notices for third-party material. Do not add guessed
  copyright holders or replace existing attribution.

## Package maintenance

- Place package modules under `huix/packages/` with matching module names,
  following the existing Scheme style and Guix packaging conventions.
- Give each temporary package its own module named for that package; keep
  closely related variants together. Record the upstream issue or pull
  request and the condition for removing the module when the fix is available.
- Check for an existing upstream package before introducing a new definition.
  Prefer reusing an exported package through inheritance when appropriate;
  document the reason for local differences and attribute any adapted code.
- Verify versions, source URLs, source hashes, dependencies, and software
  licenses against authoritative sources. Never invent hashes or validation
  results. Avoid unrelated updates.
- Keep builds reproducible: declare inputs explicitly and use verified sources
  instead of downloading dependencies during build phases.

## Validation and handoff

- Run checks from this repository's root with its modules on the load path.
  For a changed package, use `guix lint -L . <package>` and, when feasible,
  `guix build -L . <package>`. Replace `<package>` with the actual name.
- Use relevant targeted checks for other changes; documentation-only edits
  do not need package builds.
- Review the final diff for unintended changes, missing attribution, and
  licensing issues. Report what changed, which checks ran, and any checks
  that could not be completed, including the reason.
