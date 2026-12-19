#!/usr/bin/env bash
# Mobil yayın derlemelerinin --dart-define değerleri; mobil-yayin (Android) ve mobil-yayin-ios aynı değerleri
# buradan alır (docs/mimari/magaza-yayini.md § 7.1). Yalnız uygulamanın okuduğu anahtarlar verilir.
#
# Kullanım: scripts/mobil-dart-define.sh <musteri|isletme> <test|canli>
# Çıktı: her satırda bir --dart-define=ANAHTAR=değer (değerlerde boşluk yok; komuta $(...) ile eklenir).
# SUPPORT_EMAIL ortam değişkeninden gelir (iş akışında depo değişkeni OMVILA_SUPPORT_EMAIL); müşteri
# uygulamasının canlı derlemesinde zorunludur, test derlemesinde yoksa uyarı yazılır.
set -euo pipefail

app=${1:-}
ortam=${2:-}
kok=$(cd "$(dirname "$0")/.." && pwd)

case "$app" in
  musteri | isletme) ;;
  *) echo "Bilinmeyen uygulama: '$app' (musteri veya isletme)" >&2; exit 1 ;;
esac
case "$ortam" in
  test) sub=.test ;;
  canli) sub= ;;
  *) echo "Bilinmeyen ortam: '$ortam' (test veya canli)" >&2; exit 1 ;;
esac

# Cihaz kaydındaki uygulama sürümü pubspec.yaml'dan ("1.0.0+1" → "1.0.0"); yapı numarasını iş akışı verir.
surum=$(sed -n 's/^version:[[:space:]]*\([0-9][0-9.]*\).*$/\1/p' "$kok/mobile/$app/pubspec.yaml")
[ -n "$surum" ] || { echo "mobile/$app/pubspec.yaml sürümü okunamadı" >&2; exit 1; }

echo "--dart-define=API_URL=https://api$sub.omvila.com.tr"
echo "--dart-define=APP_VERSION=$surum"
# OMVILA'nın aydınlatma metni: müşteri Giriş ve Profil, işletme Ayarlar › Yasal (Apple 5.1.1(i), R4).
echo "--dart-define=PRIVACY_NOTICE_URL=https://omvila.com.tr/yasal/kvkk/"

if [ "$app" = isletme ]; then
  echo "--dart-define=PANEL_URL=https://salon$sub.omvila.com.tr"
  # Kayıt ekranındaki "Kullanım koşullarını okudum, kabul ediyorum" bağlantısı.
  echo "--dart-define=TERMS_OF_USE_URL=https://omvila.com.tr/yasal/kullanim-kosullari/"
  exit 0
fi

# Rezervasyon sayfası tanıtım sitesiyle aynı adı paylaşır: canlıda çıplak alan adı, testte www.test.
if [ -n "$sub" ]; then
  echo "--dart-define=BOOKING_URL=https://www$sub.omvila.com.tr"
else
  echo "--dart-define=BOOKING_URL=https://omvila.com.tr"
fi
destek=${SUPPORT_EMAIL:-}
if [ -n "$destek" ]; then
  if ! [[ "$destek" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]]; then
    echo "SUPPORT_EMAIL bir e-posta adresi değil: '$destek'" >&2; exit 1
  fi
  echo "--dart-define=SUPPORT_EMAIL=$destek"
elif [ "$ortam" = canli ]; then
  echo "Canlı derlemede destek e-postası zorunlu: depo değişkeni OMVILA_SUPPORT_EMAIL yok." >&2; exit 1
else
  echo "Uyarı: OMVILA_SUPPORT_EMAIL yok; Yardım sayfasında \"E-posta gönder\" görünmez." >&2
fi
