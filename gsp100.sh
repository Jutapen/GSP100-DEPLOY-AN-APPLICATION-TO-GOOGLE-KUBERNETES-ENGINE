#!/usr/bin/env bash
# ==============================================================
#  GSP100 - Deploy an Application to Google Kubernetes Engine
#  Credit : Jutapen
#  GitHub : https://github.com/Jutapen
#
#  Dijalankan di Cloud Shell dengan akun student lab.
#  Tidak ada data pribadi di script ini: project ID diambil
#  otomatis dari environment / gcloud config.
# ==============================================================
set -e

# ---------- konfigurasi sesuai instruksi lab ----------
REGION="${REGION:-us-west1}"
ZONE="${ZONE:-us-west1-a}"
CLUSTER="lab-cluster"
DEPLOY="hello-server"
IMAGE="gcr.io/google-samples/hello-app:1.0"
PORT=8080

# ---------- tampilan (warna nonaktif jika bukan terminal) ----------
if [ -t 1 ]; then TTY=1; else TTY=0; fi
col() { if [ "$TTY" = 1 ]; then printf '\033[38;5;%sm' "$1"; fi; }
rst() { if [ "$TTY" = 1 ]; then printf '\033[0m'; fi; }
info() { col 45;  printf '[INFO]  %s\n' "$*"; rst; }
ok()   { col 82;  printf '[OK]    %s\n' "$*"; rst; }
warn() { col 220; printf '[WARN]  %s\n' "$*"; rst; }
error() { col 196; printf '[ERROR] %s\n' "$*" >&2; rst; }
step() { echo; col 213; printf '=== %s ===\n' "$*"; rst; }
typeit() {
  local s="$1" i
  if [ "$TTY" = 1 ]; then
    for ((i = 0; i < ${#s}; i++)); do printf '%s' "${s:i:1}"; sleep 0.02; done
    echo
  else
    echo "$s"
  fi
}
pause_check() {
  echo
  col 226
  printf '>>> %s\n' "$@"
  rst
  read -r -p "Tekan ENTER setelah selesai untuk lanjut... " _ </dev/tty
}

# ---------- cek prasyarat ----------
command -v gcloud >/dev/null 2>&1 || { error "gcloud tidak ditemukan. Jalankan di Cloud Shell."; exit 1; }
command -v kubectl >/dev/null 2>&1 || { error "kubectl tidak ditemukan. Jalankan di Cloud Shell."; exit 1; }

PROJECT_ID="${GOOGLE_CLOUD_PROJECT:-${DEVSHELL_PROJECT_ID:-$(gcloud config get-value project 2>/dev/null || true)}}"
if [ -z "$PROJECT_ID" ] || [ "$PROJECT_ID" = "(unset)" ]; then
  warn "Project ID belum terdeteksi."
  read -r -p "Masukkan Project ID dari panel Lab setup: " PROJECT_ID </dev/tty
  [ -n "$PROJECT_ID" ] || { error "Project ID kosong."; exit 1; }
  gcloud config set project "$PROJECT_ID"
fi
info "Project : $PROJECT_ID"

if [ -z "$REGION" ]; then read -r -p "Region (sesuai lab): " REGION </dev/tty; fi
if [ -z "$ZONE" ]; then read -r -p "Zone (sesuai lab): " ZONE </dev/tty; fi
info "Region  : $REGION"
info "Zone    : $ZONE"

# ---------- Task 1 ----------
step "Task 1: Set default compute region & zone"
gcloud config set compute/region "$REGION"
gcloud config set compute/zone "$ZONE"
ok "Region dan zone default sudah diset"

# ---------- Task 2 ----------
step "Task 2: Create a GKE cluster"
if gcloud container clusters describe "$CLUSTER" --zone "$ZONE" >/dev/null 2>&1; then
  warn "Cluster $CLUSTER sudah ada, dilewati."
else
  info "Membuat cluster (beberapa menit)..."
  gcloud container clusters create --machine-type=e2-medium --zone="$ZONE" "$CLUSTER"
fi
ok "Cluster $CLUSTER siap"

# ---------- Task 3 ----------
step "Task 3: Get authentication credentials for the cluster"
gcloud container clusters get-credentials "$CLUSTER" --zone "$ZONE"
ok "Kredensial cluster didapatkan"

# ---------- Task 4 ----------
step "Task 4: Deploy an application to the cluster"
if kubectl get deployment "$DEPLOY" >/dev/null 2>&1; then
  warn "Deployment $DEPLOY sudah ada, dilewati."
else
  kubectl create deployment "$DEPLOY" --image="$IMAGE"
fi
if kubectl get service "$DEPLOY" >/dev/null 2>&1; then
  warn "Service $DEPLOY sudah ada, dilewati."
else
  kubectl expose deployment "$DEPLOY" --type=LoadBalancer --port "$PORT"
fi

info "Menunggu EXTERNAL-IP..."
EXT_IP=""
for _ in $(seq 1 40); do
  EXT_IP="$(kubectl get service "$DEPLOY" -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)"
  [ -n "$EXT_IP" ] && break
  sleep 6
done
kubectl get service
if [ -n "$EXT_IP" ]; then
  ok "Service URL: http://${EXT_IP}:${PORT}"
  curl -s --max-time 10 "http://${EXT_IP}:${PORT}" || true
else
  warn "EXTERNAL-IP belum muncul. Jalankan 'kubectl get service' lagi."
fi

# ---------- jeda sebelum cluster dihapus ----------
pause_check \
  "Klik 'Check my progress' untuk 3 objective ini SEKARANG:" \
  "  1) Create a GKE cluster" \
  "  2) Create a new Deployment: hello-server" \
  "  3) Create a Kubernetes Service" \
  "(Setelah cluster dihapus, ketiganya tidak bisa dicentang lagi.)"

# ---------- Task 5 ----------
step "Task 5: Delete the cluster"
if gcloud container clusters describe "$CLUSTER" --zone "$ZONE" >/dev/null 2>&1; then
  gcloud container clusters delete "$CLUSTER" --zone "$ZONE" --quiet
else
  warn "Cluster $CLUSTER sudah tidak ada, dilewati."
fi
ok "Cluster $CLUSTER dihapus"

pause_check "Klik 'Check my progress' untuk objective: Delete the cluster"

# ---------- penutup ----------
echo
BANNER=(
' ____   ___  _   _ _____ '
'|  _ \ / _ \| \ | | ____|'
'| | | | | | |  \| |  _|  '
'| |_| | |_| | |\  | |___ '
'|____/ \___/|_| \_|_____|'
)
COLORS=(196 208 220 82 45)
for idx in "${!BANNER[@]}"; do
  col "${COLORS[$idx]}"; printf '%s\n' "${BANNER[$idx]}"; rst
done
echo
col 51; echo "Lab: Deploy an Application to Google Kubernetes Engine (GSP100)"; rst
echo
col 82
echo "  ✔ Task 1: Default region $REGION & zone $ZONE diset"
echo "  ✔ Task 2: Cluster $CLUSTER dibuat (e2-medium)"
echo "  ✔ Task 3: Kredensial cluster didapatkan"
echo "  ✔ Task 4: Deployment $DEPLOY & Service LoadBalancer port $PORT dibuat"
echo "  ✔ Task 5: Cluster $CLUSTER dihapus"
rst
echo
col 220
echo "Service URL: http://${EXT_IP:-tidak-tersedia}:${PORT}  (tidak aktif lagi karena cluster dihapus)"
rst
echo
col 213
typeit "Jangan lupa mampir ke GitHub: https://github.com/Jutapen"
rst
echo
col 244; echo "Credit: Jutapen"; rst
