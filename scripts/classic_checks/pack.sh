#!/bin/bash
# pack.sh <leveldesign tree> <output dir> [sheet_id.bin to start from]
# Runs make_sheet_id, the client sheets_packer and sheets_packer_shard on a leveldesign tree the way the
# gamedata pipeline does, and leaves the packed sheets in <output dir>/client and <output dir>/shard,
# visual_slot.tab in <output dir>/tab. Exits 1 when a tool fails or a pack is missing.
# The tree's game_elem/sheet_id.bin is rewritten by make_sheet_id: use a scratch worktree.
# Tools and code: NEL_TOOLS_DIR (the tools build's bin/Release) and RYZOM_CODE_DIR (the code checkout);
# they default to <root>/build_win32/tools/bin/Release and <root>/code when the tree is <root>/leveldesign
# of a quick start root. EXTERNALS_ENV is the externals' env_ryz.txt (its PATH line is prepended).
set -u
winpath() { (cd "$1" && (pwd -W 2>/dev/null || pwd)); }
[ -d "$1" ] || { echo "no tree $1"; exit 1; }
mkdir -p "$2" || exit 1
LD="$(winpath "$1")"; OUT="$(winpath "$2")"; SID="${3:-}"
ROOT="$(dirname "$LD")"
TOOLS="${NEL_TOOLS_DIR:-$ROOT/build_win32/tools/bin/Release}"
CODE="${RYZOM_CODE_DIR:-$ROOT/code}"
ENVFILE="${EXTERNALS_ENV:-C:/2026q4_external_v143_x64/env_ryz.txt}"
for x in make_sheet_id sheets_packer sheets_packer_shard; do
	[ -f "$TOOLS/$x.exe" ] || [ -f "$TOOLS/$x" ] || { echo "$x not found in $TOOLS: set NEL_TOOLS_DIR"; exit 1; }
done
[ -d "$CODE/ryzom/server/data_shard" ] || { echo "no code checkout at $CODE: set RYZOM_CODE_DIR"; exit 1; }
GAMEDEV="$CODE/ryzom/client/data/gamedev"
DATACOMMON="$CODE/ryzom/common/data_common"
DATASHARD="$CODE/ryzom/server/data_shard"
if [ -f "$ENVFILE" ]; then
	EXTPATH=$(sed -e 's/^PATH=//' -e 's/;*%PATH%.*$//' "$ENVFILE" | tr -d '\r')
	export PATH="$(cygpath -u -p "$EXTPATH" 2>/dev/null || echo "$EXTPATH"):$PATH"
fi
mkdir -p "$OUT/client" "$OUT/shard" "$OUT/tab" "$OUT/work"
rm -f "$OUT"/client/* "$OUT"/shard/* "$OUT"/tab/*
if [ -n "$SID" ]; then cp "$SID" "$LD/game_elem/sheet_id.bin" || exit 1; fi
cd "$OUT/work" || exit 1
"$TOOLS/make_sheet_id" "-o$LD/game_elem/sheet_id.bin" "$LD/game_elem" "$LD/game_element" "$LD/world" "$DATASHARD/mirror_sheets" > "$OUT/make_sheet_id.log" 2>&1
RC=$?; echo "make_sheet_id exit $RC"; [ $RC -eq 0 ] || exit 1
cp "$LD/game_elem/sheet_id.bin" "$OUT/sheet_id.bin"
cat > sheets_packer.cfg <<EOF
DataPath =
{
	"$LD",
	"$LD/DFN",
	"$DATACOMMON",
	"$GAMEDEV",
	"$LD/primitives",
};
WorldSheet = "ryzom.world";
PrimitivesPath = "$LD/primitives";
OutputDataPath = "$OUT/client";
LigoPrimitiveClass = "world_editor_classes.xml";
EOF
"$TOOLS/sheets_packer" > "$OUT/sheets_packer.log" 2>&1
RC=$?; echo "sheets_packer exit $RC"; [ $RC -eq 0 ] || exit 1
mv -f visual_slot.tab "$OUT/tab/visual_slot.tab" || exit 1
"$TOOLS/sheets_packer_shard" "$LD" "$LD/DFN" "$DATASHARD/mirror_sheets" "$OUT/tab" "$OUT/shard" > "$OUT/sheets_packer_shard.log" 2>&1
RC=$?; echo "sheets_packer_shard exit $RC"; [ $RC -eq 0 ] || exit 1
NC=$(ls "$OUT/client" | grep -c 'packed'); NS=$(ls "$OUT/shard" | grep -c 'packed_sheets')
echo "$NC client packs, $NS shard packs"
[ "$NC" -gt 20 ] && [ "$NS" -gt 20 ] || { echo "packs missing"; exit 1; }
