# Laurzya iPhone

Récupérer ses photos, ses fichiers et sauvegarder son iPhone sous Linux, gamme [Laurzya](https://laurzya.com).
Photos et vidéos (HEIC en JPG), fichiers d'applis comme VLC, batterie et stockage, sauvegarde et restauration, installation d'IPA déjà signés.
Avec le câble, et en Wi-Fi pour les photos, les fichiers et la batterie. Sans compte ni publicité. Français, English, español.

**Debian 13 / Laurzya Linux**
```
wget https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/laurzya-iphone_latest_amd64.deb
sudo apt install ./laurzya-iphone_latest_amd64.deb
```

L'application prévient ensuite quand une nouvelle version existe.

Utilise les logiciels libres libimobiledevice, ifuse, ideviceinstaller, libheif, ffmpegthumbnailer, et
[netmuxd](https://github.com/jkcoxson/netmuxd/tree/acc30c0832c1ba888981024eda5e53d7f752240d) (LGPL 2.1), fourni dans le paquet sans modification.
iPhone est une marque d'Apple Inc. Application indépendante, ni approuvée ni soutenue par Apple. © 2026 Laurzya.
