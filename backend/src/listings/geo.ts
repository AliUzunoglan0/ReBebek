const R = 6371;
const rad = (d: number) => (d * Math.PI) / 180;

export function distanceKm(aLat: number, aLng: number, bLat: number, bLng: number): number {
  const dLat = rad(bLat - aLat);
  const dLng = rad(bLng - aLng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(aLat)) * Math.cos(rad(bLat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

/** Kaba ön filtre için enlem/boylam kutusu. */
export function boundingBox(lat: number, lng: number, km: number) {
  const dLat = km / 111;
  const dLng = km / (111 * Math.max(Math.cos(rad(lat)), 0.01));
  return { minLat: lat - dLat, maxLat: lat + dLat, minLng: lng - dLng, maxLng: lng + dLng };
}

/** Kullanıcıya gösterilen yaklaşık mesafe; kesin konum asla açıklanmaz. */
export function roundedDistance(km: number): number {
  if (km < 1) return Math.max(0.1, Math.round(km * 10) / 10);
  if (km < 10) return Math.round(km * 2) / 2;
  return Math.round(km);
}
