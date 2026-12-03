#!/system/bin/sh
MODDIR="${0%/*}"
. "$MODDIR/common.sh"

if [ -f "$MODDIR/disable" ] || [ -f "$MODDIR/remove" ] || [ -f "$NO_MFR_SPOOF_FLAG" ]; then
  exit 0
fi

OMK_MOD=/data/adb/modules/oh_my_keymint
if [ ! -d "$OMK_MOD" ] || [ -f "$OMK_MOD/disable" ] || [ -f "$OMK_MOD/remove" ]; then
  exit 0
fi

[ -s "$OMK_KEYBOX" ] || exit 0
[ -f "$OMK_INJ" ] || exit 0

inj_en=$(toml_get_in_section "$OMK_INJ" main enabled 2>/dev/null || echo "false")
[ "$inj_en" = "true" ] || exit 0
toml_verify_injector_safe "$OMK_INJ" >/dev/null 2>&1 || exit 0

rkp_mfr=""
if [ -s "$RKP_MFR_FILE" ] && [ ! "$OMK_KEYBOX" -nt "$RKP_MFR_FILE" ]; then
  rkp_mfr=$(tr -d '\r\n' < "$RKP_MFR_FILE" 2>/dev/null || true)
else
  rkp_mfr=$(extract_rkp_manufacturer "$OMK_KEYBOX" 2>/dev/null || true)
  if [ -n "$rkp_mfr" ]; then
    mkdir -p /data/adb 2>/dev/null || true
    printf '%s\n' "$rkp_mfr" > "$RKP_MFR_FILE"
    chmod 0644 "$RKP_MFR_FILE" 2>/dev/null || true
  fi
fi

case "$rkp_mfr" in
  *[!A-Za-z0-9._\ -]*|"") exit 0 ;;
esac

RP=""
for p in resetprop /data/adb/ksu/bin/resetprop /data/adb/magisk/resetprop /data/adb/ap/bin/resetprop; do
  if command -v "$p" >/dev/null 2>&1; then
    RP="$p"
    break
  fi
done
[ -n "$RP" ] || exit 0

cur_mfr=$(getprop ro.product.manufacturer 2>/dev/null || true)
if [ "$cur_mfr" != "$rkp_mfr" ]; then
  "$RP" -n ro.product.manufacturer "$rkp_mfr" >/dev/null 2>&1 || true
  "$RP" -c -Z ro.product.manufacturer >/dev/null 2>&1 || true
fi

att_mfr=$(getprop ro.product.manufacturer_for_attestation 2>/dev/null || true)
if [ -n "$att_mfr" ] && [ "$att_mfr" != "$rkp_mfr" ]; then
  "$RP" -n ro.product.manufacturer_for_attestation "$rkp_mfr" >/dev/null 2>&1 || true
  "$RP" -c -Z ro.product.manufacturer_for_attestation >/dev/null 2>&1 || true
fi

sdk=$(getprop ro.build.version.sdk 2>/dev/null || echo 33)
vnd_mfr=$(getprop ro.product.vendor.manufacturer 2>/dev/null || true)
if [ "${sdk:-0}" -ge 34 ] && [ -n "$vnd_mfr" ] && [ "$vnd_mfr" != "$rkp_mfr" ]; then
  "$RP" -n ro.product.vendor.manufacturer "$rkp_mfr" >/dev/null 2>&1 || true
  "$RP" -c -Z ro.product.vendor.manufacturer >/dev/null 2>&1 || true
fi
