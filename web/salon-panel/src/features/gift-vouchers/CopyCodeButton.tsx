import { Button } from '@omvila/ui-web/panel';
import { Check, Copy } from 'lucide-react';
import { useState } from 'react';

/** "Kodu kopyala" (HediyeCekiOlustu, HediyeCekiDetay): gösterim biçimiyle (7K4M-Q2PX) panoya. */
export function CopyCodeButton({ code, size }: { code: string; size?: 'sm' }) {
  const [copied, setCopied] = useState(false);
  return (
    <Button
      {...(size ? { size } : {})}
      icon={copied ? <Check size={14} aria-hidden="true" /> : <Copy size={14} aria-hidden="true" />}
      onClick={() => {
        void navigator.clipboard.writeText(code).then(
          () => {
            setCopied(true);
          },
          () => {
            setCopied(false);
          },
        );
      }}
      onBlur={() => {
        setCopied(false);
      }}
    >
      {copied ? 'Kod kopyalandı' : 'Kodu kopyala'}
    </Button>
  );
}
