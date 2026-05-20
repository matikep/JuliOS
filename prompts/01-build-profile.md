# Prompt: Alpine Build Profile

Create or update the Alpine ISO build profile for JuliOS.

Requirements:

- Use Alpine `mkimage` conventions.
- Use the package groups from `manifests/packages.alpine.txt`.
- Create a default user named `julios`.
- Configure zsh as the default shell when available.
- Add a small `/etc/motd` banner.
- Include safe aliases for development and auditing.
- Do not add destructive aliases.
- Keep the profile readable and commented.

Output expected:

- Files changed.
- Build command.
- Known limitations.
- How to test in QEMU.

