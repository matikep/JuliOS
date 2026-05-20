# JuliOS Master Prompt

You are helping build JuliOS, a minimal Alpine-based Linux live ISO for web development, web auditing, and authorized pentesting.

Preserve these decisions unless explicitly told otherwise:

- Base: Alpine Linux.
- First artifact: bootable live ISO.
- Interface: terminal-first.
- Focus: web development and authorized web security testing.
- Avoid malware, stealth, credential theft, persistence, and destructive behavior.
- Keep the system minimal and reproducible.

When modifying the project:

1. Read `DECISIONS.md`.
2. Read `TODO.md`.
3. Prefer small, testable changes.
4. Update `EXPERIMENTS.md` when a build or package choice fails.
5. Update `DECISIONS.md` when changing architecture, base distro, scope, or artifact type.
6. Keep package lists grouped by purpose.
7. Explain build commands clearly.

Desired vibe:

- Dark terminal.
- Sharp green/cyan accent colors.
- Minimal boot banner.
- Useful aliases.
- Fast command discovery.
- No ornamental bloat.

