#!/usr/bin/env bash
# Uji lokal Anggota 1 (Tugas 12).
#
#   bash bukti/anggota1-uji-lokal.sh
#
# Hasil: bukti/anggota1-uji-lokal.log, bukti/anggota1-lokal-index.png,
# bukti/anggota1-lokal-health.png. Jalankan ulang setelah NAMA_KELOMPOK di
# app/app.py diganti supaya log dan screenshot ikut memakai nama baru.
#
# Virtualenv dibuat di folder sementara, bukan di app/venv, supaya folder
# submission tetap bersih. Perintahnya sama dengan langkah uji lokal di README.
# Butuh: python3, curl, chromium (untuk screenshot), dan python3.14 kalau ada
# (versi default Render untuk service baru; uji T7 dilewati kalau tidak ada).

set -u
export PYTHONDONTWRITEBYTECODE=1

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/app"
BUKTI="$ROOT/bukti"
LOG="$BUKTI/anggota1-uji-lokal.log"
TMP="$(mktemp -d)"
PY="${PYTHON:-python3}"
PY_RENDER="${PYTHON_RENDER:-python3.14}"
SERVER_PID=""

cleanup() {
  [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null
  rm -rf "$TMP"
}
trap cleanup EXIT

# Alamat LAN mesin ini. Dipakai untuk meniru router PaaS yang menghubungi
# aplikasi dari luar, bukan lewat 127.0.0.1.
LAN_IP="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}')"

say() { printf '%s\n' "$*"; }
cmd() { say "\$ $*"; }

# req URL: tampilkan status, header, dan body. Kode exit curl 7 = koneksi ditolak.
req() {
  cmd "curl -si $1"
  curl -si --max-time 5 "$1"
  local rc=$?
  printf '\n(exit curl: %s)\n' "$rc"
}

# start_server PORT_UNTUK_DICEK HOST_UNTUK_DICEK perintah...
start_server() {
  local port=$1 host=$2 shown="" a; shift 2
  for a in "$@"; do
    case $a in *[[:space:]\$]*) shown+="'$a' " ;; *) shown+="$a " ;; esac
  done
  cmd "(cd app && ${shown% }) &"
  ( cd "$APP" && exec env "$@" ) > "$TMP/server.log" 2>&1 &
  SERVER_PID=$!
  for _ in $(seq 50); do
    curl -s -o /dev/null --max-time 1 "http://$host:$port/health" && return 0
    sleep 0.2
  done
  say "!! server tidak menjawab di $host:$port"
}

stop_server() {
  kill "$SERVER_PID" 2>/dev/null
  wait "$SERVER_PID" 2>/dev/null
  SERVER_PID=""
  say "--- output server ---"
  sed 's/\x1b\[[0-9;]*m//g' "$TMP/server.log"
  say "---------------------"
}

check_health_json() {
  curl -s "$1" | python -c '
import json, sys, datetime
d = json.load(sys.stdin)
assert d["status"] == "ok", d
t = datetime.datetime.fromisoformat(d["timestamp"])
print("JSON valid: status =", d["status"], "| timestamp =", t.isoformat(), "| offset =", t.utcoffset())
'
}

# Chromium headless tidak punya address bar, jadi halaman dibungkus iframe
# dengan bar keterangan berisi URL dan waktu pengambilan.
screenshot() {  # screenshot URL FILE LEBAR,TINGGI
  if ! command -v chromium >/dev/null; then say "chromium tidak ada, screenshot $2 dilewati"; return; fi
  cat > "$TMP/frame.html" <<EOF
<!DOCTYPE html>
<html><body style="margin:0">
<div style="font:14px monospace;background:#e8e8e8;border-bottom:1px solid #bbb;padding:7px 10px">
URL: $1 &nbsp;|&nbsp; diambil $(date '+%Y-%m-%d %H:%M:%S %Z') oleh bukti/anggota1-uji-lokal.sh</div>
<iframe src="$1" style="border:0;width:100%;height:calc(100vh - 33px)"></iframe>
</body></html>
EOF
  chromium --headless=new --disable-gpu --hide-scrollbars --user-data-dir="$TMP/chromium" \
    --window-size="$3" --screenshot="$2" "file://$TMP/frame.html" >/dev/null 2>&1
  say "screenshot $1 -> bukti/$(basename "$2")"
}

section() { printf '\n========== %s ==========\n' "$*"; }

main() {
  # main berjalan di subshell (karena pipe ke tee), jadi perlu trap sendiri.
  trap '[ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null' EXIT
  section "Lingkungan"
  say "Waktu uji     : $(date '+%Y-%m-%d %H:%M:%S %Z (UTC%z)')"
  say "OS            : $(uname -sr)"
  say "Python lokal  : $($PY --version 2>&1)"
  say "NAMA_KELOMPOK : $(grep -m1 '^NAMA_KELOMPOK' "$APP/app.py")"
  say "Alamat LAN    : ${LAN_IP:-tidak terdeteksi}"

  section "Virtualenv dan requirements.txt"
  cmd "cat app/requirements.txt"
  cat "$APP/requirements.txt"
  cmd "$PY -m venv venv && source venv/bin/activate"
  "$PY" -m venv "$TMP/venv" && source "$TMP/venv/bin/activate"
  cmd "pip install -r requirements.txt"
  pip install -q --disable-pip-version-check -r "$APP/requirements.txt" 2>&1
  say "(exit pip: $?)"
  cmd "pip freeze"
  pip freeze
  cmd "pip check"
  pip check

  section "T1: python app.py tanpa PORT (default 5000)"
  start_server 5000 127.0.0.1 python app.py
  req "http://localhost:5000/"
  req "http://localhost:5000/health"
  check_health_json "http://localhost:5000/health"
  if [ -n "$LAN_IP" ]; then
    say "# Akses lewat alamat LAN: berhasil karena app.run memakai host 0.0.0.0"
    req "http://$LAN_IP:5000/health"
  fi
  screenshot "http://localhost:5000/" "$BUKTI/anggota1-lokal-index.png" 900,360
  screenshot "http://localhost:5000/health" "$BUKTI/anggota1-lokal-health.png" 900,140
  stop_server

  section "T2: PORT=8080 python app.py"
  start_server 8080 127.0.0.1 PORT=8080 python app.py
  req "http://localhost:8080/health"
  say "# Port 5000 harus menolak koneksi karena aplikasi pindah ke 8080"
  req "http://localhost:5000/health"
  stop_server

  section "T3: start command Render, PORT=10000 (default Render)"
  start_server 10000 127.0.0.1 PORT=10000 bash -c 'gunicorn app:app --bind 0.0.0.0:$PORT'
  req "http://localhost:10000/"
  req "http://localhost:10000/health"
  check_health_json "http://localhost:10000/health"
  say "# Header Server berasal dari gunicorn, bukan Werkzeug: blok"
  say "# if __name__ == \"__main__\" di app.py tidak dijalankan oleh gunicorn."
  stop_server

  section "T4: gunicorn tanpa --bind dan tanpa PORT"
  start_server 8000 127.0.0.1 gunicorn app:app
  req "http://127.0.0.1:8000/health"
  if [ -n "$LAN_IP" ]; then
    say "# Lewat alamat LAN ditolak: gunicorn bind ke 127.0.0.1:8000"
    req "http://$LAN_IP:8000/health"
  fi
  stop_server

  section "T5: gunicorn tanpa --bind, PORT=10000"
  start_server 10000 127.0.0.1 PORT=10000 gunicorn app:app
  if [ -n "$LAN_IP" ]; then
    req "http://$LAN_IP:10000/health"
  else
    req "http://127.0.0.1:10000/health"
  fi
  stop_server

  section "T6: TZ=UTC python app.py (server dengan jam UTC)"
  start_server 5000 127.0.0.1 TZ=UTC python app.py
  req "http://localhost:5000/health"
  check_health_json "http://localhost:5000/health"
  stop_server

  deactivate

  section "T7: Python 3.14 (default Render untuk service baru)"
  if command -v "$PY_RENDER" >/dev/null; then
    say "Python: $($PY_RENDER --version 2>&1)"
    cmd "$PY_RENDER -m venv venv314 && source venv314/bin/activate && pip install -r requirements.txt"
    "$PY_RENDER" -m venv "$TMP/venv314" && source "$TMP/venv314/bin/activate"
    pip install -q --disable-pip-version-check -r "$APP/requirements.txt" 2>&1
    say "(exit pip: $?)"
    pip freeze | grep -iE '^(flask|gunicorn|werkzeug)=='
    start_server 10000 127.0.0.1 PORT=10000 bash -c 'gunicorn app:app --bind 0.0.0.0:$PORT'
    req "http://localhost:10000/health"
    stop_server
    deactivate
  else
    say "$PY_RENDER tidak ditemukan, T7 dilewati"
  fi

  section "Selesai"
}

main 2>&1 | tee "$LOG"
