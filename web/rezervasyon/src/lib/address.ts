interface BranchAddressParts {
  addressLine: string;
  district: string;
  /** Verilirse ilden önce " · " ile eklenir (salon başlığı). */
  city?: string;
}

/**
 * Şube adresi: "Moda Cad. 42, Kadıköy" veya il ile "Moda Cad. 42, Kadıköy · İstanbul". Adres işletme tarafından girilir
 * ve boş olabilir; boş parça atlanır, hepsi boşsa null (adres satırı gösterilmez).
 */
export function branchAddress(branch: BranchAddressParts): string | null {
  const street = [branch.addressLine, branch.district]
    .map((part) => part.trim())
    .filter(Boolean)
    .join(', ');
  const text = [street, branch.city?.trim() ?? ''].filter(Boolean).join(' · ');
  return text || null;
}
