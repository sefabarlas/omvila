import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount } from '@omvila/ui-web/format';
import { Banner, Button, Modal, useToast } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { useEndTrialCampaign } from './api';
import type { TrialCampaign, TrialCampaignList } from './api';
import { campaignDates, standardTrial } from './campaigns';
import { ConflictBanner } from './ConflictBanner';
import styles from './Plans.module.css';

/** PKampanyaBitir (adminEndTrialCampaign; If-Match): hemen biter, kaydolmuş markaların hakkı değişmez. */
export function EndCampaignModal({
  list,
  campaign,
  onClose,
  onRefresh,
}: {
  list: TrialCampaignList;
  campaign: TrialCampaign;
  onClose: () => void;
  onRefresh: () => void;
}) {
  const toast = useToast();
  const end = useEndTrialCampaign();
  const [failure, setFailure] = useState<{ conflict: true } | string | null>(null);

  const submit = async () => {
    setFailure(null);
    try {
      await end.mutateAsync(campaign);
      toast.show({ tone: 'basari', title: 'Kampanya bitirildi' });
      onClose();
    } catch (problem) {
      setFailure(
        problem instanceof ApiProblem && problem.status === 412
          ? { conflict: true }
          : errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
      );
    }
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Kampanyayı bitir"
      description={`${campaign.name} · ${campaignDates(campaign)}`}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="danger"
            loading={end.isPending}
            loadingLabel="Bitiriliyor…"
            onClick={() => void submit()}
          >
            Kampanyayı bitir
          </Button>
        </>
      }
    >
      <div className={styles.campaignForm}>
        {typeof failure === 'string' ? (
          <Banner tone="hata" title="Kampanya bitirilemedi.">
            {failure}
          </Banner>
        ) : failure ? (
          <ConflictBanner onRefresh={onRefresh} onClose={onClose} />
        ) : null}
        <p className={styles.body}>
          {`Bundan sonra kaydolan markalara standart deneme uygulanır: ${standardTrial(list)}.`}
          {campaign.signupCount > 0
            ? ` Kampanyayla kaydolan ${formatCount(campaign.signupCount)} markanın hakkı değişmez.`
            : null}
        </p>
        <Banner tone="uyari" title="Bitirilen kampanya yeniden açılamaz." />
      </div>
    </Modal>
  );
}
