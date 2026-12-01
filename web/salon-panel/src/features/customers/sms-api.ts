import { unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { queryOptions, useMutation, useQueryClient } from '@tanstack/react-query';
import type { Api } from '@/app/api';
import { useApi } from '@/app/api-context';
import { queryKeys } from '@/app/query-keys';

// Müşteri kartı "SMS gönder" (T-137): şablondan seçmeli, serbest metin yok. Yalnız üretilmiş istemciyle (api-client-ts).

export type CustomerSmsOptions = components['schemas']['CustomerSmsOptions'];
export type CustomerSmsTemplateOption = components['schemas']['CustomerSmsTemplateOption'];
export type CustomerSmsTemplate = components['schemas']['CustomerSmsTemplate'];
export type CustomerSmsSendResult = components['schemas']['CustomerSmsSendResult'];

/** Pencere verisi: şablonlar (uygunluk, önizleme) ve kalan kontör; her açılışta tazelenir. */
export function customerSmsOptionsQuery(api: Api, brandCustomerId: string) {
  return queryOptions({
    queryKey: queryKeys.customerSmsOptions(brandCustomerId),
    queryFn: () =>
      unwrap(
        api.GET('/api/v1/manage/customers/{brandCustomerId}/sms', {
          params: { path: { brandCustomerId } },
        }),
      ),
    staleTime: 0,
  });
}

/** "SMS'i gönder": pencere başına bir Idempotency-Key (çift tıklamada ikinci SMS gitmez). */
export function useSendCustomerSms(brandCustomerId: string) {
  const api = useApi();
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: ({
      key,
      template,
      appointmentId,
    }: {
      key: string;
      template: CustomerSmsTemplate;
      appointmentId?: string;
    }) =>
      unwrap(
        api.POST('/api/v1/manage/customers/{brandCustomerId}/sms', {
          params: { path: { brandCustomerId }, header: { 'Idempotency-Key': key } },
          body: appointmentId ? { template, appointmentId } : { template },
        }),
      ),
    onSuccess: () =>
      // Kontör ve kapora hatırlatma hakkı değişti; randevu ayrıntısı (kapora geçmişi) da yenilenir.
      Promise.all([
        queryClient.invalidateQueries({ queryKey: queryKeys.customerSmsOptions(brandCustomerId) }),
        queryClient.invalidateQueries({ queryKey: ['appointments'] }),
      ]),
  });
}
