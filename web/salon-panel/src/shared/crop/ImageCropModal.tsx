/* eslint-disable jsx-a11y/no-noninteractive-element-interactions, jsx-a11y/no-noninteractive-tabindex -- kırpma alanı
   (role="application") sürükleme ve klavyeyle (ok, +/−) kullanılır; eşdeğer etkileşimli öğe yok. */
import { errorMessage } from '@omvila/ui-web/errors';
import { Button, IconButton, Modal } from '@omvila/ui-web/panel';
import { Check, Minus, Plus } from 'lucide-react';
import { useEffect, useId, useRef, useState } from 'react';
import type { CSSProperties, KeyboardEvent, PointerEvent } from 'react';
import { loadImage, renderCrop } from './crop-image';
import type { LoadedImage } from './crop-image';
import { cropResult, initialView, maxScale, minScale, panView, zoomView } from './cropMath';
import type { CropMode, CropView } from './cropMath';
import styles from './ImageCropModal.module.css';

// Kırpma alanı (salon-paneli/FotografKirp, LogoKirp, GaleriKirp): sahne, içinde çerçeve (kare veya 4:3); dışı karartılır.
const stage = 400;
const inset = 40;
const frameWidth = stage - 2 * inset;
const zoomStep = 1.1;
const panStep = 10;
const panStepLarge = 50;

export interface ImageCropModalProps {
  /** Seçilen dosya; null iken pencere kapalı. */
  file: File | null;
  /** photo: yuvarlak önizleme, çerçeveyi doldurur, JPEG. logo: kare önizleme, sığdırılabilir, PNG. */
  mode: CropMode;
  title: string;
  /** Çerçevenin en-boy oranı (genişlik / yükseklik); varsayılan kare. Galeri 4:3 (T-165 (4)). */
  aspect?: number;
  /** Pencerenin altındaki açıklama; verilmezse kipin kare açıklaması. */
  hint?: string;
  /** Üretilen dosyanın adı (uzantısız). */
  fileName?: string;
  /** Kırpılan kaynak 400 pikselden küçükken (mevcut too_small metni). */
  tooSmallMessage: string;
  /** Dosya resim olarak çözülemezse (mevcut invalid_format metni). */
  invalidMessage: string;
  onCancel: () => void;
  /** Kırpılmış dosya; yükleme ve hata gösterimi çağıranda. */
  onCrop: (file: File) => void;
}

/** Fotoğraf, logo (kare; T-159 (7), T-160 (9)) ve galeri fotoğrafı (4:3; T-165 (4)) için kırpma penceresi. */
export function ImageCropModal({ file, ...rest }: ImageCropModalProps) {
  // Her dosya için baştan: önceki görünüm ve hata taşınmaz.
  return file ? (
    <CropDialog key={`${file.name}-${String(file.lastModified)}`} file={file} {...rest} />
  ) : null;
}

function CropDialog({
  file,
  mode,
  title,
  aspect = 1,
  hint,
  fileName,
  tooSmallMessage,
  invalidMessage,
  onCancel,
  onCrop,
}: ImageCropModalProps & { file: File }) {
  const frame = { width: frameWidth, height: Math.round(frameWidth / aspect) };
  const round = mode === 'photo' && aspect === 1;
  const [image, setImage] = useState<LoadedImage | null>(null);
  const [view, setView] = useState<CropView | null>(null);
  const [problem, setProblem] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const stageRef = useRef<HTMLDivElement>(null);
  const drag = useRef<{ id: number; x: number; y: number } | null>(null);
  const hintId = useId();

  useEffect(() => {
    let alive = true;
    let loaded: LoadedImage | null = null;
    loadImage(file).then(
      (result) => {
        if (!alive) {
          result.release();
          return;
        }

        loaded = result;
        setImage(result);
        setView(
          initialView(mode, result, { width: frameWidth, height: Math.round(frameWidth / aspect) }),
        );
      },
      () => {
        if (alive) setProblem(invalidMessage);
      },
    );
    return () => {
      alive = false;
      loaded?.release();
    };
  }, [file, mode, aspect, invalidMessage]);

  const update = (change: (current: CropView, size: LoadedImage) => CropView) => {
    if (!image) return;
    setProblem(null);
    setView((current) => (current ? change(current, image) : current));
  };

  const zoom = (factor: number, anchor?: { x: number; y: number }) => {
    update((current, size) => zoomView(mode, current, factor, size, frame, anchor));
  };

  // Tekerlek pasif olmayan dinleyiciyle: sayfa kaymaz, imlecin altındaki nokta yerinde kalır.
  useEffect(() => {
    const element = stageRef.current;
    if (!element || !image) return;
    const onWheel = (event: WheelEvent) => {
      event.preventDefault();
      const box = element.getBoundingClientRect();
      const anchor = { x: event.clientX - box.left - inset, y: event.clientY - box.top - inset };
      const factor = event.deltaY < 0 ? zoomStep : 1 / zoomStep;
      setProblem(null);
      const size = { width: frameWidth, height: Math.round(frameWidth / aspect) };
      setView((current) =>
        current ? zoomView(mode, current, factor, image, size, anchor) : current,
      );
    };
    element.addEventListener('wheel', onWheel, { passive: false });
    return () => {
      element.removeEventListener('wheel', onWheel);
    };
  }, [image, mode, aspect]);

  const onPointerDown = (event: PointerEvent<HTMLDivElement>) => {
    if (!image) return;
    event.currentTarget.setPointerCapture(event.pointerId);
    drag.current = { id: event.pointerId, x: event.clientX, y: event.clientY };
  };

  const onPointerMove = (event: PointerEvent<HTMLDivElement>) => {
    const last = drag.current;
    if (last?.id !== event.pointerId) return;
    const dx = event.clientX - last.x;
    const dy = event.clientY - last.y;
    drag.current = { id: event.pointerId, x: event.clientX, y: event.clientY };
    update((current, size) => panView(mode, current, dx, dy, size, frame));
  };

  const endDrag = () => {
    drag.current = null;
  };

  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const step = event.shiftKey ? panStepLarge : panStep;
    const moves: Record<string, [number, number]> = {
      ArrowLeft: [-step, 0],
      ArrowRight: [step, 0],
      ArrowUp: [0, -step],
      ArrowDown: [0, step],
    };
    const move = moves[event.key];
    if (move) {
      event.preventDefault();
      update((current, size) => panView(mode, current, move[0], move[1], size, frame));
    } else if (event.key === '+' || event.key === '=') {
      event.preventDefault();
      zoom(zoomStep);
    } else if (event.key === '-' || event.key === '_') {
      event.preventDefault();
      zoom(1 / zoomStep);
    }
  };

  const save = async () => {
    if (!image || !view) return;
    const result = cropResult(view, image, frame);
    if (result.tooSmall) {
      setProblem(tooSmallMessage);
      return;
    }

    setBusy(true);
    try {
      onCrop(
        await renderCrop(image, result, mode, fileName ?? (mode === 'photo' ? 'fotograf' : 'logo')),
      );
    } catch {
      setProblem(errorMessage(undefined));
      setBusy(false);
    }
  };

  const atMin = !image || !view || view.scale <= minScale(mode, image, frame) + 1e-9;
  const atMax = !image || !view || view.scale >= maxScale(mode, image, frame) - 1e-9;
  const sizes = {
    '--sahne': `${String(stage)}px`,
    '--sahne-y': `${String(frame.height + 2 * inset)}px`,
    '--pay': `${String(inset)}px`,
  } as CSSProperties;
  return (
    <Modal
      open
      onClose={onCancel}
      title={title}
      description="Sürükleyerek konumlayın, yakınlaştırmak için kaydırın."
      footer={
        <>
          <Button variant="secondary" onClick={onCancel}>
            Vazgeç
          </Button>
          <Button
            variant="primary"
            icon={<Check size={16} aria-hidden="true" />}
            disabled={!image}
            loading={busy}
            loadingLabel="Hazırlanıyor…"
            onClick={() => void save()}
          >
            Kaydet
          </Button>
        </>
      }
    >
      <div
        ref={stageRef}
        className={styles.stage}
        style={sizes}
        tabIndex={0}
        role="application"
        aria-label="Kırpma alanı. Ok tuşlarıyla kaydırın, artı ve eksiyle yakınlaştırın."
        aria-describedby={hintId}
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={endDrag}
        onPointerCancel={endDrag}
        onKeyDown={onKeyDown}
      >
        {mode === 'logo' ? <span className={styles.checker} aria-hidden="true" /> : null}
        {image && view ? (
          <img
            className={styles.image}
            src={image.url}
            alt=""
            draggable={false}
            style={{
              width: image.width * view.scale,
              height: image.height * view.scale,
              transform: `translate(${String(inset + view.x)}px, ${String(inset + view.y)}px)`,
            }}
          />
        ) : null}
        <span className={round ? styles.maskRound : styles.maskSquare} aria-hidden="true" />
        {round ? <span className={styles.guide} aria-hidden="true" /> : null}
      </div>
      <div className={styles.zoom}>
        <IconButton
          label="Uzaklaştır"
          variant="secondary"
          icon={<Minus size={18} aria-hidden="true" />}
          disabled={atMin}
          onClick={() => {
            zoom(1 / zoomStep);
          }}
        />
        <span className={styles.zoomLabel}>Yakınlaştırma</span>
        <IconButton
          label="Yakınlaştır"
          variant="secondary"
          icon={<Plus size={18} aria-hidden="true" />}
          disabled={atMax}
          onClick={() => {
            zoom(zoomStep);
          }}
        />
      </div>
      <p id={hintId} className={styles.hint}>
        {hint ??
          (mode === 'photo'
            ? 'Kare kırpılır, her yerde yuvarlak görünür. Kırpılan alan en az 400 × 400 piksel olmalı.'
            : 'Kare kırpılır. Geniş logoyu sığdırmak için uzaklaştırın; boş kalan alan saydam olur.')}
      </p>
      {problem ? (
        <p className={styles.problem} role="alert">
          {problem}
        </p>
      ) : null}
    </Modal>
  );
}
