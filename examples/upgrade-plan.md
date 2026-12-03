# Upgrade Plan: Android Example (Appium v1 → v2)

**Status:** Implemented, device run pending
**Date:** 2026-12-03
**Scope:** `examples/android`
**Issue:** #42

## Goal

Move the Android example off Appium v1.6.4 and RSpec HTML Reporter 1.1.4, onto Appium v2 with a
driver that installs on a supported Ruby, and make the example's documentation match what the
reporter actually does.

## Outcome

| Component | Before | After |
| --- | --- | --- |
| `appium` | 1.6.4 | 2.19.0 |
| `appium-uiautomator2-driver` | bundled | 4.0.0 |
| `appium_lib` | 12.0.1 | 17.0.0 |
| `appium_lib_core` | 5.2.2 | 14.5.1 |
| `selenium-webdriver` | ~4.2 | 4.54.0 |
| `nokogiri` | 1.13.8 | 1.19.7 |
| `rspec` | 3.11.0 | 3.13.2 |
| `rspec_pretty_html_reporter` | 1.1.4 | 1.3.1 |

## What changed

### Node

- `package.json` declares `appium@^2.15.0` and `appium-uiautomator2-driver@4.0.0`. `^2.15.0`
  currently resolves to `appium@2.19.0`.
- `package-lock.json` is committed so the resolution is reproducible.
- Appium 3 is the current major and driver 9.x targets it. This change stays on Appium 2; the
  Appium 3 move is a separate decision.

### Ruby

- `Gemfile` pins `appium_lib ~> 17.0`, `rspec ~> 3.13` and `rspec_pretty_html_reporter ~> 1.3`.
- `appium_lib 13` resolved `nokogiri 1.13.8`, which does not build on Ruby 3.3. `bundle update`
  without `--minor` moves to appium_lib 17 and nokogiri 1.19.7.
- `Gemfile.lock` is committed. The repository ignores lockfiles globally, so
  `examples/android/.gitignore` re-includes this one.

### Driver setup

- `spec_helper.rb` uses `platformName: 'Android'`, `automationName: 'uiautomator2'`, and the APK's
  real package: `com.vbanthia.androidsampleapp` / `.MainActivity`.
- The global driver form `Appium::Driver.new({ caps: driver_caps }, true).start_driver` is kept.
  `start_driver` returns the core driver; assigning that to `$driver` would break
  `$driver.screenshot` and `$driver.driver_quit` in the support code.
- Cleanup uses `$driver.driver_quit` (guarded by `if $driver`).

### Reporter

- `.rspec` only changes the formatter name to `RspecPrettyHtmlReporter`.
- The report location is `REPORT_PATH` (default `./reports/`). The reporter has no `configure`
  block, and RSpec's `--out` is ignored (issue #35).
- `--include screenrecord` / `--include screenshot` are not valid media options; `--include` is an
  RSpec example filter.

### Documentation

- `README.md` now documents the actual install commands, the real APK package, the Appium 2 and
  Appium 3 split, Bootstrap 4 (not 5), and the fact that this example captures screenshots on
  failure rather than the reporter doing it automatically.
- `BREAKING_CHANGES.md` is rewritten to remove the invalid reporter options and asset claims.
- `examples/README.md` is an index, not a second copy of this plan.

## Verification record

| Check | Command | Result |
| --- | --- | --- |
| Ruby dependencies install | `bundle install` | Passed after `bundle update`; `bundle check` reports satisfied |
| Suite loads | `bundle exec rspec --dry-run` | 4 examples, 0 failures |
| Node dependencies | `npm list appium appium-uiautomator2-driver --depth=0` | `appium@2.19.0`, driver `4.0.0` |
| Driver registered | `npx appium driver list --installed` | `uiautomator2@4.0.0` |
| Security audit | `npm audit` | 38 advisories: 5 critical, 17 high, 14 moderate, 2 low |
| Device run | `bundle exec rake` with an emulator/device | **Not run in this change** |

`--dry-run` does not start the Appium session, so it is not a substitute for a device run. No report
output is committed; `reports/` is ignored.

## Decisions

1. **Stay on Appium 2.19.0 for this change.** The example and driver are already working together,
   and Appium 3 needs driver 9.x and a re-test. Recorded as a follow-up rather than mixed in.
2. **Use `appium_lib ~> 17.0`.** It is the current major, installs on Ruby 3.3, and supports the
   global driver form the support files rely on.
3. **Commit both lockfiles.** The example is an application, not a library; the version claims need
   to be reproducible.
4. **Do not ignore `*.apk`.** `apks/android-sample-app.apk` is a fixture, not a build artifact.
5. **Keep the reporter integration minimal.** Only the formatter name changes; `REPORT_PATH` is the
   only location knob.

## Remaining work

- Run the suite against an emulator or device and record the result; mark the plan complete only
  then.
- Evaluate Appium 3 with `appium-uiautomator2-driver@9.x` as a separate change.
- Clear or reduce the `npm audit` advisories, which are inherited from the Appium 2 tree.
- If issue #35 is implemented, document `--out` then; until then it is not a supported option.

## Rollback

Revert the upgrade commit and restore the example's previous `Gemfile`, `package.json` and
`spec_helper.rb`. No server or fleet state is involved.

## References

- [Appium v2 migration guide](https://appium.io/docs/en/latest/guides/migrating-to-2/)
- [appium-uiautomator2-driver](https://github.com/appium/appium-uiautomator2-driver)
- [Appium Ruby bindings](https://github.com/appium/ruby_lib)
- [`examples/android/README.md`](android/README.md)
- [`examples/android/BREAKING_CHANGES.md`](android/BREAKING_CHANGES.md)
