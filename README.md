# LineageOS 24.0 for lisa with Xiaomi MiuiCamera

Build kit for **LineageOS 24.0 (Android 17)** on the **Xiaomi 11 Lite 5G NE (lisa)** with the
Xiaomi stock camera (MiuiCamera) integrated into the system, the same way PixelOS ships it.

The build is signed with **your own release keys**. MiuiCamera is signed with your platform key,
so it gets the same privileges as on PixelOS: `signature` permissions and the `platform_app`
SELinux domain. This is something a Magisk module cannot provide.

## How it works

Two LineageOS device trees and the camera package are modified. They are forked, and a local manifest swaps them in
during `repo sync`:

| Repository | Branch | Change |
|---|---|---|
| [ultrapazniy/android_device_xiaomi_lisa](https://github.com/ultrapazniy/android_device_xiaomi_lisa) | `lineage-24.0-miuicamera` | Inherit `vendor/xiaomi/miuicamera-lisa` |
| [ultrapazniy/android_device_xiaomi_sm8350-common](https://github.com/ultrapazniy/android_device_xiaomi_sm8350-common) | `lineage-24.0-miuicamera` | Drop the stub `camera_cnf.txt`; the camera package installs the real SenseTime license there |
| [ultrapazniy/proprietary_vendor_xiaomi_miuicamera-lisa](https://github.com/ultrapazniy/proprietary_vendor_xiaomi_miuicamera-lisa) | `lineage-24.0-miuicamera` | MiuiCamera `overrides` Aperture, so the LineageOS camera is not shipped (the Quick Settings QR scanner tile goes with it) |

Everything else comes from upstream:

- **LineageOS** — kernel, `hardware/xiaomi` and the rest of the tree.
- **[TheMuppets](https://github.com/TheMuppets)** — proprietary vendor blobs.
- **[xiaomi-lisa-resources/proprietary_vendor_xiaomi_miuicamera-lisa](https://github.com/xiaomi-lisa-resources/proprietary_vendor_xiaomi_miuicamera-lisa)**
  (via the fork above) — the camera package: APK, JNI libraries, `libgui` shim, sepolicy and props.

| File | Purpose |
|---|---|
| `local_manifests/lisa_miuicamera.xml` | Forks plus all device dependencies |
| `build.sh` | `init` / `migrate` / `sync` / `build` / `sign` / `all` |
| `gen-keys.sh` | One-time generation of release and APEX signing keys |
| `setup-host.sh` | Build dependencies, `repo` and ccache for Ubuntu / WSL2 |
| `config.sh` | Paths, job count, optional extras, APEX key lists |

## Requirements

- Ubuntu 22.04/24.04, native or WSL2. The source tree must live on a Linux filesystem, not `/mnt/*`.
- About 400 GB of free disk space.
- 16 GB of RAM plus **64 GB of swap**. Soong analysis alone peaks at about 50 GB on Android 16.
- Many hours for the first build: about 27 h on an i7-6700HQ with an external HDD.

On WSL2, put this in `%UserProfile%\.wslconfig`:

```ini
[wsl2]
memory=16GB
processors=6
swap=64GB
```

## Building

```bash
git clone https://github.com/ultrapazniy/lineage_lisa_miuicamera ~/lineage_lisa_miuicamera
cd ~/lineage_lisa_miuicamera
bash setup-host.sh          # once, then re-login
bash build.sh init sync     # ~150 GB download
bash gen-keys.sh            # once; back up ~/.android-certs somewhere safe and private
bash build.sh build sign
```

The output lands in `~/android/release/`:

- `lineage-miuicamera-lisa-*.zip` is the package for `adb sideload`.
- `images-lisa-*.zip` holds the fastboot images (`boot`, `dtbo`, `vendor_boot`, ...).

To update later: `bash build.sh all`.

### Existing LineageOS tree

If you already have a LineageOS 24.0 tree with upstream device trees, run:

```bash
bash build.sh migrate sync
```

`migrate` removes the upstream checkouts of the two device trees and installs the manifest.
It refuses to touch a tree that has uncommitted changes or commits not pushed to the fork.

## Source patches

`build.sh build` applies `patches/<project>/*.patch` with `git am` on top of the synced tree:

- `frameworks_base`: hides the virtual aux cameras (IDs `5,6` on lisa) from apps that are not in
  the `vendor.camera.aux.packagelist` whitelist, which is what stops some apps from crashing
  when they open them.
- `packages_apps_Settings`: adds the **Hidden aux camera IDs** field to Developer options.
- `kernel_xiaomi_sm8350`: builds [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next) into the
  kernel (root). See [KernelSU-Next](#kernelsu-next).

### KernelSU-Next

The local manifest checks out KernelSU-Next at `kernel/xiaomi/sm8350/KernelSU-Next`, pinned to the
`v3.4.0-legacy` tag: the `legacy` branch is the one that still supports non-GKI kernels such as
lisa's 5.4 (the main branch needs 5.10+). The kernel patch links it in as `drivers/kernelsu` and adds
manual hooks (exec, faccessat, stat, read, input, reboot). The syscall-table hook mode of the legacy
branch does not hook `reboot` or `init.rc`, so the manager cannot reach the kernel and `ksud` never
starts; kprobe hooks are not recommended below 5.10.

Install the manager APK whose versionCode matches the kernel (`v3.4.0`, `33294`) from the
KernelSU-Next releases. The project needs its full git history (its version is derived from the
commit count), so do not sync it with `--depth`. `SKIP_PATCHES=1` builds the kernel without KernelSU.

To move to a newer legacy release, change `revision` in the manifest, `repo sync
kernel/xiaomi/sm8350/KernelSU-Next`, rebuild, and install the matching manager.

### Hidden aux camera IDs (developer option)

**Settings → System → Developer options → Hidden aux camera IDs** changes at runtime which
camera IDs are hidden from apps outside the whitelist. Enter IDs comma-separated (e.g. `5,6`),
or leave the field empty to hide nothing. The value is stored in
`Settings.Global camera_aux_hidden_ids` and read by `CameraManager` every time an app enumerates
cameras, so force-stopping and reopening the app is enough — no reboot.

When the setting has never been edited, the framework falls back to the
`vendor.camera.aux.hiddenids` vendor property (default `5,6`). To restore that behavior later,
type `default` into the field — no adb needed.

### Optional: face detection model

PixelOS also ships `/vendor/etc/camera/facedetectpp_0_5_2_model`. The file is proprietary, so it
is not in any of these repositories. If you have it, for example extracted from a PixelOS `vendor`
image, point the build at it:

```bash
FACEDETECT_MODEL=/path/to/facedetectpp_0_5_2_model bash build.sh build sign
```

## Installing

The build is signed with your keys, so recovery from another build will reject it. Flash the
recovery from the same build first. On lisa, recovery lives in `boot`. Extract the images:

```bash
adb reboot bootloader
fastboot flash dtbo dtbo.img
fastboot flash vendor_boot vendor_boot.img
fastboot flash boot boot.img
fastboot reboot recovery
```

In recovery, run **Factory reset → Format data**. Coming from another build requires a wipe
because the keys are different. Then use **Apply update → Apply from ADB**:

```bash
adb sideload lineage-miuicamera-lisa-XXXXXXXX-XXXX.zip
```

For Magisk, patch `boot.img` from the same build. A MiuiCamera Magisk module is not needed.

## Keeping the forks up to date

After upstream updates, typically monthly security patches, rebase both forks:

```bash
cd ~/android/lineage/device/xiaomi/lisa     # and device/xiaomi/sm8350-common
git fetch https://github.com/LineageOS/android_device_xiaomi_lisa lineage-24.0
git rebase FETCH_HEAD
git push -f https://github.com/ultrapazniy/android_device_xiaomi_lisa HEAD:lineage-24.0-miuicamera
```

## Security

- **Never publish `~/.android-certs`.** Anyone holding these keys can sign an "update" that
  devices running your builds will accept as a system update. `.gitignore` blocks key files, but
  check before every push.
- Builds published from these keys are trusted only as much as you protect the keys.

## Credits

- [LineageOS](https://lineageos.org) and the lisa maintainers
- [xiaomi-lisa-resources](https://github.com/xiaomi-lisa-resources) for the MiuiCamera package
- [PixelOS](https://pixelos.net), whose lisa builds this integration mirrors
- [TheMuppets](https://github.com/TheMuppets) for the vendor blobs

MiuiCamera and the vendor blobs are proprietary Xiaomi software and are not part of this repository.
