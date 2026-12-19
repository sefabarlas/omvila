"""scripts/mobil-dart-define.sh sınamaları: python3 -m unittest scripts/test_mobil_dart_define.py"""

from __future__ import annotations

import os
import re
import subprocess
import unittest
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
BETIK = KOK / "scripts" / "mobil-dart-define.sh"


def calistir(app: str, ortam: str, destek: str | None = None) -> subprocess.CompletedProcess[str]:
    env = {k: v for k, v in os.environ.items() if k != "SUPPORT_EMAIL"}
    if destek is not None:
        env["SUPPORT_EMAIL"] = destek
    return subprocess.run(
        ["bash", str(BETIK), app, ortam], capture_output=True, text=True, env=env, check=False
    )


def degerler(cikti: str) -> dict[str, str]:
    sonuc = {}
    for satir in cikti.split():
        anahtar, _, deger = satir.removeprefix("--dart-define=").partition("=")
        sonuc[anahtar] = deger
    return sonuc


def pubspec_surumu(app: str) -> str:
    metin = (KOK / "mobile" / app / "pubspec.yaml").read_text(encoding="utf-8")
    eslesme = re.search(r"^version:\s*([0-9.]+)", metin, re.MULTILINE)
    assert eslesme
    return eslesme.group(1)


class MusteriTesti(unittest.TestCase):
    def test_canli_adresler_ve_destek(self) -> None:
        sonuc = calistir("musteri", "canli", "destek@example.com")
        self.assertEqual(sonuc.returncode, 0, sonuc.stderr)
        self.assertEqual(
            degerler(sonuc.stdout),
            {
                "API_URL": "https://api.omvila.com.tr",
                "APP_VERSION": pubspec_surumu("musteri"),
                "BOOKING_URL": "https://omvila.com.tr",
                "PRIVACY_NOTICE_URL": "https://omvila.com.tr/yasal/kvkk/",
                "SUPPORT_EMAIL": "destek@example.com",
            },
        )

    def test_test_ortami_alt_alan_adlari(self) -> None:
        d = degerler(calistir("musteri", "test", "destek@example.com").stdout)
        self.assertEqual(d["API_URL"], "https://api.test.omvila.com.tr")
        self.assertEqual(d["BOOKING_URL"], "https://www.test.omvila.com.tr")

    def test_canlida_destek_zorunlu(self) -> None:
        for destek in (None, ""):
            sonuc = calistir("musteri", "canli", destek)
            self.assertEqual(sonuc.returncode, 1)
            self.assertIn("OMVILA_SUPPORT_EMAIL", sonuc.stderr)

    def test_testte_destek_yoksa_uyari(self) -> None:
        sonuc = calistir("musteri", "test")
        self.assertEqual(sonuc.returncode, 0)
        self.assertNotIn("SUPPORT_EMAIL", degerler(sonuc.stdout))
        self.assertIn("Uyarı", sonuc.stderr)

    def test_gecersiz_destek(self) -> None:
        for destek in ("destek", "a b@example.com", "destek@omvila"):
            self.assertEqual(calistir("musteri", "test", destek).returncode, 1, destek)


class IsletmeTesti(unittest.TestCase):
    def test_yalniz_okunan_anahtarlar(self) -> None:
        sonuc = calistir("isletme", "canli")
        self.assertEqual(sonuc.returncode, 0, sonuc.stderr)
        self.assertEqual(
            degerler(sonuc.stdout),
            {
                "API_URL": "https://api.omvila.com.tr",
                "APP_VERSION": pubspec_surumu("isletme"),
                "PANEL_URL": "https://salon.omvila.com.tr",
                "PRIVACY_NOTICE_URL": "https://omvila.com.tr/yasal/kvkk/",
                "TERMS_OF_USE_URL": "https://omvila.com.tr/yasal/kullanim-kosullari/",
            },
        )

    def test_test_ortami(self) -> None:
        d = degerler(calistir("isletme", "test").stdout)
        self.assertEqual(d["PANEL_URL"], "https://salon.test.omvila.com.tr")
        # R4 (Apple 5.1.1(i)): Ayarlar › Aydınlatma metni; test ortamında da aynı adres.
        self.assertEqual(d["PRIVACY_NOTICE_URL"], "https://omvila.com.tr/yasal/kvkk/")


class GirdiTesti(unittest.TestCase):
    def test_bilinmeyen_girdi(self) -> None:
        for app, ortam in (("web", "test"), ("musteri", "uretim"), ("", "")):
            self.assertEqual(calistir(app, ortam).returncode, 1, (app, ortam))


class KodlaUyumTesti(unittest.TestCase):
    """Betiğin verdiği anahtarları uygulama gerçekten okuyor mu (yazım hatası yakalanır)."""

    def test_anahtarlar_kodda_okunuyor(self) -> None:
        for app in ("musteri", "isletme"):
            kod = "\n".join(
                p.read_text(encoding="utf-8") for p in (KOK / "mobile" / app / "lib").rglob("*.dart")
            )
            okunan = set(re.findall(r"fromEnvironment\(\s*'([A-Z_]+)'", kod))
            verilen = set(degerler(calistir(app, "canli", "destek@example.com").stdout))
            self.assertLessEqual(verilen, okunan, app)


if __name__ == "__main__":
    unittest.main()
