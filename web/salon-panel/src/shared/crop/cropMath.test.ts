import { describe, expect, it } from 'vitest';
import { clampView, cropResult, initialView, panView, zoomView } from './cropMath';

// Kural: T-159 (7), T-160 (9) (ürün sahibi kararı, 6 Ara 2026): kare kırpma; fotoğraf çerçeveyi doldurur, logo
// sığdırılabilir (dolgu saydam); 400 px alt sınırı kırpılan kaynak kenarına uygulanır, büyütme yok; çıktı ≤ 1024.
const frame = 300;

describe('fotoğraf (kaplama)', () => {
  const image = { width: 1600, height: 1200 };

  it('açılışta çerçeveyi doldurur ve ortalanır', () => {
    const view = initialView('photo', image, frame);
    expect(view.scale).toBeCloseTo(0.25);
    expect(view.x).toBeCloseTo(-50);
    expect(view.y).toBeCloseTo(0);
  });

  it('uzaklaştırma kaplamanın altına inmez, kaydırma boşluk bırakmaz', () => {
    const view = initialView('photo', image, frame);
    expect(zoomView('photo', view, 0.5, image, frame).scale).toBeCloseTo(0.25);
    const moved = panView('photo', view, 500, 500, image, frame);
    expect(moved.x).toBe(0);
    expect(moved.y).toBe(0);
    const other = panView('photo', view, -500, -500, image, frame);
    expect(other.x).toBeCloseTo(frame - 400);
    expect(other.y).toBeCloseTo(0);
  });

  it('kırpılan kare kenarı 1024 ile sınırlanır; kaynak bölgesi çıktıyı doldurur', () => {
    const result = cropResult(initialView('photo', image, frame), image, frame);
    expect(result.sourceEdge).toBeCloseTo(1200);
    expect(result.outputEdge).toBe(1024);
    expect(result.source).toEqual({ x: 200, y: 0, width: 1200, height: 1200 });
    expect(result.target.x).toBeCloseTo(0);
    expect(result.target.width).toBeCloseTo(1024);
    expect(result.tooSmall).toBe(false);
  });

  it('yakınlaşınca kırpılan kaynak 400 pikselin altına inerse büyütülmez, tooSmall', () => {
    const view = zoomView('photo', initialView('photo', image, frame), 4, image, frame);
    const result = cropResult(view, image, frame);
    expect(result.sourceEdge).toBeCloseTo(300);
    expect(result.outputEdge).toBe(300);
    expect(result.tooSmall).toBe(true);
  });

  it('küçük kaynak resim hiçbir konumda yeterli değil', () => {
    const small = { width: 380, height: 500 };
    expect(cropResult(initialView('photo', small, frame), small, frame).tooSmall).toBe(true);
  });

  it('yakınlaştırma çapa noktasını yerinde tutar', () => {
    const view = initialView('photo', image, frame);
    const zoomed = zoomView('photo', view, 2, image, frame, { x: 0, y: 0 });
    expect(zoomed.scale).toBeCloseTo(0.5);
    expect(zoomed.x).toBeCloseTo(-100);
    expect(zoomed.y).toBeCloseTo(0);
  });
});

describe('logo (sığdırma, saydam dolgu)', () => {
  const wide = { width: 1200, height: 300 };

  it('açılışta sığdırılır; dolgu sayılmadan kaynak kenarı alınır, çıktı dolgu dahil kare', () => {
    const view = initialView('logo', wide, frame);
    expect(view.scale).toBeCloseTo(0.25);
    expect(view.y).toBeCloseTo(112.5);
    const result = cropResult(view, wide, frame);
    expect(result.source).toEqual({ x: 0, y: 0, width: 1200, height: 300 });
    expect(result.sourceEdge).toBeCloseTo(1200);
    expect(result.outputEdge).toBe(1024);
    expect(result.target.y).toBeCloseTo(384);
    expect(result.target.height).toBeCloseTo(256);
    expect(result.tooSmall).toBe(false);
  });

  it('çerçeveden küçük resim çerçevenin içinde kalır', () => {
    const view = initialView('logo', wide, frame);
    expect(panView('logo', view, 0, 500, wide, frame).y).toBeCloseTo(frame - 75);
    expect(panView('logo', view, 0, -500, wide, frame).y).toBe(0);
  });

  it('sığdırmanın altına uzaklaşmaz', () => {
    const view = clampView('logo', { scale: 0.01, x: 0, y: 0 }, wide, frame);
    expect(view.scale).toBeCloseTo(0.25);
  });

  it('dar logo 400 pikselden küçükse tooSmall', () => {
    const small = { width: 390, height: 120 };
    expect(cropResult(initialView('logo', small, frame), small, frame).tooSmall).toBe(true);
  });
});

// Kural: T-165 (4): galeri fotoğrafı 4:3 kırpılır; çıktı genişliği ≤ 1024, kısa kenar en az 400.
describe('4:3 çerçeve (galeri)', () => {
  const wideFrame = { width: 320, height: 240 };
  const image = { width: 2000, height: 1000 };

  it('açılışta çerçeveyi doldurur; çıktı 1024 × 768', () => {
    const view = initialView('photo', image, wideFrame);
    expect(view.scale).toBeCloseTo(0.24);
    const result = cropResult(view, image, wideFrame);
    expect(result.source.height).toBeCloseTo(1000);
    expect(result.source.width).toBeCloseTo(1333.33, 1);
    expect(result.outputEdge).toBe(1024);
    expect(result.outputHeight).toBe(768);
    expect(result.tooSmall).toBe(false);
  });

  it('yakınlaşınca çıktı kırpılan kaynak kadar; kısa kenar 400 altına inerse tooSmall', () => {
    const start = initialView('photo', image, wideFrame);
    const near = cropResult(zoomView('photo', start, 2, image, wideFrame), image, wideFrame);
    expect(near.source.height).toBeCloseTo(500);
    expect(near.outputEdge).toBe(667);
    expect(near.outputHeight).toBe(500);
    expect(near.tooSmall).toBe(false);
    const closer = cropResult(zoomView('photo', start, 4, image, wideFrame), image, wideFrame);
    expect(closer.source.height).toBeCloseTo(250);
    expect(closer.tooSmall).toBe(true);
  });

  it('kısa kenarı 400 pikselin altına düşen resim tooSmall', () => {
    const small = { width: 500, height: 400 };
    expect(cropResult(initialView('photo', small, wideFrame), small, wideFrame).tooSmall).toBe(
      true,
    );
  });
});
