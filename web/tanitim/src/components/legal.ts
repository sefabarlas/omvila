// Alt bilgideki yasal bağlantılar. KVKK aydınlatma metni kendi sayfasında (yasal/kvkk/); diğerleri henüz yazılmadı ve yer tutucu
// sayfaya gider (yasal/[slug]/), içerik yazılmaz.
export const legalPages = [
  { slug: 'kvkk', title: 'KVKK aydınlatma metni', placeholder: false },
  { slug: 'kullanim-kosullari', title: 'Kullanım koşulları', placeholder: true },
  { slug: 'iletisim', title: 'İletişim', placeholder: true },
] as const;
