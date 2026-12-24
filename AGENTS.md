# Repository work

Read [CONTRIBUTING.md](CONTRIBUTING.md) for checks and
[architecture](docs/development/architecture.md) for source ownership.

Before backlog work, read the [product contract](docs/product/README.md).
Use the private OpenProject project `nix-nrf-dev` for IDs and status. Establish
readiness before implementation. Done requires acceptance evidence, passing
gates, a Final Summary and closure in OpenProject. Only humans decide to drop items.
Commits and PRs are separate from Done and require user authorization.
Keep planning, research and progress in OpenProject. Update affected guides
for lasting changes and ADRs for major decisions. Do not link docs to tickets.

Keep Nordic's toolchain environment in child processes and contributor tools
out of consumer `mkNrfShell` packages.

Public `mkNrfShell` keeps the nrfutil default and rejects it on ARM64; only
repository and initializer presets choose west automatically. No fallback.

NCS and nix-nrf-dev versions are independent. Keep declared tool versions,
Python resolution and observed binaries distinct. See the
[west discrepancy in NCS v3.4.1](docs/product/research/nordic-release-metadata.md).

`source.mode = "workspace"` selects existing SDK sources, not application type.
Resolve workspace strings at shell entry. Never use Nix paths that copy SDKs
into the store. Existing-source readiness checks must not fetch or update
repositories or repair Python environments.

Get explicit approval before bootstrap downloads, flashing, recovery or hardware
control. Keep small firmware fixtures in tests and production firmware in
consumer projects. Test public behavior, not just generated command arguments.
