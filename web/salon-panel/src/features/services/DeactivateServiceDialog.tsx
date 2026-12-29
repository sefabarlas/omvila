import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Button, Modal, useToast } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { useSetServiceActive } from './api';
import type { Service } from './api';
import { serviceUsageRows } from './service-usage';
import type { UsageRow } from './service-usage';
import styles from './Services.module.css';

/**
 * Pasifleştirme onayı (salon-paneli/HizmetPasif); hizmet pakette veya sadakat kartında kullanılıyorsa nerede kullanıldığını
 * gösterir (salon-paneli/HizmetPasifEngel).
 */
export function DeactivateServiceDialog({
  service,
  onClose,
  onDeactivated,
}: {
  service: Service;
  onClose: () => void;
  onDeactivated: () => void;
}) {
  const toast = useToast();
  const setActive = useSetServiceActive();
  const [usage, setUsage] = useState<UsageRow[]>();

  const deactivate = async () => {
    try {
      await setActive.mutateAsync({ id: service.id, active: false });
      toast.show({ tone: 'basari', title: `${service.name} pasifleştirildi` });
      onDeactivated();
    } catch (problem) {
      const rows = serviceUsageRows(problem, service.name);
      if (rows) {
        setUsage(rows);
        return;
      }

      toast.show({
        tone: 'hata',
        title: errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
      });
    }
  };

  if (usage) {
    return (
      <Modal
        open
        title={`${service.name} kullanımda`}
        onClose={onClose}
        footer={<Button onClick={onClose}>Kapat</Button>}
      >
        <div className={styles.dialogBody}>
          <p>
            {`${service.name} kullanımda olduğu için pasifleştirilemez. Aşağıdakiler bitince yeniden deneyin.`}
          </p>
          <dl className={styles.usage}>
            {usage.map((row) => (
              <div key={row.label}>
                <dt>{row.label}</dt>
                <dd>{row.value}</dd>
              </div>
            ))}
          </dl>
          <p className={styles.groupHint}>
            O zamana kadar hizmeti online randevuya kapatabilirsiniz; rezervasyon sayfasında
            görünmez.
          </p>
        </div>
      </Modal>
    );
  }

  return (
    <Modal
      open
      title={`${service.name} pasifleştirilsin mi?`}
      onClose={onClose}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="danger"
            loading={setActive.isPending}
            loadingLabel="Pasifleştiriliyor…"
            onClick={() => void deactivate()}
          >
            Pasifleştir
          </Button>
        </>
      }
    >
      <div className={styles.dialogBody}>
        <p>
          Yeni randevuda ve rezervasyon sayfasında görünmez, bekleme listesinde bu hizmet için saat
          önerilmez.
        </p>
        <p>
          Var olan randevular yerinde kalır, saatleri değiştirilebilir. Tekrarlayan randevulara yeni
          tarih eklenmez.
        </p>
      </div>
    </Modal>
  );
}
