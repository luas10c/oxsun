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

export class CacheBucket_180 {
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

export function mergeConfig_180(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_181 {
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

export function mergeConfig_181(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_182 {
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

export function mergeConfig_182(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_183 {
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

export function mergeConfig_183(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_184 {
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

export function mergeConfig_184(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_185 {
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

export function mergeConfig_185(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_186 {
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

export function mergeConfig_186(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_187 {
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

export function mergeConfig_187(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_188 {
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

export function mergeConfig_188(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_189 {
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

export function mergeConfig_189(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_190 {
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

export function mergeConfig_190(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_191 {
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

export function mergeConfig_191(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_192 {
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

export function mergeConfig_192(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_193 {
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

export function mergeConfig_193(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_194 {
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

export function mergeConfig_194(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_195 {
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

export function mergeConfig_195(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_196 {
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

export function mergeConfig_196(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_197 {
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

export function mergeConfig_197(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_198 {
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

export function mergeConfig_198(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_199 {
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

export function mergeConfig_199(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_200 {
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

export function mergeConfig_200(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_201 {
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

export function mergeConfig_201(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_202 {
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

export function mergeConfig_202(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_203 {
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

export function mergeConfig_203(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_204 {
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

export function mergeConfig_204(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_205 {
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

export function mergeConfig_205(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_206 {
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

export function mergeConfig_206(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_207 {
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

export function mergeConfig_207(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_208 {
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

export function mergeConfig_208(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_209 {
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

export function mergeConfig_209(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_210 {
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

export function mergeConfig_210(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_211 {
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

export function mergeConfig_211(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_212 {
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

export function mergeConfig_212(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_213 {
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

export function mergeConfig_213(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_214 {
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

export function mergeConfig_214(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_215 {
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

export function mergeConfig_215(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_216 {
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

export function mergeConfig_216(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_217 {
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

export function mergeConfig_217(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_218 {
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

export function mergeConfig_218(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_219 {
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

export function mergeConfig_219(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_220 {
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

export function mergeConfig_220(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_221 {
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

export function mergeConfig_221(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_222 {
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

export function mergeConfig_222(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_223 {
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

export function mergeConfig_223(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_224 {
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

export function mergeConfig_224(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_225 {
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

export function mergeConfig_225(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_226 {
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

export function mergeConfig_226(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_227 {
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

export function mergeConfig_227(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_228 {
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

export function mergeConfig_228(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_229 {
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

export function mergeConfig_229(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_230 {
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

export function mergeConfig_230(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_231 {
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

export function mergeConfig_231(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_232 {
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

export function mergeConfig_232(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_233 {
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

export function mergeConfig_233(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_234 {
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

export function mergeConfig_234(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_235 {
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

export function mergeConfig_235(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_236 {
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

export function mergeConfig_236(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_237 {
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

export function mergeConfig_237(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_238 {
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

export function mergeConfig_238(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_239 {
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

export function mergeConfig_239(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_240 {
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

export function mergeConfig_240(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_241 {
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

export function mergeConfig_241(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_242 {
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

export function mergeConfig_242(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_243 {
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

export function mergeConfig_243(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_244 {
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

export function mergeConfig_244(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_245 {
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

export function mergeConfig_245(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_246 {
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

export function mergeConfig_246(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_247 {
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

export function mergeConfig_247(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_248 {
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

export function mergeConfig_248(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_249 {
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

export function mergeConfig_249(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_250 {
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

export function mergeConfig_250(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_251 {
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

export function mergeConfig_251(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_252 {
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

export function mergeConfig_252(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_253 {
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

export function mergeConfig_253(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_254 {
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

export function mergeConfig_254(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_255 {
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

export function mergeConfig_255(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_256 {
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

export function mergeConfig_256(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_257 {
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

export function mergeConfig_257(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_258 {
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

export function mergeConfig_258(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_259 {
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

export function mergeConfig_259(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_260 {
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

export function mergeConfig_260(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_261 {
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

export function mergeConfig_261(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_262 {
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

export function mergeConfig_262(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_263 {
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

export function mergeConfig_263(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_264 {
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

export function mergeConfig_264(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_265 {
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

export function mergeConfig_265(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_266 {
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

export function mergeConfig_266(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_267 {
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

export function mergeConfig_267(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_268 {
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

export function mergeConfig_268(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_269 {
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

export function mergeConfig_269(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_270 {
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

export function mergeConfig_270(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_271 {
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

export function mergeConfig_271(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_272 {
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

export function mergeConfig_272(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_273 {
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

export function mergeConfig_273(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_274 {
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

export function mergeConfig_274(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_275 {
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

export function mergeConfig_275(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_276 {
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

export function mergeConfig_276(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_277 {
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

export function mergeConfig_277(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_278 {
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

export function mergeConfig_278(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_279 {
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

export function mergeConfig_279(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_280 {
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

export function mergeConfig_280(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_281 {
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

export function mergeConfig_281(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_282 {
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

export function mergeConfig_282(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_283 {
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

export function mergeConfig_283(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_284 {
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

export function mergeConfig_284(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_285 {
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

export function mergeConfig_285(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_286 {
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

export function mergeConfig_286(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_287 {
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

export function mergeConfig_287(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_288 {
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

export function mergeConfig_288(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_289 {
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

export function mergeConfig_289(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_290 {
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

export function mergeConfig_290(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_291 {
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

export function mergeConfig_291(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_292 {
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

export function mergeConfig_292(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_293 {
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

export function mergeConfig_293(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_294 {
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

export function mergeConfig_294(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_295 {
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

export function mergeConfig_295(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_296 {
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

export function mergeConfig_296(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_297 {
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

export function mergeConfig_297(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_298 {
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

export function mergeConfig_298(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_299 {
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

export function mergeConfig_299(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_300 {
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

export function mergeConfig_300(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_301 {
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

export function mergeConfig_301(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_302 {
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

export function mergeConfig_302(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_303 {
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

export function mergeConfig_303(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_304 {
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

export function mergeConfig_304(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_305 {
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

export function mergeConfig_305(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_306 {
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

export function mergeConfig_306(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_307 {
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

export function mergeConfig_307(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_308 {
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

export function mergeConfig_308(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_309 {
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

export function mergeConfig_309(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_310 {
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

export function mergeConfig_310(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_311 {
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

export function mergeConfig_311(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_312 {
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

export function mergeConfig_312(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_313 {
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

export function mergeConfig_313(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_314 {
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

export function mergeConfig_314(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_315 {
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

export function mergeConfig_315(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_316 {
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

export function mergeConfig_316(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_317 {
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

export function mergeConfig_317(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_318 {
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

export function mergeConfig_318(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_319 {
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

export function mergeConfig_319(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_320 {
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

export function mergeConfig_320(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_321 {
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

export function mergeConfig_321(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_322 {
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

export function mergeConfig_322(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_323 {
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

export function mergeConfig_323(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_324 {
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

export function mergeConfig_324(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_325 {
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

export function mergeConfig_325(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_326 {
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

export function mergeConfig_326(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_327 {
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

export function mergeConfig_327(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_328 {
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

export function mergeConfig_328(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_329 {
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

export function mergeConfig_329(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_330 {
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

export function mergeConfig_330(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_331 {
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

export function mergeConfig_331(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_332 {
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

export function mergeConfig_332(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_333 {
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

export function mergeConfig_333(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_334 {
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

export function mergeConfig_334(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_335 {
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

export function mergeConfig_335(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_336 {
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

export function mergeConfig_336(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_337 {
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

export function mergeConfig_337(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_338 {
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

export function mergeConfig_338(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_339 {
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

export function mergeConfig_339(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_340 {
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

export function mergeConfig_340(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_341 {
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

export function mergeConfig_341(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_342 {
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

export function mergeConfig_342(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_343 {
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

export function mergeConfig_343(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_344 {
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

export function mergeConfig_344(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_345 {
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

export function mergeConfig_345(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_346 {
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

export function mergeConfig_346(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_347 {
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

export function mergeConfig_347(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_348 {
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

export function mergeConfig_348(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_349 {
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

export function mergeConfig_349(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_350 {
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

export function mergeConfig_350(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_351 {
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

export function mergeConfig_351(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_352 {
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

export function mergeConfig_352(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_353 {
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

export function mergeConfig_353(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_354 {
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

export function mergeConfig_354(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_355 {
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

export function mergeConfig_355(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_356 {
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

export function mergeConfig_356(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_357 {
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

export function mergeConfig_357(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_358 {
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

export function mergeConfig_358(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_359 {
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

export function mergeConfig_359(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_360 {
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

export function mergeConfig_360(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_361 {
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

export function mergeConfig_361(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_362 {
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

export function mergeConfig_362(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_363 {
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

export function mergeConfig_363(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_364 {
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

export function mergeConfig_364(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_365 {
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

export function mergeConfig_365(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_366 {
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

export function mergeConfig_366(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_367 {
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

export function mergeConfig_367(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_368 {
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

export function mergeConfig_368(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_369 {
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

export function mergeConfig_369(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_370 {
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

export function mergeConfig_370(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_371 {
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

export function mergeConfig_371(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_372 {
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

export function mergeConfig_372(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_373 {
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

export function mergeConfig_373(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_374 {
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

export function mergeConfig_374(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_375 {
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

export function mergeConfig_375(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_376 {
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

export function mergeConfig_376(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_377 {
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

export function mergeConfig_377(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_378 {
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

export function mergeConfig_378(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_379 {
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

export function mergeConfig_379(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_380 {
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

export function mergeConfig_380(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_381 {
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

export function mergeConfig_381(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_382 {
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

export function mergeConfig_382(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_383 {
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

export function mergeConfig_383(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_384 {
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

export function mergeConfig_384(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_385 {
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

export function mergeConfig_385(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_386 {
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

export function mergeConfig_386(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_387 {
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

export function mergeConfig_387(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_388 {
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

export function mergeConfig_388(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_389 {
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

export function mergeConfig_389(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_390 {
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

export function mergeConfig_390(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_391 {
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

export function mergeConfig_391(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_392 {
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

export function mergeConfig_392(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_393 {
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

export function mergeConfig_393(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_394 {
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

export function mergeConfig_394(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_395 {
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

export function mergeConfig_395(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_396 {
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

export function mergeConfig_396(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_397 {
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

export function mergeConfig_397(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_398 {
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

export function mergeConfig_398(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_399 {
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

export function mergeConfig_399(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_400 {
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

export function mergeConfig_400(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_401 {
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

export function mergeConfig_401(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_402 {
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

export function mergeConfig_402(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_403 {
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

export function mergeConfig_403(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_404 {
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

export function mergeConfig_404(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_405 {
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

export function mergeConfig_405(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_406 {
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

export function mergeConfig_406(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_407 {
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

export function mergeConfig_407(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_408 {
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

export function mergeConfig_408(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_409 {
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

export function mergeConfig_409(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_410 {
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

export function mergeConfig_410(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_411 {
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

export function mergeConfig_411(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_412 {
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

export function mergeConfig_412(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_413 {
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

export function mergeConfig_413(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_414 {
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

export function mergeConfig_414(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_415 {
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

export function mergeConfig_415(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_416 {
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

export function mergeConfig_416(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_417 {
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

export function mergeConfig_417(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_418 {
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

export function mergeConfig_418(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_419 {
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

export function mergeConfig_419(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_420 {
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

export function mergeConfig_420(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_421 {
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

export function mergeConfig_421(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_422 {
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

export function mergeConfig_422(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_423 {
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

export function mergeConfig_423(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_424 {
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

export function mergeConfig_424(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_425 {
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

export function mergeConfig_425(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_426 {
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

export function mergeConfig_426(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_427 {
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

export function mergeConfig_427(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_428 {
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

export function mergeConfig_428(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_429 {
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

export function mergeConfig_429(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_430 {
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

export function mergeConfig_430(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_431 {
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

export function mergeConfig_431(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_432 {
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

export function mergeConfig_432(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_433 {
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

export function mergeConfig_433(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_434 {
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

export function mergeConfig_434(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_435 {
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

export function mergeConfig_435(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_436 {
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

export function mergeConfig_436(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_437 {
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

export function mergeConfig_437(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_438 {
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

export function mergeConfig_438(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_439 {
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

export function mergeConfig_439(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_440 {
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

export function mergeConfig_440(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_441 {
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

export function mergeConfig_441(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_442 {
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

export function mergeConfig_442(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_443 {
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

export function mergeConfig_443(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_444 {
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

export function mergeConfig_444(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_445 {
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

export function mergeConfig_445(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_446 {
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

export function mergeConfig_446(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_447 {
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

export function mergeConfig_447(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_448 {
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

export function mergeConfig_448(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_449 {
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

export function mergeConfig_449(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_450 {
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

export function mergeConfig_450(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_451 {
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

export function mergeConfig_451(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_452 {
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

export function mergeConfig_452(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_453 {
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

export function mergeConfig_453(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_454 {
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

export function mergeConfig_454(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_455 {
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

export function mergeConfig_455(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_456 {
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

export function mergeConfig_456(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_457 {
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

export function mergeConfig_457(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_458 {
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

export function mergeConfig_458(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_459 {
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

export function mergeConfig_459(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_460 {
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

export function mergeConfig_460(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_461 {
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

export function mergeConfig_461(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_462 {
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

export function mergeConfig_462(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_463 {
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

export function mergeConfig_463(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_464 {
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

export function mergeConfig_464(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_465 {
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

export function mergeConfig_465(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_466 {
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

export function mergeConfig_466(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_467 {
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

export function mergeConfig_467(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_468 {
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

export function mergeConfig_468(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_469 {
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

export function mergeConfig_469(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_470 {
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

export function mergeConfig_470(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_471 {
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

export function mergeConfig_471(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_472 {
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

export function mergeConfig_472(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_473 {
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

export function mergeConfig_473(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_474 {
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

export function mergeConfig_474(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_475 {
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

export function mergeConfig_475(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_476 {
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

export function mergeConfig_476(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_477 {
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

export function mergeConfig_477(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_478 {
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

export function mergeConfig_478(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_479 {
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

export function mergeConfig_479(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_480 {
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

export function mergeConfig_480(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_481 {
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

export function mergeConfig_481(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_482 {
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

export function mergeConfig_482(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_483 {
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

export function mergeConfig_483(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_484 {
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

export function mergeConfig_484(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_485 {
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

export function mergeConfig_485(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_486 {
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

export function mergeConfig_486(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_487 {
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

export function mergeConfig_487(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_488 {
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

export function mergeConfig_488(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_489 {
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

export function mergeConfig_489(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_490 {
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

export function mergeConfig_490(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_491 {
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

export function mergeConfig_491(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_492 {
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

export function mergeConfig_492(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_493 {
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

export function mergeConfig_493(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_494 {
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

export function mergeConfig_494(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_495 {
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

export function mergeConfig_495(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_496 {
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

export function mergeConfig_496(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_497 {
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

export function mergeConfig_497(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_498 {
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

export function mergeConfig_498(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_499 {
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

export function mergeConfig_499(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_500 {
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

export function mergeConfig_500(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_501 {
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

export function mergeConfig_501(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_502 {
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

export function mergeConfig_502(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_503 {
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

export function mergeConfig_503(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_504 {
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

export function mergeConfig_504(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_505 {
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

export function mergeConfig_505(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_506 {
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

export function mergeConfig_506(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_507 {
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

export function mergeConfig_507(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_508 {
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

export function mergeConfig_508(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_509 {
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

export function mergeConfig_509(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_510 {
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

export function mergeConfig_510(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_511 {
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

export function mergeConfig_511(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_512 {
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

export function mergeConfig_512(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_513 {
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

export function mergeConfig_513(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_514 {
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

export function mergeConfig_514(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_515 {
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

export function mergeConfig_515(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_516 {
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

export function mergeConfig_516(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_517 {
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

export function mergeConfig_517(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_518 {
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

export function mergeConfig_518(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_519 {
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

export function mergeConfig_519(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_520 {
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

export function mergeConfig_520(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_521 {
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

export function mergeConfig_521(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_522 {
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

export function mergeConfig_522(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_523 {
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

export function mergeConfig_523(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_524 {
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

export function mergeConfig_524(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_525 {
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

export function mergeConfig_525(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_526 {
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

export function mergeConfig_526(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_527 {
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

export function mergeConfig_527(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_528 {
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

export function mergeConfig_528(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_529 {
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

export function mergeConfig_529(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_530 {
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

export function mergeConfig_530(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_531 {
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

export function mergeConfig_531(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_532 {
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

export function mergeConfig_532(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_533 {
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

export function mergeConfig_533(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_534 {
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

export function mergeConfig_534(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_535 {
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

export function mergeConfig_535(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_536 {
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

export function mergeConfig_536(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_537 {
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

export function mergeConfig_537(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_538 {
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

export function mergeConfig_538(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_539 {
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

export function mergeConfig_539(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_540 {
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

export function mergeConfig_540(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_541 {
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

export function mergeConfig_541(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_542 {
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

export function mergeConfig_542(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_543 {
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

export function mergeConfig_543(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_544 {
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

export function mergeConfig_544(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_545 {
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

export function mergeConfig_545(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_546 {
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

export function mergeConfig_546(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_547 {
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

export function mergeConfig_547(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_548 {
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

export function mergeConfig_548(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_549 {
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

export function mergeConfig_549(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_550 {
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

export function mergeConfig_550(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_551 {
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

export function mergeConfig_551(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_552 {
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

export function mergeConfig_552(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_553 {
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

export function mergeConfig_553(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_554 {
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

export function mergeConfig_554(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_555 {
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

export function mergeConfig_555(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_556 {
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

export function mergeConfig_556(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_557 {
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

export function mergeConfig_557(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_558 {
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

export function mergeConfig_558(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_559 {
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

export function mergeConfig_559(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_560 {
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

export function mergeConfig_560(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_561 {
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

export function mergeConfig_561(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_562 {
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

export function mergeConfig_562(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_563 {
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

export function mergeConfig_563(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_564 {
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

export function mergeConfig_564(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_565 {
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

export function mergeConfig_565(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_566 {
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

export function mergeConfig_566(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_567 {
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

export function mergeConfig_567(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_568 {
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

export function mergeConfig_568(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_569 {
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

export function mergeConfig_569(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_570 {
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

export function mergeConfig_570(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_571 {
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

export function mergeConfig_571(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_572 {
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

export function mergeConfig_572(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_573 {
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

export function mergeConfig_573(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_574 {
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

export function mergeConfig_574(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_575 {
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

export function mergeConfig_575(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_576 {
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

export function mergeConfig_576(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_577 {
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

export function mergeConfig_577(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_578 {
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

export function mergeConfig_578(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_579 {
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

export function mergeConfig_579(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_580 {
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

export function mergeConfig_580(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_581 {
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

export function mergeConfig_581(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_582 {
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

export function mergeConfig_582(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_583 {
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

export function mergeConfig_583(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_584 {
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

export function mergeConfig_584(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_585 {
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

export function mergeConfig_585(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_586 {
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

export function mergeConfig_586(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_587 {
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

export function mergeConfig_587(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_588 {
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

export function mergeConfig_588(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_589 {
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

export function mergeConfig_589(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_590 {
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

export function mergeConfig_590(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_591 {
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

export function mergeConfig_591(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_592 {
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

export function mergeConfig_592(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_593 {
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

export function mergeConfig_593(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_594 {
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

export function mergeConfig_594(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_595 {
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

export function mergeConfig_595(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_596 {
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

export function mergeConfig_596(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_597 {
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

export function mergeConfig_597(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_598 {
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

export function mergeConfig_598(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_599 {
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

export function mergeConfig_599(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_600 {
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

export function mergeConfig_600(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_601 {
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

export function mergeConfig_601(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_602 {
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

export function mergeConfig_602(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_603 {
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

export function mergeConfig_603(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_604 {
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

export function mergeConfig_604(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_605 {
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

export function mergeConfig_605(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_606 {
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

export function mergeConfig_606(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_607 {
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

export function mergeConfig_607(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_608 {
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

export function mergeConfig_608(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_609 {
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

export function mergeConfig_609(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_610 {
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

export function mergeConfig_610(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_611 {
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

export function mergeConfig_611(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_612 {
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

export function mergeConfig_612(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_613 {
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

export function mergeConfig_613(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_614 {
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

export function mergeConfig_614(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_615 {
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

export function mergeConfig_615(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_616 {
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

export function mergeConfig_616(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_617 {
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

export function mergeConfig_617(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_618 {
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

export function mergeConfig_618(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_619 {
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

export function mergeConfig_619(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_620 {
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

export function mergeConfig_620(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_621 {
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

export function mergeConfig_621(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_622 {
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

export function mergeConfig_622(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_623 {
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

export function mergeConfig_623(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_624 {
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

export function mergeConfig_624(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_625 {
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

export function mergeConfig_625(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_626 {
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

export function mergeConfig_626(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_627 {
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

export function mergeConfig_627(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_628 {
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

export function mergeConfig_628(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_629 {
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

export function mergeConfig_629(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_630 {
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

export function mergeConfig_630(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_631 {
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

export function mergeConfig_631(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_632 {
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

export function mergeConfig_632(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_633 {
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

export function mergeConfig_633(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_634 {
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

export function mergeConfig_634(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_635 {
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

export function mergeConfig_635(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_636 {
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

export function mergeConfig_636(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_637 {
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

export function mergeConfig_637(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_638 {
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

export function mergeConfig_638(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_639 {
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

export function mergeConfig_639(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_640 {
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

export function mergeConfig_640(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_641 {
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

export function mergeConfig_641(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_642 {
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

export function mergeConfig_642(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_643 {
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

export function mergeConfig_643(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_644 {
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

export function mergeConfig_644(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_645 {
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

export function mergeConfig_645(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_646 {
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

export function mergeConfig_646(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_647 {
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

export function mergeConfig_647(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_648 {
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

export function mergeConfig_648(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_649 {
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

export function mergeConfig_649(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_650 {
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

export function mergeConfig_650(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_651 {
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

export function mergeConfig_651(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_652 {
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

export function mergeConfig_652(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_653 {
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

export function mergeConfig_653(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_654 {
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

export function mergeConfig_654(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_655 {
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

export function mergeConfig_655(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_656 {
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

export function mergeConfig_656(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_657 {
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

export function mergeConfig_657(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_658 {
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

export function mergeConfig_658(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_659 {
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

export function mergeConfig_659(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_660 {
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

export function mergeConfig_660(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_661 {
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

export function mergeConfig_661(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_662 {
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

export function mergeConfig_662(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_663 {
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

export function mergeConfig_663(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_664 {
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

export function mergeConfig_664(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_665 {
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

export function mergeConfig_665(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_666 {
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

export function mergeConfig_666(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_667 {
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

export function mergeConfig_667(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_668 {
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

export function mergeConfig_668(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_669 {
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

export function mergeConfig_669(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_670 {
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

export function mergeConfig_670(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_671 {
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

export function mergeConfig_671(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_672 {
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

export function mergeConfig_672(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_673 {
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

export function mergeConfig_673(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_674 {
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

export function mergeConfig_674(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_675 {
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

export function mergeConfig_675(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_676 {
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

export function mergeConfig_676(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_677 {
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

export function mergeConfig_677(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_678 {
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

export function mergeConfig_678(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_679 {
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

export function mergeConfig_679(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_680 {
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

export function mergeConfig_680(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_681 {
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

export function mergeConfig_681(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_682 {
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

export function mergeConfig_682(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_683 {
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

export function mergeConfig_683(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_684 {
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

export function mergeConfig_684(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_685 {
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

export function mergeConfig_685(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_686 {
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

export function mergeConfig_686(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_687 {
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

export function mergeConfig_687(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_688 {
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

export function mergeConfig_688(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_689 {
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

export function mergeConfig_689(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_690 {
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

export function mergeConfig_690(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_691 {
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

export function mergeConfig_691(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_692 {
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

export function mergeConfig_692(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_693 {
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

export function mergeConfig_693(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_694 {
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

export function mergeConfig_694(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_695 {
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

export function mergeConfig_695(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_696 {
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

export function mergeConfig_696(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_697 {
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

export function mergeConfig_697(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_698 {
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

export function mergeConfig_698(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_699 {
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

export function mergeConfig_699(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_700 {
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

export function mergeConfig_700(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_701 {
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

export function mergeConfig_701(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_702 {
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

export function mergeConfig_702(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_703 {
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

export function mergeConfig_703(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_704 {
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

export function mergeConfig_704(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_705 {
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

export function mergeConfig_705(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_706 {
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

export function mergeConfig_706(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_707 {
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

export function mergeConfig_707(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_708 {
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

export function mergeConfig_708(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_709 {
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

export function mergeConfig_709(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_710 {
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

export function mergeConfig_710(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_711 {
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

export function mergeConfig_711(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_712 {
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

export function mergeConfig_712(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_713 {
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

export function mergeConfig_713(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_714 {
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

export function mergeConfig_714(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_715 {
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

export function mergeConfig_715(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_716 {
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

export function mergeConfig_716(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_717 {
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

export function mergeConfig_717(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_718 {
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

export function mergeConfig_718(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_719 {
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

export function mergeConfig_719(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_720 {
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

export function mergeConfig_720(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_721 {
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

export function mergeConfig_721(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_722 {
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

export function mergeConfig_722(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_723 {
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

export function mergeConfig_723(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_724 {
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

export function mergeConfig_724(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_725 {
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

export function mergeConfig_725(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_726 {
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

export function mergeConfig_726(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_727 {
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

export function mergeConfig_727(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_728 {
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

export function mergeConfig_728(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_729 {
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

export function mergeConfig_729(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_730 {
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

export function mergeConfig_730(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_731 {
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

export function mergeConfig_731(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_732 {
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

export function mergeConfig_732(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_733 {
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

export function mergeConfig_733(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_734 {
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

export function mergeConfig_734(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_735 {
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

export function mergeConfig_735(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_736 {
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

export function mergeConfig_736(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_737 {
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

export function mergeConfig_737(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_738 {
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

export function mergeConfig_738(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_739 {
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

export function mergeConfig_739(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_740 {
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

export function mergeConfig_740(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_741 {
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

export function mergeConfig_741(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_742 {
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

export function mergeConfig_742(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_743 {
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

export function mergeConfig_743(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_744 {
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

export function mergeConfig_744(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_745 {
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

export function mergeConfig_745(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_746 {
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

export function mergeConfig_746(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_747 {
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

export function mergeConfig_747(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_748 {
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

export function mergeConfig_748(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_749 {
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

export function mergeConfig_749(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_750 {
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

export function mergeConfig_750(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_751 {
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

export function mergeConfig_751(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_752 {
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

export function mergeConfig_752(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_753 {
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

export function mergeConfig_753(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_754 {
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

export function mergeConfig_754(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_755 {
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

export function mergeConfig_755(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_756 {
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

export function mergeConfig_756(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_757 {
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

export function mergeConfig_757(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_758 {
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

export function mergeConfig_758(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_759 {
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

export function mergeConfig_759(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_760 {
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

export function mergeConfig_760(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_761 {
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

export function mergeConfig_761(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_762 {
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

export function mergeConfig_762(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_763 {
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

export function mergeConfig_763(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_764 {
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

export function mergeConfig_764(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_765 {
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

export function mergeConfig_765(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_766 {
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

export function mergeConfig_766(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_767 {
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

export function mergeConfig_767(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_768 {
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

export function mergeConfig_768(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_769 {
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

export function mergeConfig_769(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_770 {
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

export function mergeConfig_770(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_771 {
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

export function mergeConfig_771(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_772 {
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

export function mergeConfig_772(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_773 {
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

export function mergeConfig_773(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_774 {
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

export function mergeConfig_774(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_775 {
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

export function mergeConfig_775(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_776 {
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

export function mergeConfig_776(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_777 {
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

export function mergeConfig_777(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_778 {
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

export function mergeConfig_778(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_779 {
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

export function mergeConfig_779(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_780 {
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

export function mergeConfig_780(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_781 {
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

export function mergeConfig_781(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_782 {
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

export function mergeConfig_782(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_783 {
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

export function mergeConfig_783(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_784 {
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

export function mergeConfig_784(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_785 {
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

export function mergeConfig_785(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_786 {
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

export function mergeConfig_786(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_787 {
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

export function mergeConfig_787(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_788 {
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

export function mergeConfig_788(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_789 {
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

export function mergeConfig_789(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_790 {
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

export function mergeConfig_790(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_791 {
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

export function mergeConfig_791(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_792 {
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

export function mergeConfig_792(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_793 {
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

export function mergeConfig_793(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_794 {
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

export function mergeConfig_794(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_795 {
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

export function mergeConfig_795(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_796 {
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

export function mergeConfig_796(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_797 {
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

export function mergeConfig_797(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_798 {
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

export function mergeConfig_798(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_799 {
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

export function mergeConfig_799(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_800 {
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

export function mergeConfig_800(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_801 {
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

export function mergeConfig_801(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_802 {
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

export function mergeConfig_802(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_803 {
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

export function mergeConfig_803(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_804 {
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

export function mergeConfig_804(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_805 {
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

export function mergeConfig_805(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_806 {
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

export function mergeConfig_806(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_807 {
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

export function mergeConfig_807(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_808 {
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

export function mergeConfig_808(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_809 {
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

export function mergeConfig_809(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_810 {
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

export function mergeConfig_810(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_811 {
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

export function mergeConfig_811(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_812 {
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

export function mergeConfig_812(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_813 {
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

export function mergeConfig_813(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_814 {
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

export function mergeConfig_814(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_815 {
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

export function mergeConfig_815(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_816 {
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

export function mergeConfig_816(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_817 {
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

export function mergeConfig_817(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_818 {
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

export function mergeConfig_818(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_819 {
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

export function mergeConfig_819(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_820 {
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

export function mergeConfig_820(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_821 {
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

export function mergeConfig_821(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_822 {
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

export function mergeConfig_822(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_823 {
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

export function mergeConfig_823(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_824 {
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

export function mergeConfig_824(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_825 {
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

export function mergeConfig_825(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_826 {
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

export function mergeConfig_826(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_827 {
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

export function mergeConfig_827(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_828 {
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

export function mergeConfig_828(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_829 {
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

export function mergeConfig_829(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_830 {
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

export function mergeConfig_830(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_831 {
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

export function mergeConfig_831(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_832 {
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

export function mergeConfig_832(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_833 {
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

export function mergeConfig_833(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_834 {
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

export function mergeConfig_834(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_835 {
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

export function mergeConfig_835(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_836 {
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

export function mergeConfig_836(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_837 {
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

export function mergeConfig_837(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_838 {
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

export function mergeConfig_838(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_839 {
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

export function mergeConfig_839(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_840 {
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

export function mergeConfig_840(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_841 {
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

export function mergeConfig_841(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_842 {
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

export function mergeConfig_842(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_843 {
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

export function mergeConfig_843(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_844 {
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

export function mergeConfig_844(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_845 {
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

export function mergeConfig_845(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_846 {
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

export function mergeConfig_846(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_847 {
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

export function mergeConfig_847(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_848 {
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

export function mergeConfig_848(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_849 {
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

export function mergeConfig_849(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_850 {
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

export function mergeConfig_850(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_851 {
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

export function mergeConfig_851(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_852 {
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

export function mergeConfig_852(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_853 {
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

export function mergeConfig_853(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_854 {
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

export function mergeConfig_854(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_855 {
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

export function mergeConfig_855(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_856 {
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

export function mergeConfig_856(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_857 {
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

export function mergeConfig_857(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_858 {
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

export function mergeConfig_858(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_859 {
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

export function mergeConfig_859(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_860 {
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

export function mergeConfig_860(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_861 {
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

export function mergeConfig_861(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_862 {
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

export function mergeConfig_862(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_863 {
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

export function mergeConfig_863(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_864 {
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

export function mergeConfig_864(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_865 {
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

export function mergeConfig_865(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_866 {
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

export function mergeConfig_866(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_867 {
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

export function mergeConfig_867(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_868 {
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

export function mergeConfig_868(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_869 {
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

export function mergeConfig_869(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_870 {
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

export function mergeConfig_870(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_871 {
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

export function mergeConfig_871(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_872 {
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

export function mergeConfig_872(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_873 {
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

export function mergeConfig_873(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_874 {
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

export function mergeConfig_874(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_875 {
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

export function mergeConfig_875(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_876 {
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

export function mergeConfig_876(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_877 {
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

export function mergeConfig_877(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_878 {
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

export function mergeConfig_878(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_879 {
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

export function mergeConfig_879(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_880 {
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

export function mergeConfig_880(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_881 {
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

export function mergeConfig_881(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_882 {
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

export function mergeConfig_882(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_883 {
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

export function mergeConfig_883(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_884 {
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

export function mergeConfig_884(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_885 {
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

export function mergeConfig_885(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_886 {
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

export function mergeConfig_886(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_887 {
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

export function mergeConfig_887(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_888 {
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

export function mergeConfig_888(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_889 {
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

export function mergeConfig_889(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_890 {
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

export function mergeConfig_890(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_891 {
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

export function mergeConfig_891(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_892 {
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

export function mergeConfig_892(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_893 {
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

export function mergeConfig_893(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_894 {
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

export function mergeConfig_894(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_895 {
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

export function mergeConfig_895(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_896 {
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

export function mergeConfig_896(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_897 {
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

export function mergeConfig_897(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_898 {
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

export function mergeConfig_898(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_899 {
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

export function mergeConfig_899(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_900 {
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

export function mergeConfig_900(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_901 {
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

export function mergeConfig_901(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_902 {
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

export function mergeConfig_902(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_903 {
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

export function mergeConfig_903(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_904 {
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

export function mergeConfig_904(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_905 {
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

export function mergeConfig_905(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_906 {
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

export function mergeConfig_906(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_907 {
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

export function mergeConfig_907(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_908 {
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

export function mergeConfig_908(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_909 {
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

export function mergeConfig_909(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_910 {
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

export function mergeConfig_910(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_911 {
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

export function mergeConfig_911(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_912 {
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

export function mergeConfig_912(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_913 {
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

export function mergeConfig_913(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_914 {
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

export function mergeConfig_914(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_915 {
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

export function mergeConfig_915(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_916 {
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

export function mergeConfig_916(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_917 {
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

export function mergeConfig_917(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_918 {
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

export function mergeConfig_918(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_919 {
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

export function mergeConfig_919(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_920 {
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

export function mergeConfig_920(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_921 {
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

export function mergeConfig_921(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_922 {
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

export function mergeConfig_922(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_923 {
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

export function mergeConfig_923(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_924 {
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

export function mergeConfig_924(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_925 {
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

export function mergeConfig_925(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_926 {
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

export function mergeConfig_926(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_927 {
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

export function mergeConfig_927(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_928 {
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

export function mergeConfig_928(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_929 {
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

export function mergeConfig_929(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_930 {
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

export function mergeConfig_930(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_931 {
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

export function mergeConfig_931(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_932 {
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

export function mergeConfig_932(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_933 {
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

export function mergeConfig_933(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_934 {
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

export function mergeConfig_934(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_935 {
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

export function mergeConfig_935(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_936 {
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

export function mergeConfig_936(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_937 {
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

export function mergeConfig_937(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_938 {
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

export function mergeConfig_938(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_939 {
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

export function mergeConfig_939(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_940 {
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

export function mergeConfig_940(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_941 {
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

export function mergeConfig_941(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_942 {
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

export function mergeConfig_942(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_943 {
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

export function mergeConfig_943(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_944 {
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

export function mergeConfig_944(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_945 {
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

export function mergeConfig_945(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_946 {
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

export function mergeConfig_946(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_947 {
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

export function mergeConfig_947(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_948 {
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

export function mergeConfig_948(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_949 {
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

export function mergeConfig_949(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_950 {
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

export function mergeConfig_950(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_951 {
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

export function mergeConfig_951(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_952 {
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

export function mergeConfig_952(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_953 {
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

export function mergeConfig_953(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_954 {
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

export function mergeConfig_954(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_955 {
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

export function mergeConfig_955(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_956 {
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

export function mergeConfig_956(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_957 {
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

export function mergeConfig_957(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_958 {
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

export function mergeConfig_958(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_959 {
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

export function mergeConfig_959(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_960 {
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

export function mergeConfig_960(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_961 {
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

export function mergeConfig_961(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_962 {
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

export function mergeConfig_962(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_963 {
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

export function mergeConfig_963(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_964 {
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

export function mergeConfig_964(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_965 {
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

export function mergeConfig_965(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_966 {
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

export function mergeConfig_966(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_967 {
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

export function mergeConfig_967(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_968 {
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

export function mergeConfig_968(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_969 {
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

export function mergeConfig_969(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_970 {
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

export function mergeConfig_970(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_971 {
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

export function mergeConfig_971(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_972 {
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

export function mergeConfig_972(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_973 {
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

export function mergeConfig_973(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_974 {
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

export function mergeConfig_974(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_975 {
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

export function mergeConfig_975(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_976 {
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

export function mergeConfig_976(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_977 {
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

export function mergeConfig_977(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_978 {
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

export function mergeConfig_978(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_979 {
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

export function mergeConfig_979(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_980 {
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

export function mergeConfig_980(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_981 {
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

export function mergeConfig_981(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_982 {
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

export function mergeConfig_982(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_983 {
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

export function mergeConfig_983(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_984 {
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

export function mergeConfig_984(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_985 {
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

export function mergeConfig_985(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_986 {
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

export function mergeConfig_986(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_987 {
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

export function mergeConfig_987(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_988 {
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

export function mergeConfig_988(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_989 {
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

export function mergeConfig_989(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_990 {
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

export function mergeConfig_990(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_991 {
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

export function mergeConfig_991(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_992 {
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

export function mergeConfig_992(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_993 {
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

export function mergeConfig_993(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_994 {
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

export function mergeConfig_994(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_995 {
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

export function mergeConfig_995(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_996 {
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

export function mergeConfig_996(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_997 {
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

export function mergeConfig_997(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_998 {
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

export function mergeConfig_998(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_999 {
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

export function mergeConfig_999(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1000 {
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

export function mergeConfig_1000(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1001 {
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

export function mergeConfig_1001(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1002 {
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

export function mergeConfig_1002(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1003 {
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

export function mergeConfig_1003(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1004 {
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

export function mergeConfig_1004(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1005 {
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

export function mergeConfig_1005(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1006 {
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

export function mergeConfig_1006(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1007 {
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

export function mergeConfig_1007(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1008 {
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

export function mergeConfig_1008(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1009 {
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

export function mergeConfig_1009(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1010 {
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

export function mergeConfig_1010(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1011 {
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

export function mergeConfig_1011(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1012 {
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

export function mergeConfig_1012(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1013 {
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

export function mergeConfig_1013(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1014 {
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

export function mergeConfig_1014(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1015 {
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

export function mergeConfig_1015(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1016 {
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

export function mergeConfig_1016(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1017 {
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

export function mergeConfig_1017(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1018 {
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

export function mergeConfig_1018(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1019 {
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

export function mergeConfig_1019(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1020 {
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

export function mergeConfig_1020(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1021 {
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

export function mergeConfig_1021(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1022 {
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

export function mergeConfig_1022(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1023 {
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

export function mergeConfig_1023(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1024 {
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

export function mergeConfig_1024(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1025 {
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

export function mergeConfig_1025(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1026 {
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

export function mergeConfig_1026(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1027 {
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

export function mergeConfig_1027(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1028 {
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

export function mergeConfig_1028(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1029 {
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

export function mergeConfig_1029(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1030 {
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

export function mergeConfig_1030(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1031 {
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

export function mergeConfig_1031(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1032 {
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

export function mergeConfig_1032(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1033 {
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

export function mergeConfig_1033(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1034 {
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

export function mergeConfig_1034(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1035 {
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

export function mergeConfig_1035(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1036 {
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

export function mergeConfig_1036(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1037 {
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

export function mergeConfig_1037(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1038 {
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

export function mergeConfig_1038(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1039 {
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

export function mergeConfig_1039(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1040 {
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

export function mergeConfig_1040(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1041 {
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

export function mergeConfig_1041(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1042 {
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

export function mergeConfig_1042(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1043 {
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

export function mergeConfig_1043(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1044 {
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

export function mergeConfig_1044(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1045 {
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

export function mergeConfig_1045(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1046 {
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

export function mergeConfig_1046(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1047 {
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

export function mergeConfig_1047(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1048 {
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

export function mergeConfig_1048(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1049 {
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

export function mergeConfig_1049(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1050 {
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

export function mergeConfig_1050(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1051 {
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

export function mergeConfig_1051(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1052 {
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

export function mergeConfig_1052(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1053 {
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

export function mergeConfig_1053(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1054 {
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

export function mergeConfig_1054(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1055 {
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

export function mergeConfig_1055(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1056 {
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

export function mergeConfig_1056(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1057 {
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

export function mergeConfig_1057(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1058 {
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

export function mergeConfig_1058(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1059 {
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

export function mergeConfig_1059(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1060 {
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

export function mergeConfig_1060(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1061 {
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

export function mergeConfig_1061(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1062 {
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

export function mergeConfig_1062(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1063 {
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

export function mergeConfig_1063(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1064 {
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

export function mergeConfig_1064(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1065 {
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

export function mergeConfig_1065(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1066 {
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

export function mergeConfig_1066(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1067 {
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

export function mergeConfig_1067(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1068 {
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

export function mergeConfig_1068(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1069 {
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

export function mergeConfig_1069(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1070 {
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

export function mergeConfig_1070(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1071 {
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

export function mergeConfig_1071(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1072 {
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

export function mergeConfig_1072(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1073 {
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

export function mergeConfig_1073(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1074 {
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

export function mergeConfig_1074(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1075 {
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

export function mergeConfig_1075(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1076 {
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

export function mergeConfig_1076(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1077 {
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

export function mergeConfig_1077(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1078 {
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

export function mergeConfig_1078(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1079 {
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

export function mergeConfig_1079(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1080 {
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

export function mergeConfig_1080(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1081 {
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

export function mergeConfig_1081(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1082 {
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

export function mergeConfig_1082(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1083 {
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

export function mergeConfig_1083(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1084 {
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

export function mergeConfig_1084(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1085 {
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

export function mergeConfig_1085(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1086 {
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

export function mergeConfig_1086(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1087 {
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

export function mergeConfig_1087(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1088 {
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

export function mergeConfig_1088(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1089 {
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

export function mergeConfig_1089(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1090 {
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

export function mergeConfig_1090(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1091 {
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

export function mergeConfig_1091(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1092 {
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

export function mergeConfig_1092(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1093 {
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

export function mergeConfig_1093(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1094 {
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

export function mergeConfig_1094(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1095 {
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

export function mergeConfig_1095(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1096 {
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

export function mergeConfig_1096(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1097 {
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

export function mergeConfig_1097(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1098 {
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

export function mergeConfig_1098(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1099 {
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

export function mergeConfig_1099(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1100 {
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

export function mergeConfig_1100(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1101 {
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

export function mergeConfig_1101(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1102 {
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

export function mergeConfig_1102(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1103 {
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

export function mergeConfig_1103(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1104 {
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

export function mergeConfig_1104(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1105 {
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

export function mergeConfig_1105(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1106 {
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

export function mergeConfig_1106(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1107 {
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

export function mergeConfig_1107(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1108 {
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

export function mergeConfig_1108(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1109 {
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

export function mergeConfig_1109(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1110 {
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

export function mergeConfig_1110(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1111 {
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

export function mergeConfig_1111(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1112 {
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

export function mergeConfig_1112(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1113 {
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

export function mergeConfig_1113(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1114 {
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

export function mergeConfig_1114(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1115 {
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

export function mergeConfig_1115(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1116 {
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

export function mergeConfig_1116(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1117 {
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

export function mergeConfig_1117(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1118 {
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

export function mergeConfig_1118(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1119 {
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

export function mergeConfig_1119(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1120 {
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

export function mergeConfig_1120(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1121 {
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

export function mergeConfig_1121(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1122 {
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

export function mergeConfig_1122(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1123 {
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

export function mergeConfig_1123(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1124 {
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

export function mergeConfig_1124(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1125 {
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

export function mergeConfig_1125(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1126 {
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

export function mergeConfig_1126(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1127 {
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

export function mergeConfig_1127(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1128 {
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

export function mergeConfig_1128(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1129 {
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

export function mergeConfig_1129(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1130 {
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

export function mergeConfig_1130(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1131 {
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

export function mergeConfig_1131(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1132 {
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

export function mergeConfig_1132(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1133 {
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

export function mergeConfig_1133(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1134 {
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

export function mergeConfig_1134(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1135 {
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

export function mergeConfig_1135(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1136 {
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

export function mergeConfig_1136(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1137 {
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

export function mergeConfig_1137(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1138 {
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

export function mergeConfig_1138(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1139 {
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

export function mergeConfig_1139(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1140 {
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

export function mergeConfig_1140(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1141 {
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

export function mergeConfig_1141(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1142 {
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

export function mergeConfig_1142(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1143 {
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

export function mergeConfig_1143(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1144 {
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

export function mergeConfig_1144(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1145 {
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

export function mergeConfig_1145(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1146 {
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

export function mergeConfig_1146(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1147 {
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

export function mergeConfig_1147(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1148 {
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

export function mergeConfig_1148(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1149 {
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

export function mergeConfig_1149(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1150 {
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

export function mergeConfig_1150(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1151 {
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

export function mergeConfig_1151(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1152 {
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

export function mergeConfig_1152(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1153 {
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

export function mergeConfig_1153(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1154 {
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

export function mergeConfig_1154(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1155 {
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

export function mergeConfig_1155(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1156 {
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

export function mergeConfig_1156(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1157 {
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

export function mergeConfig_1157(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1158 {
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

export function mergeConfig_1158(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1159 {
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

export function mergeConfig_1159(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1160 {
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

export function mergeConfig_1160(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1161 {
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

export function mergeConfig_1161(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1162 {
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

export function mergeConfig_1162(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1163 {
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

export function mergeConfig_1163(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1164 {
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

export function mergeConfig_1164(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1165 {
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

export function mergeConfig_1165(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1166 {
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

export function mergeConfig_1166(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1167 {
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

export function mergeConfig_1167(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1168 {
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

export function mergeConfig_1168(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1169 {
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

export function mergeConfig_1169(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1170 {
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

export function mergeConfig_1170(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1171 {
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

export function mergeConfig_1171(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1172 {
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

export function mergeConfig_1172(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1173 {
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

export function mergeConfig_1173(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1174 {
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

export function mergeConfig_1174(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1175 {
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

export function mergeConfig_1175(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1176 {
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

export function mergeConfig_1176(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1177 {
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

export function mergeConfig_1177(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1178 {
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

export function mergeConfig_1178(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}

export class CacheBucket_1179 {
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

export function mergeConfig_1179(base, overrides) {
  return {
    ...base,
    ...overrides,
    flags: { ...(base.flags ?? {}), ...(overrides.flags ?? {}) },
  };
}
