export class CacheBucket_0 {
  #entries = new Map();

  set(key, value, ttlMs = 60000) {
    const expiresAt = Date.now() + ttlMs;
    this.#entries.set(key, { value, expiresAt });
    return value;
  }

  get(key) {
    const hit = this.#entries.get(key);
    if (!hit) return undefined;
    if (hit.expiresAt < Date.now()) {
      this.#entries.delete(key);
      return undefined;
    }
    return hit.value;
  }

  entries(filterFn) {
    const out = [];
    for (const [k, v] of this.#entries.entries()) {
      if (!filterFn || filterFn(k, v.value)) {
        out.push({ key: k, value: v.value });
      }
    }
    return out;
  }
}

export function mergeConfig_0(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}
