import { useSyncExternalStore } from 'react';

// Tarayıcının bağlantı durumu (navigator.onLine, online/offline olayları). Sunucuda çevrimiçi sayılır.

function subscribe(onChange: () => void) {
  window.addEventListener('online', onChange);
  window.addEventListener('offline', onChange);
  return () => {
    window.removeEventListener('online', onChange);
    window.removeEventListener('offline', onChange);
  };
}

export function useOnline(): boolean {
  return useSyncExternalStore(
    subscribe,
    () => navigator.onLine,
    () => true,
  );
}
