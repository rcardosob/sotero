#!/usr/bin/env python3
"""Validate Sotero skill metadata, links, release archive, and Lean pilot."""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL_DIR = ROOT / "sotero"
DIST_DIR = ROOT / "dist"
PILOT_DIR = ROOT / "examples" / "weighted-index"

ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
EXPECTED_OBLIGATIONS = [
    "WeightedIndex.p1",
    "WeightedIndex.p2",
    "WeightedIndex.p3",
    "WeightedIndex.p4",
    "WeightedIndex.p5",
    "WeightedIndex.w1",
]
EXPECTED_ZIP_FILES = {
    "LICENSE",
    "sotero/SKILL.md",
    "sotero/assets/specification-template.md",
    "sotero/references/lean-verification.md",
    "sotero/references/preflight.md",
}


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def parse_skill_frontmatter(skill_md: Path) -> dict[str, str]:
    text = skill_md.read_text(encoding="utf-8")
    m = re.match(r"^---\r?\n(.*?)\r?\n---\r?\n", text, re.DOTALL)
    if not m:
        raise ValueError(f"Missing YAML frontmatter in {skill_md}")
    fm = m.group(1)

    name_m = re.search(r"^name:\s*(\S+)\s*$", fm, re.MULTILINE)
    version_m = re.search(r'^\s+version:\s*"?([^"\r\n]+)"?\s*$', fm, re.MULTILINE)
    desc_present = bool(re.search(r"^description:\s*.+", fm, re.MULTILINE))
    if not name_m:
        raise ValueError("Frontmatter missing 'name'")
    if not desc_present:
        raise ValueError("Frontmatter missing 'description'")
    if not version_m:
        raise ValueError("Frontmatter missing 'metadata.version'")

    return {
        "name": name_m.group(1).strip(),
        "version": version_m.group(1).strip(),
    }


def validate_skill_structure() -> str:
    skill_md = SKILL_DIR / "SKILL.md"
    if not skill_md.is_file():
        raise FileNotFoundError(f"Missing {skill_md}")

    meta = parse_skill_frontmatter(skill_md)
    if meta["name"] != "sotero":
        raise ValueError(f"Expected skill name 'sotero', got {meta['name']!r}")
    version = meta["version"]
    if not re.match(r"^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$", version):
        raise ValueError(f"Invalid metadata.version: {version!r}")

    for required in ("LICENSE", "CHANGELOG.md"):
        if not (ROOT / required).is_file():
            raise FileNotFoundError(f"Missing required root file: {required}")

    link_re = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
    for md_file in sorted(SKILL_DIR.rglob("*.md")):
        content = md_file.read_text(encoding="utf-8")
        for match in link_re.finditer(content):
            target = match.group(1).strip()
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            target_path = target.split("#", 1)[0]
            resolved = (md_file.parent / target_path).resolve()
            if not resolved.exists():
                raise FileNotFoundError(
                    f"Broken relative link in {md_file.relative_to(ROOT)}: {target}"
                )

    print(f"Skill structure valid (name={meta['name']}, version={version}).")
    return version


def release_paths(version: str) -> tuple[Path, Path]:
    zip_name = f"sotero-v{version}.zip"
    return DIST_DIR / zip_name, DIST_DIR / f"{zip_name}.sha256"


def build_zip(version: str) -> None:
    DIST_DIR.mkdir(parents=True, exist_ok=True)
    zip_path, sha_path = release_paths(version)

    entries: list[tuple[str, Path]] = [("LICENSE", ROOT / "LICENSE")]
    for src in sorted(SKILL_DIR.rglob("*")):
        if src.is_file():
            arcname = f"sotero/{src.relative_to(SKILL_DIR).as_posix()}"
            entries.append((arcname, src))
    entries.sort(key=lambda item: item[0])

    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for arcname, src in entries:
            info = zipfile.ZipInfo(arcname, date_time=(2026, 12, 8, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            zf.writestr(info, src.read_bytes().replace(b"\r\n", b"\n"))

    digest = sha256_file(zip_path)
    sha_path.write_text(f"{digest}  {zip_path.name}\n", encoding="utf-8")
    print(f"Built {zip_path.relative_to(ROOT)} (sha256={digest}).")


def check_zip(version: str) -> None:
    zip_path, sha_path = release_paths(version)
    if not zip_path.is_file():
        raise FileNotFoundError(f"Missing release archive: {zip_path}")
    if not sha_path.is_file():
        raise FileNotFoundError(f"Missing SHA-256 file: {sha_path}")

    sha_line = sha_path.read_text(encoding="utf-8").strip()
    parts = sha_line.split()
    if len(parts) != 2 or parts[1] != zip_path.name:
        raise ValueError(f"Unexpected .sha256 format in {sha_path}: {sha_line!r}")

    actual_digest = sha256_file(zip_path)
    if parts[0].lower() != actual_digest.lower():
        raise ValueError(
            f"SHA-256 mismatch for {zip_path.name}: expected {parts[0]}, got {actual_digest}"
        )

    with zipfile.ZipFile(zip_path, "r") as zf:
        names = zf.namelist()
        for name in names:
            if "\\" in name or name.startswith("/") or ".." in Path(name).parts:
                raise ValueError(f"Invalid archive entry path: {name!r}")
        if set(names) != EXPECTED_ZIP_FILES:
            raise ValueError(
                f"Archive entries mismatch.\nExpected: {sorted(EXPECTED_ZIP_FILES)}\nActual:   {sorted(names)}"
            )

        with tempfile.TemporaryDirectory(prefix="sotero-check-") as tmp:
            zf.extractall(tmp)
            tmp_root = Path(tmp)
            for rel in sorted(EXPECTED_ZIP_FILES):
                extracted = tmp_root / rel
                source = ROOT / rel
                expected_bytes = source.read_bytes().replace(b"\r\n", b"\n")
                if sha256_bytes(extracted.read_bytes()) != sha256_bytes(expected_bytes):
                    raise ValueError(f"Content mismatch between ZIP and repo for {rel}")

    print(f"Release archive verified ({zip_path.name}, sha256={actual_digest}).")


def find_lake() -> str:
    found = shutil.which("lake")
    if found:
        return found
    elan_bin = Path.home() / ".elan" / "bin" / ("lake.exe" if os.name == "nt" else "lake")
    if elan_bin.is_file():
        return str(elan_bin)
    raise FileNotFoundError("Could not locate 'lake' on PATH or in ~/.elan/bin.")


def run_cmd(cmd: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True, encoding="utf-8", errors="replace")


def parse_axioms(output: str) -> dict[str, set[str]]:
    pattern = re.compile(r"'([^']+)' depends on axioms: \[([^\]]*)\]")
    result: dict[str, set[str]] = {}
    for match in pattern.finditer(output):
        decl = match.group(1).strip()
        raw_axioms = match.group(2).strip()
        axioms = {a.strip() for a in raw_axioms.split(",") if a.strip()} if raw_axioms else set()
        result[decl] = axioms
    return result


def check_pilot() -> None:
    lake = find_lake()

    for label, cmd in (
        ("Smoke.lean", [lake, "env", "lean", "Smoke.lean"]),
        ("lake build", [lake, "build"]),
        ("WeightedIndex/Specification.lean", [lake, "env", "lean", "WeightedIndex/Specification.lean"]),
    ):
        res = run_cmd(cmd, PILOT_DIR)
        if res.returncode != 0:
            raise RuntimeError(f"{label} failed (exit {res.returncode}):\n{res.stdout}\n{res.stderr}")
        print(f"PASS: {label}")

    audit = run_cmd([lake, "env", "lean", "WeightedIndex/Audit.lean"], PILOT_DIR)
    if audit.returncode != 0:
        raise RuntimeError(f"Audit.lean failed (exit {audit.returncode}):\n{audit.stdout}\n{audit.stderr}")
    combined_audit = audit.stdout + "\n" + audit.stderr
    axioms_map = parse_axioms(combined_audit)
    for decl in EXPECTED_OBLIGATIONS:
        if decl not in axioms_map:
            raise AssertionError(f"Missing axiom report for {decl} in Audit.lean output:\n{combined_audit}")
        disallowed = axioms_map[decl] - ALLOWED_AXIOMS
        if disallowed:
            raise AssertionError(f"{decl} uses disallowed axioms: {sorted(disallowed)}")
    print("PASS: WeightedIndex/Audit.lean (all 6 declarations use only standard axioms)")

    neg_cases = [
        ("cases/N1.lean", 0, "NegativeCases.N1.counterexample", "standard"),
        ("cases/N2.lean", 0, "NegativeCases.N2.inconsistent", "standard"),
        ("cases/N3.lean", 0, "NegativeCases.N3.inherited", "sorryAx"),
        ("cases/N4.lean", 0, "NegativeCases.N4.dependsOnUnapproved", "unapproved"),
        ("cases/N5Statement.lean", 1, None, None),
        ("cases/N5Definition.lean", 1, None, None),
    ]
    for file_rel, expected_exit, decl, expectation in neg_cases:
        res = run_cmd([lake, "env", "lean", file_rel], PILOT_DIR)
        if expected_exit == 0 and res.returncode != 0:
            raise RuntimeError(f"{file_rel} failed unexpectedly:\n{res.stdout}\n{res.stderr}")
        if expected_exit != 0 and res.returncode == 0:
            raise AssertionError(f"{file_rel} succeeded when non-zero exit was expected")
        if decl and expectation:
            parsed = parse_axioms(res.stdout + "\n" + res.stderr)
            if decl not in parsed:
                raise AssertionError(f"Missing axiom output for {decl} in {file_rel}")
            if expectation == "standard" and (parsed[decl] - ALLOWED_AXIOMS):
                raise AssertionError(f"{decl} had unexpected axioms: {sorted(parsed[decl])}")
            if expectation in ("sorryAx", "unapproved") and expectation not in parsed[decl]:
                raise AssertionError(f"Expected {expectation} in {decl}, got {sorted(parsed[decl])}")
        print(f"PASS: {file_rel} (exit={res.returncode})")

    manifest_diff = run_cmd(["git", "diff", "--exit-code", "examples/weighted-index/lake-manifest.json"], ROOT)
    if manifest_diff.returncode != 0:
        raise AssertionError("examples/weighted-index/lake-manifest.json was modified!")
    print("PASS: lake-manifest.json unchanged")


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Sotero release artifacts and Lean pilot.")
    parser.add_argument("--build-zip", action="store_true", help="Build dist/sotero-v<version>.zip and .sha256")
    parser.add_argument("--check-zip", action="store_true", help="Verify dist/sotero-v<version>.zip and .sha256")
    parser.add_argument("--check-pilot", action="store_true", help="Verify Lean pilot and negative controls")
    args = parser.parse_args()

    version = validate_skill_structure()
    if args.build_zip:
        build_zip(version)
    if args.check_zip:
        check_zip(version)
    if args.check_pilot:
        check_pilot()
    return 0


if __name__ == "__main__":
    sys.exit(main())
