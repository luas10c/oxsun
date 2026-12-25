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
