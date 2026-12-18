import { zodResolver } from '@hookform/resolvers/zod';
import { Banner, Button, Modal, TextArea, useToast } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { z } from 'zod';
import { useCompleteClosure, useRejectClosure } from './api';
import type { QueueClosure } from './api';
import styles from './Approvals.module.css';
import { decisionError } from './decision-error';
import { closureConsequences, closureDescription } from './labels';

interface ClosureModalProps {
  brandName: string;
  requestId: string;
  closure: QueueClosure;
  onClose: () => void;
}

/** platform-paneli/POnayKapatmaOnayla: "İşletmeyi kapat"; onayda abonelik iptal olur (adminCompleteBrandClosure). */
export function CompleteClosureModal({
  brandName,
  requestId,
  closure,
  onClose,
}: ClosureModalProps) {
  const toast = useToast();
  const complete = useCompleteClosure();
  const [failure, setFailure] = useState<ReturnType<typeof decisionError> | null>(null);

  // mutateAsync: başarıda satır kuyruktan düşer ve pencere kapanır.
  const confirm = async () => {
    setFailure(null);
    try {
      await complete.mutateAsync({ requestId, version: closure.version });
      toast.show({
        tone: 'basari',
        title: 'İşletme kapatıldı',
        message: `${brandName} salt okunur kaldı.`,
      });
      onClose();
    } catch (problem) {
      setFailure(decisionError(problem));
    }
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="İşletmeyi kapat"
      description={closureDescription(brandName, closure)}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="danger"
            loading={complete.isPending}
            loadingLabel="Kapatılıyor…"
            onClick={() => void confirm()}
          >
            Kapatmayı onayla
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {failure ? (
          <Banner tone="hata" title={failure.title}>
            {failure.text}
          </Banner>
        ) : null}
        <ul className={styles.consequences}>
          {closureConsequences(closure).map((line) => (
            <li key={line}>{line}</li>
          ))}
        </ul>
        <p className={styles.note}>Karar denetim kaydına yazılır.</p>
      </div>
    </Modal>
  );
}

// Sözleşme (AdminBrandClosureRejection): neden 3–300 karakter; sahibe e-postayla gider.
const schema = z.object({
  message: z
    .string()
    .trim()
    .min(3, 'Nedeni en az 3 harfle yazın.')
    .max(300, 'Neden en fazla 300 karakter olabilir.'),
});

type Form = z.infer<typeof schema>;

/** platform-paneli/POnayKapatmaReddet: talep reddedilir, işletmede hiçbir şey değişmez (adminRejectBrandClosure). */
export function RejectClosureModal({ brandName, requestId, closure, onClose }: ClosureModalProps) {
  const toast = useToast();
  const reject = useRejectClosure();
  const form = useForm<Form>({ resolver: zodResolver(schema), defaultValues: { message: '' } });

  const submit = form.handleSubmit(async ({ message }) => {
    try {
      await reject.mutateAsync({ requestId, version: closure.version, message });
      toast.show({
        tone: 'basari',
        title: 'Kapatma talebi reddedildi',
        message: `${brandName} açık kalır.`,
      });
      onClose();
    } catch (problem) {
      const failure = decisionError(problem);
      form.setError('root', { message: `${failure.title} ${failure.text}` });
    }
  });

  return (
    <Modal
      open
      onClose={onClose}
      title="Kapatma talebini reddet"
      description={closureDescription(brandName, closure)}
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="danger"
            type="submit"
            form="kapatma-reddet"
            loading={form.formState.isSubmitting}
            loadingLabel="Reddediliyor…"
          >
            Talebi reddet
          </Button>
        </>
      }
    >
      <form
        id="kapatma-reddet"
        className={styles.form}
        onSubmit={(event) => void submit(event)}
        noValidate
      >
        {form.formState.errors.root?.message ? (
          <Banner tone="hata" title="Reddedilemedi.">
            {form.formState.errors.root.message}
          </Banner>
        ) : null}
        <TextArea
          label="Neden"
          placeholder="İşletme sahibi telefonla vazgeçtiğini bildirdi."
          hint={
            closure.notifyEmail
              ? 'Sahibe e-postayla gider. İşletmede hiçbir şey değişmez; sahip yeniden talep gönderebilir.'
              : 'İşletmenin e-postası kayıtlı değil; nedeni sahibe telefonla bildirin. İşletmede hiçbir şey değişmez.'
          }
          error={form.formState.errors.message?.message}
          {...form.register('message')}
        />
      </form>
    </Modal>
  );
}
