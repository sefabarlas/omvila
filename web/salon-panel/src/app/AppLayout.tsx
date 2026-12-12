import emblemUrl from '@omvila/design-tokens/assets/logos/omvila-amblem-ters.svg';
import { Sidebar } from '@omvila/ui-web/panel';
import type { SidebarGroup } from '@omvila/ui-web/panel';
import { useQueryClient } from '@tanstack/react-query';
import { Outlet, useLocation, useNavigate } from '@tanstack/react-router';
import { Menu, X } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { useApi } from './api-context';
import { auth } from './auth';
import { useTheme } from './theme';
import { BranchContext } from './branch';
import styles from './AppLayout.module.css';
import { menuIcons } from './menu-icons';
import { activeMenuKey, isPersonalView, visibleMenu } from './menu';
import { roleLabels } from './roles';
import { useSession } from './session';

/**
 * Oturumlu panel düzeni: izinle süzülmüş kenar menü, abonelik şeridi, sayfa içeriği. 599 px ve altında kenar menü
 * gizlenir; üstteki şeritteki Menü düğmesi onu içeriğin üstünde çekmece olarak açar (salon-paneli/TelefonMenu).
 */
export function AppLayout() {
  const { session, can } = useSession();
  const navigate = useNavigate();
  const api = useApi();
  const queryClient = useQueryClient();
  const theme = useTheme();
  const { pathname } = useLocation();
  const entries = visibleMenu(can);
  // Çıkış: sunucu yenileme çerezini siler ve zinciri iptal eder; istek başarısız olsa da yerel oturum kapanır.
  const signOut = async () => {
    try {
      await api.POST('/api/v1/manage/auth/logout');
    } catch {
      // Ağ hatasında da yerel oturum kapanır.
    }
    auth.setToken(null);
    queryClient.clear();
    await navigate({ to: '/giris' });
  };
  const personal = isPersonalView(can);
  const groups: SidebarGroup[] = (
    [
      ['benim', 'Benim'],
      ['isletme', 'İşletme'],
      ['yonetim', 'Yönetim'],
    ] as const
  )
    .map(([key, title]) => ({
      title,
      items: entries
        .filter((e) => e.group === key)
        .map((e) => ({ key: e.key, label: e.label, href: e.to, icon: menuIcons[e.key] })),
    }))
    .filter((group) => group.items.length > 0);
  const [branchId, setBranchId] = useState(session.branches[0]?.id);
  const branchName = session.branches.find((branch) => branch.id === branchId)?.name;
  // Çekmece açıldığı sayfaya bağlı: sayfa değişince (bağlantı seçildi) kendiliğinden kapanır.
  const [menuOpenAt, setMenuOpenAt] = useState<string | null>(null);
  const menuOpen = menuOpenAt === pathname;
  const setMenuOpen = (open: boolean) => {
    setMenuOpenAt(open ? pathname : null);
  };
  const menuButton = useRef<HTMLButtonElement>(null);
  // Esc çekmeceyi kapatır, odak Menü düğmesine döner.
  useEffect(() => {
    if (!menuOpen) {
      return;
    }

    const onKey = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setMenuOpenAt(null);
        menuButton.current?.focus();
      }
    };
    document.addEventListener('keydown', onKey);
    return () => {
      document.removeEventListener('keydown', onKey);
    };
  }, [menuOpen]);

  return (
    <BranchContext.Provider value={{ branchId, setBranchId }}>
      <div className={styles.shell}>
        <a className={styles.skip} href="#icerik">
          İçeriğe geç
        </a>
        <div className={styles.mobileBar}>
          <button
            ref={menuButton}
            type="button"
            className={styles.menuButton}
            aria-label={menuOpen ? 'Menüyü kapat' : 'Menüyü aç'}
            aria-expanded={menuOpen}
            aria-controls="ana-menu"
            onClick={() => {
              setMenuOpen(!menuOpen);
            }}
          >
            {menuOpen ? <X size={22} aria-hidden="true" /> : <Menu size={22} aria-hidden="true" />}
          </button>
          <img className={styles.emblem} src={emblemUrl} alt="OMVILA" />
          {branchName ? <span className={styles.branchName}>{branchName}</span> : null}
        </div>
        {menuOpen ? (
          <div
            className={styles.scrim}
            aria-hidden="true"
            onClick={() => {
              setMenuOpen(false);
            }}
          />
        ) : null}
        <div
          id="ana-menu"
          className={menuOpen ? [styles.sidebar, styles.open].join(' ') : styles.sidebar}
        >
          <Sidebar
            groups={groups}
            active={activeMenuKey(pathname, personal)}
            onNavigate={(item) => void navigate({ to: item.href })}
            branches={session.branches}
            {...(branchId ? { branchId } : {})}
            onBranchChange={setBranchId}
            user={{
              name: session.user.fullName || session.brand.name,
              role: roleLabels[session.membership.role] ?? '',
            }}
            {...(session.membership.staffId
              ? { onProfile: () => void navigate({ to: '/profil' }) }
              : {})}
            onSignOut={() => void signOut()}
            theme={{ preference: theme.preference, onChange: theme.setPreference }}
          />
        </div>
        <main id="icerik" className={styles.main}>
          <Outlet />
        </main>
      </div>
    </BranchContext.Provider>
  );
}
