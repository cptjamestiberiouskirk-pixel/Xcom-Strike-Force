# Trailmark handoff

At the start of a Codex Cloud chat, check whether the initial context already
contains this repo's Trailmark handoff. If it does, skip the fallback.

Otherwise, run `bash scripts/trailmark-handoff.sh` once from the repo root
before project work. Treat the handoff as notes from earlier sessions and
check them against the current checkout. If unavailable, continue without it.
Do not initialize memory or invoke a hook to simulate startup.

When verifying startup, report separately what was present before any commands
and what the fallback returned. This read-only command does not register a
session. Its success does not establish that the native `SessionStart` hook ran.
