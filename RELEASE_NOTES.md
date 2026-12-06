WeeWX 5.6.0, with a fix for websites that a separate web server could not read. Python 3.11, WDC 3.5.1, Interceptor 1.0.1, Forecast 5.4, MQTT, XAggs, GTS and XCumulative are unchanged.

**Fix: Nginx returned 403 for generated reports (regression in 5.5.2).** Release 5.5.2 also launched `weewxd` with umask `077`, so new reports were `0600 root:root` and the Nginx workers (UID 101) could not read them.

- Startup still uses umask `077` for configuration, backups and state. `weewxd` now uses `WEEWX_UMASK`, default `022`: reports are `0644` and directories `0755`. Unsafe values stop the container before it changes anything.
- At each start, existing report files and directories get the read permissions that the umask allows. Nothing is removed, symlinks and hard links are skipped, and report directories that contain station data are refused. No manual `chmod` is needed after upgrading.

**WeeWX 5.6.0** fixes bugs and adds no new dependency on Python 3.11. The changes most relevant here: no LOOP data is lost when packets arrive out of order or after the clock is set back, calculated `rainRate` no longer misses packets, and overlapping report runs keep the correct skin directory. The database schema is unchanged. The config upgrade only changes `version`. See the [WeeWX changelog](https://www.weewx.com/docs/latest/changes/).

- Pillow 12.2.0 → 13.0.0, which fixes many security advisories. WeeWX uses no API that 13.0 removes.
- Other bundled extensions and Python dependencies are already the latest release or have no advisories, so they are not changed. Paho MQTT stays on 1.6.1, which weewx-mqtt 0.24 requires.
- New test `tests/integration.sh`: simulated Bresser uploads, archive records and reports from `weewxd`, report permissions after repeated generation, a restart and recreation, private configuration, and HTTP 200 from a separate non-root Nginx with a read-only bind mount. CI also runs it as an upgrade from the published 5.5.2 image.

Upgrade: make the usual external backup and retain the 5.5.2 image, then change only the image tag to `mynygit/weewxv5_docker:5.6.0`. To roll back, start the 5.5.2 image on the same mounts. No database restore is needed, but 5.5.2 will again create reports that Nginx cannot read. See readme.md.
