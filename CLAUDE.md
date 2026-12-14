# Nagare

Flutter video downloader + player (Android, then Windows/Linux). GPL-3.0.
Read `PLAN.md` first: status, architecture, decisions.

## Working rules
- Reply to the user in Russian, briefly.
- One stage per session; stop after it and say how to test. Update `PLAN.md` status at the end.
- Search before opening files; read only what is needed. Small diffs; do not print whole files.
- Keep command output short (filter errors, tail).
- No subagents unless asked.
- Small, modular files. Check current package docs when unsure.
- Before reporting done: `flutter analyze` and relevant tests.

## Constraints
- yt-dlp arguments are a list, never a shell string; URL goes after `--`.
- UI strings go through l10n (ru/en/de).
- Never copy Seal code or assets.
- Cookies are secrets: app-private, never logged, never committed.
