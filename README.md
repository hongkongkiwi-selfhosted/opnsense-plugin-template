# OPNsense {{TITLE}} (`os-{{PLUGIN}}`)

{{DESCRIPTION}} for OPNsense, with config.xml persistence, service controls,
RBAC ACLs, syslog integration and a dashboard widget.

Part of the [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted)
self-hosted collection. Install via
[`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages)
once a `v*` release is tagged.

## Build

```sh
sh scripts/init.sh {{PLUGIN}} "{{TITLE}}" "{{DESCRIPTION}}"  # only on a fresh clone
sh scripts/build-pkg.sh
```
