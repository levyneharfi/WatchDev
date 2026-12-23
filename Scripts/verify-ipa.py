#!/usr/bin/env python3
"""Verify WatchDev device build packaging and its optional SHA-256 sidecar."""

import argparse
import hashlib
import plistlib
import struct
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path, PurePosixPath


@dataclass(frozen=True)
class Bundle:
    path: str
    identifier: str
    platform: str
    minimum_version: str


DIAGNOSTIC = Bundle("WatchDev.app", "org.watchdev.diagnostic", "iPhoneOS", "17.0")
STANDALONE = Bundle(
    "WatchDevTestStandalone.app", "org.watchdev.test.standalone", "WatchOS", "10.0"
)
COMPANION = Bundle(
    "WatchDevTestCompanion.app", "org.watchdev.test.companion", "iPhoneOS", "17.0"
)
WEARABLE = Bundle(
    f"{COMPANION.path}/Watch/WatchDevTestWearable.app",
    f"{COMPANION.identifier}.watchkitapp",
    "WatchOS",
    "10.0",
)
VARIANTS = {
    "diagnostic": (DIAGNOSTIC,),
    "standalone": (STANDALONE,),
    "companion": (COMPANION, WEARABLE),
}
CPU_ARM64 = 0x0100000C
CPU_ARM64_32 = 0x0200000C
LC_CODE_SIGNATURE = 0x1D
LC_BUILD_VERSION = 0x32
PLATFORM_IDS = {"iPhoneOS": 2, "WatchOS": 4}
THIN_HEADERS = {
    b"\xce\xfa\xed\xfe": ("<", 28),
    b"\xfe\xed\xfa\xce": (">", 28),
    b"\xcf\xfa\xed\xfe": ("<", 32),
    b"\xfe\xed\xfa\xcf": (">", 32),
}
FAT_HEADERS = {
    b"\xca\xfe\xba\xbe": (">", "5I"),
    b"\xbe\xba\xfe\xca": ("<", "5I"),
    b"\xca\xfe\xba\xbf": (">", "IIQQII"),
    b"\xbf\xba\xfe\xca": ("<", "IIQQII"),
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def binary_slices(binary):
    magic = binary[:4]
    if magic not in FAT_HEADERS:
        yield binary
        return

    order, format_ = FAT_HEADERS[magic]
    slice_count = struct.unpack_from(f"{order}I", binary, 4)[0]
    entry_size = struct.calcsize(f"{order}{format_}")
    require(slice_count > 0, "Mach-O has no architecture slices")
    for index in range(slice_count):
        entry = struct.unpack_from(f"{order}{format_}", binary, 8 + index * entry_size)
        offset, length = entry[2:4]
        require(length and offset + length <= len(binary), "Mach-O slice is truncated")
        yield binary[offset : offset + length]


def verify_binary(binary, bundle):
    expected_platform = PLATFORM_IDS[bundle.platform]
    expected_cpu_types = (
        {CPU_ARM64} if bundle.platform == "iPhoneOS" else {CPU_ARM64, CPU_ARM64_32}
    )
    for slice_ in binary_slices(binary):
        require(slice_[:4] in THIN_HEADERS, "Executable is not a Mach-O binary")
        order, header_size = THIN_HEADERS[slice_[:4]]
        cpu, _, file_type, command_count, command_size = struct.unpack_from(
            f"{order}5I", slice_, 4
        )
        require(cpu in expected_cpu_types, "Executable uses an unexpected architecture")
        require(file_type == 2, "Mach-O is not an executable")
        end = header_size + command_size
        require(end <= len(slice_), "Mach-O load commands are truncated")
        offset = header_size
        platforms = set()
        for _ in range(command_count):
            require(offset + 8 <= end, "Mach-O load command header is truncated")
            command, size = struct.unpack_from(f"{order}2I", slice_, offset)
            require(size >= 8 and offset + size <= end, "Invalid Mach-O load command size")
            require(command != LC_CODE_SIGNATURE, "Executable has a code signature")
            if command == LC_BUILD_VERSION:
                require(size >= 24, "Invalid Mach-O build version command")
                platforms.add(struct.unpack_from(f"{order}I", slice_, offset + 8)[0])
            offset += size
        require(offset == end, "Mach-O load command size mismatch")
        require(platforms == {expected_platform}, f"Executable platform must be {bundle.platform}")


def verify_bundle(archive, bundle):
    prefix = f"Payload/{bundle.path}"
    info = plistlib.loads(archive.read(f"{prefix}/Info.plist"))
    require(info.get("CFBundlePackageType") == "APPL", f"{prefix} is not an app bundle")
    require(info.get("CFBundleIdentifier") == bundle.identifier, f"Unexpected bundle ID in {prefix}")
    require(
        info.get("CFBundleSupportedPlatforms") == [bundle.platform],
        f"Unexpected supported platforms in {prefix}",
    )
    require(
        info.get("MinimumOSVersion") == bundle.minimum_version,
        f"Expected minimum OS {bundle.minimum_version} in {prefix}",
    )
    executable = info["CFBundleExecutable"]
    require(executable and "/" not in executable, f"Invalid executable name in {prefix}")
    try:
        verify_binary(archive.read(f"{prefix}/{executable}"), bundle)
    except ValueError as exc:
        raise ValueError(f"{prefix}/{executable}: {exc}") from exc
    return info


def verify_archive(path, variant):
    bundles = VARIANTS[variant]
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        require(len(names) == len(set(names)), "Archive has duplicate entries")
        expected_prefix = f"Payload/{bundles[0].path}/"
        require(
            all(name == "Payload/" or name.startswith(expected_prefix) for name in names),
            f"Archive must contain one root application at {expected_prefix}",
        )
        forbidden = {"_CodeSignature", "embedded.mobileprovision", "embedded.provisionprofile"}
        require(
            all(not (set(PurePosixPath(name).parts) & forbidden) for name in names),
            "Archive includes signing or provisioning metadata",
        )
        require(archive.testzip() is None, "Archive integrity check failed")
        manifests = [verify_bundle(archive, bundle) for bundle in bundles]
        app_plists = {name for name in names if name.endswith(".app/Info.plist")}
        require(
            app_plists == {f"Payload/{bundle.path}/Info.plist" for bundle in bundles},
            "Archive has unexpected app bundles",
        )
        if variant == "standalone":
            require(manifests[0].get("WKWatchOnly") is True, "Missing watch-only app flag")
        if variant == "companion":
            require(
                manifests[1].get("WKCompanionAppBundleIdentifier") == COMPANION.identifier,
                "Watch app companion identifier does not match the host",
            )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ipa", type=Path)
    parser.add_argument("--variant", choices=VARIANTS, default="diagnostic")
    parser.add_argument("--sha256-file", type=Path)
    args = parser.parse_args()
    try:
        digest = hashlib.sha256(args.ipa.read_bytes()).hexdigest()
        if args.sha256_file:
            entries = args.sha256_file.read_text(encoding="utf-8").split()
            require(entries == [digest, args.ipa.name], "SHA-256 sidecar does not match IPA")
        verify_archive(args.ipa, args.variant)
    except (OSError, KeyError, ValueError, TypeError, struct.error, zipfile.BadZipFile) as exc:
        print(f"IPA verification failed: {exc}", file=sys.stderr)
        return 1
    print(f"Verified unsigned {args.variant} IPA: {args.ipa.name}")
    print(f"{digest}  {args.ipa.name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
