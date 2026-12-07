#!/system/bin/sh
# Prepare Trustonic mcRegistry and keybox for mcDriverDaemon in recovery.
# Read persist through a private read-only mount, copy TEE data to tmpfs,
# then release persist so TWRP can mount and unmount it normally.
# Never write persist and never reformat the SFS.

PERSIST_DEV=/dev/block/by-name/persist
PRIVATE=/tmp/persist-ro
SRC=/mnt/vendor/persist/mcRegistry
KEYBOX=/mnt/vendor/persist/keybox

log() { echo "galaga_tee_prep: $*" > /dev/kmsg; }

mkdir -p "$PRIVATE" /tmp/mcRegistry /tmp/keybox /persist

# Mount persist read-only at a private path.
private_mounted=0
if mount -t ext4 -o ro,nosuid,nodev,noatime "$PERSIST_DEV" "$PRIVATE" 2>/dev/null ||
   mount -t f2fs -o ro,nosuid,nodev,noatime "$PERSIST_DEV" "$PRIVATE" 2>/dev/null; then
    private_mounted=1
    log "private persist mounted"
else
    log "private persist mount failed"
fi

# Copy the TEE data, preferring the private mount over an existing TWRP mount.
copy_dir() {
    name=$1
    if [ -d "$PRIVATE/$name" ]; then
        cp -R "$PRIVATE/$name/." "/tmp/$name/" 2>/dev/null || log "$name copy failed"
    elif [ -d "/persist/$name" ]; then
        cp -R "/persist/$name/." "/tmp/$name/" 2>/dev/null || log "$name copy failed"
    else
        log "$name not found"
    fi
}

copy_dir mcRegistry
copy_dir keybox

# Release persist so TWRP is the only owner of the partition.
if [ "$private_mounted" = 1 ]; then
    umount "$PRIVATE" 2>/dev/null ||
    umount -l "$PRIVATE" 2>/dev/null ||
    log "persist release failed"
fi

chown -R system:system /tmp/mcRegistry /tmp/keybox
chmod 0771 /tmp/mcRegistry
chmod 0700 /tmp/keybox

mkdir -p "$SRC" "$KEYBOX"
if [ "$(ls /tmp/mcRegistry | wc -l)" -gt 0 ] && mount -o bind /tmp/mcRegistry "$SRC"; then
    if [ "$(ls /tmp/keybox | wc -l)" -gt 0 ]; then
        if mount -o bind /tmp/keybox "$KEYBOX" 2>/dev/null; then
            log "bound $(ls "$KEYBOX" | wc -l) keybox entries at $KEYBOX"
        else
            log "keybox bind failed"
        fi
    else
        log "keybox empty, skipping bind"
    fi
    log "bound $(ls "$SRC" | wc -l) entries at $SRC"
    setprop galaga.tee.registry_ok 1
else
    log "bind failed, not starting mobicore"
    setprop galaga.tee.registry_ok 0
fi
