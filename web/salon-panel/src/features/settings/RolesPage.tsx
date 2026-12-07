import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import {
  Avatar,
  Badge,
  Button,
  DataTable,
  EmptyState,
  Skeleton,
  Switch,
  useToast,
} from '@omvila/ui-web/panel';
import type { BadgeTone } from '@omvila/ui-web/panel';
import { useQuery, useSuspenseQueries } from '@tanstack/react-query';
import { Check, Users } from 'lucide-react';
import { Suspense, useState } from 'react';
import type { ReactNode } from 'react';
import { useApi } from '@/app/api-context';
import { useSelectedBranch } from '@/app/branch';
import { useSession } from '@/app/session';
import { servicesQuery, staffQuery } from '@/features/services/api';
import { AddStaffDrawer } from '@/features/staff/AddStaffDrawer';
import { EditUserModal } from './EditUserModal';
import kvkk from './Kvkk.module.css';
import {
  membershipRoleLabels,
  roleGroupLabels,
  roleMatrixQuery,
  staffPermissionsQuery,
  useUpdateStaffPermissions,
  userStatusLabels,
  usersQuery,
} from './roles-api';
import type {
  ManageUser,
  RoleAccessLevel,
  RoleMatrixRow,
  StaffPermissionSettings,
} from './roles-api';
import { describeSaveError } from './save-error';
import roles from './Roles.module.css';
import styles from './Settings.module.css';
import { SettingsLayout } from './SettingsLayout';

const statusTone: Record<ManageUser['status'], BadgeTone> = {
  Active: 'basari',
  Invited: 'notr',
  Disabled: 'notr',
};

function loadError(error: unknown, title: string, retry: () => void) {
  return (
    <EmptyState
      headingLevel={3}
      title={title}
      description={errorMessage(error instanceof ApiProblem ? error.code : undefined)}
      actions={<Button onClick={retry}>Tekrar dene</Button>}
    />
  );
}

/** Matris hücresi: tam ve şube düzeyi onay işareti, "Kendi", yoksa "—". */
function AccessCell({ level }: { level: RoleAccessLevel }) {
  switch (level) {
    case 'All':
    case 'Branch':
      return (
        <span className={[roles.level, roles.allowed].join(' ')}>
          <Check size={16} aria-label={level === 'All' ? 'Tam' : 'Kendi şubesinde'} />
        </span>
      );
    case 'Own':
      return <span className={roles.level}>Kendi</span>;
    default:
      return (
        <span className={roles.level} aria-label="Yok">
          —
        </span>
      );
  }
}

/**
 * Ayarlar → Roller ve yetkiler (salon-paneli/AyarlarRoller; K6). Kullanıcılar tablosu ve salt okunur rol matrisi;
 * "Düzenle" rolü ve şubeleri değiştirir. "Kullanıcı ekle" ayrı uç değil, personel davet akışıdır (manageCreateStaff).
 * Markaya özel rol yok; matris düzenlenmez. settings.roles (yalnız işletme sahibi).
 */
export function RolesPage() {
  const api = useApi();
  const { session } = useSession();
  const users = useQuery(usersQuery(api));
  const matrix = useQuery(roleMatrixQuery(api));
  const [editing, setEditing] = useState<ManageUser | null>(null);
  const [adding, setAdding] = useState(false);
  const branchNames = new Map(session.branches.map((b) => [b.id, b.name]));
  const branchText = (user: ManageUser) =>
    user.role === 'Owner' || user.branchIds.length === 0
      ? 'Tümü'
      : user.branchIds.map((id) => branchNames.get(id) ?? '—').join(', ');

  return (
    <SettingsLayout context="Kim neyi görebilir">
      <section className={kvkk.tableCard} aria-labelledby="kullanicilar">
        <div className={kvkk.tableHead}>
          <h2 id="kullanicilar" className={styles.cardTitle}>
            Kullanıcılar
          </h2>
          <Button
            size="sm"
            variant="ghost"
            className={roles.addUser}
            onClick={() => {
              setAdding(true);
            }}
          >
            Kullanıcı ekle
          </Button>
        </div>
        {users.isPending ? (
          <Skeleton variant="block" height="200px" />
        ) : users.isError ? (
          loadError(users.error, 'Kullanıcılar yüklenemedi', () => void users.refetch())
        ) : (
          <DataTable<ManageUser>
            caption="Kullanıcılar"
            rows={users.data.items}
            rowKey={(user) => user.userId}
            empty={
              <EmptyState
                icon={<Users size={24} />}
                headingLevel={3}
                title="Kullanıcı yok"
                description="Personel eklediğinizde telefonuyla giriş yapar ve burada rolüyle görünür."
              />
            }
            columns={[
              {
                key: 'name',
                label: 'Ad',
                render: (user) => (
                  <span className={roles.person}>
                    <Avatar name={user.fullName} size="sm" />
                    <span>
                      {user.fullName}
                      {user.isCurrentUser ? <span className={roles.you}> (siz)</span> : null}
                    </span>
                  </span>
                ),
              },
              { key: 'role', label: 'Rol', render: (user) => membershipRoleLabels[user.role] },
              { key: 'branch', label: 'Şube', render: branchText },
              {
                key: 'status',
                label: 'Durum',
                render: (user) => (
                  <Badge tone={statusTone[user.status]}>{userStatusLabels[user.status]}</Badge>
                ),
              },
              {
                key: 'actions',
                label: 'Eylem',
                align: 'right',
                render: (user) => (
                  <Button
                    size="sm"
                    variant="ghost"
                    aria-label={`${user.fullName}: düzenle`}
                    onClick={() => {
                      setEditing(user);
                    }}
                  >
                    Düzenle
                  </Button>
                ),
              },
            ]}
          />
        )}
      </section>
      <section className={kvkk.tableCard} aria-labelledby="rol-izinleri">
        <div className={kvkk.tableHead}>
          <h2 id="rol-izinleri" className={styles.cardTitle}>
            Rol izinleri
          </h2>
          <span className={styles.cardText}>İşletme sahibi her şeyi görür</span>
        </div>
        {matrix.isPending ? (
          <Skeleton variant="block" height="320px" />
        ) : matrix.isError ? (
          loadError(matrix.error, 'Rol izinleri yüklenemedi', () => void matrix.refetch())
        ) : (
          <>
            <DataTable<RoleMatrixRow>
              caption="Rol izinleri"
              rows={matrix.data.rows}
              rowKey={(row) => row.group}
              columns={[
                {
                  key: 'group',
                  label: 'İzin',
                  render: (row) => <strong>{roleGroupLabels[row.group]}</strong>,
                },
                {
                  key: 'manager',
                  label: membershipRoleLabels.BranchManager,
                  align: 'center',
                  render: (row) => <AccessCell level={row.branchManager} />,
                },
                {
                  key: 'staff',
                  label: membershipRoleLabels.Staff,
                  align: 'center',
                  render: (row) => <AccessCell level={row.staff} />,
                },
              ]}
            />
            <StaffPermissions />
            <p className={roles.footnote}>
              “Kendi”: yalnızca kendi randevuları ve kendi primi. Şube yöneticisi yalnızca kendi
              şubesinde işlem yapar.
            </p>
          </>
        )}
      </section>
      {editing ? (
        <EditUserModal
          user={editing}
          onClose={() => {
            setEditing(null);
          }}
        />
      ) : null}
      {adding ? (
        <Suspense fallback={null}>
          <InviteStaff
            onClose={() => {
              setAdding(false);
            }}
          />
        </Suspense>
      ) : null}
    </SettingsLayout>
  );
}

type StaffToggle = keyof Omit<StaffPermissionSettings, 'version'>;

const staffToggles: { key: StaffToggle; label: string; description: string }[] = [
  {
    key: 'staffCanCancelOwnAppointments',
    label: 'Personel kendi randevusunu iptal edebilir',
    description:
      'Kapalıyken iptali şube yöneticisi veya işletme sahibi yapar. Gelmiş randevu yine yalnızca yöneticiler tarafından iptal edilir.',
  },
  {
    key: 'staffCanMarkDeposit',
    label: 'Personel kapora işaretleyebilir',
    description:
      'Kendi randevusunda havaleyi görünce “Kapora geldi” diyebilir. Kaporasız onay ve iade yöneticilerde kalır.',
  },
];

/**
 * "Personele ek yetkiler" (salon-paneli/AyarlarRoller; S-07, T-162): marka düzeyinde iki anahtar, varsayılan kapalı, anında
 * kaydedilir. Personelin oturumu izinleri yeniden okuyunca menü ve butonlar değişir.
 */
function StaffPermissions() {
  const api = useApi();
  const toast = useToast();
  const settings = useQuery(staffPermissionsQuery(api));
  const update = useUpdateStaffPermissions();

  if (settings.isPending) {
    return <Skeleton variant="block" height="120px" />;
  }

  if (settings.isError) {
    return loadError(
      settings.error,
      'Personel yetkileri yüklenemedi',
      () => void settings.refetch(),
    );
  }

  const current = settings.data;
  const change = (key: StaffToggle, value: boolean) => {
    update.mutate(
      {
        version: current.version,
        body: {
          staffCanCancelOwnAppointments: current.staffCanCancelOwnAppointments,
          staffCanMarkDeposit: current.staffCanMarkDeposit,
          [key]: value,
        },
      },
      {
        onError: (error) => {
          toast.show({ tone: 'hata', title: describeSaveError(error).message });
          void settings.refetch();
        },
      },
    );
  };

  return (
    <section className={roles.extra} aria-labelledby="personel-ek-yetkiler">
      <h3 id="personel-ek-yetkiler" className={roles.extraTitle}>
        Personele ek yetkiler
      </h3>
      <p className={roles.extraText}>
        Bütün personel için geçerlidir. Yalnızca kendi randevularında kullanılır.
      </p>
      {staffToggles.map((toggle) => (
        <Switch
          key={toggle.key}
          label={toggle.label}
          description={toggle.description}
          checked={current[toggle.key]}
          disabled={update.isPending}
          onChange={(event) => {
            change(toggle.key, event.currentTarget.checked);
          }}
        />
      ))}
    </section>
  );
}

/** "Kullanıcı ekle": personel davet akışı (PersonelEkle); eklenen kişi kullanıcılar tablosuna düşer. */
function InviteStaff({ onClose }: { onClose: () => void }): ReactNode {
  const api = useApi();
  const { session } = useSession();
  const { branchId: selected } = useSelectedBranch();
  const branchId = selected ?? session.branches[0]?.id ?? '';
  const [staff, services] = useSuspenseQueries({
    queries: [staffQuery(api), servicesQuery(api, branchId)],
  });
  return (
    <AddStaffDrawer
      services={services.data.items.filter((s) => s.isActive)}
      branchId={branchId}
      usedColors={staff.data.items.map((p) => p.calendarColor)}
      onClose={onClose}
      onCreated={() => undefined}
    />
  );
}
