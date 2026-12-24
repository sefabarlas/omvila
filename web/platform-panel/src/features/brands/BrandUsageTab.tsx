import type { components } from '@omvila/api-client-ts';
import { formatCount, formatDate } from '@omvila/ui-web/format';
import { Badge, DataTable, Skeleton } from '@omvila/ui-web/panel';
import { addDays, toBranchDate } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { Calendar, MessageSquare } from 'lucide-react';
import { useApi } from '@/app/api-context';
import { platformTimeZone } from '@/app/config';
import cardStyles from '@/shared/Card.module.css';
import { QueryState } from '@/shared/QueryState';
import { possessiveCount } from '@/shared/turkish';
import { brandQuery, usageQuery } from './api';
import { AuditNote } from './AuditNote';
import styles from './Brands.module.css';
import { EmptyCard, TableCard } from './TableCard';

type Usage = components['schemas']['AdminBrandUsage'];
type FeatureUsage = Usage['features'][number];
type UndeliveredGroup = Usage['undeliveredMessages']['reasons'][number];

/** PMarkaDetayKullanim: haftalık randevu, kullanılan özellikler ve iletilemeyen mesajlar; yalnız sayılar (T-185). */
export function BrandUsageTab({ brandId }: { brandId: string }) {
  const api = useApi();
  const query = useQuery(usageQuery(api, brandId));
  const timeline = useQuery(brandQuery(api, brandId)).data?.timeline;
  return (
    <QueryState
      query={query}
      loading={<Skeleton variant="block" height="calc(var(--bosluk-12) * 4)" />}
    >
      {({ weeks, features, undeliveredMessages }) => (
        <div className={cardStyles.grid}>
          <div className={styles.side}>
            {timeline?.firstAppointmentUtc === null ? (
              <EmptyCard
                caption="Haftalık randevu"
                icon={<Calendar size={22} />}
                title="Henüz randevu yok"
                description="İlk randevudan sonra haftalık sayılar burada görünür."
              />
            ) : (
              <WeeksCard weeks={weeks} />
            )}
            {undeliveredMessages.undeliveredCount === 0 ? (
              <EmptyCard
                caption="İletilemeyen mesajlar"
                icon={<MessageSquare size={22} />}
                title="İletilemeyen mesaj yok"
                description="Son 30 günde gönderilemeyen mesaj olmadı."
              />
            ) : (
              <UndeliveredCard messages={undeliveredMessages} />
            )}
          </div>
          <div className={styles.side}>
            <FeaturesCard features={features} />
            <AuditNote>
              Yalnız sayılar gösterilir; müşteri adı, telefon ve mesaj metni görünmez.
            </AuditNote>
          </div>
        </div>
      )}
    </QueryState>
  );
}

/** "5 – 11 Eki", ay değişiyorsa "28 Eyl – 4 Eki". */
function weekLabel(weekStart: string): string {
  const end = addDays(weekStart, 6);
  const start = formatDate(
    weekStart,
    weekStart.slice(0, 7) === end.slice(0, 7) ? 'day' : 'dayMonthShort',
  );
  return `${start} – ${formatDate(end, 'dayMonthShort')}`;
}

function WeeksCard({ weeks }: { weeks: Usage['weeks'] }) {
  const max = Math.max(1, ...weeks.map((week) => week.appointmentCount));
  return (
    <section className={cardStyles.card} aria-labelledby="haftalik-randevu">
      <div className={cardStyles.cardHead}>
        <h2 id="haftalik-randevu" className={cardStyles.cardTitle}>
          Haftalık randevu
        </h2>
        <span className={cardStyles.muted}>{`son ${String(weeks.length)} hafta`}</span>
      </div>
      <div className={styles.weeksBody}>
        <ul className={styles.weeks}>
          {weeks.map((week, index) => (
            <li key={week.weekStart} className={styles.week}>
              <span className={cardStyles.muted}>
                {index === weeks.length - 1 ? 'Bu hafta' : weekLabel(week.weekStart)}
              </span>
              <span className={styles.weekTrack} aria-hidden="true">
                <span
                  className={styles.weekBar}
                  style={{ width: `${String(Math.round((week.appointmentCount / max) * 100))}%` }}
                />
              </span>
              <span className={styles.weekCount}>
                <strong>{formatCount(week.appointmentCount)}</strong>{' '}
                <span
                  className={cardStyles.muted}
                >{`· ${formatCount(week.onlineCount)} online`}</span>
              </span>
            </li>
          ))}
        </ul>
        <p className={styles.cardNote}>Taslak ve iptal edilen randevular sayılmaz.</p>
      </div>
    </section>
  );
}

const featureNames: Record<FeatureUsage['feature'], string> = {
  Deposit: 'Kapora havalesi',
  CashRegister: 'Kasa',
  Packages: 'Paketler',
  LoyaltyCard: 'Sadakat kartı',
  GiftVouchers: 'Hediye çeki',
  ProductSales: 'Ürün satışı',
  BusinessApp: 'İşletme uygulaması',
};

function featureDetail({ feature, configured, count }: FeatureUsage): string {
  const n = formatCount(count);
  switch (feature) {
    case 'Deposit':
      return count > 0 ? `${n} kapora geldi` : configured ? 'Kapora kaydı yok' : 'IBAN girilmedi';
    case 'CashRegister':
      return count > 0 ? `${n} ödeme kaydı` : 'Ödeme kaydı yok';
    case 'LoyaltyCard':
      return count > 0 ? `${n} damga` : configured ? 'Damga yok' : 'Kapalı';
    case 'BusinessApp':
      return count > 0 ? `${n} cihaz` : 'Cihaz yok';
    case 'Packages':
    case 'GiftVouchers':
    case 'ProductSales':
      return count > 0 ? `${n} satış` : 'Satış yok';
  }
}

function FeaturesCard({ features }: { features: Usage['features'] }) {
  return (
    <section className={cardStyles.card} aria-labelledby="kullandigi-ozellikler">
      <div className={cardStyles.cardHead}>
        <h2 id="kullandigi-ozellikler" className={cardStyles.cardTitle}>
          Kullandığı özellikler
        </h2>
        <span className={cardStyles.muted}>son 30 gün</span>
      </div>
      <ul className={styles.features}>
        {features.map((usage) => (
          <li key={usage.feature} className={styles.feature}>
            <span className={styles.brandText}>
              <span className={styles.brandName}>{featureNames[usage.feature]}</span>
              <span className={styles.brandDetail}>{featureDetail(usage)}</span>
            </span>
            <Badge tone={usage.inUse ? 'basari' : 'notr'}>
              {usage.inUse ? 'Kullanıyor' : 'Kullanmıyor'}
            </Badge>
          </li>
        ))}
      </ul>
    </section>
  );
}

const reasonLabels: Record<UndeliveredGroup['reason'], string> = {
  InsufficientCredits: 'Kontör yetersiz',
  InvalidNumber: 'Numara geçersiz',
  Undelivered: 'Teslim edilemedi',
  ProviderError: 'Sağlayıcı hatası',
  Other: 'Diğer',
};

const channelLabels: Record<UndeliveredGroup['channel'], string> = {
  Sms: 'SMS',
  WhatsApp: 'WhatsApp',
  Push: 'Push',
  Email: 'E-posta',
};

function UndeliveredCard({ messages }: { messages: Usage['undeliveredMessages'] }) {
  return (
    <TableCard
      id="iletilemeyen-mesajlar"
      title="İletilemeyen mesajlar"
      note={`son 30 gün · ${formatCount(messages.attemptedCount)} mesajın ${possessiveCount(messages.undeliveredCount)}`}
    >
      <DataTable
        caption="İletilemeyen mesajlar"
        rows={messages.reasons}
        rowKey={(group) => `${group.reason}-${group.channel}`}
        columns={[
          { key: 'reason', label: 'Neden', render: (group) => reasonLabels[group.reason] },
          { key: 'channel', label: 'Kanal', render: (group) => channelLabels[group.channel] },
          {
            key: 'last',
            label: 'Son',
            render: (group) =>
              formatDate(
                toBranchDate(new Date(group.lastOccurredUtc), platformTimeZone),
                'dayMonthShort',
              ),
          },
          {
            key: 'count',
            label: 'Mesaj',
            numeric: true,
            render: (group) => <strong>{formatCount(group.count)}</strong>,
          },
        ]}
      />
    </TableCard>
  );
}
