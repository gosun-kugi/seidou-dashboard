#!/usr/bin/env bash
# 伸銅品ダッシュボード（GitHub Pages）へ最新CSVを反映してpushする
set -euo pipefail
SRC="$HOME/workspace/your_files/seidou_shindo"
cd "$HOME/workspace/seidou_pages"
cp "$SRC/shindo_monthly_wide.csv" data/
cp "$SRC/shindo_items.csv" data/
python3 - <<'EOF'
import csv, json
items = list(csv.DictReader(open('data/shindo_items.csv', encoding='utf-8-sig')))
out = [{k: i[k] for k in ('section','item_code','item_name','measure_code','measure_name','unit','first_yyyymm','last_yyyymm','era_notes')} for i in items]
json.dump(out, open('data/items.json','w',encoding='utf-8'), ensure_ascii=False)
EOF
if git diff --quiet && git diff --cached --quiet; then
  echo "GitHub Pages: no changes"
  exit 0
fi
git add -A
git -c user.name='Muse' -c user.email='noreply@muse.dev' commit -q -m "データ更新 $(date +%Y-%m-%d)"
git push -q origin main
echo "GitHub Pages published: https://gosun-kugi.github.io/seidou-dashboard/"
