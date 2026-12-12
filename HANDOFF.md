# Dependency refresh checkpoint

The goal is to refresh dependencies in [qarnet/nix-nrf-dev](https://github.com/qarnet/nix-nrf-dev), review CI and open PRs, and clean up merged branches. Resume only after the maintenance pause ends.

## Checkpoint on 2026-12-12

Branch `chore/dependency-refresh` starts at `origin/main` commit `94f7371646f56d5fb46bf32406cdef817f52b85b` (v0.2.0). The checkpoint covers 38 dependency-related files and this handoff. The local edits to `.envrc` and `AGENTS.md` predate this work and remain outside the checkpoint.

The initial GitHub review found green main CI and no open PRs or issues. Branch `origin/feat/pb-034-optional-ncs-documentation` has one unique commit, `4a289f3`. Leave it for human review. No merged branches needed deletion.

## Decisions

- Refreshed Nix inputs, OpenOCD, GitHub Actions and sdk-manager 1.17.0 for both Linux architectures. Updated the repository presets, tests and docs to NCS v3.4.3. West retains v3.4.1 and its package alias. Both versions use Zephyr SDK 1.0.1. The project release version stays unchanged.
- Nordic lists West 1.4.0 in the tools YAML and pins 1.5.0 in the Python requirements. The v3.4.3 metadata matched Nordic's x86_64 bundle ID `197d1ad490`. No toolchain bundle was installed.
- Pinned Backlog.md 1.53.0 after 1.57.4 failed the lifecycle test. [Version 1.54 removed task complete](https://github.com/MrLesk/Backlog.md/releases/tag/v1.54.0). No backlog records changed.
- Worked around [Nixpkgs issue 580434](https://github.com/NixOS/nixpkgs/issues/580434) for SEGGER downloads with curl 8.23. The fetch keeps the upstream URL, license form and hash.

## Verification and remaining work

Shared CI passed evaluation on both Linux architectures, formatting, all 12 hooks and release consistency. The initializer and release suites passed 16 and 22 tests respectively. All seven named x86_64 package outputs built. Both Linux sdk-manager archive hashes matched Nordic's indexes. The x86_64 live index lookup, clean environment check and generated west and nrfutil shells passed.

All 36 x86_64 checks passed with `nix flake check -L`. Nix now advertises `kvm` and `nixos-test`. The udev VM result was cached. Its build log confirms that the guest booted systemd 262.2 and completed all eight subtests, including device permissions for synthetic CMSIS-DAP hardware, the nonmatching control and rule activation.

## Resume

After the maintenance pause, inspect the branch and use these commands to repeat the checks on an x86_64 Linux builder with KVM.

```bash
git status --short --branch
git diff --stat origin/main...HEAD
git diff --check origin/main...HEAD
direnv exec "$PWD" nix config show system-features
direnv exec "$PWD" nix config show builders
direnv exec "$PWD" nix build -L --no-link .#checks.x86_64-linux.udev-vm
direnv exec "$PWD" nix flake check -L
direnv exec "$PWD" python3 -B scripts/ci.py shared
direnv exec "$PWD" python3 -B scripts/ci.py packages
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for all pre-commit checks. Native ARM64, forced-TCG on the Pi, firmware builds and hardware qualification remain outstanding. Bootstrap and hardware access need explicit approval. Leave merges to a human.
