#!/system/bin/sh
ui_print "- Installing OMK PIF Suite (v1.8.5)"
set_perm_recursive "$MODPATH/webroot" 0 0 0755 0644
[ -d "$MODPATH/probe" ] && set_perm_recursive "$MODPATH/probe" 0 0 0755 0644
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/common.sh" 0 0 0644
if [ -f "$MODPATH/common.sh" ] && [ -s /data/misc/keystore/omk/keybox.xml ]; then
  . "$MODPATH/common.sh"
  sync_rkp_manufacturer /data/misc/keystore/omk/keybox.xml >/dev/null 2>&1 || true
fi
