# Shared settings; every variable can be overridden from the environment.
SRC=${SRC:-$HOME/android/lineage-24}          # source tree (must be on a Linux filesystem, not /mnt/c or /mnt/d)
BRANCH=${BRANCH:-lineage-24.0}
DEVICE=${DEVICE:-lisa}
KEYS=${KEYS:-$HOME/.android-certs}
JOBS=${JOBS:-4}
OUTDIR=${OUTDIR:-$HOME/android/release}    # where signed zips end up

# Set to 1 to build without patches/ (to rule them out when debugging a boot failure).
# Patches already applied to the tree stay there until the next sync.
SKIP_PATCHES=${SKIP_PATCHES:-0}

# Optional path to facedetectpp_0_5_2_model (proprietary, from PixelOS /vendor/etc/camera).
# It is copied to vendor/miuicamera-extras/ and shipped to /vendor/etc/camera if set.
FACEDETECT_MODEL=${FACEDETECT_MODEL:-}

# Lists from https://wiki.lineageos.org/signing_builds
APEX_APKS=(
    com.android.appsearch.apk AdServicesApk FederatedCompute HalfSheetUX
    HealthConnectBackupRestore HealthConnectController OsuLogin SafetyCenterResources
    ServiceConnectivityResources ServiceUwbResources ServiceWifiResources
    TelecomServiceResources TelecomUi WebAppService WifiDialog
)
APEXES=(
    com.android.adbd com.android.adservices com.android.adservices.api com.android.appsearch
    com.android.art com.android.bluetooth com.android.bt com.android.btservices
    com.android.cellbroadcast com.android.compos com.android.configinfrastructure
    com.android.connectivity.resources com.android.conscrypt com.android.crashrecovery
    com.android.devicelock com.android.extservices com.android.graphics.pdf
    com.android.hardware.authsecret com.android.hardware.biometrics.face.virtual
    com.android.hardware.biometrics.fingerprint.virtual com.android.hardware.boot
    com.android.hardware.cas com.android.hardware.contexthub com.android.hardware.drm.clearkey
    com.android.hardware.dumpstate com.android.hardware.gatekeeper.nonsecure
    com.android.hardware.neuralnetworks com.android.hardware.power
    com.android.hardware.rebootescrow com.android.hardware.thermal
    com.android.hardware.threadnetwork com.android.hardware.uwb com.android.hardware.vibrator
    com.android.hardware.wifi com.android.healthfitness com.android.hotspot2.osulogin
    com.android.i18n com.android.ipsec com.android.media com.android.media.swcodec
    com.android.mediaprovider com.android.nearby.halfsheet com.android.networkstack.tethering
    com.android.neuralnetworks com.android.nfcservices com.android.npumanager
    com.android.ondevicepersonalization com.android.os.statsd com.android.permission
    com.android.profiling com.android.resolv com.android.rkpd com.android.runtime
    com.android.safetycenter.resources com.android.scheduling com.android.sdkext
    com.android.support.apexer com.android.telephony com.android.telephonycore
    com.android.telephonymodules com.android.tethering com.android.tzdata
    com.android.uprobestats com.android.uwb com.android.uwb.resources com.android.virt
    com.android.vndk.current com.android.vndk.current.on_vendor com.android.webapp
    com.android.wifi com.android.wifi.dialog com.android.wifi.resources
    com.google.pixel.camera.hal com.google.pixel.vibrator.hal com.qorvo.uwb
)
