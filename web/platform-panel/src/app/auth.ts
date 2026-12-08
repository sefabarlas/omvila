// Platform oturumu: erişim jetonu yalnız bellekte (kodlama-typescript.md: localStorage'a jeton yazılmaz). Yenileme jetonu
// HttpOnly oturum çerezinde (omvila_admin_rt; A3 bulgu 16): betik okuyamaz, tarayıcı kapanınca düşer. Sayfa yenilenince
// erişim jetonu çerezle yeniden alınır (ADR-0007, salon paneliyle aynı desen).

let accessToken: string | null = null;

export const auth = {
  getToken: (): string | null => accessToken,
  setToken: (token: string | null): void => {
    accessToken = token;
  },
  clear: (): void => {
    accessToken = null;
  },
};
