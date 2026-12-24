import type { components } from '@omvila/api-client-ts';
import { formatCount } from '@omvila/ui-web/format';
import type { BadgeTone } from '@omvila/ui-web/panel';
import { possessiveCount } from '@/shared/turkish';

export type BrandAttention = components['schemas']['AdminBrandAttention'];
type Reason = BrandAttention['reason'];

// Dikkat işaretleri (Dilim 12, T-185): adlar ve tonlar PMarkalarDikkat, cümleler PMarkaDetayKurulum ve
// PMarkaDetayKullanim şeridinden. Kurallar ve eşikler sunucudadır.
const labels: Record<Reason, string> = {
  PastDue: 'Ödeme gecikti',
  CreditsDepleted: 'Kontör bitti',
  TrialEnding: 'Deneme bitiyor',
  StalledOnboarding: 'Kurulum takıldı',
  Inactive: 'Giriş yok',
  AppointmentDrop: 'Randevu düştü',
  MessagesFailing: 'Mesaj iletilemiyor',
};

const tones: Record<Reason, BadgeTone> = {
  PastDue: 'uyari',
  CreditsDepleted: 'hata',
  TrialEnding: 'notr',
  StalledOnboarding: 'uyari',
  Inactive: 'notr',
  AppointmentDrop: 'uyari',
  MessagesFailing: 'uyari',
};

const stepNames = { WorkingHours: 'çalışma saatleri', Services: 'hizmet' } as const;

const average = new Intl.NumberFormat('tr-TR', { maximumFractionDigits: 1 });

/** Markalar "Dikkat" rozeti: "Ödeme gecikti · 6 gün", "Giriş yok · 30+ gün", "Randevu düştü". */
export function brandAttentionBadge(sign: BrandAttention): { label: string; tone: BadgeTone } {
  const name = labels[sign.reason];
  const tone = tones[sign.reason];
  switch (sign.reason) {
    case 'PastDue':
    case 'TrialEnding':
      return { label: sign.days === undefined ? name : `${name} · ${String(sign.days)} gün`, tone };
    case 'Inactive':
      // Oturum kaydı 30 gün tutulur; daha eskisinde gün dönmez.
      return {
        label: `${name} · ${sign.days === undefined ? '30+' : String(sign.days)} gün`,
        tone,
      };
    default:
      return { label: name, tone };
  }
}

/** Marka detayı şeridi: işaretin adı ve nedenini yazan cümle. */
export function attentionSentence(sign: BrandAttention): { title: string; text: string } {
  return { title: `${labels[sign.reason]}.`, text: sentence(sign) };
}

function sentence(sign: BrandAttention): string {
  switch (sign.reason) {
    case 'PastDue':
      return sign.days
        ? `${String(sign.days)} gündür abonelik ödemesi bekleniyor.`
        : 'Abonelik ödemesi bekleniyor.';
    case 'CreditsDepleted':
      return "Bakiye 0; randevu SMS'leri gönderilmiyor.";
    case 'TrialEnding': {
      const when = sign.days
        ? `Denemenin bitmesine ${String(sign.days)} gün kaldı.`
        : 'Deneme bugün bitiyor.';
      return sign.hasAppointments === false ? `${when} Henüz randevu yok.` : when;
    }
    case 'StalledOnboarding': {
      const missing = (sign.missingSteps ?? []).map((step) => stepNames[step]).join(' ve ');
      return `Kayıttan ${String(sign.days ?? 0)} gün sonra ${missing} eksik.`;
    }
    case 'Inactive':
      return sign.days === undefined
        ? '30 günden uzun süredir hiçbir kullanıcı girmedi.'
        : `${String(sign.days)} gündür hiçbir kullanıcı girmedi.`;
    case 'AppointmentDrop':
      return `Son 7 günde ${formatCount(sign.recentAppointmentCount ?? 0)} randevu; önceki 4 haftanın ortalaması ${average.format(sign.weeklyAppointmentAverage ?? 0)}.`;
    case 'MessagesFailing':
      return `Son 7 günde denenen ${formatCount(sign.attemptedMessageCount ?? 0)} mesajın ${possessiveCount(sign.failedMessageCount ?? 0)} iletilemedi.`;
  }
}
