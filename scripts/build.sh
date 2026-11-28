set -euo pipefail

cd "$(dirname "$0")/.."
shiroa_binary="${1:-./shiroa}"
test -x "$shiroa_binary"

mkdir -p .build-check assets/fonts
if [ ! -s .build-check/charter-font-assets.tar.gz ]; then
  curl --fail --location --silent --show-error \
    https://github.com/Myriad-Dreamin/shiroa/releases/download/v0.1.0/charter-font-assets.tar.gz \
    --output .build-check/charter-font-assets.tar.gz.download
  mv .build-check/charter-font-assets.tar.gz.download .build-check/charter-font-assets.tar.gz
fi
tar -xzf .build-check/charter-font-assets.tar.gz -C assets/fonts
if [ ! -s .build-check/source-han-serif-font-assets.tar.gz ]; then
  curl --fail --location --silent --show-error \
    https://github.com/Myriad-Dreamin/shiroa/releases/download/v0.1.5/source-han-serif-font-assets.tar.gz \
    --output .build-check/source-han-serif-font-assets.tar.gz.download
  mv .build-check/source-han-serif-font-assets.tar.gz.download .build-check/source-han-serif-font-assets.tar.gz
fi
tar -xzf .build-check/source-han-serif-font-assets.tar.gz -C assets/fonts

for weight in Regular Bold; do
  font="SourceHanSansCN-$weight.otf"
  if [ ! -s "assets/fonts/$font" ]; then
    curl --fail --location --silent --show-error \
      "https://raw.githubusercontent.com/adobe-fonts/source-han-sans/2.005R/SubsetOTF/CN/$font" \
      --output ".build-check/$font.download"
    mv ".build-check/$font.download" "assets/fonts/$font"
  fi
done

"$shiroa_binary" build --mode static-html --path-to-root / --font-path assets/fonts
cp templates/reader.css templates/chapter-tree.js book/internal/
# 已有课程书签继续使用当前的课程入口。
cp "book/2025fall/气象统计实习报告一.html" "book/2025fall/气象统计.html"
test -s book/index.html
test -s book/internal/typst_ts_renderer_bg.wasm
