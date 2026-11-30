#!/usr/bin/env bash
# 用 .env 里的豆包 key，逐个试火山方舟当前列出的生图模型，告诉你哪个能用。
# 每个能用的模型会真实生成 1 张小图（按张计费，几分到几毛钱）。
set -euo pipefail
cd "$(dirname "$0")"
KEY=$(grep -E '^DOUBAO_API_KEY=' .env | cut -d= -f2-)
[ -n "$KEY" ] || { echo "先在 .env 里填 DOUBAO_API_KEY"; exit 1; }
B=https://ark.cn-beijing.volces.com/api/v3
ids=$(curl -s "$B/models" -H "Authorization: Bearer $KEY" | python3 -c "import json,sys; print('\n'.join(x['id'] for x in json.load(sys.stdin).get('data',[]) if 'seedream' in x['id']))")
[ -n "$ids" ] || { echo "没列出任何生图模型，检查 key 是否正确"; exit 1; }
for m in $ids; do
  code=$(curl -s -o /tmp/bs_check.json -w '%{http_code}' "$B/images/generations" -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
    -d "{\"model\":\"$m\",\"prompt\":\"测试\",\"size\":\"2K\",\"response_format\":\"url\"}")
  if [ "$code" = 200 ]; then echo "能用   $m"; else echo "不能用 $m  ($(python3 -c "import json; print((json.load(open('/tmp/bs_check.json')).get('error') or {}).get('code'))"))"; fi
done
rm -f /tmp/bs_check.json
echo "把能用的型号（建议 5.0 及以上）填进 .env 的 IMAGE_MODEL，然后 docker compose up -d --force-recreate backend"
