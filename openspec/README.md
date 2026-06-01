# OpenSpec Workflow

We use OpenSpec before writing production code.

## Repository layout

- `openspec/config.yaml`: OpenSpec project config.
- `openspec/changes/`: Active change proposals.
- `openspec/changes/archive/`: Completed/archived changes.
- `openspec/specs/`: Baseline capability specs.

## Change-first flow

1. Propose: create `openspec/changes/<change-id>/proposal.md`.
2. Design: add `design.md` when design details are needed.
3. Tasks: add `tasks.md` with implementation checklist.
4. Specs: add capability deltas in `openspec/changes/<change-id>/specs/<capability>/spec.md`.
5. Implement only after proposal/design/tasks/spec deltas are reviewed.
6. Archive completed changes to `openspec/changes/archive/<date>-<change-id>/`.

## Suggested starter change folder

For each new change, include:

- `.openspec.yaml`
- `proposal.md`
- `design.md` (optional)
- `tasks.md`
- `specs/<capability>/spec.md`
