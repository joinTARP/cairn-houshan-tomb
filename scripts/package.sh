#!/usr/bin/env bash
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

# 只打包提交中的内容，避免夹带本地草稿和未跟踪素材。
if git ls-tree -r HEAD -- module LICENSE | grep -E '^(120000|160000) '; then
  echo '模组包不支持符号链接或子模块' >&2
  exit 1
fi
git archive HEAD -- module LICENSE | tar -xf - -C "$stage"
repo=${GITHUB_REPOSITORY:-}
if [[ -z "$repo" ]]; then
  remote=$(git remote get-url origin 2>/dev/null || true)
  if [[ "$remote" =~ github.com[:/]([^/]+/[^/]+)$ ]]; then
    repo=${BASH_REMATCH[1]%.git}
  else
    repo="local/$(basename "$PWD")"
  fi
fi
export GITHUB_REPOSITORY="$repo"
tag=$("${PYTHON:-python3}" - "$stage" "${1:-}" <<'PY'
import json, os, pathlib, re, sys

root = pathlib.Path(sys.argv[1])
repo = os.environ["GITHUB_REPOSITORY"]
if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9-]{0,38}/(?!\.+$)[A-Za-z0-9_.-]{1,100}", repo):
    sys.exit("请设置 GITHUB_REPOSITORY 为 owner/repo")
configs = [root / "module" / f"module.{ext}" for ext in ("json", "toml")]
files = [path for path in configs if path.is_file()]
if len(files) != 1:
    sys.exit("请保留一个 module.json 或 module.toml")
config = files[0]
if config.suffix == ".toml":
    import tomllib
    version = tomllib.loads(config.read_text("utf-8"))["version"]
else:
    version = json.loads(config.read_text("utf-8"))["version"]
tag = f"v{version}"
if len(tag) > 33 or not re.fullmatch(r"v(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", tag):
    sys.exit("模组版本须为 X.Y.Z")
if sys.argv[2] and sys.argv[2] != tag:
    sys.exit(f"发布标签与模组版本不符，应为 {tag}")
manifest = {"formatVersion": 1, "id": repo, "version": version}
(root / "manifest.json").write_text(json.dumps(manifest) + "\n", encoding="utf-8")
print(tag)
PY
)
name="${repo##*/}-$tag.tarp"
mkdir -p dist
export COPYFILE_DISABLE=1
tar --format=pax -C "$stage" -cf - manifest.json module LICENSE | zstd -3 -q -o "$stage/$name"
mkdir "$stage/check"
zstd -dc "$stage/$name" | tar -xf - -C "$stage/check"
diff -r "$stage/module" "$stage/check/module"
cmp "$stage/manifest.json" "$stage/check/manifest.json"
mv "$stage/$name" dist/
cd dist
shasum -a 256 "$name" > "$name.sha256"
shasum -a 256 -c "$name.sha256"
