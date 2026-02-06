#!/bin/bash
set -e

ZETTEL="$HOME/zettelkasten"
GARDEN="$HOME/Documents/writeahead-garden"
CONTENT="$GARDEN/content"

rm -rf "$CONTENT"/*

# MOC as index page
cp "$ZETTEL/4-project/WriteAhead Sprint 4 工程分析報告.md" "$CONTENT/index.md"

# --- All project notes (SCRUM User Story analyses) ---
PROJECT_NOTES=(
  "SCRUM-36 前台數據頁實作分析"
  "SCRUM-43 後台數據監控與管理實作分析"
  "SCRUM-49 後台操作紀錄實作分析"
  "SCRUM-67 核心數據抽取實作分析"
  "SCRUM-68 圖表數據抽取實作分析"
  "SCRUM-251 批閱點數實作分析"
)
for note in "${PROJECT_NOTES[@]}"; do
  src="$ZETTEL/4-project/$note.md"
  [ -f "$src" ] && cp "$src" "$CONTENT/$note.md"
done

# --- Strip broken wikilinks (links without pages in this garden) ---
VALID_TARGETS=()
for f in "$CONTENT"/*.md; do
  name="$(basename "$f" .md)"
  VALID_TARGETS+=("$name")
done

for f in "$CONTENT"/*.md; do
  perl -pi -e '
    my @valid = split /\n/, q{'"$(printf '%s\n' "${VALID_TARGETS[@]}")"'};
    my %ok = map { $_ => 1 } @valid;
    # [[target|alias]] form
    s/\[\[([^\]|]+)\|([^\]]+)\]\]/exists $ok{$1} ? "[[$1|$2]]" : "$2"/ge;
    # [[target]] form (no alias) — skip image embeds ![[...]]
    s/(?<!!)\[\[([^\]|]+)\]\]/exists $ok{$1} ? "[[$1]]" : "$1"/ge;
  ' "$f"
done

echo "Synced and cleaned: $(ls "$CONTENT"/*.md | wc -l) files"
