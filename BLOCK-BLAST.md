# Block Blast

Game puzzle Block Blast buatan kafka untuk Raizen. Menu page, ikon SVG, tanpa emoji.

## Main di browser
Buka `index.html` (atau `game/index.html`) — satu file mandiri, tanpa aset eksternal.

## Fitur
- Menu page: Main, Cara Bermain, Pengaturan (suara, getaran, hapus skor tertinggi)
- Papan 8x8, 3 potongan balok di tray, drag-and-drop sentuh + mouse
- Preview posisi valid/tidak valid, highlight baris/kolom yang akan meledak
- Skor, combo beruntun, skor tertinggi (localStorage), game over otomatis, pause

## Build APK Android
`build.sh` membungkus game jadi APK WebView (package `com.raizen.blockblast`,
min Android 7.0 / API 24). Butuh JDK 17 dan Android build-tools 34 + platform 34
di `~/workspace/block-blast-apk/tools/`, serta ikon launcher PNG di
`android-project/res/mipmap-*/ic_launcher.png` (file biner, tidak ikut ter-push).
