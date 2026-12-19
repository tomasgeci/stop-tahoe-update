# 🛑 Stop Tahoe Update

_A community-led effort to defer major macOS upgrades, including Tahoe → Golden Gate._

[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Contributions Welcome](https://img.shields.io/badge/contributions-welcome-blue.svg)](.github/CONTRIBUTING.md)
[![GitHub Discussions](https://img.shields.io/github/discussions/travisvn/stop-tahoe-update?logo=github)](https://github.com/travisvn/stop-tahoe-update/discussions)
[![Build & Validate](https://github.com/travisvn/stop-tahoe-update/actions/workflows/validate.yml/badge.svg)](https://github.com/travisvn/stop-tahoe-update/actions)

> Safe • Transparent • Reversible
> 
> Everything here is inspectable and easy to undo.

---

## ⚙️ What This Does

The policy defers major macOS upgrades in Software Update for 90 days from each build’s release date. Sequoia point releases and Safari updates for Sequoia can still appear as Apple publishes them. A newer Golden Gate build can still be within its deferral window after an older build becomes eligible. [Apple deployment guide](https://support.apple.com/guide/deployment/depd30715cbb/web), [Apple’s software release dates](https://support.apple.com/guide/deployment/about-software-updates-depc4c80847a/web).

| macOS currently installed | 90-day major-upgrade policy |
| --- | --- |
| macOS 11.3 through Tahoe 26 | [Legacy configuration profile](profiles/deferral-90days.mobileconfig). Apple deprecated its deferral keys in macOS 26. Verify the effect in Software Update after installing. |
| macOS 15 and later with supervised MDM enrollment | [Declarative software update policy](declarations/major-upgrade-deferral-90days.json). Use this for future major upgrades on Golden Gate and later. |

Apple removed the legacy deferral keys in macOS 27. On an unmanaged Mac running Golden Gate or later, the local profile cannot defer the next major upgrade. [Apple’s legacy profile schema](https://github.com/apple/device-management/blob/release/mdm/profiles/com.apple.applicationaccess.yaml), [Apple’s declarative schema](https://github.com/apple/device-management/blob/release/declarative/declarations/configurations/softwareupdate.settings.yaml).

---

## 🧰 Install the legacy profile on Tahoe or earlier

### 1. Apply the 90-day profile

Run the installer from the repository directory to generate the profile and open it for approval.

```bash
./scripts/install-profile.sh profiles/deferral-90days.mobileconfig
```

In **System Settings → General → Device Management**, select **Defer Major macOS Upgrades for 90 Days** under Downloaded and click **Install**. Older releases use **Profiles** in System Settings or System Preferences. The repository profile uses the same identifier as the previous version (`org.stayonsequoia.profile`), so installing it replaces the previous settings. If the previous profile came from an organization, update or unassign it through MDM. After you finish in System Settings, press Enter in Terminal. [Apple’s profile installation guide](https://support.apple.com/guide/mac-help/mh35561/mac).

### 2. Verify status

```bash
bash scripts/status.sh
```

Check that **Defer Major macOS Upgrades for 90 Days** appears in Device Management. In **System Settings → General → Software Update**, verify that eligible Sequoia and Safari updates are offered when available, and that eligible major upgrades within their first 90 days are deferred. The CLI profile list can be limited to the current user’s scope.

### 3. Remove later if needed

Remove the deferral profile in **Device Management** or use the existing removal script.

```bash
bash scripts/uninstall-profile.sh
```

## Deploy the declarative policy through MDM

1. In your MDM’s declarative **Software Update** settings, set the major upgrade delay (`Deferrals.MajorPeriodInDays`) to `90`. Leave the minor (`MinorPeriodInDays`) and system or non-OS (`SystemPeriodInDays`) delays unset. If your MDM accepts raw declarations, use the [configuration](declarations/major-upgrade-deferral-90days.json) and reference it from an activation, as shown in the [example activation](declarations/activate-major-upgrade-deferral-90days.json). [Apple’s Software Update settings](https://support.apple.com/guide/deployment/dep0578d8b8a/web), [Apple’s activation reference](https://developer.apple.com/documentation/devicemanagement/activationsimple).
2. Assign the policy to supervised Macs running macOS 15 or later. Clear minor and non-OS deferrals from any other policies still assigned to those Macs, including the previous legacy profile. Safari is a non-OS update. [Apple deployment guide](https://support.apple.com/guide/deployment/depd30715cbb/web).
3. Confirm the configuration is active in your MDM console and check **Software Update** on a Mac in scope. To remove the deferral, unassign the policy in MDM.

---

## 📖 Guides

- [Remove the Red Badge from the System Settings Dock Icon](./docs/REMOVE_DOCK_BADGE.md) — Get rid of the persistent notification badge on the System Settings icon in your Dock

---

## 🧩 What's Next? (Help Wanted)

There are open questions the community can help answer:

- **Can we suppress the Settings badge and upgrade prompts?** The red notification badge and "Install Now" prompts are a separate annoyance.
- **Are there other safe, reversible approaches?** If you've found something that works, we'd love to hear about it.
- **What changes with new macOS versions?** Apple may change deferral behavior in future releases.

If you have findings, ideas, or just want to share your experience, open a [Discussion](https://github.com/travisvn/stop-tahoe-update/discussions) or submit a PR.

---

## 🧑‍💻 Contributing

We welcome contributions of all kinds:

- **Testing** — verify the profile works on your macOS version and report results
- **Research** — document macOS update behavior, deferral edge cases, or new Apple keys
- **Scripts & tooling** — improve the install/uninstall experience
- **Ideas** — propose approaches for suppressing prompts or extending deferrals

📄 See [CONTRIBUTING.md](./.github/CONTRIBUTING.md) and [docs/GOALS.md](./docs/GOALS.md).

---

## ⚖️ Safety Philosophy

- **No surprises** — every approach is documented and well-understood before it ships
- **Community-reviewed** — all code goes through PR review

---

## 💬 Community & Support

- [GitHub Discussions](https://github.com/travisvn/stop-tahoe-update/discussions) — share findings, test results, and ideas
- [Issues](https://github.com/travisvn/stop-tahoe-update/issues) — report bugs or problems with the scripts/profiles

---

## 🧾 License

**MIT License** — simple, permissive, and open.
