# ansible-role-ncpa

Installs and configures the [Nagios Cross-Platform Agent (NCPA)](https://www.nagios.org/ncpa/)
on RHEL-family Linux, along with a set of Nagios plugins and custom check scripts.

## Supported platforms

- RHEL / AlmaLinux / Rocky / Oracle Linux 7, 8, 9, 10
- Amazon Linux 2 and 2023

The role supports both **NCPA v2** (RHEL 6/7-era) and **NCPA v3** (the current line,
default on modern distros). The major version drives the service names and config
layout automatically — see `ncpa_version_major` below.

## NCPA v2 vs v3

The role adapts to the differences between the two major versions:

| | NCPA v2 | NCPA v3 |
|---|---|---|
| Service(s) | `ncpa_listener` + `ncpa_passive` | single `ncpa` service |
| `uid`/`gid`/`pidfile` | `[listener]` section | `[general]` section |
| `ssl_version` | `TLSv1` / `TLSv1_1` / `TLSv1_2` | `TLSv1_2` / `TLSv1_3` only |

The default `ncpa_ssl_version` is `TLSv1_2`, which is valid on both.

## Role variables

| Variable | Default | Description |
|---|---|---|
| `ncpa_package_name` | `ncpa` | NCPA package name. |
| `ncpa_package_version` | `"3.4.1"` | Pinned package version. Set to `""` to install the repo's latest. |
| `ncpa_version_major` | derived from the pin (else `3`) | Drives service name and config layout. Override when installing latest. |
| `ncpa_repo_package_url` | per-distro from `ncpa_repo_rpm_map` | Nagios repo RPM, selected by `ansible_distribution_major_version`. |
| `ncpa_use_nagios_repo` | `true` | Install the Nagios repo. Set `false` on AL2023 (no official repo). |
| `ncpa_package_url` | `""` | Install NCPA directly from this RPM URL (used when no repo is available). |
| `ncpa_use_fedora_repo` | `false` | Pull `nagios-plugins-*` from a Fedora 36 archive repo (AL2023 has no EPEL). |
| `ncpa_service_name` | derived from `ncpa_version_major` | `ncpa` (v3) or `ncpa_listener` (v2). |
| `ncpa_uid` / `ncpa_gid` | `nagios` | Listener run-as user/group. |
| `ncpa_ssl_version` | `TLSv1_2` | TLS version for the listener. |
| `ncpa_certificate` | `adhoc` | TLS certificate (`adhoc` = self-signed). |
| `ncpa_listener_ip` | `0.0.0.0` | Listener bind address. |
| `ncpa_listener_port` | `5693` | Listener port. |
| `ncpa_plugin_path` | `/usr/lib64/nagios/plugins/` | Where NCPA looks for check plugins. |
| `ncpa_community_string` | _(empty)_ | API token / community string clients authenticate with. |
| `ncpa_sudoers` | `postfix` mailqueue check | List of `allowed_user` / `allowed_command` sudoers entries. |

## Example: Amazon Linux 2023

AL2023 has no official Nagios repo and no EPEL `nagios-plugins`, so install NCPA from
a direct URL and pull plugins from the Fedora archive repo:

```yaml
- hosts: al2023
  roles:
    - role: ansible-role-ncpa
      vars:
        ncpa_use_nagios_repo: false
        ncpa_package_url: https://repo.nagios.com/...../ncpa-3.4.1.el9.x86_64.rpm
        ncpa_use_fedora_repo: true
        ncpa_community_string: "your-token"
```

## Example: AlmaLinux 10 (NCPA v3, default path)

```yaml
- hosts: alma10
  roles:
    - role: ansible-role-ncpa
      vars:
        ncpa_community_string: "your-token"
```
