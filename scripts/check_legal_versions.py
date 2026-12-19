#!/usr/bin/env python3
"""Yasal metin sürümleri eşleşmesi (T-156).

Sunucu kayıtta istemcinin gönderdiği aydınlatma metni sürümünü yürürlüktekiyle karşılaştırır; koşul kabulünü yürürlükteki
koşul sürümüyle kaydeder. Bu sürümler altı yerde yazılıdır ve biri unutulursa salon kaydı 400 ile düşer veya kayda
yayımlanmamış bir sürüm geçer:

- api/src/Omvila.Host/appsettings.json "Legal" (TermsOfUseVersion, PrivacyNoticeVersion)
- web/tanitim/content/kullanim-kosullari.json ve kvkk.json "version" (yayımlanan metin)
- web/tanitim/content/veri-isleme-eki.json "version" (kullanım koşullarının parçası; koşullarla aynı sürüm, H-07)
- web/salon-panel/src/app/config.ts privacyNoticeVersion (kayıt isteği)
- mobile/isletme/lib/app/providers.dart privacyNoticeVersion (uygulamadan kayıt, Dilim 10)

Hepsi aynı değilse farkları yazar ve 1 ile çıkar.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    legal = json.loads((ROOT / "api/src/Omvila.Host/appsettings.json").read_text(encoding="utf-8"))["Legal"]
    terms_page = json.loads((ROOT / "web/tanitim/content/kullanim-kosullari.json").read_text(encoding="utf-8"))["version"]
    processing_page = json.loads((ROOT / "web/tanitim/content/veri-isleme-eki.json").read_text(encoding="utf-8"))["version"]
    notice_page = json.loads((ROOT / "web/tanitim/content/kvkk.json").read_text(encoding="utf-8"))["version"]
    config = (ROOT / "web/salon-panel/src/app/config.ts").read_text(encoding="utf-8")
    match = re.search(r"privacyNoticeVersion\s*=\s*'([^']+)'", config)
    panel = match.group(1) if match else None
    providers = (ROOT / "mobile/isletme/lib/app/providers.dart").read_text(encoding="utf-8")
    match = re.search(r"privacyNoticeVersion\s*=\s*'([^']+)'", providers)
    mobile = match.group(1) if match else None

    groups = {
        "Kullanım koşulları": {
            "appsettings.json Legal:TermsOfUseVersion": legal.get("TermsOfUseVersion"),
            "web/tanitim/content/kullanim-kosullari.json version": terms_page,
            "web/tanitim/content/veri-isleme-eki.json version": processing_page,
        },
        "Aydınlatma metni": {
            "appsettings.json Legal:PrivacyNoticeVersion": legal.get("PrivacyNoticeVersion"),
            "web/tanitim/content/kvkk.json version": notice_page,
            "web/salon-panel/src/app/config.ts privacyNoticeVersion": panel,
            "mobile/isletme/lib/app/providers.dart privacyNoticeVersion": mobile,
        },
    }

    failed = False
    for title, values in groups.items():
        if len(set(values.values())) != 1:
            failed = True
            print(f"{title} sürümleri eşleşmiyor:")
            for where, value in values.items():
                print(f"  {where}: {value}")
    if failed:
        return 1
    print("Yasal metin sürümleri eşleşiyor.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
