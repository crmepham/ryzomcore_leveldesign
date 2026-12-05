#!/usr/bin/env python3
"""Compile encyclopedia rite mission sources into the giver NPC primitives.

usage: compile_rite.py R_05_15 [R_xx_yy ...]     (or a rite_AA_TT_name.primitive file name)

Runs ryzom_mission_compiler.exe on every primitives/_unpublished_/missions/rites/rite_AA_TT_*.primitive
of the rite. The compiler edits the giver primitive (giver_primitive in the source) in place and writes
rite_AA_TT_name_wk.txt (phrases), which is copied to translation/work/phrases/rites/.
Prints one line per source file: OK / FAIL <reason>.
"""
import glob, os, re, shutil, subprocess, sys, tempfile

ROOT = os.environ.get("RC_ROOT", r"E:\ryzomcore_next")
LD = os.path.join(ROOT, "leveldesign")
EXE = os.path.join(ROOT, r"build_win32\tools\bin\Release\ryzom_mission_compiler.exe")
LIGO = os.path.join(ROOT, r"code\ryzom\common\data_leveldesign\leveldesign\world_editor_files\world_editor_classes.xml")
DLLS = os.path.join(ROOT, r"pipeline\install\exedll_win64_lib")  # libxml2.dll etc
SRC = os.path.join(LD, r"primitives\_unpublished_\missions\rites")
PHR = os.path.join(LD, r"translation\work\phrases\rites")


def compile_file(src):
    name = os.path.basename(src)
    work = tempfile.mkdtemp(prefix="rite_")
    shutil.copy(src, os.path.join(work, name))
    env = dict(os.environ, RYZOM_LEVELDESIGN=LD, PATH=DLLS + os.pathsep + os.environ["PATH"])
    p = subprocess.run([EXE, LIGO, name], cwd=work, env=env, capture_output=True, text=True,
                       encoding="latin-1", timeout=300)
    out = p.stdout + p.stderr
    bad = [l for l in out.splitlines()
           if re.match(r"(WRN|ERR|AST)\b", l.strip()) and "path.cpp" not in l and "CF: Adding" not in l]
    if p.returncode != 0 or bad or "Found 0 mission tree" in out:
        shutil.rmtree(work, ignore_errors=True)
        return False, (bad[:3] or ["rc=%d" % p.returncode, out[-300:]])
    wk = os.path.join(work, name.replace(".primitive", "_wk.txt"))
    if os.path.exists(wk):
        shutil.copy(wk, os.path.join(PHR, os.path.basename(wk)))
    shutil.rmtree(work, ignore_errors=True)
    return True, []


def main():
    for a in sys.argv[1:]:
        files = [a] if a.endswith(".primitive") else sorted(glob.glob(os.path.join(SRC, "rite_%s_*.primitive" % a[2:])))
        files = [f if os.path.isabs(f) else os.path.join(SRC, f) for f in files]
        if not files:
            print(a, "FAIL no source file")
        for f in files:
            ok, why = compile_file(f)
            print(a, os.path.basename(f), "OK" if ok else "FAIL " + " | ".join(w.strip()[:300] for w in why))


if __name__ == "__main__":
    main()
