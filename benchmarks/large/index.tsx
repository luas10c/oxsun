export interface CardProps_0 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_0(props: CardProps_0) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_1 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_1(props: CardProps_1) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_2 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_2(props: CardProps_2) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_3 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_3(props: CardProps_3) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_4 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_4(props: CardProps_4) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_5 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_5(props: CardProps_5) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_6 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_6(props: CardProps_6) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_7 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_7(props: CardProps_7) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_8 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_8(props: CardProps_8) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_9 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_9(props: CardProps_9) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_10 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_10(props: CardProps_10) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_11 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_11(props: CardProps_11) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_12 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_12(props: CardProps_12) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_13 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_13(props: CardProps_13) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_14 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_14(props: CardProps_14) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_15 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_15(props: CardProps_15) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_16 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_16(props: CardProps_16) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_17 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_17(props: CardProps_17) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_18 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_18(props: CardProps_18) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_19 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_19(props: CardProps_19) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_20 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_20(props: CardProps_20) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_21 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_21(props: CardProps_21) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_22 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_22(props: CardProps_22) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_23 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_23(props: CardProps_23) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_24 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_24(props: CardProps_24) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_25 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_25(props: CardProps_25) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_26 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_26(props: CardProps_26) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_27 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_27(props: CardProps_27) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_28 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_28(props: CardProps_28) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_29 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_29(props: CardProps_29) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_30 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_30(props: CardProps_30) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_31 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_31(props: CardProps_31) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_32 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_32(props: CardProps_32) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_33 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_33(props: CardProps_33) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_34 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_34(props: CardProps_34) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_35 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_35(props: CardProps_35) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_36 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_36(props: CardProps_36) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_37 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_37(props: CardProps_37) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_38 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_38(props: CardProps_38) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_39 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_39(props: CardProps_39) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_40 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_40(props: CardProps_40) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_41 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_41(props: CardProps_41) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_42 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_42(props: CardProps_42) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_43 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_43(props: CardProps_43) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_44 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_44(props: CardProps_44) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_45 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_45(props: CardProps_45) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_46 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_46(props: CardProps_46) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_47 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_47(props: CardProps_47) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_48 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_48(props: CardProps_48) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_49 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_49(props: CardProps_49) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_50 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_50(props: CardProps_50) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_51 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_51(props: CardProps_51) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_52 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_52(props: CardProps_52) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_53 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_53(props: CardProps_53) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_54 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_54(props: CardProps_54) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_55 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_55(props: CardProps_55) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_56 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_56(props: CardProps_56) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_57 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_57(props: CardProps_57) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_58 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_58(props: CardProps_58) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_59 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_59(props: CardProps_59) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_60 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_60(props: CardProps_60) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_61 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_61(props: CardProps_61) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_62 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_62(props: CardProps_62) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_63 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_63(props: CardProps_63) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_64 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_64(props: CardProps_64) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_65 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_65(props: CardProps_65) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_66 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_66(props: CardProps_66) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_67 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_67(props: CardProps_67) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_68 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_68(props: CardProps_68) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_69 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_69(props: CardProps_69) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_70 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_70(props: CardProps_70) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_71 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_71(props: CardProps_71) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_72 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_72(props: CardProps_72) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_73 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_73(props: CardProps_73) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_74 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_74(props: CardProps_74) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_75 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_75(props: CardProps_75) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_76 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_76(props: CardProps_76) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_77 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_77(props: CardProps_77) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_78 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_78(props: CardProps_78) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_79 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_79(props: CardProps_79) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_80 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_80(props: CardProps_80) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_81 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_81(props: CardProps_81) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_82 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_82(props: CardProps_82) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_83 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_83(props: CardProps_83) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_84 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_84(props: CardProps_84) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_85 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_85(props: CardProps_85) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_86 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_86(props: CardProps_86) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_87 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_87(props: CardProps_87) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_88 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_88(props: CardProps_88) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_89 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_89(props: CardProps_89) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_90 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_90(props: CardProps_90) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_91 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_91(props: CardProps_91) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_92 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_92(props: CardProps_92) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_93 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_93(props: CardProps_93) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_94 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_94(props: CardProps_94) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_95 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_95(props: CardProps_95) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_96 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_96(props: CardProps_96) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_97 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_97(props: CardProps_97) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_98 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_98(props: CardProps_98) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_99 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_99(props: CardProps_99) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_100 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_100(props: CardProps_100) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_101 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_101(props: CardProps_101) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_102 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_102(props: CardProps_102) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_103 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_103(props: CardProps_103) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_104 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_104(props: CardProps_104) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_105 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_105(props: CardProps_105) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_106 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_106(props: CardProps_106) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_107 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_107(props: CardProps_107) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_108 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_108(props: CardProps_108) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_109 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_109(props: CardProps_109) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_110 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_110(props: CardProps_110) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_111 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_111(props: CardProps_111) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_112 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_112(props: CardProps_112) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_113 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_113(props: CardProps_113) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_114 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_114(props: CardProps_114) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_115 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_115(props: CardProps_115) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_116 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_116(props: CardProps_116) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_117 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_117(props: CardProps_117) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_118 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_118(props: CardProps_118) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_119 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_119(props: CardProps_119) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_120 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_120(props: CardProps_120) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_121 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_121(props: CardProps_121) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_122 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_122(props: CardProps_122) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_123 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_123(props: CardProps_123) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_124 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_124(props: CardProps_124) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_125 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_125(props: CardProps_125) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_126 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_126(props: CardProps_126) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_127 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_127(props: CardProps_127) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_128 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_128(props: CardProps_128) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_129 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_129(props: CardProps_129) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_130 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_130(props: CardProps_130) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_131 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_131(props: CardProps_131) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_132 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_132(props: CardProps_132) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_133 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_133(props: CardProps_133) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_134 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_134(props: CardProps_134) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_135 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_135(props: CardProps_135) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_136 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_136(props: CardProps_136) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_137 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_137(props: CardProps_137) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_138 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_138(props: CardProps_138) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_139 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_139(props: CardProps_139) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_140 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_140(props: CardProps_140) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_141 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_141(props: CardProps_141) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_142 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_142(props: CardProps_142) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_143 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_143(props: CardProps_143) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_144 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_144(props: CardProps_144) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_145 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_145(props: CardProps_145) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_146 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_146(props: CardProps_146) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_147 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_147(props: CardProps_147) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_148 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_148(props: CardProps_148) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_149 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_149(props: CardProps_149) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_150 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_150(props: CardProps_150) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_151 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_151(props: CardProps_151) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_152 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_152(props: CardProps_152) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_153 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_153(props: CardProps_153) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_154 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_154(props: CardProps_154) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_155 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_155(props: CardProps_155) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_156 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_156(props: CardProps_156) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_157 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_157(props: CardProps_157) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_158 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_158(props: CardProps_158) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_159 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_159(props: CardProps_159) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_160 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_160(props: CardProps_160) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_161 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_161(props: CardProps_161) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_162 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_162(props: CardProps_162) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_163 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_163(props: CardProps_163) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_164 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_164(props: CardProps_164) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_165 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_165(props: CardProps_165) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_166 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_166(props: CardProps_166) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_167 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_167(props: CardProps_167) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_168 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_168(props: CardProps_168) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_169 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_169(props: CardProps_169) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_170 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_170(props: CardProps_170) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_171 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_171(props: CardProps_171) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_172 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_172(props: CardProps_172) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_173 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_173(props: CardProps_173) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_174 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_174(props: CardProps_174) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_175 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_175(props: CardProps_175) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_176 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_176(props: CardProps_176) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_177 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_177(props: CardProps_177) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_178 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_178(props: CardProps_178) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_179 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_179(props: CardProps_179) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_180 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_180(props: CardProps_180) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_181 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_181(props: CardProps_181) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_182 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_182(props: CardProps_182) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_183 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_183(props: CardProps_183) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_184 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_184(props: CardProps_184) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_185 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_185(props: CardProps_185) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_186 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_186(props: CardProps_186) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_187 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_187(props: CardProps_187) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_188 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_188(props: CardProps_188) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_189 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_189(props: CardProps_189) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_190 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_190(props: CardProps_190) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_191 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_191(props: CardProps_191) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_192 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_192(props: CardProps_192) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_193 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_193(props: CardProps_193) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_194 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_194(props: CardProps_194) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_195 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_195(props: CardProps_195) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_196 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_196(props: CardProps_196) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_197 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_197(props: CardProps_197) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_198 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_198(props: CardProps_198) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}

export interface CardProps_199 {
  title: string;
  subtitle?: string;
  count: number;
  items: readonly string[];
  onSelect?: (item: string, idx: number) => void;
}

export function Card_199(props: CardProps_199) {
  const { title, subtitle, count, items, onSelect } = props;
  return (
    <section className="card" data-index={count}>
      <header className="card-header">
        <h2>{title}</h2>
        {subtitle ? <p className="subtitle">{subtitle}</p> : null}
        <span className="badge">{count > 99 ? '99+' : count}</span>
      </header>
      <ul className="card-list">
        {items.map((item, idx) => (
          <li key={item} onClick={() => onSelect?.(item, idx)}>
            <span>{idx + 1}.</span> <strong>{item}</strong>
          </li>
        ))}
      </ul>
    </section>
  );
}
