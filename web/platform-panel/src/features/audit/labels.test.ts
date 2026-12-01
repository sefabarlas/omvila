import { describe, expect, it } from 'vitest';
import { auditDetail } from './labels';
import type { AuditEntry } from './labels';

// Kural: platform-paneli/PDenetim "KVKK silme tamamlandı" satırının ayrıntısı "1 müşteri kaydı anonimleştirildi";
// sayı changes.count'tan, yoksa kart başına yazılan kayıt tek kart sayılır.
const entry = (patch: Partial<AuditEntry>): AuditEntry => ({
  id: 1,
  occurredUtc: '2026-11-19T23:02:00Z',
  actor: { type: 'System', id: null, name: null, platformRole: null },
  action: 'Anonymize',
  entityType: 'BrandCustomer',
  entityId: null,
  brand: null,
  changes: {},
  ...patch,
});

describe('denetim ayrıntısı', () => {
  it('KVKK anonimleştirme: müşteri kaydı sayısı', () => {
    expect(auditDetail(entry({ changes: { count: 1 } }))).toBe('1 müşteri kaydı anonimleştirildi');
    expect(auditDetail(entry({ changes: { count: 3 } }))).toBe('3 müşteri kaydı anonimleştirildi');
    expect(auditDetail(entry({ changes: { requestedVia: 'CustomerApp' } }))).toBe(
      '1 müşteri kaydı anonimleştirildi',
    );
  });

  it('abonelik durum geçişi aynen kalır', () => {
    expect(
      auditDetail(
        entry({
          action: 'Update',
          entityType: 'Subscription',
          changes: { status: 'ReadOnly', previousStatus: 'PastDue' },
        }),
      ),
    ).toBe('Ödeme gecikti → Salt okunur');
  });
});
