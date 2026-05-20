# Develop On JuliOS

JuliOS is built around a terminal-first web workflow with a small distro-specific CLI.

## CLI

```sh
julios version
julios help
```

## Create A Vite App

```sh
julios new vite my-app
cd my-app
npm install
julios serve
```

When running through the provided QEMU script with `WEB_PORT=28095`, open the app from the host at:

```text
http://127.0.0.1:28095
```

## Dashboard

Inside JuliOS:

```sh
julios dashboard 8080
```

From the host, open the forwarded web port configured when starting QEMU.

## Authorized Web Audits

```sh
julios audit headers https://example.test
julios audit ports 192.168.1.10
```

Only audit systems you own, operate, administer, or are explicitly authorized to test.

## Included Tooling

- Shell/dev: zsh, git, tmux, curl, jq, ripgrep, neovim.
- Web runtimes: Node.js, npm, Python, pipx, Go.
- Browser: Firefox.
- Web audit: nmap, httpie, nikto, ffuf, tcpdump, whois, traceroute.
