# Notes for AI coding tools

- `hosts/<host>/configuration.nix` holds system settings, `hosts/<host>/home.nix` holds apps and the desktop. Prefer changing those over changing modules.
- All own options start with `doom.` (system) or `doom.home.` (user). `docs/options.md` lists them. Rebuild that file with `nix build .#options && cat result > docs/options.md`.
- Every `.nix` file in `modules/` and in `home/{applications,environment,services,desktop}/` is imported automatically and must be a module. Nix files that are not modules belong in `configs/` or `packages/`.
- A new file is invisible to Nix until `git add`.
- Every feature has an `enable` option that is off by default.
- Never commit passwords, keys or tokens. Use sops (`docs/secrets.md`).
- Format with `nix fmt .` and check with `nix flake check` before committing.
