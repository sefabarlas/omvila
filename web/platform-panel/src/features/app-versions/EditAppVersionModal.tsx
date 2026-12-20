import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount } from '@omvila/ui-web/format';
import { Banner, Button, Checkbox, Modal, TextField, useToast } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { appVersionImpactQuery, useUpdateAppVersionPolicy } from './api';
import type { AppVersionPolicy } from './api';
import styles from './AppVersions.module.css';
import { appNames, compareVersions, parseVersion, platformNames, storeName } from './labels';

const formatError = 'Sürümü 1.1.0 gibi noktayla ayrılmış üç sayıyla yazın.';
const orderError = 'Önerilen sürüm en düşük sürümden eski olamaz.';

/** Sunucunun alan hatası (errors.minimumVersion = [invalid_format] …) → alan metni. */
function serverFieldError(codes: string[] | undefined): string | undefined {
  if (!codes?.length) return undefined;
  return codes.includes('out_of_range') ? orderError : formatError;
}

/**
 * platform-paneli/PSurumDuzenle (adminUpdateAppVersionPolicy, If-Match). En düşük sürüm yükselirken etkilenecek cihaz
 * sayısı uyarısı (adminGetAppVersionImpact) ve "… herkese açık" mağaza onayı; onay yoksa kaydedilmez. Düşürmek ve
 * önerileni değiştirmek onay istemez.
 */
export function EditAppVersionModal({
  policy,
  deviceWindowDays,
  onClose,
  onRefresh,
}: {
  policy: AppVersionPolicy;
  deviceWindowDays: number;
  onClose: () => void;
  onRefresh: () => void;
}) {
  const api = useApi();
  const toast = useToast();
  const update = useUpdateAppVersionPolicy();
  const [minimum, setMinimum] = useState(policy.minimumVersion);
  const [recommended, setRecommended] = useState(policy.recommendedVersion);
  const [confirmed, setConfirmed] = useState(false);
  const [errors, setErrors] = useState<{
    minimum?: string | undefined;
    recommended?: string | undefined;
  }>({});
  const [failure, setFailure] = useState<{ conflict: true } | string | null>(null);

  const nextMinimum = minimum.trim();
  const raising =
    parseVersion(nextMinimum) !== null && compareVersions(nextMinimum, policy.minimumVersion) > 0;
  const impact = useQuery(appVersionImpactQuery(api, policy, nextMinimum, raising));
  const windowDays = impact.data?.deviceWindowDays ?? deviceWindowDays;

  const submit = async () => {
    setFailure(null);
    const next: typeof errors = {};
    const nextRecommended = recommended.trim();
    if (!parseVersion(nextMinimum)) next.minimum = formatError;
    if (!parseVersion(nextRecommended)) next.recommended = formatError;
    else if (!next.minimum && compareVersions(nextRecommended, nextMinimum) < 0)
      next.recommended = orderError;
    setErrors(next);
    if (next.minimum || next.recommended) return;
    try {
      await update.mutateAsync({
        policy,
        body: {
          minimumVersion: nextMinimum,
          recommendedVersion: nextRecommended,
          storeAvailabilityConfirmed: raising && confirmed,
        },
      });
      toast.show({ tone: 'basari', title: 'Sürüm kuralı kaydedildi' });
      onClose();
    } catch (problem) {
      if (problem instanceof ApiProblem && problem.status === 412) {
        setFailure({ conflict: true });
        return;
      }

      if (problem instanceof ApiProblem && problem.status === 400) {
        const server = {
          minimum: serverFieldError(problem.errors.minimumVersion),
          recommended: serverFieldError(problem.errors.recommendedVersion),
        };
        if (server.minimum || server.recommended) {
          setErrors(server);
          return;
        }
      }

      setFailure(errorMessage(problem instanceof ApiProblem ? problem.code : undefined));
    }
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Sürüm kuralını düzenle"
      description={`${appNames[policy.app]} · ${platformNames[policy.platform]}`}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            disabled={raising && !confirmed}
            loading={update.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={() => void submit()}
          >
            Kaydet
          </Button>
        </>
      }
    >
      <div className={styles.editor}>
        {typeof failure === 'object' && failure !== null ? (
          <Banner
            tone="uyari"
            title="Kayıt çakışması."
            action={
              <Button
                size="sm"
                onClick={() => {
                  onRefresh();
                  onClose();
                }}
              >
                Yenile
              </Button>
            }
          >
            Kural başka biri tarafından değiştirildi. Güncel değerlerle yeniden düzenleyin.
          </Banner>
        ) : failure ? (
          <Banner tone="hata" title="Sürüm kuralı kaydedilemedi.">
            {failure}
          </Banner>
        ) : null}
        <TextField
          label="En düşük sürüm"
          inputMode="decimal"
          autoComplete="off"
          className={styles.version}
          hint="Bunun altındaki sürüm açılmaz; kullanıcı güncelleme ekranını görür."
          value={minimum}
          error={errors.minimum}
          onChange={(event) => {
            setMinimum(event.target.value);
            setConfirmed(false);
          }}
        />
        <TextField
          label="Önerilen sürüm"
          inputMode="decimal"
          autoComplete="off"
          className={styles.version}
          hint="Bunun altındaki sürümde ana ekranda kapatılabilir şerit çıkar."
          value={recommended}
          error={errors.recommended}
          onChange={(event) => {
            setRecommended(event.target.value);
          }}
        />
        {raising ? (
          <>
            <Banner
              tone="uyari"
              title={`En düşük sürüm ${policy.minimumVersion} → ${nextMinimum}.`}
            >
              {impact.data
                ? `Son ${formatCount(windowDays)} günde görülen ${formatCount(impact.data.devicesBelow)} cihaz güncellemeden uygulamayı kullanamayacak.`
                : 'Bu sürümün altındaki cihazlar güncellemeden uygulamayı kullanamayacak.'}
            </Banner>
            <Checkbox
              label={`${nextMinimum} ${storeName(policy.platform)} herkese açık`}
              description="Kaydetmek için gerekli. Mağazada yayında olmayan sürüme yükseltirseniz kullanıcı güncelleyemez."
              checked={confirmed}
              onChange={(event) => {
                setConfirmed(event.target.checked);
              }}
            />
          </>
        ) : null}
      </div>
    </Modal>
  );
}
