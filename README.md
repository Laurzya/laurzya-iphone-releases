# Laurzya Mobile

Anciennement « Laurzya iPhone ».

Récupérer les photos et les fichiers de son iPhone ou de son téléphone Android sous Linux, macOS, OpenBSD et FreeBSD, gamme [Laurzya](https://laurzya.com).
**iPhone :** photos et vidéos (HEIC en JPG), fichiers d'applis comme VLC, batterie et stockage, sauvegarde et restauration, installation d'IPA déjà signés.

**Android :** photos et vidéos, fichiers, batterie et stockage, installation d'APK. Il faut activer le débogage USB, l'application montre comment faire. Essayé avec Android 11 et 16 dans l'émulateur de Google, pas encore avec un vrai téléphone.

Avec le câble, et en Wi-Fi pour les photos, les fichiers et la batterie. Sans compte ni publicité. Français, English, español.

**Debian 13 / Laurzya Linux**
```
wget https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/laurzya-mobile_latest_amd64.deb
sudo apt install ./laurzya-mobile_latest_amd64.deb
```

**Fedora 45**
```
wget https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/laurzya-mobile-latest.x86_64.rpm
sudo dnf install ./laurzya-mobile-latest.x86_64.rpm
```

**Mac (macOS 12 et plus, Intel et Apple Silicon)**

[Télécharger le .dmg](https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/laurzya-mobile_latest_universal.dmg), l'ouvrir et glisser l'application dans Applications.
Elle n'est pas signée par Apple. Si macOS la bloque la première fois : Réglages Système, Confidentialité et sécurité, « Ouvrir quand même ».
Essayée sur un Mac avec un iPhone simulé, pas encore avec un vrai.

**OpenBSD 8.0** (en root ; le nom du fichier doit rester le même)
```
ftp -o /tmp/laurzya-mobile-3.2.0.tgz https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/3.2.0/laurzya-mobile-3.2.0.tgz
pkg_add -r -D unsigned /tmp/laurzya-mobile-3.2.0.tgz
```
OpenBSD prend l'iPhone pour un casque USB. L'application propose de préparer l'ordinateur, une seule fois, puis il faut le redémarrer. Le son des casques et micros USB est alors coupé ; les haut-parleurs et la prise casque ne changent pas. Android : le compte doit être dans le groupe wheel.

**FreeBSD 15.1** (en root)
```
fetch -o /tmp/laurzya-mobile.pkg https://raw.githubusercontent.com/Laurzya/laurzya-iphone-releases/main/3.2.0/laurzya-mobile-3.2.0-freebsd-amd64.pkg
pkg install -y webkit2-gtk_41 gtk3 xdg-utils polkit libimobiledevice usbmuxd android-tools libheif ffmpegthumbnailer libzip
pkg add -f /tmp/laurzya-mobile.pkg
service devd restart
```
OpenBSD et FreeBSD : essayée avec un vrai iPhone, et avec un téléphone Android simulé seulement. Sans la mise à jour d'iOS.

Dans une machine virtuelle VMware, règle la compatibilité USB sur « USB 2.0 », sinon l'iPhone n'est pas reconnu.

L'application prévient ensuite quand une nouvelle version existe.

Utilise les logiciels libres adb, libimobiledevice, ifuse, ideviceinstaller, libheif, ffmpegthumbnailer, et
[netmuxd](https://github.com/jkcoxson/netmuxd/tree/acc30c0832c1ba888981024eda5e53d7f752240d) (LGPL 2.1), fourni dans le paquet sans modification.
Sur OpenBSD et FreeBSD : usbmuxd, netmuxd, libusb, libimobiledevice et ideviceinstaller, dont certains modifiés, compilés par [outils-bsd/construire.sh](outils-bsd/construire.sh).
Sur Mac : libimobiledevice, ideviceinstaller, OpenSSL et libzip, compilés sans modification par
[outils-mac/construire.sh](outils-mac/construire.sh) ; adb est téléchargé chez Google à la demande.
iPhone et Mac sont des marques d'Apple Inc. Android est une marque de Google LLC. Application indépendante, ni approuvée ni soutenue par Apple ou Google. © 2026 Laurzya.
