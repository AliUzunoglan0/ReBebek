import { boundingBox, distanceKm, roundedDistance } from './geo.js';

describe('geo', () => {
  it('Kadıköy–Beşiktaş arası yaklaşık 7 km', () => {
    expect(distanceKm(40.987, 29.028, 41.043, 29.007)).toBeCloseTo(6.5, 0);
  });

  it('sınır kutusu noktayı içerir', () => {
    const b = boundingBox(41, 29, 5);
    expect(b.minLat).toBeLessThan(41);
    expect(b.maxLng).toBeGreaterThan(29);
  });

  it('mesafeyi kesin konumu belli etmeyecek şekilde yuvarlar', () => {
    expect(roundedDistance(0.03)).toBe(0.1);
    expect(roundedDistance(0.64)).toBe(0.6);
    expect(roundedDistance(3.3)).toBe(3.5);
    expect(roundedDistance(12.4)).toBe(12);
  });
});
