# Breaking Changes: Appium v1 → v2 Migration

This document records the changes made when the example moved from Appium v1 to Appium v2.

## Key Changes

### 1. Appium Server Version

**Before (v1.6.4):**

```json
{
  "appium": "^1.6.4"
}
```

**After (v2.19.0):**

```json
{
  "appium": "^2.15.0",
  "appium-uiautomator2-driver": "4.0.0"
}
```

`^2.15.0` currently resolves to `appium@2.19.0`. Appium 3 is the current major and the 9.x
driver line targets it; this example stays on Appium 2 for now, and the Appium 3 move is tracked
separately.

**Impact:** Appium v2 uses a modular architecture where drivers are installed separately instead of
being bundled with the core server.

---

### 2. Driver Installation

**Before (v1):**

- Drivers were included in the core Appium package
- No separate installation required

**After (v2):**

`appium-uiautomator2-driver@4.0.0` is declared in `package.json`, so the normal install is enough:

```bash
npm install
npx appium driver list --installed
```

The manual command below is only needed when the driver is not declared as a dependency:

```bash
npx appium driver install uiautomator2@4.0.0
```

**Note:** Version compatibility is critical. `appium-uiautomator2-driver@4.0.0` is compatible with
`appium@2.x`; driver 9.x requires Appium 3.

---

### 3. Driver Initialization

**Before (v1, `spec_helper.rb`):**

```ruby
driver_caps = {
  platformName: :android,
  deviceName: 'Android',
  newCommandTimeout: 9999,
  app: app_path
}

Appium::Driver.new({ caps: driver_caps }, true).start_driver
```

**After (v2):**

```ruby
driver_caps = {
  platformName: 'Android',
  deviceName: 'Android',
  newCommandTimeout: 9999,
  app: app_path,
  automationName: 'uiautomator2',
  appPackage: 'com.vbanthia.androidsampleapp',
  appActivity: '.MainActivity'
}

Appium::Driver.new({ caps: driver_caps }, true).start_driver
```

**Changes:**

- `platformName` changed from a symbol (`:android`) to a string (`'Android'`)
- `automationName` is set explicitly to `uiautomator2`
- `appPackage` and `appActivity` match the APK in `apks/`; the package is
  `com.vbanthia.androidsampleapp`
- The `true` second argument is kept. It stores the `Appium::Driver` wrapper in `$driver`;
  `start_driver` returns the core driver, which does not respond to the `screenshot` helper the
  support code uses
- Cleanup is `$driver.driver_quit` (`quit_driver` is an alias in appium_lib 17)

---

### 4. Dependency Updates

#### Ruby Gems

| Package                       | Before | After  |
| ----------------------------- | ------ | ------ |
| `appium_lib`                  | 12.0.1 | 17.0.0 |
| `appium_lib_core`             | 5.2.2  | 14.5.1 |
| `rspec`                       | 3.11.0 | 3.13.2 |
| `rspec_pretty_html_reporter`  | 1.1.4  | 1.3.1  |
| `selenium-webdriver`          | ~4.2   | 4.54.0 |
| `nokogiri`                    | 1.13.8 | 1.19.7 |

`appium_lib 13` pins an old nokogiri that does not build on Ruby 3.3. `bundle update --minor` keeps
the old appium_lib major and therefore does not fix it; use `bundle update`.

`Gemfile.lock` is committed so these versions are reproducible. The repository ignores lockfiles
globally, so `examples/android/.gitignore` re-includes this one.

#### Node.js Packages

| Package                     | Before  | After   |
| --------------------------- | ------- | ------- |
| `appium`                    | ^1.6.4  | ^2.15.0 |
| `appium-uiautomator2-driver`| —       | 4.0.0   |

`npm audit` reports 38 advisories in the Appium 2 tree (5 critical, 17 high, 14 moderate, 2 low).
They are recorded as a known issue; the Appium 3 upgrade is the path to clearing them.

---

### 5. Reporter Configuration

**Before (`.rspec`):**

```
--format RspecHtmlReporter
```

**After (`.rspec`):**

```
--format RspecPrettyHtmlReporter
```

**Changes:**

- `RspecHtmlReporter` → `RspecPrettyHtmlReporter` (since gem v1.1.0)
- The report location is controlled by `REPORT_PATH`, not by RSpec's `--out`
- The reporter has no `RspecPrettyHtmlReporter.configure` block
- `--include screenrecord` and `--include screenshot` are not reporter options; `--include` is an
  RSpec example filter and would change which specs run

```bash
REPORT_PATH=./custom-reports bundle exec rake
```

`--out` is accepted by RSpec but ignored by the reporter (issue #35).

---

### 6. Report Assets

The reporter still bundles Bootstrap 4.0.0, Chart.js 3.7.1 and jQuery 1.11.1. The generated report
keeps using those versions; they were not updated as part of this change.

---

## Migration Checklist

When updating your own Appium projects from v1 to v2:

- [ ] Update `package.json` to use `appium@^2.x`
- [ ] Add `appium-uiautomator2-driver` as a dependency, or install it with
      `npx appium driver install uiautomator2@4.0.0`
- [ ] Update capabilities in `spec_helper.rb`:
  - [ ] Use a string instead of a symbol for `platformName`
  - [ ] Add `automationName: 'uiautomator2'`
  - [ ] Set `appPackage` and `appActivity` to match your APK
- [ ] Keep the global driver form `Appium::Driver.new({ caps: ... }, true)`
- [ ] Update `Gemfile`:
  - [ ] `appium_lib` → `~> 17.0`
  - [ ] `rspec` → `~> 3.13`
- [ ] Update `.rspec`:
  - [ ] Change `RspecHtmlReporter` to `RspecPrettyHtmlReporter`
  - [ ] Do not add `--out` or `--include`
- [ ] Run `bundle update`, not `bundle update --minor`
- [ ] Commit `Gemfile.lock` and `package-lock.json`
- [ ] Test with a real device/emulator before rollout

---

## Known Issues & Workarounds

### Issue 1: Driver Version Incompatibility

**Symptoms:** `uiautomator2` driver installation fails with "server version does not meet
requirements".

**Solution:** Use a compatible driver version. `appium@2.19.0` requires
`appium-uiautomator2-driver@4.0.0`.

### Issue 2: nokogiri Does Not Build on Ruby 3.3

**Symptoms:** `bundle install` fails while compiling `nokogiri 1.13.8`.

**Solution:** Use `appium_lib ~> 17.0` and run `bundle update`. The old lock came from an
`appium_lib 13` resolution.

### Issue 3: APK Package Mismatch

**Symptoms:** Tests fail with "app not found" or the app does not launch.

**Solution:** The sample APK's package is `com.vbanthia.androidsampleapp`. Ensure
`apks/android-sample-app.apk` exists and the capabilities match:

```ruby
app_path = File.join(Bundler.root, 'apks', 'android-sample-app.apk')
appPackage: 'com.vbanthia.androidsampleapp'
appActivity: '.MainActivity'
```

---

## Verification

```bash
bundle check
bundle exec rspec --dry-run
# 4 examples, 0 failures
npm list appium appium-uiautomator2-driver --depth=0
# appium@2.19.0, appium-uiautomator2-driver@4.0.0
```

A device/emulator run is still required before this example is treated as fully verified.

---

## References

- [Appium v2 Migration Guide](https://appium.io/docs/en/latest/guides/migrating-to-2/)
- [Appium v2 Documentation](https://appium.io/docs/en/latest/)
- [Appium-uiautomator2-driver](https://github.com/appium/appium-uiautomator2-driver)
- [Appium Ruby Bindings](https://github.com/appium/ruby_lib)
