# JuliOS Decisions

This file records technical decisions so prompt-driven iteration does not silently change the project direction.

## 0001 - Start With Alpine Linux

Status: accepted

JuliOS starts as an Alpine Linux based live ISO.

Why:

- Alpine is small and fast.
- Package management is simple.
- The `alpine-iso` tooling gives us a practical path to a custom bootable image.
- It is a better first prototype than Linux From Scratch because we can validate the product idea quickly.

Tradeoffs:

- Some security tools may be missing from Alpine repositories.
- musl compatibility can be annoying for certain binaries.
- Browser and Playwright support may require extra work.

## 0002 - Terminal First

Status: accepted

The first JuliOS prototype is terminal-first.

Why:

- Smaller image.
- Faster boot.
- Easier to automate.
- Better fit for auditing workflows.

Later:

- A lightweight graphical profile can be added after the terminal ISO works.
- Browser tooling can initially be run headless or from the host.

## 0003 - Web Audit Scope

Status: accepted

JuliOS focuses on web development and authorized web auditing.

Included categories:

- Reconnaissance of owned or authorized targets.
- HTTP inspection.
- Local web app testing.
- Dependency and configuration checks.
- Browser automation.
- API testing.
- TLS and header analysis.

Excluded categories:

- Malware.
- Credential theft.
- Persistence.
- Stealth or evasion.
- Unauthorized exploitation workflows.
- Destructive defaults.

## 0004 - Hacker Aesthetic

Status: accepted

JuliOS should feel like a focused hacker workstation: dark terminal, sharp contrast, minimal visual noise, useful boot banner, and fast command discovery.

The aesthetic should not add bloat or reduce readability.

