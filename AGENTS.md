# AGENTS.md — OPNsense {{TITLE}} (`os-{{PLUGIN}}`)

## Architecture
- **OPNsense MVC plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML models under `OPNsense\{{CLASS}}` (`Overview`, `Settings`, `Logs`), RBAC ACL, and dashboard widget.
- **Service and templates (`src/etc/rc.d/`, `src/opnsense/service/`, `src/opnsense/scripts/`):** configd lifecycle, template reload and syslog routing.
- **Daemon (optional):** keep the daemon source in this repository and add a `Dockerfile` for the TrueNAS image build.

## Commands
```sh
# PHP syntax
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l

# Shell syntax
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/*; do
  [ -f "$f" ] && sh -n "$f"
done

# Build a native FreeBSD .pkg on FreeBSD/OPNsense
sh scripts/build-pkg.sh
```

## Invariants
- Never modify core OPNsense files.
- Persist settings in `/conf/config.xml` through the MVC model, never ad-hoc files.
- Keep `.pkg` releases tagged `v*` so `opnsense-packages` picks them up.
