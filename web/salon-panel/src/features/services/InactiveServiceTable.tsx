import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDuration } from '@omvila/ui-web/format';
import { Button, DataTable, useToast } from '@omvila/ui-web/panel';
import { useSetServiceActive } from './api';
import type { Service, ServiceCategory } from './api';
import { formatServicePrice } from './labels';
import { serviceFieldMessage } from './service-form';
import styles from './Services.module.css';

/** Pasif hizmetler (salon-paneli/HizmetlerPasif): ad, kategori, süre, fiyat ve Etkinleştir. */
export function InactiveServiceTable({
  services,
  categories,
}: {
  services: readonly Service[];
  categories: readonly ServiceCategory[];
}) {
  const toast = useToast();
  const setActive = useSetServiceActive();
  const names = new Map(categories.map((c) => [c.id, c.name]));

  const activate = async (service: Service) => {
    try {
      await setActive.mutateAsync({ id: service.id, active: true });
      toast.show({ tone: 'basari', title: `${service.name} etkinleştirildi` });
    } catch (problem) {
      const known = problem instanceof ApiProblem ? problem : undefined;
      const nameCode = known?.errors.name?.[0];
      toast.show({
        tone: 'hata',
        title:
          (nameCode ? serviceFieldMessage('name', nameCode) : undefined) ??
          errorMessage(known?.code),
      });
    }
  };

  return (
    <DataTable<Service>
      caption="Pasif hizmetler"
      rows={services}
      rowKey={(s) => s.id}
      columns={[
        {
          key: 'name',
          label: 'Hizmet',
          render: (s) => (
            <span className={styles.nameCell}>
              <span className={styles.serviceName}>{s.name}</span>
              {s.description ? <span className={styles.serviceDetail}>{s.description}</span> : null}
            </span>
          ),
        },
        { key: 'category', label: 'Kategori', render: (s) => names.get(s.categoryId) ?? '' },
        { key: 'duration', label: 'Süre', render: (s) => formatDuration(s.durationMinutes) },
        {
          key: 'price',
          label: 'Fiyat',
          numeric: true,
          render: (s) => <span className={styles.price}>{formatServicePrice(s)}</span>,
        },
        {
          key: 'actions',
          label: 'İşlemler',
          hideLabel: true,
          align: 'right',
          render: (s) => (
            <Button
              size="sm"
              aria-label={`${s.name} hizmetini etkinleştir`}
              loading={setActive.isPending && setActive.variables.id === s.id}
              onClick={() => void activate(s)}
            >
              Etkinleştir
            </Button>
          ),
        },
      ]}
    />
  );
}
