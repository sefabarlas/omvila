# Yük testi ortam değişkenleri (ortam.sh ve API aynı değerlerle çalışır). Gizli değer yoktur: anahtarlar
# her kabukta yeniden üretilir; seed ve API'yi aynı kabukta çalıştırın.
PORT="${YUK_PG_PORT:-55432}"
export ASPNETCORE_ENVIRONMENT=Development
export ConnectionStrings__Default="Host=localhost;Port=$PORT;Database=omvila;Username=omvila_app;Password=dev_only_password;Maximum Pool Size=100"
export ConnectionStrings__Migrator="Host=localhost;Port=$PORT;Database=omvila;Username=omvila_migrator;Password=dev_only_password"
export Tenancy__IbanEncryptionKey="${Tenancy__IbanEncryptionKey:-$(openssl rand -base64 32)}"
# Jeton hazırlığı tek IP'den çok sayıda kod ister; IP başına ve platform geneli OTP sınırları yalnız bu ortamda yükseltilir.
export Auth__Otp__MaxPerIpPerHour=100000
export Auth__Otp__GlobalMaxPerHour=100000
export Auth__Otp__GlobalMaxPerDay=100000
export Logging__LogLevel__Default=Warning
export Serilog__MinimumLevel__Default=Warning
