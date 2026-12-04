# Ryzom Classic leveldesign as a downstream of core4

This repository holds the Ryzom Classic leveldesign: the original game's world, missions, creatures,
items and balancing. It follows the arrangement of the core4 leveldesign (`ryzomcore4_leveldesign`,
branch `core4`): the same folders, the same base (parent) sheet hierarchy, the same workspace and DFN,
so that it builds on the core4 pipeline and runs on a core4 shard. The EGS gameplay settings come
with the leveldesign (`shard/egs/entities_game_service_gameplay.cfg`), here with classic's values,
among them `ApplyAverageDodgeFactor = 1`, which the original creature sheets count on. A client built
with `WITH_RYZOM_CLASSIC` shows the classic login screen.
With the merge of core4 0bac96bf it becomes a downstream branch of core4: core4 fixes and
translations come in with `git merge`.

## What classic keeps of its own

- The sheet values: classic balancing, never core4's. Where core4 generates a sheet of the same name
  (bricks, phrases, plans, items, creatures), the classic file sits at the same path with classic
  values. Core4's new parent sheets exist here with the values most classic sheets below them share.
- The EGS gameplay settings, `shard/egs/entities_game_service_gameplay.cfg`: the values of the shard
  configuration before core4's 2021 rebalance (the 2014 one): the weapon damage table (`MinDamage` 27,
  `DamageStep` 1), regen, team XP, the physical characteristics at their code defaults,
  `ApplyAverageDodgeFactor = 1`, PvP challenges off, no Ring loot or XP.
- The primitives (world, missions, NPCs; `primitives.cfg` keeps the episode 2 island regions commented
  out), shard/ (named items, reserved names), r2_scenarios/, game_elem/createperso (starting roles),
  game_elem/mission, deposits, loot tables, outposts.
- Classic sheets core4 does not have, under core4's folder names where a folder exists for their
  kind; a few classic folders stay as they were (game_elem/fx(tmp), game_elem/items, saibrick,
  saiphrase).
- In the role of a 3d set, armor set, ecosystem or raw material parent, a classic sheet keeps its
  classic parent where core4 chose another. The generic 3d sets keep their names (`fyhc3`, core4
  `_fyhc3`): the classic primitives use them as NPC sheets.
- Translations: core4's texts, with classic's own entries (the loading screen texts, "The Saga of Ryzom
  Classic"); the TCM and Kitin Lair texts are classic's, incomplete pending their design review.
- Left out on purpose: core4's sample content (the Barkdell rite, Tryker Story 4; the welcomer texts
  of the core4 newbieland; the Ring terminals core4 placed in Silan and the newbie towns), core4's
  sheet generators (scripts/generate_core4_sheets, generate_r2_sheets, raw_material_tables: they own
  sheet folders and would overwrite classic sheets), core4-only sheets. The rite and welcomer texts
  were taken out of the translation files by phrase id.

## The merge of core4 0bac96bf

It was made with `git merge -s ours`: the tree stayed classic's, and every core4 change up to 0bac96bf
counts as merged, so none of them arrives by a later merge. Before it, classic took from core4: the
workspace, common/, the translations, scripts/translation_tools and mission_checks, the layout,
Jan's 2021 craft plan names (`<family number>_<item>`, matched by the item crafted), and these fixes:
fx objects without collision (`_parent_fx`, the goo insect cloud), the fire base collision, the
alias of `region_r2.primitive`. Left as classic has them: core4's balancing and generated content,
the episode 2 island regions in `primitives.cfg`.

## Merging core4

1. `git fetch <core4 leveldesign> core4` and `git merge FETCH_HEAD`.
2. Conflicts:
   - modify/delete on files classic does not have (generated sheets, core4 primitives, generators):
     keep them deleted unless the change is wanted in classic;
   - content conflicts in sheets both trees have: keep the classic values; take a core4 change only
     when it is a fix that applies to classic;
   - `game_elem/sheet_id.bin` is binary: keep classic's (`git checkout --ours`), let the pipeline's
     sheet_id step (or pack.sh) add the new names, and commit the result;
   - translation files: take core4's text, keep classic's own entries; afterwards run
     `scripts/translation_tools/check_hashes.py translation`.
3. What merges without a conflict needs a look too:
   - files core4 adds: `git diff --name-status --diff-filter=AR HEAD^1 HEAD` lists them (new
     generated sheets, sample primitives, new lines in primitives.cfg or file_index.cfg);
   - a core4 hunk in a sheet that does not overlap a classic change: check every merge with the pack
     comparison below; every difference must be a change you meant to take;
   - a core4 change in `shard/egs/entities_game_service_gameplay.cfg` on a line classic left alone
     changes a game rule of classic too: take it only when it applies to classic.
4. Known traps:
   - some core4-named parents cover more sheets in classic than in core4 (the ecosystem parents of the
     kitins, `_kitikil_pr` 155 creatures against 35; armor sets such as `_medium_*`): a core4 edit to
     one of them reaches classic creatures of other ecosystems;
   - core4 edits to its `_` 3d sets come as modify/delete conflicts beside the classic sets;
   - a core4 regeneration of a generated folder (npc/ring, sbrick, sphrase, raw materials) touches
     hundreds of files at once;
   - file aliases (`primitives/file_index.cfg`): classic uses 1 to 810 and 812, core4 811 to 822; give
     new classic primitives numbers from a range core4 does not use.

## Pack comparison

`pack.sh <leveldesign tree> <output dir> [sheet_id.bin]` runs `make_sheet_id`, the client
`sheets_packer` and `sheets_packer_shard` on a tree, as the gamedata pipeline does. It rewrites the
tree's `game_elem/sheet_id.bin`, so use a scratch worktree, and give it the tools and the code:
`NEL_TOOLS_DIR` (the tools build's `bin/Release`, in a quick start root `build_win32/tools/bin/Release`)
and `RYZOM_CODE_DIR` (the code checkout, `code`); `EXTERNALS_ENV` points at the externals'
`env_ryz.txt`. `compare_packs.py <a> <b>` compares the containers of every packed file byte for byte
(the dependency block of file names and dates skipped) and `visual_slot.tab`.

To check a merge: make worktrees of the classic commit before the merge and of the merge commit, pack
the first, pack the second with the first one's `sheet_id.bin`, and compare.

Uninitialized members make four files differ between two packs of the same tree: the client
`lmconts.packed` (`IPrimitive::_ChildId` of default-built zones) and `continent.packed_sheets`, and
one byte each in the shard `ais.packed_sheets` and `egs_outpost_building.packed_sheets`.
`compare_packs.py` lists those as noise with their offsets; anything else is a real difference.
To see which sheets a shard difference comes from, turn both packs into text with the tools build's
`sheets_dump_shard <file.packed_sheets> <out.txt> <folder holding sheet_id.bin>` and diff them.

Bricks keep their own file name as text in the shard pack, and `IndexInFamily` and `Level` of a brick
default to the number at the end of its file name: a renamed brick changes the packs, and a renamed
brick that relies on that default needs the number written out.
