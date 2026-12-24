import { Banner, Button } from '@omvila/ui-web/panel';

/** Kampanya kaydında veya bitirmede 412: güncel listeyle yeniden başlatır. */
export function ConflictBanner({
  onRefresh,
  onClose,
}: {
  onRefresh: () => void;
  onClose: () => void;
}) {
  return (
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
      Kampanya başka biri tarafından değiştirildi. Güncel değerlerle yeniden deneyin.
    </Banner>
  );
}
