import { formatCount } from '@omvila/ui-web/format';
import { Badge, DataTable, EmptyState } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { Tag } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import cardStyles from '@/shared/Card.module.css';
import { adminOrFinanceHint, PermissionButton } from '@/shared/PermissionButton';
import { QueryState } from '@/shared/QueryState';
import { trialCampaignsQuery } from './api';
import type { TrialCampaign, TrialCampaignList } from './api';
import { CampaignModal } from './CampaignModal';
import { campaignDates, campaignStatus, standardTrial } from './campaigns';
import { EndCampaignModal } from './EndCampaignModal';
import styles from './Plans.module.css';

type Dialog = { kind: 'add' } | { kind: 'edit' | 'end'; campaign: TrialCampaign };

/**
 * platform-paneli/PPlanlar "Kampanyalar" (T-188): kayıt tarihine göre uygulanan deneme kampanyaları. Planlanan düzenlenir,
 * süren yalnız bitirilir. Kaydetme Yönetici ve Finans'ta (platform.plans.manage); Destek görür, butonlar kilitli.
 */
export function CampaignsCard() {
  const campaigns = useQuery(trialCampaignsQuery(useApi()));
  const [dialog, setDialog] = useState<Dialog | null>(null);
  const close = () => {
    setDialog(null);
  };
  const refresh = () => void campaigns.refetch();

  return (
    <section
      className={`${cardStyles.card ?? ''} ${cardStyles.flush ?? ''}`}
      aria-labelledby="kampanya-baslik"
    >
      <div className={cardStyles.cardHead}>
        <h2 id="kampanya-baslik" className={cardStyles.cardTitle}>
          Kampanyalar
        </h2>
        <PermissionButton
          size="sm"
          permission="platform.plans.manage"
          lockedHint={adminOrFinanceHint}
          disabled={!campaigns.data}
          onClick={() => {
            setDialog({ kind: 'add' });
          }}
        >
          Kampanya ekle
        </PermissionButton>
      </div>
      <QueryState query={campaigns}>
        {(list) => <CampaignsTable list={list} onOpen={setDialog} />}
      </QueryState>
      {campaigns.data && dialog && dialog.kind !== 'end' ? (
        <CampaignModal
          list={campaigns.data}
          campaign={dialog.kind === 'edit' ? dialog.campaign : null}
          onRefresh={refresh}
          onClose={close}
        />
      ) : null}
      {campaigns.data && dialog?.kind === 'end' ? (
        <EndCampaignModal
          list={campaigns.data}
          campaign={dialog.campaign}
          onRefresh={refresh}
          onClose={close}
        />
      ) : null}
    </section>
  );
}

function CampaignsTable({
  list,
  onOpen,
}: {
  list: TrialCampaignList;
  onOpen: (dialog: Dialog) => void;
}) {
  return (
    <DataTable
      caption="Kampanyalar"
      rows={list.items}
      rowKey={(c) => c.id}
      columns={[
        { key: 'name', label: 'Kampanya', render: (c) => <strong>{c.name}</strong> },
        { key: 'dates', label: 'Kayıt tarihleri', render: campaignDates },
        {
          key: 'days',
          label: 'Deneme',
          numeric: true,
          render: (c) => `${formatCount(c.trialDays)} gün`,
        },
        {
          key: 'credits',
          label: 'Hediye',
          numeric: true,
          render: (c) => `${formatCount(c.trialCredits)} SMS`,
        },
        {
          key: 'signups',
          label: 'Kayıt',
          numeric: true,
          render: (c) => formatCount(c.signupCount),
        },
        {
          key: 'status',
          label: 'Durum',
          render: (c) => (
            <Badge tone={campaignStatus[c.status].tone}>{campaignStatus[c.status].label}</Badge>
          ),
        },
        {
          key: 'actions',
          label: 'İşlemler',
          hideLabel: true,
          align: 'right',
          render: (c) => <RowActions campaign={c} onOpen={onOpen} />,
        },
      ]}
      empty={
        <EmptyState
          icon={<Tag size={22} />}
          title="Kampanya yok"
          description={`Yeni kayıtlara standart deneme uygulanır: ${standardTrial(list)}.`}
        />
      }
    />
  );
}

function RowActions({
  campaign,
  onOpen,
}: {
  campaign: TrialCampaign;
  onOpen: (dialog: Dialog) => void;
}) {
  if (campaign.status === 'Ended') return null;
  const button = (kind: 'edit' | 'end', label: string) => (
    <PermissionButton
      size="sm"
      permission="platform.plans.manage"
      lockedHint={adminOrFinanceHint}
      aria-label={`${label}: ${campaign.name}`}
      onClick={() => {
        onOpen({ kind, campaign });
      }}
    >
      {label}
    </PermissionButton>
  );
  return (
    <span className={styles.rowActions}>
      {campaign.status === 'Planned' ? button('edit', 'Düzenle') : null}
      {button('end', 'Bitir')}
    </span>
  );
}
