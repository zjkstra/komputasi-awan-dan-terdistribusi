#!/usr/bin/env bash
# Verifikasi aplikasi live Anggota 3 (Tugas 12).
#
#   bash bukti/anggota3-uji-live.sh
#   URL=https://nama-lain.onrender.com bash bukti/anggota3-uji-live.sh
#
# Hasil: bukti/anggota3-uji-live.log, bukti/anggota3-live-index.png,
# bukti/anggota3-live-health.png.
#
# Yang dicek: halaman / dan /health lewat HTTPS, isi JSON /health,
# redirect HTTP -> HTTPS, sertifikat TLS (penerbit, masa berlaku, kecocokan
# nama host), header yang menunjukkan gunicorn berjalan di belakang proxy
# platform, 404 untuk path yang tidak ada, dan lama waktu bangun dari sleep.
# Butuh: curl dan python3. Screenshot butuh chromium atau google-chrome
# (dilewati kalau tidak ada).
#
# Hanya mengambil cara membangunkan aplikasi tanpa uji lain:
#   bash bukti/anggota3-uji-live.sh bangun

set -u
URL="${URL:-https://komputasi-awan-dan-terdistribusi.onrender.com}"
URL="${URL%/}"
HOST="${URL#https://}"
HOST="${HOST%%/*}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BUKTI="$ROOT/bukti"
LOG="$BUKTI/anggota3-uji-live.log"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

say() { printf '%s\n' "$*"; }
cmd() { say "\$ $*"; }
section() { printf '\n========== %s ==========\n' "$*"; }

# bangun: panggil /health berulang sampai 200, maksimal 180 detik.
# Service free Render tidur setelah 15 menit tanpa traffic dan butuh sekitar
# satu menit untuk bangun. Request pertama bisa menunggu lama atau timeout,
# jadi diulang sampai berhasil.
bangun() {
  local mulai=$SECONDS kode
  while :; do
    kode=$(curl -s -o /dev/null -w '%{http_code}' --max-time 90 "$URL/health")
    if [ "$kode" = "200" ]; then
      say "Aplikasi aktif: /health = 200 setelah $((SECONDS - mulai)) detik"
      return 0
    fi
    if [ $((SECONDS - mulai)) -ge 180 ]; then
      say "!! Belum aktif setelah 180 detik (kode terakhir: $kode). Cek dashboard Render."
      return 1
    fi
    say "  ... /health = ${kode:-tanpa jawaban}, coba lagi dalam 5 detik"
    sleep 5
  done
}

# req URL: tampilkan status, header, body, dan waktu respons.
req() {
  cmd "curl -si $1"
  curl -si --suppress-connect-headers --max-time 90 -w '\n(waktu total: %{time_total} s, http: %{http_code})' "$1"
  local rc=$?
  printf '\n(exit curl: %s)\n' "$rc"
}

check_health_json() {
  curl -s --max-time 90 "$1" | python3 -c '
import json, sys, datetime
d = json.load(sys.stdin)
assert d["status"] == "ok", d
t = datetime.datetime.fromisoformat(d["timestamp"])
print("JSON valid: status =", d["status"], "| timestamp =", t.isoformat(), "| offset =", t.utcoffset())
'
}

# Chromium headless tidak punya address bar, jadi halaman dibungkus iframe
# dengan bar keterangan berisi URL dan waktu pengambilan (sama seperti
# skrip Anggota 1).
screenshot() {  # screenshot URL FILE LEBAR,TINGGI
  local b
  b=$(command -v chromium || command -v chromium-browser || command -v google-chrome || true)
  if [ -z "$b" ]; then say "chromium tidak ada, screenshot $2 dilewati"; return; fi
  local proxy=()
  [ -n "${HTTPS_PROXY:-${https_proxy:-}}" ] && proxy=(--proxy-server="${HTTPS_PROXY:-$https_proxy}")
  cat > "$TMP/frame.html" <<EOF
<!DOCTYPE html>
<html><body style="margin:0">
<div style="font:14px monospace;background:#e8e8e8;border-bottom:1px solid #bbb;padding:7px 10px;white-space:nowrap;overflow:hidden">
URL: $1 &nbsp;|&nbsp; diambil $(date '+%Y-%m-%d %H:%M:%S %Z') (anggota3-uji-live.sh)</div>
<iframe src="$1" style="border:0;width:100%;height:calc(100vh - 33px)"></iframe>
</body></html>
EOF
  "$b" --headless=new --disable-gpu --hide-scrollbars --no-sandbox "${proxy[@]}" \
    --user-data-dir="$TMP/chromium" --virtual-time-budget=15000 \
    --window-size="$3" --screenshot="$2" "file://$TMP/frame.html" >/dev/null 2>&1
  say "screenshot $1 -> bukti/$(basename "$2")"
}

main() {
  section "Lingkungan"
  say "Waktu uji : $(date '+%Y-%m-%d %H:%M:%S %Z (UTC%z)')"
  say "OS        : $(uname -sr)"
  say "curl      : $(curl --version | head -1 | cut -d' ' -f1-2)"
  say "URL       : $URL"

  section "L0: bangunkan aplikasi dulu"
  bangun

  section "L1: GET / lewat HTTPS"
  req "$URL/"
  if curl -s --max-time 90 "$URL/" | grep -q '<h1>'; then
    say "Judul halaman: $(curl -s --max-time 90 "$URL/" | sed -n 's:.*<h1>\(.*\)</h1>.*:\1:p')"
  fi

  section "L2: GET /health lewat HTTPS"
  req "$URL/health"
  check_health_json "$URL/health"
  say "# Offset +00:00 berarti jam server Render memakai UTC (7 jam di belakang WIB)."

  section "L3: HTTP polos dialihkan ke HTTPS"
  cmd "curl -sI http://$HOST/health"
  curl -sI --max-time 90 "http://$HOST/health" | grep -iE '^(HTTP|location|server)'
  cmd "curl -sL -o /dev/null -w '%{url_effective} %{http_code}' http://$HOST/health"
  curl -sL --max-time 90 -o /dev/null -w '%{url_effective} %{http_code}\n' "http://$HOST/health"

  section "L4: sertifikat TLS"
  cmd "curl -sv -o /dev/null $URL/"
  curl -sv --max-time 90 -o /dev/null "$URL/" 2>&1 \
    | grep -E 'SSL connection|subject:|issuer:|start date|expire date|subjectAltName|SSL certificate verify'
  say "verifikasi sertifikat oleh curl (0 = sah): $(curl -s --max-time 90 -o /dev/null -w '%{ssl_verify_result}' "$URL/")"
  say "# Sertifikat ini tidak kami pasang sendiri: Render yang menerbitkan dan memperbaruinya."

  section "L5: header dari platform"
  cmd "curl -sI $URL/health"
  curl -sI --suppress-connect-headers --max-time 90 "$URL/health" | grep -iE '^(HTTP|server|x-render-origin-server|rndr-id|cf-ray|alt-svc|strict-transport-security)'
  say "# server: cloudflare = edge/proxy platform yang menerima koneksi publik."
  say "# x-render-origin-server: gunicorn = start command kami yang menjawab di belakangnya."

  section "L6: path yang tidak ada"
  cmd "curl -s -o /dev/null -w '%{http_code}' $URL/tidak-ada"
  curl -s --max-time 90 -o /dev/null -w '%{http_code}\n' "$URL/tidak-ada"

  section "Screenshot"
  screenshot "$URL/" "$BUKTI/anggota3-live-index.png" 1000,360
  screenshot "$URL/health" "$BUKTI/anggota3-live-health.png" 1000,220

  section "Selesai"
}

if [ "${1:-}" = "bangun" ]; then
  bangun
  exit $?
fi

main 2>&1 | tee "$LOG"
