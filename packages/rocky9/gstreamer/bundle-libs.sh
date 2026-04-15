#!/bin/bash
set -e

TARGET_LIB="${1:-/opt/gstreamer/lib64}"
SCAN_ROOT="${2:-/opt/gstreamer}"

# Libs that must come from the host system
SKIP_PATTERN='ld-linux*|libc.so*|libm.so*|libdl.so*|librt.so*|libpthread.so*|libstdc++.so*|libgcc_s.so*|linux-vdso*|libmvec.so*|libresolv.so*|libnss_*|libnsl*'

should_skip() {
	local name="$1"
	case "$name" in
	ld-linux* | libc.so* | libm.so* | libdl.so* | librt.so* | libpthread.so* | \
		libstdc++.so* | libgcc_s.so* | linux-vdso* | libmvec.so* | libresolv.so* | \
		libnss_* | libnsl*) return 0 ;;
	esac
	return 1
}

copy_lib() {
	local src="$1"
	local basename
	basename="$(basename "$src")"
	if [ ! -f "$TARGET_LIB/$basename" ]; then
		cp -v "$src" "$TARGET_LIB/"
	fi
}

echo "=== Phase 1: Collecting ldd-resolved dependencies ==="
find "$SCAN_ROOT" -type f \( -name '*.so*' -o -executable \) -print0 |
	xargs -0 ldd 2>/dev/null |
	grep '=> /' | awk '{print $3}' | sort -u |
	while read -r lib; do
		case "$lib" in "$SCAN_ROOT"/*) continue ;; esac
		should_skip "$(basename "$lib")" && continue
		copy_lib "$lib"
	done

echo "=== Phase 2: Resolving NEEDED entries via readelf ==="
NEEDED_LIBS=$(find "$SCAN_ROOT" -type f \( -name '*.so*' -o -executable \) -print0 |
	xargs -0 readelf -d 2>/dev/null |
	grep NEEDED | sed 's/.*\[\(.*\)\]/\1/' | sort -u)

for soname in $NEEDED_LIBS; do
	[ -f "$TARGET_LIB/$soname" ] && continue
	should_skip "$soname" && continue

	found=$(find /usr/lib64 /usr/lib /usr/local/lib64 /usr/local/lib -name "$soname" 2>/dev/null | head -1)
	if [ -n "$found" ]; then
		copy_lib "$found"
	else
		echo "WARNING: $soname not found on system"
	fi
done

echo "=== Phase 3: Resolving transitive dependencies ==="
for lib in "$TARGET_LIB"/*.so*; do
	[ -f "$lib" ] || continue
	ldd "$lib" 2>/dev/null | grep '=> /' | awk '{print $3}' | while read -r dep; do
		case "$dep" in "$SCAN_ROOT"/*) continue ;; esac
		should_skip "$(basename "$dep")" && continue
		copy_lib "$dep"
	done
done

echo "=== Phase 4: Updating linker cache ==="
ldconfig -n "$TARGET_LIB"

echo "=== Summary ==="
count=$(find "$TARGET_LIB" -name '*.so*' | wc -l)
echo "Total shared libraries in $TARGET_LIB: $count"

echo "=== Checking for missing dependencies ==="
missing=$(LD_LIBRARY_PATH="$TARGET_LIB" find "$SCAN_ROOT" -name '*.so*' -exec ldd {} \; 2>/dev/null | grep "not found" | sort -u || true)
if [ -n "$missing" ]; then
	echo "MISSING LIBRARIES:"
	echo "$missing"
	exit 1
else
	echo "All dependencies satisfied."
fi
