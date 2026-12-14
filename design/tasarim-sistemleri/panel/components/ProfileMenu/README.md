# ProfileMenu

Kenar menüsünün altındaki kullanıcı satırından açılan menü: kimlik, tema seçimi ve oturumu kapatma.

- Açan öğe `Sidebar` kullanıcı satırıdır (buton, sağda `chevrons-up-down`). Açıkken satıra `user.open` verilir; satır `sidebar-secili` zemin alır.
- Menü kullanıcı satırının hemen üstünde, kenar menüsüyle sol kenarı hizalı açılır; genişlik 272px, `golge-lg`.
- **Tema:** Açık · Koyu · Sistem. Varsayılan `sistem` (cihazın ayarını izler). Seçim anında uygulanır, kullanıcıya özeldir ve cihazda hatırlanır; `data-theme="light" | "dark"` kökte değişir.
- **Oturumu kapat** onay istemez; giriş ekranına (telefon + doğrulama kodu) döner. Kaydedilmemiş bir form varsa önce o formun kendi uyarısı çıkar.
- Esc ve menü dışına tıklama menüyü kapatır; odak açan butona döner. Ok tuşları seçenekler arasında gezer.
- Personel rolünde de aynı menü görünür; içerik role göre değişmez.
- Tüketici: `name`, `role`, `theme`, `onTheme`, `onSignOut`.
