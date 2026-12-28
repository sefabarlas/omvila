import { BusinessTypePage } from '@/components/BusinessTypePage';
import { businessTypes } from '@/lib/business-types';
import { businessTypeMetadata } from '@/lib/metadata';

const type = businessTypes['fotograf-studyosu'];

export const metadata = businessTypeMetadata(type);

export default function Page() {
  return <BusinessTypePage type={type} />;
}
