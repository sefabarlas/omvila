# OtpInput

WhatsApp'tan gelen 6 haneli doğrulama kodu.

- Kod tamamlanınca kendiliğinden doğrulanır. Otomatik doldurma SMS açılınca çalışır.
- Hata: "Kod hatalı. Tekrar deneyin."; 60 sn sonra "Kodu yeniden gönder".

**Flutter:** `pinput` paketi veya 6 `TextField`; SMS açılınca iOS'ta `autofillHints: [AutofillHints.oneTimeCode]`, Android'de SMS Retriever.
