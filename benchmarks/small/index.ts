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
