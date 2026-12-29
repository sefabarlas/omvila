import { cleanup, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { renderApp } from '../../test/render-app';
import { signupHandoff } from './handoff';

// Kural: dilim-01 kabul kriterleri 1 (kayıt → panel), 2 (yanlış kod → kalan deneme; sınırda bekleme), 3 (kayıtsız numara
// SignupRequired → kayıt), 4 (30 gün hatırla), ADR-0007 (jeton bellekte), salon-paneli/Giris, GirisKod, Kayit.
afterEach(() => {
  cleanup();
  signupHandoff.clear();
});

async function enterPhoneAndCode(phone = '0532 418 77 05') {
  await userEvent.type(await screen.findByLabelText('Cep telefonu'), phone);
  await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
  expect(await screen.findByText('0532 *** ** 05 numarasına 6 haneli kod gönderdik.')).toBeTruthy();
  await userEvent.click(screen.getByLabelText('Doğrulama kodu, hane 1'));
  await userEvent.keyboard('482193');
}

describe('giriş', () => {
  it('telefon → kod → panel; hatırla seçimi gönderilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/giris', { signedIn: false, calls });
    await enterPhoneAndCode();
    await userEvent.click(screen.getByRole('checkbox', { name: 'Bu bilgisayarda 30 gün hatırla' }));
    await userEvent.click(screen.getByRole('button', { name: 'Giriş yap' }));

    expect(
      await screen.findByRole('heading', { level: 1, name: 'Hoş geldiniz, Defne' }),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/auth/otp/request']?.[0]).toEqual({
      phone: '+905324187705',
      purpose: 'Login',
    });
    expect(calls['/api/v1/manage/auth/otp/verify']?.[0]).toEqual({
      otpId: '0193a8f0-0000-7000-8000-0000000000f1',
      code: '482193',
      rememberDevice: false,
    });
  });

  // Kural: T-191 (7): giriş ekranı her işletme türüne açık (salon-paneli/Giris).
  it('tanıtım cümlesi "işletme" der, "salon" demez', async () => {
    renderApp('/giris', { signedIn: false });
    await screen.findByLabelText('Cep telefonu');
    expect(screen.getByText(/İşletmenizin bütün günü tek ekranda/)).toBeTruthy();
    expect(document.body.textContent).not.toMatch(/salonunuz/i);
  });

  it('geçersiz telefon alan hatası', async () => {
    renderApp('/giris', { signedIn: false });
    await userEvent.type(await screen.findByLabelText('Cep telefonu'), '0212 555 12 34');
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    expect(await screen.findByText('Telefon numarası 10 haneli olmalı.')).toBeTruthy();
  });

  it('yanlış kod: kalan deneme; sınır: bekleme şeridi', async () => {
    renderApp('/giris', { signedIn: false, verify: 'otp_invalid' });
    await enterPhoneAndCode();
    await userEvent.click(screen.getByRole('button', { name: 'Giriş yap' }));
    expect(await screen.findByText('Kod hatalı. 4 deneme hakkınız kaldı.')).toBeTruthy();
  });

  it('deneme sınırı aşılınca bekleme sayacı', async () => {
    renderApp('/giris', { signedIn: false, verify: 'otp_attempts_exceeded' });
    await enterPhoneAndCode();
    await userEvent.click(screen.getByRole('button', { name: 'Giriş yap' }));
    expect((await screen.findByRole('alert')).textContent).toContain('Yeniden deneme: 5:00');
  });

  it('yeniden gönderme sayacı', async () => {
    renderApp('/giris', { signedIn: false });
    await userEvent.type(await screen.findByLabelText('Cep telefonu'), '0532 418 77 05');
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    expect(
      await screen.findByText('Kod gelmedi mi? 1:00 sonra tekrar gönderebilirsiniz.'),
    ).toBeTruthy();
  });

  it('kayıtsız numara: doğrulanmış telefonla kayıt ekranı, tek adımda işletme', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/giris', { signedIn: false, verify: 'SignupRequired', calls });
    await enterPhoneAndCode();
    await userEvent.click(screen.getByRole('button', { name: 'Giriş yap' }));

    expect(await screen.findByText('0532 *** ** 05 numarası doğrulandı.')).toBeTruthy();
    expect(screen.queryByLabelText('Cep telefonunuz')).toBeNull();
    await userEvent.type(screen.getByLabelText('Adınız soyadınız'), 'Defne Kaya');
    await userEvent.type(screen.getByLabelText('İşletme adı'), 'Kuaför Defne');
    await userEvent.click(
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
    );
    await userEvent.click(screen.getByRole('button', { name: 'İşletmeyi oluştur' }));

    expect(
      await screen.findByRole('heading', { level: 1, name: 'Hoş geldiniz, Defne' }),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/auth/signup']?.[0]).toEqual({
      signupToken: 'kayit-jetonu',
      ownerFullName: 'Defne Kaya',
      businessName: 'Kuaför Defne',
      industryCode: 'hair_salon',
      acceptedTerms: true,
      privacyNoticeVersion: '2026-12-19',
    });
  });

  it('oturumu süren kullanıcı girişten panele döner', async () => {
    renderApp('/giris');
    expect(
      await screen.findByRole('heading', { level: 1, name: 'Hoş geldiniz, Defne' }),
    ).toBeTruthy();
  });
});

describe('kayıt', () => {
  it('işletme bilgileri → kod → işletme oluşur', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, verify: 'SignupRequired', calls });
    await userEvent.type(
      await screen.findByLabelText('Adınız soyadınız'),
      '  Kaan   Öztürk-Şahin ',
    );
    await userEvent.type(screen.getByLabelText('İşletme adı'), 'Berber Kaan');
    await userEvent.selectOptions(screen.getByLabelText('Ne tür bir işletme?'), 'barber');
    await userEvent.type(screen.getByLabelText('Cep telefonunuz'), '0532 418 77 05');
    await userEvent.click(
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
    );
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));

    expect(await screen.findByText('2 / 2 · Telefon doğrulama')).toBeTruthy();
    expect(screen.queryByRole('checkbox', { name: 'Bu bilgisayarda 30 gün hatırla' })).toBeNull();
    await userEvent.click(screen.getByLabelText('Doğrulama kodu, hane 1'));
    await userEvent.keyboard('482193');
    await userEvent.click(screen.getByRole('button', { name: 'İşletmeyi oluştur' }));

    expect(
      await screen.findByRole('heading', { level: 1, name: 'Hoş geldiniz, Defne' }),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/auth/otp/request']?.[0]).toEqual({
      phone: '+905324187705',
      purpose: 'Signup',
    });
    expect(calls['/api/v1/manage/auth/signup']?.[0]).toMatchObject({
      ownerFullName: 'Kaan Öztürk-Şahin',
      businessName: 'Berber Kaan',
      industryCode: 'barber',
    });
  });

  // Kural: dilim-14 kabul kriteri 1 ve K1 (altı yeni tür "Diğer"den önce; tanıtım cümlesi her türe uyar).
  it('yeni işletme türü seçilir ve o kodla kaydolur', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, verify: 'SignupRequired', calls });
    const industry = await screen.findByLabelText<HTMLSelectElement>('Ne tür bir işletme?');
    expect([...industry.options].map((option) => option.text)).toEqual([
      'Kuaför',
      'Berber',
      'Güzellik salonu',
      'Tırnak',
      'Spa ve masaj',
      'Diyetisyen',
      'Dövme ve piercing',
      'Pet kuaförü',
      'Kişisel antrenör',
      'Özel ders',
      'Fotoğraf stüdyosu',
      'Danışmanlık ve koçluk',
      'Diğer',
    ]);
    expect(screen.getByText(/İşletmenizin bütün günü tek ekranda/)).toBeTruthy();

    await userEvent.type(screen.getByLabelText('Adınız soyadınız'), 'Kaan Öztürk');
    await userEvent.type(screen.getByLabelText('İşletme adı'), 'Kaan Dövme');
    await userEvent.selectOptions(industry, 'Dövme ve piercing');
    await userEvent.type(screen.getByLabelText('Cep telefonunuz'), '0532 418 77 05');
    await userEvent.click(
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
    );
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    await userEvent.click(await screen.findByLabelText('Doğrulama kodu, hane 1'));
    await userEvent.keyboard('482193');
    await userEvent.click(screen.getByRole('button', { name: 'İşletmeyi oluştur' }));

    await screen.findByRole('heading', { level: 1, name: 'Hoş geldiniz, Defne' });
    expect(calls['/api/v1/manage/auth/signup']?.[0]).toMatchObject({ industryCode: 'tattoo' });
  });

  it('koşullar onaylanmadan ve kısa adla gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, calls });
    await userEvent.type(await screen.findByLabelText('İşletme adı'), 'K');
    await userEvent.type(screen.getByLabelText('Cep telefonunuz'), '0532 418 77 05');
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));

    expect(await screen.findByText('İşletme adı en az 2 harf olmalı.')).toBeTruthy();
    expect(screen.getByText('Devam etmek için kullanım koşullarını kabul edin.')).toBeTruthy();
    expect(calls['/api/v1/manage/auth/otp/request']).toBeUndefined();
  });

  // Kural: T-156: koşullar kabul edilir (sözleşme), aydınlatma ayrı satırda yalnız bilgilendirir; ikisi de yayımlanan
  // metne yeni sekmede bağlanır.
  it('koşul kabulü ile aydınlatma ayrı, bağlantılar yayımlanan metinlere yeni sekmede', async () => {
    renderApp('/kayit', { signedIn: false });
    const terms = await screen.findByRole('link', { name: 'Kullanım koşullarını' });
    expect(terms.getAttribute('href')).toBe('https://omvila.com.tr/yasal/kullanim-kosullari/');
    expect(terms.getAttribute('target')).toBe('_blank');
    const notice = screen.getByRole('link', { name: 'aydınlatma metninde' });
    expect(notice.getAttribute('href')).toBe('https://omvila.com.tr/yasal/kvkk/');
    expect(notice.getAttribute('target')).toBe('_blank');
    expect(notice.closest('label')).toBeNull();
    expect(
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
    ).toBeTruthy();
  });

  // Kural: T-130 (ürün sahibi kararı 2026-11-23): kayıt formunda "Adınız soyadınız" ilk alan ve zorunlu; kurallar
  // sunucuyla aynı (ui-web personNameError).
  const fillSignupExceptName = async () => {
    await userEvent.type(screen.getByLabelText('İşletme adı'), 'Kuaför Defne');
    await userEvent.type(screen.getByLabelText('Cep telefonunuz'), '0532 418 77 05');
    await userEvent.click(
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
    );
  };

  it('alan sırası: ad soyad, işletme adı, tür, telefon, onay; ad alanı autocomplete="name"', async () => {
    renderApp('/kayit', { signedIn: false });
    const name = await screen.findByLabelText('Adınız soyadınız');

    expect(name.getAttribute('autocomplete')).toBe('name');
    const controls = [
      name,
      screen.getByLabelText('İşletme adı'),
      screen.getByLabelText('Ne tür bir işletme?'),
      screen.getByLabelText('Cep telefonunuz'),
      screen.getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' }),
      screen.getByRole('button', { name: 'Doğrulama kodu gönder' }),
    ];
    controls.slice(1).forEach((control, index) => {
      const previous = controls[index];
      expect(
        previous && previous.compareDocumentPosition(control) & Node.DOCUMENT_POSITION_FOLLOWING,
      ).toBeTruthy();
    });
    expect(screen.getByText('Giriş ve doğrulama için')).toBeTruthy();
  });

  it.each([
    ['boş', null],
    ['yalnız boşluk', '   '],
    ['tek harf', 'E'],
  ])('ad soyad %s: hata gösterilir, kod istenmez', async (_case, value) => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, calls });
    const name = await screen.findByLabelText('Adınız soyadınız');
    if (value) {
      await userEvent.type(name, value);
    }

    await fillSignupExceptName();
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));

    expect(await screen.findByText('Adınızı ve soyadınızı yazın.')).toBeTruthy();
    expect(name.getAttribute('aria-invalid')).toBe('true');
    expect(calls['/api/v1/manage/auth/otp/request']).toBeUndefined();
  });

  it('ad soyad rakamlı veya 120 karakterden uzun: gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, calls });
    const name = await screen.findByLabelText('Adınız soyadınız');
    await userEvent.type(name, 'Defne Kaya 2');
    await fillSignupExceptName();
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    expect(
      await screen.findByText(
        'Adınızı ve soyadınızı yalnız harfle yazın; kesme işareti ve tire kullanabilirsiniz.',
      ),
    ).toBeTruthy();

    await userEvent.clear(name);
    await userEvent.click(name);
    await userEvent.paste('a'.repeat(121));
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    expect(
      await screen.findByText('Adınız soyadınız en fazla 120 karakter olabilir.'),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/auth/otp/request']).toBeUndefined();
  });

  it('kod ekranından geri dönünce ad soyad ve diğer alanlar dolu kalır', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/kayit', { signedIn: false, calls });
    await userEvent.type(await screen.findByLabelText('Adınız soyadınız'), 'Çağrı Işık');
    await fillSignupExceptName();
    await userEvent.click(screen.getByRole('button', { name: 'Doğrulama kodu gönder' }));
    expect(await screen.findByText('2 / 2 · Telefon doğrulama')).toBeTruthy();
    // Ad kod doğrulanana kadar yalnız formda bekler: kod isteğinde gitmez, hesap henüz yok.
    expect(calls['/api/v1/manage/auth/otp/request']?.[0]).toEqual({
      phone: '+905324187705',
      purpose: 'Signup',
    });
    expect(calls['/api/v1/manage/auth/signup']).toBeUndefined();

    await userEvent.click(screen.getByRole('button', { name: 'Geri' }));

    const name = await screen.findByLabelText<HTMLInputElement>('Adınız soyadınız');
    expect(name.value).toBe('Çağrı Işık');
    expect(screen.getByLabelText<HTMLInputElement>('İşletme adı').value).toBe('Kuaför Defne');
    expect(screen.getByLabelText<HTMLInputElement>('Cep telefonunuz').value).toBe('0532 418 77 05');
  });
});
