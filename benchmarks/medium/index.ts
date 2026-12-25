export interface UserRecord_0 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_0 {
  private readonly store = new Map<number, UserRecord_0>();

  public upsert(user: UserRecord_0): UserRecord_0 {
    const normalized: UserRecord_0 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_0[] {
    const out: UserRecord_0[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_0(users: readonly UserRecord_0[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_1 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_1 {
  private readonly store = new Map<number, UserRecord_1>();

  public upsert(user: UserRecord_1): UserRecord_1 {
    const normalized: UserRecord_1 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_1[] {
    const out: UserRecord_1[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_1(users: readonly UserRecord_1[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_2 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_2 {
  private readonly store = new Map<number, UserRecord_2>();

  public upsert(user: UserRecord_2): UserRecord_2 {
    const normalized: UserRecord_2 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_2[] {
    const out: UserRecord_2[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_2(users: readonly UserRecord_2[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_3 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_3 {
  private readonly store = new Map<number, UserRecord_3>();

  public upsert(user: UserRecord_3): UserRecord_3 {
    const normalized: UserRecord_3 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_3[] {
    const out: UserRecord_3[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_3(users: readonly UserRecord_3[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_4 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_4 {
  private readonly store = new Map<number, UserRecord_4>();

  public upsert(user: UserRecord_4): UserRecord_4 {
    const normalized: UserRecord_4 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_4[] {
    const out: UserRecord_4[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_4(users: readonly UserRecord_4[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_5 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_5 {
  private readonly store = new Map<number, UserRecord_5>();

  public upsert(user: UserRecord_5): UserRecord_5 {
    const normalized: UserRecord_5 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_5[] {
    const out: UserRecord_5[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_5(users: readonly UserRecord_5[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_6 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_6 {
  private readonly store = new Map<number, UserRecord_6>();

  public upsert(user: UserRecord_6): UserRecord_6 {
    const normalized: UserRecord_6 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_6[] {
    const out: UserRecord_6[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_6(users: readonly UserRecord_6[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_7 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_7 {
  private readonly store = new Map<number, UserRecord_7>();

  public upsert(user: UserRecord_7): UserRecord_7 {
    const normalized: UserRecord_7 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_7[] {
    const out: UserRecord_7[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_7(users: readonly UserRecord_7[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_8 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_8 {
  private readonly store = new Map<number, UserRecord_8>();

  public upsert(user: UserRecord_8): UserRecord_8 {
    const normalized: UserRecord_8 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_8[] {
    const out: UserRecord_8[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_8(users: readonly UserRecord_8[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_9 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_9 {
  private readonly store = new Map<number, UserRecord_9>();

  public upsert(user: UserRecord_9): UserRecord_9 {
    const normalized: UserRecord_9 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_9[] {
    const out: UserRecord_9[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_9(users: readonly UserRecord_9[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_10 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_10 {
  private readonly store = new Map<number, UserRecord_10>();

  public upsert(user: UserRecord_10): UserRecord_10 {
    const normalized: UserRecord_10 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_10[] {
    const out: UserRecord_10[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_10(users: readonly UserRecord_10[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_11 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_11 {
  private readonly store = new Map<number, UserRecord_11>();

  public upsert(user: UserRecord_11): UserRecord_11 {
    const normalized: UserRecord_11 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_11[] {
    const out: UserRecord_11[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_11(users: readonly UserRecord_11[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_12 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_12 {
  private readonly store = new Map<number, UserRecord_12>();

  public upsert(user: UserRecord_12): UserRecord_12 {
    const normalized: UserRecord_12 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_12[] {
    const out: UserRecord_12[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_12(users: readonly UserRecord_12[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_13 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_13 {
  private readonly store = new Map<number, UserRecord_13>();

  public upsert(user: UserRecord_13): UserRecord_13 {
    const normalized: UserRecord_13 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_13[] {
    const out: UserRecord_13[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_13(users: readonly UserRecord_13[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}

export interface UserRecord_14 {
  id: number;
  name: string;
  email: string;
  active: boolean;
  tags: readonly string[];
  meta?: { score: number; role: 'admin' | 'member' | 'guest' };
}

export class UserService_14 {
  private readonly store = new Map<number, UserRecord_14>();

  public upsert(user: UserRecord_14): UserRecord_14 {
    const normalized: UserRecord_14 = {
      ...user,
      name: user.name.trim(),
      email: user.email.toLowerCase(),
      tags: [...new Set(user.tags)],
    };
    this.store.set(normalized.id, normalized);
    return normalized;
  }

  public findActive(minScore: number = 0): UserRecord_14[] {
    const out: UserRecord_14[] = [];
    for (const u of this.store.values()) {
      const score = u.meta?.score ?? 0;
      if (u.active && score >= minScore) {
        out.push(u);
      }
    }
    return out.sort((a, b) => a.name.localeCompare(b.name));
  }
}

export function formatSummary_14(users: readonly UserRecord_14[]): string {
  return users.map((u) => `${u.id}:${u.name}<${u.email}>`).join(', ');
}
