export function cellOffset(order: number, count: number) {
  if (
    !Number.isInteger(order) ||
    !Number.isInteger(count) ||
    order < 1 ||
    order > count ||
    count > 6
  ) {
    throw new Error("Invalid match position in season.");
  }

  const columns = count > 4 ? 3 : 2;
  const index = order - 1;
  const row = Math.floor(index / columns);
  const items = Math.min(columns, count - row * columns);
  return {
    x: (index % columns) - (items - 1) / 2,
    y: row - (Math.ceil(count / columns) - 1) / 2,
  };
}
