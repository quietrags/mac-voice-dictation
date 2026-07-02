# mac-voice-dictation

_Auto-loads for any session inside this folder._

## What this is
A push-to-talk dictation app for Mac (Apple Silicon M4 Pro) — hold a hotkey, speak, release, get transcribed text (target: under 5% word error rate, on-device via WhisperKit, couple-second turnaround).  (created 2026-07-01)

## What belongs / what doesn't
- Belongs: work on mac-voice-dictation. Specs and design docs → `specs/` (HTML, per the Development rule).
- Doesn't: client-specific data (→ `ClientProjects/<client>`); an unrelated experiment (→ its own `/project-new`).

## Where output goes
| Artefact | Destination | Naming |
|---|---|---|
| Spec / design doc | `specs/` | `YYYY-MM-DD-<topic>-vN.html` |
| Working drafts, scratch | project root | — |
| Final client-facing deliverable | `delivered/` | `YYYY-MM-DD-<artefact>` |

## Session protocol
- **Start:** read this file, then `.remember/remember.md` (if present) for where the project left off, then the most recent file in `specs/`.
- **End:** run `/remember` to save a handoff to `.remember/remember.md` — **not here.** This file is the stable rulebook; the handoff is the running state. Add a durable rule to this file only with the `#` shortcut when you notice one missing.

_Keep this file lean (under ~200 lines). It loads into every session — bloat makes Claude ignore the rules that matter. Stable rules here; running state via `/remember`; Claude's own learnings go to native auto-memory automatically._
