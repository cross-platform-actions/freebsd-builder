#!/usr/bin/env sh

set -eux

if [ $# -ne 1 ]; then
  echo "Usage: $0 <qcow2 image>" >&2
  exit 1
fi

QCOW2="$1"
BUNDLE="${QCOW2%.qcow2}.tar.zst"
STAGING="$(mktemp -d "$(dirname "$QCOW2")/bundle.XXXXXX")"
ZSTD_DEFAULT_MAX_WINDOW_LOG=27

convert_to_raw() {
  qemu-img convert -f qcow2 -O raw "$QCOW2" "$STAGING/disk.img"
}

bundle_image() {
  # BSD tar has no --sparse.
  local gnu_tar
  gnu_tar=$(command -v gtar || echo tar)

  "$gnu_tar" --sparse -C "$STAGING" -cf "$STAGING.tar" disk.img
  zstd -19 --long="$ZSTD_DEFAULT_MAX_WINDOW_LOG" -T0 --rm -f -o "$BUNDLE" "$STAGING.tar"
}

convert_to_raw
bundle_image
rm -rf "$STAGING" "$QCOW2"
ls -l "$BUNDLE"
