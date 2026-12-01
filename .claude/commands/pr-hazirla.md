---
description: Mevcut dal için tanım-bitti kontrolü yapıp PR açıklaması hazırla
---
1. `git log origin/main..HEAD` ve `git diff --stat origin/main...HEAD` ile değişiklikleri özetle.
2. İlgili projelerde lint, test ve (backend için) sözleşme kontrollerini çalıştır. Başarısız olan varsa PR hazırlama; önce düzelt.
3. Görünüm değiştiyse `design/ekranlar/` aynı dalda güncellenmiş mi bak; değilse ve [tasarim-akisi.md § 2](../../docs/standartlar/tasarim-akisi.md) istisnasına girmiyorsa PR hazırlama, önce tasarımı güncelle. İstisnaysa açıklamada `- [x] Tasarım: gerekmedi, çünkü <neden>` yaz (CI `tasarim` işi bunu arar); `PR_BODY="<açıklama>" python3 scripts/check_design_first.py origin/main` ile dene.
4. `docs/standartlar/tanim-bitti.md` listesinden bu değişikliğe uyan maddeleri tek tek doğrula.
5. `.github/pull_request_template.md` biçiminde PR açıklaması yaz: Ne, Neden/Bağlam (dilim, belgeler, açık sorular), Nasıl doğrulandı, Tanım-bitti işaretleri, Varsayımlar.
6. PR başlığını commit biçiminde öner (`feat(salon-panel): …`).
7. Verilen varsayımları `docs/acik-sorular.md`'ye işle (henüz işlenmediyse).
