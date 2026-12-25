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
