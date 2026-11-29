import { idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage, fieldErrorMessage, validationErrors } from '@omvila/ui-web/errors';
import { formatDuration, parseMoneyInput } from '@omvila/ui-web/format';
import { Banner, Button, Checkbox, Modal, TextField, useToast } from '@omvila/ui-web/panel';
import { ApiProblem } from '@omvila/api-client-ts';
import { useState } from 'react';
import type { SyntheticEvent } from 'react';
import { useCreateFromTemplates } from './api';
import type { ServiceTemplate } from './api';
import styles from './Services.module.css';

/**
 * Hazır listeden başla (kabul kriteri 8): sektörün şablonlarından seçilenler eklenir, kategoriler yoksa oluşur.
 * Seçilen her hizmetin fiyatı zorunludur ve 0'dan büyüktür (acik-sorular.md S-24; sunucu da fiyatsız kalemi reddeder).
 * Eksik fiyat ilk gönderme denemesinden sonra alanında işaretlenir. Tasarımı yok (T-43). Açıkken bağlanır.
 */
export function TemplatesModal({
  industryLabel,
  templates,
  onClose,
}: {
  industryLabel: string;
  templates: readonly ServiceTemplate[];
  onClose: () => void;
}) {
  const toast = useToast();
  const create = useCreateFromTemplates();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [selected, setSelected] = useState<Set<string>>(() => new Set(templates.map((t) => t.id)));
  const [prices, setPrices] = useState<Record<string, string>>({});
  const [error, setError] = useState<string>();
  const [submitted, setSubmitted] = useState(false);
  /** Sunucunun satır hataları (şablon kimliği → mesaj); satır değişince silinir. */
  const [serverErrors, setServerErrors] = useState<Record<string, string>>({});
  const clearServerError = (id: string) => {
    if (id in serverErrors) {
      setServerErrors(
        Object.fromEntries(Object.entries(serverErrors).filter(([key]) => key !== id)),
      );
    }
  };
  const categories = [...new Set(templates.map((t) => t.categoryName))];
  /** Fiyat alanının hatası; boş fiyat yalnız gönderme denemesinden sonra işaretlenir. */
  const priceError = (id: string): string | undefined => {
    if (!selected.has(id)) {
      return undefined;
    }

    if (serverErrors[id]) {
      return serverErrors[id];
    }

    const text = prices[id]?.trim() ?? '';
    if (text === '') {
      return submitted ? 'Fiyat girin.' : undefined;
    }

    const amount = parseMoneyInput(text);
    if (amount === null) {
      return 'Fiyatı kontrol edin.';
    }

    return amount > 0 ? undefined : "Fiyat 0'dan büyük olmalı.";
  };

  const toggle = (id: string) => {
    const next = new Set(selected);
    if (next.has(id)) {
      next.delete(id);
    } else {
      next.add(id);
    }

    setSelected(next);
    clearServerError(id);
  };

  const onSubmit = async (event: SyntheticEvent) => {
    event.preventDefault();
    const chosen = templates.filter((t) => selected.has(t.id));
    if (chosen.length === 0) {
      setError('En az bir hizmet seçin.');
      return;
    }

    const amounts = chosen.map((t) => parseMoneyInput(prices[t.id]?.trim() ?? ''));
    if (amounts.some((amount) => amount === null || amount <= 0)) {
      setSubmitted(true);
      setError('İşaretli hizmetlerin fiyatını girin: 450 veya 85,50 gibi.');
      return;
    }

    try {
      const result = await create.mutateAsync({
        key,
        items: chosen.map((t, index) => ({
          templateId: t.id,
          price: { amountMinor: amounts[index] ?? 0, currency: 'TRY' as const },
        })),
      });
      toast.show({ tone: 'basari', title: `${String(result.items.length)} hizmet eklendi` });
      onClose();
    } catch (problem) {
      // Sunucunun satır hataları (items[i].templateId: already_exists, items[i].price…) ilgili satırda.
      const rows: Record<string, string> = {};
      for (const [path, codes] of Object.entries(validationErrors(problem))) {
        const match = /^items\[(\d+)\]\.(\w+)/.exec(path);
        const template = match ? chosen[Number(match[1])] : undefined;
        if (!match || !template) {
          continue;
        }

        rows[template.id] =
          match[2] === 'templateId' && codes[0] === 'already_exists'
            ? 'Bu adda bir hizmet zaten var; seçimi kaldırın.'
            : fieldErrorMessage(codes[0]);
      }

      if (Object.keys(rows).length > 0) {
        setServerErrors(rows);
        setError('İşaretli satırları düzeltin.');
        return;
      }

      toast.show({
        tone: 'hata',
        title: errorMessage(problem instanceof ApiProblem ? problem.code : undefined),
      });
    }
  };

  return (
    <Modal
      open
      size="lg"
      onClose={onClose}
      title={`${industryLabel} hazır listesi`}
      description="Verdiğiniz hizmetleri seçin ve fiyatlarını girin."
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            type="submit"
            form="hazir-liste"
            loading={create.isPending}
            loadingLabel="Ekleniyor…"
          >
            {`${String(selected.size)} hizmeti ekle`}
          </Button>
        </>
      }
    >
      <form id="hazir-liste" noValidate onSubmit={(e) => void onSubmit(e)}>
        {error ? <Banner tone="hata">{error}</Banner> : null}
        {categories.map((category) => (
          <fieldset key={category} className={styles.templateGroup}>
            <legend className={styles.groupTitle}>{category}</legend>
            {templates
              .filter((t) => t.categoryName === category)
              .map((t) => (
                <div key={t.id} className={styles.templateRow}>
                  <Checkbox
                    label={t.name}
                    checked={selected.has(t.id)}
                    onChange={() => {
                      toggle(t.id);
                    }}
                  />
                  <span className={styles.muted}>{formatDuration(t.defaultDurationMinutes)}</span>
                  <TextField
                    label={`${t.name} fiyatı`}
                    hideLabel
                    inputMode="decimal"
                    placeholder="Fiyat"
                    suffix="₺"
                    disabled={!selected.has(t.id)}
                    error={priceError(t.id)}
                    value={prices[t.id] ?? ''}
                    onChange={(event) => {
                      setPrices({ ...prices, [t.id]: event.target.value });
                      setError(undefined);
                      clearServerError(t.id);
                    }}
                  />
                </div>
              ))}
          </fieldset>
        ))}
      </form>
    </Modal>
  );
}
