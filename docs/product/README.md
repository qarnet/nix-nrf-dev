# Product planning

Use the private **nix-nrf-dev** project in OpenProject, either in the web UI
or through the `planning` MCP connection. Check the project and user before
writing. If access is missing, ask the maintainer. Do not initialize a local
tracker or create a second ticket in another project.

OpenProject assigns new work package numbers. Search within this project
for the legacy ID before creating work. Keep that ID in
the subject. Do not allocate new `PB` IDs. Use the work package number
for new items. Qualify cross-project references with the repository name.

Keep planning, research and progress in OpenProject. Preserve original
attachments and Git history. Do not restore ticket files from older branches.
When behavior changes, update the affected guide. Record major decisions
in ADRs. Documentation must stand on its own without links to tickets.

## Status and priority

| Product state | OpenProject Task status |
|---|---|
| Backlog | New |
| Ready | New with `[Ready]` in the subject |
| In Progress | In progress |
| Review | In progress with `[Review]` in the subject |
| Blocked | On hold |
| Done | Closed |
| Dropped by the owner | Rejected |

Change status and the subject marker together. Remove obsolete markers.
New alone does not mean Ready. Record blockers, dependencies, acceptance
criteria and evidence on the work package. Preserve the original attachments
when editing the current description. Use Immediate for P0, High for P1,
Normal for P2 and Low for P3.

## Vocabulary

- Statuses: `Backlog`, `Ready`, `In Progress`, `Blocked`, `Review`, `Done`.
- Priorities: `P0` urgent or actively blocking; `P1` near-term work; `P2` useful
  planned work and the default; `P3` speculative or deliberately deferred.
- Types: `feature`, `bug`, `research`, `refactor`, `tech-debt`, `docs`.
- Size labels: `size:S` localized, `size:M` several components, `size:L`
  cross-cutting. Omit an unsupported estimate in Backlog; set it before Ready.
- Area labels: `area:nrfutil`, `area:west`, `area:toolchain`, `area:openocd`,
  `area:rtt`, `area:debug`, `area:flpr`, `area:serial`, `area:nix`, `area:cli`,
  `area:testing`, `area:ci`, `area:release`, `area:documentation`, `area:security`.

Types distinguish new capabilities, incorrect behavior, investigations,
behavior-preserving restructuring, maintenance, and documentation deliverables.
Use predecessor relations only for true sequencing. Link related independent
work in the Description. Qualify cross-repository IDs with their repository.

## Item structure

Descriptions use these subsections in order:

1. `### Problem`
2. `### Desired outcome`
3. `### Scope / Non-goals`
4. `### Technical context`
5. `### Open questions`

Cite verified source paths and versions in Technical context. Keep unresolved
questions visible instead of inventing requirements. Acceptance criteria state
observable outcomes and the smallest public-boundary verification that catches
regression. Safety and validation belong in the relevant item's acceptance,
not optional follow-up work.

Use Implementation Plan, Implementation Notes, and Final Summary for execution.
Record commands, outcomes, limitations, and hardware evidence there. A detailed
research note alone does not make an item Ready.

## Lifecycle and evidence

Normal progression is Backlog to Ready to In Progress to Review or Done.
In Progress can move to Blocked and back. Dropped is not a status: the human
decides to drop an item, its Final Summary records why, and the work package is marked Rejected.

Agents may manage status as part of requested work, including refinement to
Ready and verified completion. That permission does not authorize unrequested
implementation, product changes, commits, PRs, or hardware operations.

- **Ready:** understandable problem, explicit outcome, bounded scope and
  non-goals, observable acceptance, known dependencies, size set, and no open
  product question requiring the implementer to invent behavior. Establish
  readiness before implementation; an underspecified item stays Backlog.
- **Blocked:** a concrete external or technical obstacle is recorded in Notes.
  Missing specification alone is not Blocked.
- **Review:** implementation and acceptance evidence are recorded, relevant
  repository gates pass, required docs are updated, and direction or review
  remains pending. Do not mark failed or unperformed acceptance as passed.
- **Done:** acceptance is demonstrated, relevant repository gates pass, Final
  Summary records verification, and the work package is Closed. No commit, PR, merge, or release is required for this transition.
  Git publication and releases remain separate actions.

Default work-in-progress limit is one item unless parallel work is explicitly
intended. Reopen in OpenProject when needed. Preserve history.

Relevant gates come from [CONTRIBUTING.md](../../CONTRIBUTING.md). Use real
encoded traffic for protocol behavior, subprocess boundaries for command
behavior, and approved hardware tests for probe/target claims. Mock launch
arguments do not prove non-halting attachment or successful capture. When
required hardware validation is unavailable, record the blocker rather than
claiming Done. Research items can finish with sourced findings and a decision
without pretending to have performed hardware validation.

Firmware fixtures must be small and test-owned. Production firmware, DMA
recorders, application schemas, and fault policy remain in consumer projects.
Flashing, erasing, recovery, and intrusive target control require explicit
approval; backlog priority is not that approval.

## Ownership

Documentation has separate roles:

- User guides in `docs/` describe current public behavior and limits.
- `docs/development/architecture.md` maps maintained source ownership.
- `docs/adr/` records accepted architectural choices and their consequences.
- OpenProject retains plans, investigations, execution history and acceptance
  evidence. Extract only lasting constraints into the relevant technical guide.

Do not commit session checkpoints, implementation handoffs or progress diaries
as contributor guides. Temporary evidence paths may identify a historical local
run in product notes, but are not public documentation or durable team artifacts.
Older product notes referring to removed development reports describe the file
at the recorded revision; [the pre-cleanup tree](https://github.com/qarnet/nix-nrf-dev/tree/82f7440ddbdc2c34221379db308c3fb134d17562/docs/development)
retains those historical reports. Use current guides/ADRs for current behavior.

Product-owned fields are title, priority, type, intended behavior, scope,
non-goals, and acceptance text. Do not silently change them during execution.
Execution owns plans, notes, summaries, checkbox state, and evidence. Status
is agent-manageable under the definitions above. Size, area, and dependencies
may be corrected from repository evidence, with the reason recorded.

## Contributor tooling

The legacy CLI is a contributor dependency, not a consumer `mkNrfShell`
package. Keep its upstream Nixpkgs pin: substituting a newer consumer
Nixpkgs can break the installation check.

The SDK-free `backlog` check still exercises the historical CLI and
configuration with disposable data. Before a cold `nix flake check --no-build`,
run `nix eval --raw .#devShells.x86_64-linux.product.drvPath >/dev/null` to
materialize bun2nix's nested source paths. This check is not a work package
sync and needs no OpenProject credentials.
