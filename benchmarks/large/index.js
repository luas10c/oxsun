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

export class CacheBucket_1 {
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

export function mergeConfig_1(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_2 {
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

export function mergeConfig_2(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_3 {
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

export function mergeConfig_3(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_4 {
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

export function mergeConfig_4(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_5 {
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

export function mergeConfig_5(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_6 {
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

export function mergeConfig_6(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_7 {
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

export function mergeConfig_7(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_8 {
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

export function mergeConfig_8(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_9 {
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

export function mergeConfig_9(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_10 {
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

export function mergeConfig_10(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_11 {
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

export function mergeConfig_11(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_12 {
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

export function mergeConfig_12(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_13 {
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

export function mergeConfig_13(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_14 {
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

export function mergeConfig_14(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_15 {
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

export function mergeConfig_15(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_16 {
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

export function mergeConfig_16(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_17 {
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

export function mergeConfig_17(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_18 {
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

export function mergeConfig_18(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_19 {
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

export function mergeConfig_19(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_20 {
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

export function mergeConfig_20(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_21 {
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

export function mergeConfig_21(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_22 {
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

export function mergeConfig_22(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_23 {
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

export function mergeConfig_23(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_24 {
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

export function mergeConfig_24(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_25 {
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

export function mergeConfig_25(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_26 {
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

export function mergeConfig_26(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_27 {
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

export function mergeConfig_27(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_28 {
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

export function mergeConfig_28(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_29 {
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

export function mergeConfig_29(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_30 {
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

export function mergeConfig_30(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_31 {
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

export function mergeConfig_31(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_32 {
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

export function mergeConfig_32(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_33 {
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

export function mergeConfig_33(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_34 {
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

export function mergeConfig_34(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_35 {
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

export function mergeConfig_35(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_36 {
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

export function mergeConfig_36(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_37 {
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

export function mergeConfig_37(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_38 {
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

export function mergeConfig_38(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_39 {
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

export function mergeConfig_39(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_40 {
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

export function mergeConfig_40(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_41 {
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

export function mergeConfig_41(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_42 {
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

export function mergeConfig_42(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_43 {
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

export function mergeConfig_43(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_44 {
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

export function mergeConfig_44(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_45 {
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

export function mergeConfig_45(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_46 {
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

export function mergeConfig_46(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_47 {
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

export function mergeConfig_47(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_48 {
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

export function mergeConfig_48(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_49 {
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

export function mergeConfig_49(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_50 {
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

export function mergeConfig_50(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_51 {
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

export function mergeConfig_51(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_52 {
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

export function mergeConfig_52(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_53 {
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

export function mergeConfig_53(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_54 {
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

export function mergeConfig_54(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_55 {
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

export function mergeConfig_55(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_56 {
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

export function mergeConfig_56(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_57 {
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

export function mergeConfig_57(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_58 {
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

export function mergeConfig_58(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_59 {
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

export function mergeConfig_59(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_60 {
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

export function mergeConfig_60(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_61 {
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

export function mergeConfig_61(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_62 {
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

export function mergeConfig_62(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_63 {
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

export function mergeConfig_63(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_64 {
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

export function mergeConfig_64(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_65 {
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

export function mergeConfig_65(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_66 {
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

export function mergeConfig_66(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_67 {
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

export function mergeConfig_67(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_68 {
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

export function mergeConfig_68(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_69 {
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

export function mergeConfig_69(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_70 {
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

export function mergeConfig_70(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_71 {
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

export function mergeConfig_71(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_72 {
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

export function mergeConfig_72(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_73 {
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

export function mergeConfig_73(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_74 {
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

export function mergeConfig_74(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_75 {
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

export function mergeConfig_75(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_76 {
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

export function mergeConfig_76(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_77 {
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

export function mergeConfig_77(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_78 {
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

export function mergeConfig_78(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_79 {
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

export function mergeConfig_79(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_80 {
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

export function mergeConfig_80(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_81 {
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

export function mergeConfig_81(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_82 {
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

export function mergeConfig_82(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_83 {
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

export function mergeConfig_83(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_84 {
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

export function mergeConfig_84(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_85 {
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

export function mergeConfig_85(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_86 {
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

export function mergeConfig_86(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_87 {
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

export function mergeConfig_87(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_88 {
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

export function mergeConfig_88(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_89 {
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

export function mergeConfig_89(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_90 {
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

export function mergeConfig_90(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_91 {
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

export function mergeConfig_91(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_92 {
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

export function mergeConfig_92(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_93 {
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

export function mergeConfig_93(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_94 {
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

export function mergeConfig_94(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_95 {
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

export function mergeConfig_95(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_96 {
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

export function mergeConfig_96(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_97 {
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

export function mergeConfig_97(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_98 {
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

export function mergeConfig_98(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_99 {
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

export function mergeConfig_99(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_100 {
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

export function mergeConfig_100(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_101 {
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

export function mergeConfig_101(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_102 {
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

export function mergeConfig_102(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_103 {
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

export function mergeConfig_103(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_104 {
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

export function mergeConfig_104(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_105 {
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

export function mergeConfig_105(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_106 {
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

export function mergeConfig_106(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_107 {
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

export function mergeConfig_107(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_108 {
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

export function mergeConfig_108(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_109 {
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

export function mergeConfig_109(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_110 {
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

export function mergeConfig_110(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_111 {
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

export function mergeConfig_111(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_112 {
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

export function mergeConfig_112(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_113 {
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

export function mergeConfig_113(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_114 {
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

export function mergeConfig_114(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_115 {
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

export function mergeConfig_115(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_116 {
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

export function mergeConfig_116(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_117 {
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

export function mergeConfig_117(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_118 {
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

export function mergeConfig_118(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_119 {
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

export function mergeConfig_119(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_120 {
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

export function mergeConfig_120(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_121 {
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

export function mergeConfig_121(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_122 {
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

export function mergeConfig_122(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_123 {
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

export function mergeConfig_123(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_124 {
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

export function mergeConfig_124(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_125 {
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

export function mergeConfig_125(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_126 {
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

export function mergeConfig_126(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_127 {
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

export function mergeConfig_127(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_128 {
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

export function mergeConfig_128(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_129 {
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

export function mergeConfig_129(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_130 {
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

export function mergeConfig_130(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_131 {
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

export function mergeConfig_131(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_132 {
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

export function mergeConfig_132(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_133 {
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

export function mergeConfig_133(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_134 {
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

export function mergeConfig_134(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_135 {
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

export function mergeConfig_135(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_136 {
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

export function mergeConfig_136(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_137 {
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

export function mergeConfig_137(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_138 {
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

export function mergeConfig_138(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_139 {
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

export function mergeConfig_139(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_140 {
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

export function mergeConfig_140(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_141 {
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

export function mergeConfig_141(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_142 {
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

export function mergeConfig_142(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_143 {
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

export function mergeConfig_143(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_144 {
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

export function mergeConfig_144(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_145 {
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

export function mergeConfig_145(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_146 {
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

export function mergeConfig_146(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_147 {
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

export function mergeConfig_147(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_148 {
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

export function mergeConfig_148(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_149 {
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

export function mergeConfig_149(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_150 {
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

export function mergeConfig_150(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_151 {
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

export function mergeConfig_151(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_152 {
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

export function mergeConfig_152(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_153 {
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

export function mergeConfig_153(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_154 {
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

export function mergeConfig_154(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_155 {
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

export function mergeConfig_155(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_156 {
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

export function mergeConfig_156(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_157 {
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

export function mergeConfig_157(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_158 {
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

export function mergeConfig_158(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_159 {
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

export function mergeConfig_159(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_160 {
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

export function mergeConfig_160(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_161 {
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

export function mergeConfig_161(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_162 {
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

export function mergeConfig_162(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_163 {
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

export function mergeConfig_163(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_164 {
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

export function mergeConfig_164(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_165 {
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

export function mergeConfig_165(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_166 {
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

export function mergeConfig_166(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_167 {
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

export function mergeConfig_167(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_168 {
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

export function mergeConfig_168(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_169 {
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

export function mergeConfig_169(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_170 {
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

export function mergeConfig_170(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_171 {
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

export function mergeConfig_171(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_172 {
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

export function mergeConfig_172(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_173 {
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

export function mergeConfig_173(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_174 {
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

export function mergeConfig_174(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_175 {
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

export function mergeConfig_175(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_176 {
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

export function mergeConfig_176(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_177 {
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

export function mergeConfig_177(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_178 {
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

export function mergeConfig_178(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_179 {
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

export function mergeConfig_179(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}
