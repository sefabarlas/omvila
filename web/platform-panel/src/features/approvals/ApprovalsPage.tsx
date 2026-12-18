import { formatCount } from '@omvila/ui-web/format';
import { Avatar, Badge, Banner, Button, EmptyState, Tabs, useToast } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { Check, History } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { useNow } from '@/app/clock';
import { useSession } from '@/app/session';
import { Page } from '@/shared/Page';
import { QueryState } from '@/shared/QueryState';
import { approvalQueueQuery, useApproveSender, useMatchNotice } from './api';
import type { ApprovalItem, ApprovalQueue, QueueClosure, QueueNotice, QueueSender } from './api';
import styles from './Approvals.module.css';
import { CompleteClosureModal, RejectClosureModal } from './ClosureModals';
import { decisionError } from './decision-error';
import {
  checkReason,
  closureDetails,
  expectedAmountText,
  noticeHeadline,
  waitingDays,
  waitingText,
} from './labels';
import { RejectSenderModal } from './RejectSenderModal';

export type ApprovalTab = 'havale' | 'sms' | 'kapatma';

/**
 * platform-paneli/POnay ve POnayBos: bekleyen havale bildirimleri, SMS gönderen adı başvuruları ve işletmeyi kapatma
 * talepleri (en eski üstte). "Kod tutuyor" adayı olan bildirim listeden eşleştirilir; diğerleri "İncele" ile
 * POnayDetay'da karara bağlanır. Kapatma talebi (POnayKapatma, R1) yalnız platform.brands.manage izninde görünür.
 */
export function ApprovalsPage({ tab }: { tab: ApprovalTab | undefined }) {
  const query = useQuery(approvalQueueQuery(useApi()));
  const now = useNow();
  const queue = query.data;
  const total = queue ? pendingTotal(queue) : 0;
  const context = !queue
    ? undefined
    : total === 0
      ? 'Bekleyen yok'
      : `${formatCount(total)} bekleyen${
          queue.oldestSubmittedUtc
            ? ` · en eskisi ${
                waitingDays(queue.oldestSubmittedUtc, now) === 0
                  ? 'bugün'
                  : `${formatCount(waitingDays(queue.oldestSubmittedUtc, now))} gün`
              }`
            : ''
        }`;

  return (
    <Page title="Onay kuyrukları" {...(context ? { context } : {})}>
      <QueryState query={query}>{(data) => <Queue queue={data} tab={tab} />}</QueryState>
    </Page>
  );
}

/** Bekleyen toplamı; kapatma talebi sayısı izin yoksa API'de 0'dır. */
function pendingTotal(queue: ApprovalQueue): number {
  return queue.paymentNoticeCount + queue.smsSenderCount + queue.brandClosureCount;
}

const emptyTabTitles: Record<ApprovalTab, string> = {
  havale: 'Bekleyen havale bildirimi yok',
  sms: 'Bekleyen SMS başlığı yok',
  kapatma: 'Bekleyen kapatma talebi yok',
};

function Queue({ queue, tab }: { queue: ApprovalQueue; tab: ApprovalTab | undefined }) {
  const navigate = useNavigate();
  const { can } = useSession();
  const canDecideSenders = can('platform.sms-senders.decide');
  const canDecideClosures = can('platform.brands.manage');
  if (pendingTotal(queue) === 0) {
    return (
      <div className={styles.emptyCard}>
        <EmptyState
          icon={<Check size={22} />}
          title="Bekleyen onay yok"
          description="Havale ile ödenen abonelik ve kontör bildirimleri ile SMS gönderen adı talepleri burada sıraya girer. En eskisi en üstte durur."
          actions={
            <Button
              icon={<History size={16} aria-hidden="true" />}
              onClick={() => void navigate({ to: '/denetim' })}
            >
              Denetim kaydı
            </Button>
          }
        />
      </div>
    );
  }

  // Varsayılan sekme: havale bildirimi varsa o, yoksa bekleyeni olan ilk sekme. İzni olmayan sekme adres elle
  // yazılsa da açılmaz.
  const allowed: Record<ApprovalTab, boolean> = {
    havale: true,
    sms: canDecideSenders,
    kapatma: canDecideClosures,
  };
  const fallback: ApprovalTab =
    queue.paymentNoticeCount === 0 && canDecideSenders && queue.smsSenderCount > 0
      ? 'sms'
      : queue.paymentNoticeCount === 0 && canDecideClosures && queue.brandClosureCount > 0
        ? 'kapatma'
        : queue.paymentNoticeCount === 0 && canDecideSenders
          ? 'sms'
          : 'havale';
  const active: ApprovalTab = tab && allowed[tab] ? tab : fallback;
  const itemType = { havale: 'PaymentNotice', sms: 'SmsSender', kapatma: 'BrandClosure' }[active];
  const items = queue.items.filter((item) => item.type === itemType);
  const tabs = [
    { value: 'havale', label: 'Havale bildirimi', count: queue.paymentNoticeCount },
    ...(canDecideSenders
      ? [{ value: 'sms', label: 'SMS başlığı', count: queue.smsSenderCount }]
      : []),
    ...(canDecideClosures
      ? [{ value: 'kapatma', label: 'Kapatma talebi', count: queue.brandClosureCount }]
      : []),
  ];

  return (
    <div className={styles.queue}>
      <Tabs
        label="Onay kuyrukları"
        idPrefix="onay"
        items={tabs}
        value={active}
        onChange={(next) =>
          void navigate({
            to: '/onay',
            search: next === 'sms' || next === 'kapatma' ? { sekme: next } : {},
          })
        }
      />
      <div role="tabpanel" id={`onay-panel-${active}`} aria-labelledby={`onay-tab-${active}`}>
        {items.length === 0 ? (
          <div className={styles.emptyCard}>
            <EmptyState
              icon={<Check size={22} />}
              title={emptyTabTitles[active]}
              description={
                active === 'kapatma'
                  ? 'İşletme sahibi İşletme uygulamasında “Hesabı sil” ile talep gönderdiğinde burada sıraya girer.'
                  : 'Yeni talep geldiğinde burada sıraya girer.'
              }
            />
          </div>
        ) : (
          <ul className={styles.list} aria-label="Bekleyen kayıtlar">
            {items.map((item) =>
              item.paymentNotice ? (
                <NoticeItem key={item.id} item={item} notice={item.paymentNotice} />
              ) : item.smsSender ? (
                <SenderItem key={item.id} item={item} sender={item.smsSender} />
              ) : item.brandClosure ? (
                <ClosureItem key={item.id} item={item} closure={item.brandClosure} />
              ) : null,
            )}
          </ul>
        )}
      </div>
      {active === 'kapatma' ? (
        <p className={styles.note}>
          Onaylanan talepte abonelik hemen iptal olur: panel ve İşletme uygulaması salt okunur
          kalır, online rezervasyon ve SMS kapanır, süre dolunca marka arşivlenir. Kapatma
          taleplerini yalnız Yönetici rolü görür.
        </p>
      ) : (
        <p className={styles.note}>
          Eşleşen havale aboneliği ya da kontörü hemen açar ve markaya bildirim gider. Müşteri
          kaporaları buraya düşmez; onları salon kendisi işaretler.
        </p>
      )}
    </div>
  );
}

function NoticeItem({ item, notice }: { item: ApprovalItem; notice: QueueNotice }) {
  const navigate = useNavigate();
  const toast = useToast();
  const now = useNow();
  const match = useMatchNotice();
  const [failure, setFailure] = useState<ReturnType<typeof decisionError> | null>(null);
  const candidate = notice.candidate;
  const codeMatches = candidate?.verdict === 'CodeMatches';
  const details = [
    `Açıklama ${notice.transferCode}`,
    codeMatches ? 'tutar ve açıklama tutuyor' : expectedAmountText(notice.expectedAmount),
    notice.senderName ? `gönderen “${notice.senderName}”` : null,
    notice.hasReceipt ? 'dekont yüklendi' : null,
    waitingText(item.submittedUtc, now),
  ].filter(Boolean);
  const open = () => void navigate({ to: '/onay/havale/$noticeId', params: { noticeId: item.id } });
  const searchBank = () =>
    void navigate({ to: '/onay/banka-hareketleri', search: { q: notice.transferCode } });

  // mutateAsync: başarıda satır kuyruktan düşer; çağrı başına geri çağrı kaybolmasın.
  const matchCandidate = async () => {
    if (!candidate) {
      return;
    }

    setFailure(null);
    try {
      await match.mutateAsync({
        noticeId: item.id,
        version: notice.version,
        bankTransactionId: candidate.bankTransactionId,
      });
      toast.show({
        tone: 'basari',
        title: 'Havale eşleştirildi',
        message: `${item.brandName} markasına bildirim gitti.`,
      });
    } catch (problem) {
      setFailure(decisionError(problem));
    }
  };

  return (
    <li className={styles.item}>
      <div className={styles.row}>
        <Avatar name={item.brandName} size="sm" />
        <div className={styles.body}>
          <p className={styles.title}>
            {item.brandName} <span>· {noticeHeadline(notice)}</span>
          </p>
          <span>{details.join(' · ')}</span>
        </div>
        <div className={styles.actions}>
          {codeMatches ? (
            <>
              <Button size="sm" onClick={open}>
                İncele
              </Button>
              <Button
                size="sm"
                variant="primary"
                icon={<Check size={14} aria-hidden="true" />}
                loading={match.isPending}
                loadingLabel="Eşleştiriliyor…"
                onClick={() => void matchCandidate()}
                aria-label={`${item.brandName} havalesini eşleştir`}
              >
                Eşleştir
              </Button>
            </>
          ) : (
            <>
              <Button size="sm" onClick={searchBank}>
                Banka hareketlerinde ara
              </Button>
              <Button size="sm" variant="primary" onClick={open}>
                İncele
              </Button>
            </>
          )}
        </div>
      </div>
      {codeMatches ? (
        <div className={styles.badgeRow}>
          <Badge tone="marka">Bankada eşleşen hareket var</Badge>
        </div>
      ) : candidate ? (
        <Banner tone="uyari" title="Kontrol edin:">
          {checkReason(candidate, 'queue')}
        </Banner>
      ) : (
        <p className={styles.note}>Aday aralığında eşleşmemiş banka hareketi yok.</p>
      )}
      {failure ? (
        <Banner tone="hata" title={failure.title}>
          {failure.text}
        </Banner>
      ) : null}
    </li>
  );
}

function SenderItem({ item, sender }: { item: ApprovalItem; sender: QueueSender }) {
  const toast = useToast();
  const now = useNow();
  const approve = useApproveSender();
  const [rejecting, setRejecting] = useState(false);
  const [failure, setFailure] = useState<ReturnType<typeof decisionError> | null>(null);
  const approveSender = async () => {
    setFailure(null);
    try {
      await approve.mutateAsync({ senderId: item.id, version: sender.version });
      toast.show({
        tone: 'basari',
        title: 'SMS gönderen adı onaylandı',
        message: `${item.brandName} SMS'leri ${sender.requestedName} adıyla gidecek.`,
      });
    } catch (problem) {
      setFailure(decisionError(problem));
    }
  };

  return (
    <li className={styles.item}>
      <div className={styles.row}>
        <Avatar name={item.brandName} size="sm" />
        <div className={styles.body}>
          <p className={styles.title}>
            {item.brandName} <span>· SMS gönderen adı</span>
          </p>
          <span>
            {`${sender.requestedName} · şu an ${sender.currentEffectiveName} adıyla gidiyor · ${waitingText(item.submittedUtc, now)}`}
          </span>
        </div>
        <div className={styles.actions}>
          <Button
            size="sm"
            variant="danger"
            onClick={() => {
              setRejecting(true);
            }}
            aria-label={`${sender.requestedName} adını reddet`}
          >
            Reddet
          </Button>
          <Button
            size="sm"
            variant="primary"
            icon={<Check size={14} aria-hidden="true" />}
            loading={approve.isPending}
            loadingLabel="Onaylanıyor…"
            aria-label={`${sender.requestedName} adını onayla`}
            onClick={() => void approveSender()}
          >
            Onayla
          </Button>
        </div>
      </div>
      {failure ? (
        <Banner tone="hata" title={failure.title}>
          {failure.text}
        </Banner>
      ) : null}
      {rejecting ? (
        <RejectSenderModal
          brandName={item.brandName}
          senderId={item.id}
          sender={sender}
          onClose={() => {
            setRejecting(false);
          }}
        />
      ) : null}
    </li>
  );
}

function ClosureItem({ item, closure }: { item: ApprovalItem; closure: QueueClosure }) {
  const now = useNow();
  const [dialog, setDialog] = useState<'complete' | 'reject' | null>(null);
  const close = () => {
    setDialog(null);
  };

  return (
    <li className={styles.item}>
      <div className={styles.row}>
        <Avatar name={item.brandName} size="sm" />
        <div className={styles.body}>
          <p className={styles.title}>
            {item.brandName} <span>· İşletmeyi kapatma talebi</span>
          </p>
          <span>{closureDetails(closure, item.submittedUtc, now)}</span>
        </div>
        <div className={styles.actions}>
          <Button
            size="sm"
            onClick={() => {
              setDialog('reject');
            }}
            aria-label={`${item.brandName} kapatma talebini reddet`}
          >
            Reddet
          </Button>
          <Button
            size="sm"
            variant="danger"
            onClick={() => {
              setDialog('complete');
            }}
            aria-label={`${item.brandName} işletmesini kapat`}
          >
            Kapatmayı onayla
          </Button>
        </div>
      </div>
      {closure.notifyEmail ? null : (
        <Banner tone="uyari" title="E-posta yok:">
          işletmenin e-postası kayıtlı değil; kararı sahibe telefonla bildirin.
        </Banner>
      )}
      {dialog === 'complete' ? (
        <CompleteClosureModal
          brandName={item.brandName}
          requestId={item.id}
          closure={closure}
          onClose={close}
        />
      ) : null}
      {dialog === 'reject' ? (
        <RejectClosureModal
          brandName={item.brandName}
          requestId={item.id}
          closure={closure}
          onClose={close}
        />
      ) : null}
    </li>
  );
}
