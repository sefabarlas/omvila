import { cx } from '@/lib/cx';
import styles from './guide.module.css';

/** Yazı içi tablo; üçten çok sütun mobilde kendi kutusunda yana kayar (RehberDefterMobil.png). */
export function GuideTable({
  label,
  head,
  rows,
}: {
  label: string;
  head: string[];
  rows: string[][];
}) {
  return (
    // eslint-disable-next-line jsx-a11y/no-noninteractive-tabindex -- yana kayan kutu klavyeyle de kaydırılır
    <div className={styles.tableBox} role="region" aria-label={label} tabIndex={0}>
      <table className={cx(styles.table, head.length > 3 && styles.wide)}>
        <thead>
          <tr>
            {head.map((title) =>
              title ? (
                <th key={title} scope="col">
                  {title}
                </th>
              ) : (
                <td key="bos" />
              ),
            )}
          </tr>
        </thead>
        <tbody>
          {rows.map(([first, ...cells]) => (
            <tr key={[first, ...cells].join('|')}>
              <th scope="row">{first}</th>
              {cells.map((cell, i) => (
                <td key={head[i + 1]}>{cell}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
