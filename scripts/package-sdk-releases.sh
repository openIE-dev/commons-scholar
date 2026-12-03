#!/usr/bin/env bash
# Deterministic Release Packager for all 13 Commons Scholar Native SDKs & Hosted Registries (v0.71.0)
# Produces:
#   - 13 clean root-relative `.tar.gz` archives (`COPYFILE_DISABLE=1`, zero `./` prefix, zero build-cache bloat)
#   - PEP 427 pure-Python wheel (`commons_scholar-0.71.0-py3-none-any.whl`)
#   - Unified npm package tarball (`commons-scholar-0.71.0.tgz` + legacy alias `media-scholar-commons-0.71.0.tgz`)
#   - Cargo `.crate` archive (`commons-scholar-0.71.0.crate`)
#   - Go Module Proxy `.zip` (`scholar-go-v0.71.0.zip` -> `scholar.askdavidc.ai/sdk/go@v0.71.0/{go.mod,scholar.go}`)
#   - NuGet `.nupkg` & `.nuspec` (`CommonsScholar.0.71.0.nupkg`, `CommonsScholar.nuspec`)
#   - Synced embedded registry bundle (`rust/crates/commons-cli/sdk_dist/*`) for Cloud Run + GCE parity
#   - `SHA256SUMS.txt`, `manifest.json`, `release.wai` (`WAI1` binary envelope), and `../latest.json`
set -euo pipefail

export COPYFILE_DISABLE=1
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="0.71.0"
REL_ROOT="${ROOT_DIR}/rust/target/sdk-releases"
OUT_DIR="${REL_ROOT}/v${VERSION}"
EMBED_DIR="${ROOT_DIR}/rust/crates/commons-cli/sdk_dist"
rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}" "${EMBED_DIR}"

# 1. Refresh TypeScript dist/ before packaging
(cd "${ROOT_DIR}/clients/typescript" && npm run build >/dev/null)

# 2. Native unified npm tarball (`commons-scholar-0.71.0.tgz` + legacy compatibility copy)
(cd "${ROOT_DIR}/clients/typescript" && npm pack --pack-destination "${OUT_DIR}" >/dev/null 2>&1)
cp -f "${OUT_DIR}/commons-scholar-${VERSION}.tgz" "${OUT_DIR}/media-scholar-commons-${VERSION}.tgz"

# 3. Native Cargo `.crate` (`commons-scholar-0.71.0.crate`)
TARGET_ROOT="${CARGO_TARGET_DIR:-${ROOT_DIR}/rust/target}"
cargo package --offline --manifest-path "${ROOT_DIR}/rust/Cargo.toml" -p commons-scholar --allow-dirty --no-verify >/dev/null 2>&1
cp -f "${TARGET_ROOT}/package/commons-scholar-${VERSION}.crate" "${OUT_DIR}/commons-scholar-${VERSION}.crate"

# 4. Native NuGet `.nupkg` (`CommonsScholar.0.71.0.nupkg`)
if command -v dotnet >/dev/null 2>&1; then
  (cd "${ROOT_DIR}/clients/dotnet" && dotnet pack -c Release -o "${OUT_DIR}" >/dev/null && rm -rf bin obj)
fi

# 5. Deterministic 13-lang tarballs (clean paths for `zig fetch`), PEP 427 wheel, Go module zip, `.nuspec`, `manifest.json` & `release.wai`
python3 - "${ROOT_DIR}" "${OUT_DIR}" "${REL_ROOT}" "${EMBED_DIR}" "${VERSION}" <<'PY'
import base64
import gzip
import hashlib
import io
import json
import pathlib
import shutil
import struct
import sys
import tarfile
import zipfile

root_dir = pathlib.Path(sys.argv[1])
out_dir = pathlib.Path(sys.argv[2])
rel_root = pathlib.Path(sys.argv[3])
embed_dir = pathlib.Path(sys.argv[4])
version = sys.argv[5]

EXCLUDED_DIRS = {"node_modules", ".zig-cache", "zig-out", "bin", "obj", ".build", "__pycache__", "target"}
EXCLUDED_FILES = {".DS_Store"}

def build_clean_targz(src_dir: pathlib.Path, dst_path: pathlib.Path) -> None:
    buf = io.BytesIO()
    with gzip.GzipFile(filename="", mode="wb", fileobj=buf, mtime=0) as gz:
        with tarfile.open(mode="w", fileobj=gz, format=tarfile.PAX_FORMAT) as tf:
            for p in sorted(src_dir.rglob("*")):
                rel = p.relative_to(src_dir)
                if any(part in EXCLUDED_DIRS for part in rel.parts) or p.name in EXCLUDED_FILES:
                    continue
                if p.is_file():
                    raw = p.read_bytes()
                    ti = tarfile.TarInfo(name=rel.as_posix())
                    ti.size = len(raw)
                    ti.mtime = 1795824000
                    ti.mode = 0o755 if p.suffix == ".sh" else 0o644
                    ti.uid = 0
                    ti.gid = 0
                    ti.uname = ""
                    ti.gname = ""
                    tf.addfile(ti, io.BytesIO(raw))
    dst_path.write_bytes(buf.getvalue())

sdk_dirs = {
    "python": root_dir / "clients" / "python",
    "typescript": root_dir / "clients" / "typescript",
    "rust": root_dir / "rust" / "crates" / "commons-sdk",
    "go": root_dir / "clients" / "go",
    "zig": root_dir / "clients" / "zig",
    "julia": root_dir / "clients" / "julia",
    "c_cpp": root_dir / "clients" / "c_cpp",
    "swift": root_dir / "clients" / "swift",
    "dotnet": root_dir / "clients" / "dotnet",
    "jvm": root_dir / "clients" / "jvm",
    "elixir": root_dir / "clients" / "elixir",
    "r": root_dir / "clients" / "r",
    "sh": root_dir / "clients" / "sh",
}
for name, sdir in sdk_dirs.items():
    build_clean_targz(sdir, out_dir / f"commons-scholar-{name}-{version}.tar.gz")

# Build PEP 427 wheel deterministically
py_pkg = root_dir / "clients" / "python" / "commons_scholar"
dist_info = f"commons_scholar-{version}.dist-info"
whl_path = out_dir / f"commons_scholar-{version}-py3-none-any.whl"

metadata_txt = (
    "Metadata-Version: 2.1\n"
    "Name: commons-scholar\n"
    f"Version: {version}\n"
    "Summary: Zero-dependency Python SDK for Commons Scholar\n"
    "Home-page: https://scholar.askdavidc.ai/docs\n"
    "License: AGPL-3.0-or-later\n"
    "Requires-Python: >=3.10\n\n"
    + (root_dir / "clients" / "python" / "README.md").read_text(encoding="utf-8")
)
wheel_txt = (
    "Wheel-Version: 1.0\n"
    "Generator: commons-scholar-release-packager\n"
    "Root-Is-Purelib: true\n"
    "Tag: py3-none-any\n"
)

entries = [
    ("commons_scholar/__init__.py", (py_pkg / "__init__.py").read_bytes()),
    ("commons_scholar/client.py", (py_pkg / "client.py").read_bytes()),
    (f"{dist_info}/METADATA", metadata_txt.encode("utf-8")),
    (f"{dist_info}/WHEEL", wheel_txt.encode("utf-8")),
]

record_lines = []
for rel_name, data in entries:
    digest = base64.urlsafe_b64encode(hashlib.sha256(data).digest()).decode("ascii").rstrip("=")
    record_lines.append(f"{rel_name},sha256={digest},{len(data)}")
record_lines.append(f"{dist_info}/RECORD,,")
record_bytes = ("\n".join(record_lines) + "\n").encode("utf-8")
entries.append((f"{dist_info}/RECORD", record_bytes))

with zipfile.ZipFile(whl_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    for rel_name, data in entries:
        zi = zipfile.ZipInfo(rel_name, date_time=(2026, 11, 28, 0, 0, 0))
        zi.external_attr = 0o644 << 16
        zf.writestr(zi, data)

# Build spec-compliant Go Module Proxy `.zip` (`scholar.askdavidc.ai/sdk/go@v0.71.0/...`)
go_zip_path = out_dir / f"scholar-go-v{version}.zip"
go_prefix = f"scholar.askdavidc.ai/sdk/go@v{version}"
with zipfile.ZipFile(go_zip_path, "w", compression=zipfile.ZIP_DEFLATED) as gzf:
    for gfile in ["go.mod", "scholar.go"]:
        zi = zipfile.ZipInfo(f"{go_prefix}/{gfile}", date_time=(2026, 11, 28, 0, 0, 0))
        zi.external_attr = 0o644 << 16
        gzf.writestr(zi, (root_dir / "clients" / "go" / gfile).read_bytes())

# Extract `.nuspec` from `.nupkg` for NuGet v3 FlatContainer
nupkg_path = out_dir / f"CommonsScholar.{version}.nupkg"
nuspec_path = out_dir / "CommonsScholar.nuspec"
if nupkg_path.exists():
    with zipfile.ZipFile(nupkg_path, "r") as nzf:
        for nname in nzf.namelist():
            if nname.lower().endswith(".nuspec"):
                nuspec_path.write_bytes(nzf.read(nname))
                break

# Sync core registry binaries into `rust/crates/commons-cli/sdk_dist/` for stateless Cloud Run & GCE parity
jvm_sources_jar = out_dir / f"commons-scholar-{version}-sources.jar"
with zipfile.ZipFile(jvm_sources_jar, "w", compression=zipfile.ZIP_DEFLATED) as jzf:
    for jname, jbytes in [
        ("META-INF/MANIFEST.MF", f"Manifest-Version: 1.0\nImplementation-Title: commons-scholar\nImplementation-Version: {version}\n".encode("utf-8")),
        ("ai/openie/scholar/CommonsScholarClient.java", (root_dir / "clients" / "jvm" / "CommonsScholarClient.java").read_bytes()),
        ("META-INF/maven/ai.openie.scholar/commons-scholar/pom.xml", (root_dir / "clients" / "jvm" / "pom.xml").read_bytes()),
    ]:
        zi = zipfile.ZipInfo(jname, date_time=(2026, 11, 28, 0, 0, 0))
        zi.external_attr = 0o644 << 16
        jzf.writestr(zi, jbytes)

for asset_name in [
    f"commons_scholar-{version}-py3-none-any.whl",
    f"commons-scholar-{version}.tgz",
    f"commons-scholar-{version}.crate",
    f"scholar-go-v{version}.zip",
    f"CommonsScholar.{version}.nupkg",
    "CommonsScholar.nuspec",
    f"commons-scholar-zig-{version}.tar.gz",
    f"commons-scholar-{version}-sources.jar",
]:
    src_f = out_dir / asset_name
    if src_f.exists():
        shutil.copyfile(src_f, embed_dir / asset_name)

# Compute SHA-256 over all packaged binary artifacts
artifacts = []
sha_lines = []
for f in sorted(out_dir.iterdir()):
    if f.name in {"SHA256SUMS.txt", "SHA256SUMS.txt.sig", "manifest.json", "release.wai", "provenance.intoto.jsonl", "provenance.pq.intoto.jsonl", "conformance-receipt.json"} or not f.is_file():
        continue
    raw = f.read_bytes()
    h256 = hashlib.sha256(raw).hexdigest()
    sha_lines.append(f"{h256}  {f.name}")
    artifacts.append({
        "filename": f.name,
        "url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/{f.name}",
        "bytes": len(raw),
        "sha256": h256,
    })

sums_bytes = ("\n".join(sha_lines) + "\n").encode("utf-8")
(out_dir / "SHA256SUMS.txt").write_bytes(sums_bytes)

sums_sha256 = hashlib.sha256(sums_bytes).hexdigest()
manifest_obj = {
    "schema": "commons-scholar.sdk-release-manifest.v1",
    "version": version,
    "sdk_count": 13,
    "artifact_count": len(artifacts),
    "wai1_envelope_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/release.wai",
    "sha256sums_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/SHA256SUMS.txt",
    "sha256sums_digest": sums_sha256,
    "hosted_registries": {
        "pypi_simple": "https://scholar.askdavidc.ai/pypi/simple/",
        "npm_registry": "https://scholar.askdavidc.ai/npm",
        "cargo_sparse": "sparse+https://scholar.askdavidc.ai/cargo/index/",
        "go_proxy": "https://scholar.askdavidc.ai/goproxy",
        "nuget_v3": "https://scholar.askdavidc.ai/nuget/v3/index.json",
        "mcp_server_json": "https://scholar.askdavidc.ai/.well-known/mcp-server.json",
    },
    "direct_install_commands": {
        "python_pip": "pip install --extra-index-url https://scholar.askdavidc.ai/pypi/simple commons-scholar==0.71.0 (or https://scholar.askdavidc.ai/sdk-releases/v0.71.0/commons_scholar-0.71.0-py3-none-any.whl)",
        "typescript_npm": "npm install --registry https://scholar.askdavidc.ai/npm commons-scholar (or https://scholar.askdavidc.ai/sdk-releases/v0.71.0/commons-scholar-0.71.0.tgz)",
        "rust_cargo": "CARGO_REGISTRIES_SCHOLAR_INDEX=sparse+https://scholar.askdavidc.ai/cargo/index/ cargo add --registry scholar commons-scholar",
        "go_get": "GOPROXY=https://scholar.askdavidc.ai/goproxy,direct GONOSUMDB=scholar.askdavidc.ai/* go get scholar.askdavidc.ai/sdk/go@v0.71.0",
        "zig_fetch": f"zig fetch --save https://scholar.askdavidc.ai/sdk-releases/v{version}/commons-scholar-zig-{version}.tar.gz",
        "dotnet_nupkg": "dotnet add package CommonsScholar --version 0.71.0 --source https://scholar.askdavidc.ai/nuget/v3/index.json",
    },
    "artifacts": artifacts,
}
manifest_bytes = (json.dumps(manifest_obj, indent=2) + "\n").encode("utf-8")
(out_dir / "manifest.json").write_bytes(manifest_bytes)

# Mint WAI1 (`b"WAI1" + u32_le(manifest_len) + u32_le(payload_len) + manifest + payload`) envelope!
wai_header = b"WAI1" + struct.pack("<II", len(manifest_bytes), len(sums_bytes))
(out_dir / "release.wai").write_bytes(wai_header + manifest_bytes + sums_bytes)

latest_obj = {
    "latest_version": version,
    "manifest_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/manifest.json",
    "release_wai_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/release.wai",
    "artifact_count": len(artifacts),
    "sha256sums_digest": sums_sha256,
}
(rel_root / "latest.json").write_text(json.dumps(latest_obj, indent=2) + "\n", encoding="utf-8")
print(f"Packaged {len(artifacts)} v{version} artifacts + manifest.json + release.wai ({len(wai_header) + len(manifest_bytes) + len(sums_bytes)} B)")
PY

# 6. Sign release bundle with SLSA v1.0 + in-toto Statement v1 DSSE PAE Ed25519 (`provenance.intoto.jsonl` + `SHA256SUMS.txt.sig` + `public-key.json`)
COMMONS_BIN="${COMMONS_BIN:-${TARGET_ROOT}/debug/commons}"
if [[ ! -x "${COMMONS_BIN}" ]]; then
  cargo build --manifest-path "${ROOT_DIR}/rust/Cargo.toml" -p commons-cli --bin commons
fi
"${COMMONS_BIN}" sign-sdk-releases --dir "${OUT_DIR}" --version "${VERSION}"

# 7. Enrich manifest.json & latest.json with SLSA v1.0 + FIPS 204 ML-DSA-65 composite provenance URLs
python3 - "${OUT_DIR}" "${REL_ROOT}" "${VERSION}" <<'PY'
import json
import pathlib
import sys

out_dir = pathlib.Path(sys.argv[1])
rel_root = pathlib.Path(sys.argv[2])
version = sys.argv[3]

pub = json.loads((rel_root / "public-key.json").read_text(encoding="utf-8"))
extra = {
    "provenance_intoto_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/provenance.intoto.jsonl",
    "provenance_pq_intoto_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/provenance.pq.intoto.jsonl",
    "sha256sums_sig_url": f"https://scholar.askdavidc.ai/sdk-releases/v{version}/SHA256SUMS.txt.sig",
    "public_key_url": "https://scholar.askdavidc.ai/sdk-releases/public-key.json",
    "public_key_ed25519_hex": pub.get("public_key_ed25519_hex", ""),
    "key_id": pub.get("key_id", ""),
    "pq_composite_algorithm": "id-MLDSA65-Ed25519-SHA512",
}
for target in [out_dir / "manifest.json", rel_root / "latest.json"]:
    obj = json.loads(target.read_text(encoding="utf-8"))
    obj.update(extra)
    target.write_text(json.dumps(obj, indent=2) + "\n", encoding="utf-8")
PY
