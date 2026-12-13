# GSP100 - Deploy an Application to Google Kubernetes Engine

Script bash otomatis untuk menyelesaikan lab **GSP100: Deploy an Application to Google Kubernetes Engine** di Cloud Shell, mengikuti instruksi lab apa adanya.

Credit: **Jutapen** | GitHub: https://github.com/Jutapen

## Cara pakai (satu baris)

Buka Cloud Shell di project lab, lalu jalankan:

```bash
curl -fsSL https://raw.githubusercontent.com/Jutapen/GSP100-DEPLOY-AN-APPLICATION-TO-GOOGLE-KUBERNETES-ENGINE/main/gsp100.sh | bash
```

Script berhenti (menunggu ENTER) di titik **Check my progress**:

1. Setelah Task 4 selesai: klik Check my progress untuk *Create a GKE cluster*, *Create a new Deployment: hello-server*, dan *Create a Kubernetes Service*, lalu tekan ENTER. Cluster baru dihapus setelah ini.
2. Setelah Task 5 selesai: klik Check my progress untuk *Delete the cluster*, lalu tekan ENTER untuk melihat penutup.

Project ID diambil otomatis dari environment atau `gcloud config`. Tidak ada kredensial yang disimpan di script.

## Langkah manual (tanpa script)

Semua task di lab ini dikerjakan lewat Cloud Shell:

```bash
# Task 1
gcloud config set compute/region us-west1
gcloud config set compute/zone us-west1-a

# Task 2
gcloud container clusters create --machine-type=e2-medium --zone=us-west1-a lab-cluster

# Task 3
gcloud container clusters get-credentials lab-cluster

# Task 4
kubectl create deployment hello-server --image=gcr.io/google-samples/hello-app:1.0
kubectl expose deployment hello-server --type=LoadBalancer --port 8080
kubectl get service
# buka http://[EXTERNAL-IP]:8080 di tab browser baru

# Task 5 (setelah semua Check my progress sebelumnya dicentang)
gcloud container clusters delete lab-cluster
```

Jika ingin melihat hasilnya di Console: menu **Kubernetes Engine > Clusters** untuk cluster, dan **Workloads** / **Services & Ingress** untuk deployment dan service.

## Yang normal terjadi

- Ada warning saat pembuatan cluster. Boleh diabaikan sesuai lab.
- Pembuatan cluster butuh beberapa menit.
- `EXTERNAL-IP` bisa `<pending>` sebentar. Script menunggu sampai muncul, lalu menampilkan pesan *Hello, world!*.
- Dijalankan ulang aman: cluster, deployment, dan service yang sudah ada dilewati.
- Penghapusan cluster memakai `--quiet` (setara mengetik Y).
- Teks di dokumen lab bisa menyebut nama cluster atau versi yang berbeda pada contoh output. Itu hanya perbedaan teks dan tidak berpengaruh.

## Disclaimer

Repo ini hanya untuk tujuan edukasi. Tidak berafiliasi dengan Google atau Google Cloud. Gunakan hanya dengan akun student lab yang diberikan, bukan akun Google Cloud pribadi. Pahami setiap perintah sebelum menjalankannya.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).
