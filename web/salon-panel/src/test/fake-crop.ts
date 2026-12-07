import { screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { expect, vi } from 'vitest';
import type { LoadedImage } from '@/shared/crop/crop-image';
import type { CropMode, CropResult } from '@/shared/crop/cropMath';

/**
 * jsdom'da resim çözme ve canvas yok: kırpma penceresinin G/Ç'si (shared/crop/crop-image) bununla değişir.
 * Kullanım: vi.mock('@/shared/crop/crop-image', () => import('../../test/fake-crop').then((m) => m.fakeCropImage));
 * Hesap shared/crop/cropMath.test.ts'te.
 */
export const fakeCropState = { width: 800, height: 800 };

export const fakeCropImage = {
  loadImage: vi.fn((): Promise<LoadedImage> =>
    Promise.resolve({
      element: {} as HTMLImageElement,
      url: 'blob:kirp',
      width: fakeCropState.width,
      height: fakeCropState.height,
      release: () => undefined,
    }),
  ),
  renderCrop: vi.fn(
    (_image: LoadedImage, result: CropResult, mode: CropMode, fileName?: string): Promise<File> =>
      Promise.resolve(
        new File(
          [String(result.outputEdge)],
          `${fileName ?? (mode === 'photo' ? 'fotograf' : 'logo')}.${mode === 'photo' ? 'jpg' : 'png'}`,
          { type: mode === 'photo' ? 'image/jpeg' : 'image/png' },
        ),
      ),
  ),
};

/** Kırpma penceresi açılır; resim yüklenince "Kaydet" etkinleşir. */
export async function findCropDialog(title: string): Promise<HTMLElement> {
  const dialog = await screen.findByRole('dialog', { name: title });
  await waitFor(() => {
    expect(within(dialog).getByRole('button', { name: 'Kaydet' }).hasAttribute('disabled')).toBe(
      false,
    );
  });
  return dialog;
}

export async function saveCrop(title: string): Promise<void> {
  const dialog = await findCropDialog(title);
  await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
}
