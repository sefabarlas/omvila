import { Checkbox, Select, Switch, TextField, useToast } from '@omvila/ui-web/panel';
import { useQuery, useSuspenseQuery } from '@tanstack/react-query';
import { useState } from 'react';
import type { SyntheticEvent } from 'react';
import { useApi } from '@/app/api-context';
import { useSession } from '@/app/session';
import { loyaltyProgramQuery, useUpdateLoyaltyProgram } from '@/features/loyalty/api';
import type {
  LoyaltyEligibleScope,
  LoyaltyProgram,
  LoyaltyProgramUpdate,
} from '@/features/loyalty/api';
import { LoyaltyStamps } from '@/features/loyalty/LoyaltyStamps';
import { servicesQuery } from '@/features/services/api';
import { ConflictBanner } from '@/shared/ConflictBanner';
import { Segmented } from '@/shared/Segmented';
import styles from './Loyalty.module.css';
import { describeSaveError } from './save-error';
import { SettingRow, SettingRows, SettingsCard, SettingsLayout } from './SettingsLayout';

const formId = 'sadakat-karti';

/** Önizlemede hedefe kalan randevu (AyarlarSadakat "3 randevu sonra Fön hediye"). */
const previewRemaining = 3;

const validityOptions = [
  { value: '', label: 'Süresiz' },
  { value: '90', label: '90 gün' },
  { value: '180', label: '180 gün' },
  { value: '365', label: '365 gün' },
];

const scopeOptions: { value: LoyaltyEligibleScope; label: string }[] = [
  { value: 'AllServices', label: 'Tüm hizmetler' },
  { value: 'SelectedServices', label: 'Seçili hizmetler' },
];

interface Draft {
  isEnabled: boolean;
  stampTarget: string;
  rewardServiceId: string;
  eligibleScope: LoyaltyEligibleScope;
  eligibleServiceIds: string[];
  rewardValidityDays: string;
}

type Errors = Partial<Record<'stampTarget' | 'rewardServiceId' | 'eligibleServiceIds', string>>;

const toDraft = (program: LoyaltyProgram): Draft => ({
  isEnabled: program.isEnabled,
  stampTarget: String(program.stampTarget),
  rewardServiceId: program.rewardService?.id ?? '',
  eligibleScope: program.eligibleScope,
  eligibleServiceIds: [...program.eligibleServiceIds],
  rewardValidityDays: program.rewardValidityDays === null ? '' : String(program.rewardValidityDays),
});

function validate(draft: Draft, program: LoyaltyProgram): Errors {
  const errors: Errors = {};
  const target = Number(draft.stampTarget);
  if (
    !Number.isInteger(target) ||
    target < program.stampTargetMin ||
    target > program.stampTargetMax
  ) {
    errors.stampTarget = `Hedef ${String(program.stampTargetMin)} ile ${String(program.stampTargetMax)} randevu arasında olmalı.`;
  }

  if (draft.isEnabled && draft.rewardServiceId === '') {
    errors.rewardServiceId = 'Hediye hizmeti seçin.';
  }

  if (draft.eligibleScope === 'SelectedServices' && draft.eligibleServiceIds.length === 0) {
    errors.eligibleServiceIds = 'Damga veren en az bir hizmet seçin.';
  }

  return errors;
}

const serverErrors: Record<string, string> = {
  stampTarget: 'Hedefi kontrol edin.',
  rewardServiceId: 'Hediye hizmeti seçin: markanın etkin hizmetlerinden biri olmalı.',
  eligibleServiceIds: 'Damga veren hizmetleri kontrol edin.',
};

/**
 * Ayarlar → Sadakat kartı (salon-paneli/AyarlarSadakat; dilim-08 kabul kriteri 1, 9). Kural marka geneli; kaydedince
 * toplanan damgalar ve haklar korunur, hedef düşerse sayacı yetişen kartlarda hak doğar (sunucu).
 */
export function LoyaltySettingsPage() {
  const api = useApi();
  const toast = useToast();
  const { session } = useSession();
  const query = useSuspenseQuery(loyaltyProgramQuery(api));
  const program = query.data;
  const services = (useQuery(servicesQuery(api, undefined)).data?.items ?? []).filter(
    (s) => s.isActive,
  );
  const update = useUpdateLoyaltyProgram();
  const [draft, setDraft] = useState(() => toDraft(program));
  const [errors, setErrors] = useState<Errors>({});
  const [conflict, setConflict] = useState(false);
  const set = (patch: Partial<Draft>) => {
    setDraft((current) => ({ ...current, ...patch }));
  };

  // Kayıtlı hediye hizmet, liste yüklenmeden veya hizmet pasifleşse de seçili görünür.
  const saved = program.rewardService;
  const rewardOptions = [
    ...(draft.rewardServiceId === '' ? [{ value: '', label: 'Hizmet seçin' }] : []),
    ...(saved && !services.some((s) => s.id === saved.id)
      ? [{ value: saved.id, label: saved.name }]
      : []),
    ...services.map((s) => ({ value: s.id, label: s.name })),
  ];
  const rewardName =
    services.find((s) => s.id === draft.rewardServiceId)?.name ?? program.rewardService?.name;
  const target = Number(draft.stampTarget);
  const previewTarget =
    Number.isInteger(target) && target >= program.stampTargetMin && target <= program.stampTargetMax
      ? target
      : program.stampTarget;

  const onSubmit = async (event: SyntheticEvent) => {
    event.preventDefault();
    const found = validate(draft, program);
    setErrors(found);
    if (Object.keys(found).length > 0) {
      return;
    }

    const body: LoyaltyProgramUpdate = {
      isEnabled: draft.isEnabled,
      stampTarget: Number(draft.stampTarget),
      rewardServiceId: draft.rewardServiceId === '' ? null : draft.rewardServiceId,
      eligibleScope: draft.eligibleScope,
      eligibleServiceIds:
        draft.eligibleScope === 'SelectedServices' ? draft.eligibleServiceIds : [],
      rewardValidityDays:
        draft.rewardValidityDays === ''
          ? null
          : (Number(draft.rewardValidityDays) as LoyaltyProgramUpdate['rewardValidityDays']),
    };
    try {
      const saved = await update.mutateAsync({ version: program.version, body });
      setDraft(toDraft(saved));
      setConflict(false);
      toast.show({ tone: 'basari', title: 'Değişiklikler kaydedildi' });
    } catch (error) {
      const view = describeSaveError(error);
      setConflict(view.conflict);
      const fields = Object.keys(view.fields).filter((f) => f in serverErrors);
      if (fields.length > 0) {
        setErrors(Object.fromEntries(fields.map((f) => [f, serverErrors[f]])));
      } else if (!view.conflict) {
        toast.show({ tone: 'hata', title: view.message });
      }
    }
  };

  const reload = async () => {
    const fresh = await query.refetch();
    if (fresh.data) {
      setDraft(toDraft(fresh.data));
    }

    setConflict(false);
  };

  return (
    <SettingsLayout context="Bütün şubeler için ortak" formId={formId} saving={update.isPending}>
      {conflict ? <ConflictBanner onReload={() => void reload()} /> : null}
      <form id={formId} className={styles.form} noValidate onSubmit={(e) => void onSubmit(e)}>
        <SettingsCard
          title="Sadakat kartı"
          description="Müşteri her tamamlanan randevuda bir damga alır; hedefe ulaşınca seçtiğiniz hizmet bir kez hediye olur. Kural bütün şubelerde geçerlidir."
          aside={
            <Switch
              label="Sadakat kartı açık"
              hideLabel
              checked={draft.isEnabled}
              onChange={(e) => {
                set({ isEnabled: e.target.checked });
              }}
            />
          }
        >
          <SettingRows>
            <SettingRow
              id="hedef"
              title="Hedef"
              description="Kaç tamamlanan randevuda bir hediye kazanılır."
            >
              <TextField
                label="Hedef"
                hideLabel
                inputMode="numeric"
                suffix="randevu"
                value={draft.stampTarget}
                error={errors.stampTarget}
                aria-describedby="hedef-aciklama"
                onChange={(e) => {
                  set({ stampTarget: e.target.value.replace(/\D/g, '') });
                }}
              />
            </SettingRow>
            <SettingRow
              id="hediye"
              title="Hediye hizmet"
              description="Hediye hakkı kasada bu hizmetin kalemine uygulanır; kalem 0 ₺ olur."
            >
              <Select
                label="Hediye hizmet"
                hideLabel
                options={rewardOptions}
                value={draft.rewardServiceId}
                error={errors.rewardServiceId}
                aria-describedby="hediye-aciklama"
                onChange={(e) => {
                  set({ rewardServiceId: e.target.value });
                }}
              />
            </SettingRow>
            <SettingRow
              id="damga"
              title="Damga veren hizmetler"
              description="Seçili hizmetlerde damga yalnız bu hizmetlerden birini içeren randevuya düşer."
            >
              <Segmented<LoyaltyEligibleScope>
                legend="Damga veren hizmetler"
                name="damga"
                describedBy="damga-aciklama"
                options={scopeOptions}
                value={draft.eligibleScope}
                onChange={(value) => {
                  set({ eligibleScope: value });
                }}
              />
            </SettingRow>
            {draft.eligibleScope === 'SelectedServices' ? (
              <li className={styles.serviceList}>
                <fieldset className={styles.fieldset}>
                  <legend className={styles.legend}>Damga veren hizmetler</legend>
                  {services.map((service) => (
                    <Checkbox
                      key={service.id}
                      label={service.name}
                      checked={draft.eligibleServiceIds.includes(service.id)}
                      onChange={(e) => {
                        set({
                          eligibleServiceIds: e.target.checked
                            ? [...draft.eligibleServiceIds, service.id]
                            : draft.eligibleServiceIds.filter((id) => id !== service.id),
                        });
                      }}
                    />
                  ))}
                </fieldset>
                {errors.eligibleServiceIds ? (
                  <p className={styles.error} role="alert">
                    {errors.eligibleServiceIds}
                  </p>
                ) : null}
              </li>
            ) : null}
            <SettingRow
              id="gecerlilik"
              title="Hediyenin geçerliliği"
              description="Süre seçerseniz kullanılmayan hak bu sürenin sonunda düşer."
            >
              <Select
                label="Hediyenin geçerliliği"
                hideLabel
                options={validityOptions}
                value={draft.rewardValidityDays}
                aria-describedby="gecerlilik-aciklama"
                onChange={(e) => {
                  set({ rewardValidityDays: e.target.value });
                }}
              />
            </SettingRow>
          </SettingRows>
        </SettingsCard>
      </form>

      <SettingsCard title="Nasıl işler">
        <ul className={styles.rules}>
          <li>
            Damga, randevu <strong>Tamamlandı</strong> olunca düşer; bir randevu bir damga verir.
          </li>
          <li>
            Gelmedi ve iptal edilen randevu damga vermez. Tamamlanan randevunun tahsilatı iptal
            edilirse damga geri alınır.
          </li>
          <li>Yalnız hediye kalemiyle tamamlanan randevu damga vermez.</li>
          <li>
            Kâğıt karttan geçen veya yanlış düşen damgayı müşteri kartında <strong>Düzelt</strong>{' '}
            ile değiştirirsiniz.
          </li>
          <li>
            Kuralı değiştirir veya kapatırsanız toplanan damgalar ve kazanılmış haklar korunur.
          </li>
        </ul>
      </SettingsCard>

      <SettingsCard
        title="Müşteri nasıl görür"
        description="Rezervasyon sayfasındaki randevu sayfasında ve OMVILA uygulamasında. OMVILA ilerleme için SMS veya bildirim göndermez."
      >
        <div className={styles.preview}>
          <div className={styles.previewHead}>
            <span className={styles.previewTitle}>{`${session.brand.name} sadakat kartı`}</span>
            <span className={styles.previewCount}>
              {`${String(previewTarget - previewRemaining)}/${String(previewTarget)}`}
            </span>
          </div>
          <LoyaltyStamps
            stampCount={previewTarget - previewRemaining}
            stampTarget={previewTarget}
          />
          <p className={styles.previewText}>
            {rewardName
              ? `${String(previewRemaining)} randevu sonra ${rewardName} hediye`
              : `${String(previewRemaining)} randevu sonra hediye`}
          </p>
        </div>
      </SettingsCard>
    </SettingsLayout>
  );
}
