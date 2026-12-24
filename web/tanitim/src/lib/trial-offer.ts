'use client';

import { useEffect, useSyncExternalStore } from 'react';
import { fetchTrialOffer } from './api';
import type { TrialOffer } from './api';
import { pricing } from './pricing';

// Geçerli deneme (publicGetTrialOffer, T-188). Site statiktir: sayfa pricing.json'daki standart denemeyle çizilir, kampanya
// sürüyorsa tarayıcıda güncellenir. Çağrı sayfa boyunca bir kez yapılır; başarısız olursa standart deneme kalır.
const standard: TrialOffer = {
  trialDays: pricing.trialDays,
  trialCredits: pricing.trialCredits,
  campaign: null,
};

let current = standard;
let requested = false;
const listeners = new Set<() => void>();

async function load(): Promise<void> {
  try {
    current = await fetchTrialOffer();
    for (const listener of listeners) listener();
  } catch {
    // Platforma ulaşılamadı: standart deneme gösterilir.
  }
}

function subscribe(listener: () => void): () => void {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export function useTrialOffer(): TrialOffer {
  useEffect(() => {
    if (requested) return;
    requested = true;
    void load();
  }, []);
  return useSyncExternalStore(
    subscribe,
    () => current,
    () => standard,
  );
}
