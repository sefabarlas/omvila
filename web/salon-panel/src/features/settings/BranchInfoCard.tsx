import { formatPhone } from '@omvila/ui-web/format';
import { TextField } from '@omvila/ui-web/panel';
import type { UseFormReturn } from 'react-hook-form';
import { z } from 'zod';
import type { Branch, BranchUpdate } from './branch-api';
import styles from './Settings.module.css';
import { SettingsCard } from './SettingsLayout';

// Uzunluk sınırları sözleşmeden (BranchUpdate); ad ve adres alanları boşaltılamaz.
export const branchInfoSchema = z.object({
  name: z.string().trim().min(2, 'Şube adı en az 2 karakter olmalı.').max(120),
  addressLine: z.string().trim().min(1, 'Adresi girin.').max(300),
  district: z.string().trim().min(1, 'İlçeyi girin.').max(80),
  city: z.string().trim().min(1, 'İli girin.').max(80),
  phone: z.string().trim(),
});

export type BranchInfoValues = z.infer<typeof branchInfoSchema>;

export const branchPhoneMessage = 'Telefon numarasını kontrol edin: 0216 330 40 40';

export function toBranchInfo(branch: Branch): BranchInfoValues {
  return {
    name: branch.name,
    addressLine: branch.addressLine,
    district: branch.district,
    city: branch.city,
    phone: branch.phone ? formatPhone(branch.phone) : '',
  };
}

/** Yalnız değişen alanlar; boş telefon "yok" demektir (null). Telefonu sunucu E.164'e çevirir ve doğrular. */
export function changedBranchInfo(branch: Branch, values: BranchInfoValues): BranchUpdate {
  const saved = toBranchInfo(branch);
  const body: BranchUpdate = {};
  for (const key of ['name', 'addressLine', 'district', 'city'] as const) {
    if (values[key] !== saved[key]) {
      body[key] = values[key];
    }
  }

  if (values.phone !== saved.phone) {
    body.phone = values.phone === '' ? null : values.phone;
  }

  return body;
}

/** AyarlarSube "<şube> · şube bilgileri": rezervasyon sayfasında ve müşteri uygulamasında görünen şube bilgileri. */
export function BranchInfoCard({
  branchName,
  form,
}: {
  branchName: string;
  form: UseFormReturn<BranchInfoValues>;
}) {
  const { errors } = form.formState;
  return (
    <SettingsCard
      title={`${branchName} · şube bilgileri`}
      description="Rezervasyon sayfasında ve müşteri uygulamasında görünür."
    >
      <div className={styles.grid}>
        <TextField
          label="Şube adı"
          error={errors.name?.message}
          {...form.register('name')}
        />
        <TextField
          label="Şube telefonu"
          type="tel"
          inputMode="tel"
          placeholder="0216 330 40 40"
          error={errors.phone?.message}
          {...form.register('phone')}
        />
        <TextField
          className={styles.full}
          label="Adres"
          autoComplete="street-address"
          error={errors.addressLine?.message}
          {...form.register('addressLine')}
        />
        <TextField
          label="İlçe"
          error={errors.district?.message}
          {...form.register('district')}
        />
        <TextField
          label="İl"
          error={errors.city?.message}
          {...form.register('city')}
        />
      </div>
    </SettingsCard>
  );
}
