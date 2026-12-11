#!/bin/sh
# Alertmanager yapılandırmasını ortamdan üretir ve başlatır (Alertmanager ortam değişkeni açmaz). Değerler yalnız
# e-posta adresi, sunucu ve kullanıcı adıdır; parola dosyaya girmez (smtp_auth_password_file).
set -eu
src=/etc/alertmanager
out=/tmp/alertmanager.yml
if [ -z "${OPS_ALERT_EMAIL:-}" ]; then
  cp "$src/bos.yml" "$out"
else
  for name in EMAIL_SMTP_HOST EMAIL_SMTP_PORT EMAIL_FROM_ADDRESS EMAIL_SMTP_USER OPS_ALERT_EMAIL OMVILA_ENV; do
    eval "value=\${$name:-}"
    case $value in *'|'* | *'&'* | *"'"*) echo "$name geçersiz karakter içeriyor" >&2; exit 1 ;; esac
  done
  sed -e "s|\${EMAIL_SMTP_HOST}|$EMAIL_SMTP_HOST|g" \
    -e "s|\${EMAIL_SMTP_PORT}|${EMAIL_SMTP_PORT:-587}|g" \
    -e "s|\${EMAIL_FROM_ADDRESS}|$EMAIL_FROM_ADDRESS|g" \
    -e "s|\${EMAIL_SMTP_USER}|${EMAIL_SMTP_USER:-}|g" \
    -e "s|\${OPS_ALERT_EMAIL}|$OPS_ALERT_EMAIL|g" \
    -e "s|\${OMVILA_ENV}|${OMVILA_ENV:-}|g" \
    "$src/alertmanager.yml.tmpl" > "$out"
fi
exec /bin/alertmanager --config.file="$out" --storage.path=/alertmanager --web.listen-address=:9093
