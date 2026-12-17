#!/usr/bin/env bash
# Inspect selected TKP-SELLER domain model classes with REA CLI.
set -u
export JAVA_HOME='C:/Program Files/Java/jdk-26.0.1'
export PATH="$JAVA_HOME/bin:$PATH"
export REA_JADX_HEAP_MIB=6144
export REA_JADX_OPERATION_TIMEOUT_MS=1800000

R="C:/CODES/Campus-Project/TAB/lokara/reverse-engineering-anything"
APK="$R/00-reference-apks/tokopedia-seller/extracted/11.3.1/apk-splits/com.tiktokshop.seller.apk"
OUT="$R/09-evidence/raw/tokopedia-seller/classes"
mkdir -p "$OUT"

classes=(
  "product.data.SKU"
  "product.data.Product"
  "product.data.Price"
  "trade.data.OrderDetailResponse"
  "fulfillment.data.Package"
  "fulfillment.data.LogisticDetail"
  "reverse.data.ReverseSubmitDetail"
)

for c in "${classes[@]}"; do
  out="$OUT/${c//\//_}.json"
  if [[ -s "$out" ]] && grep -q '"operation"' "$out"; then
    echo "SKIP $c"
    continue
  fi
  echo "RUN  $c"
  rea inspect-android-class "$APK" "$c" --format json > "$out" 2>"$OUT/.stderr"
  echo "DONE $c rc=$?"
done
