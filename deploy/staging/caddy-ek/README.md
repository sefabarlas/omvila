# Ek siteler

Test ortamının Caddy'si `*.caddy` dosyalarını bu klasörden okur ([`Caddyfile`](../Caddyfile)'ın sonundaki `import`). Depoda yalnız bu açıklama durur; ek sitelerin dosyaları buraya eklenmez (depo herkese açık). Sunucuda klasör uygulama kopyasının dışındadır ve `CADDY_EK_KLASORU` ile verilir.

Dosyanın biçimi, denetimi (`caddy validate`) ve ağ: [test-ortami.md § Ek siteler](../../../docs/mimari/test-ortami.md#ek-siteler).
