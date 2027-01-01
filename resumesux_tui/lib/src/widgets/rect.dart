/// A rectangle in buffer coordinates (top-left inclusive, bottom-right
/// exclusive).
library;

/// An axis-aligned rectangle in buffer coordinates.
class Rect {
  /// Left edge, exclusive right edge / bottom edge and size in cells.
  final int x, y, width, height;

  /// Creates a rect at ([x], [y]) with [width] and [height].
  const Rect(this.x, this.y, this.width, this.height);

  /// Exclusive right edge (x + width).
  int get right => x + width;

  /// Exclusive bottom edge (y + height).
  int get bottom => y + height;

  /// Inner rect with [pad] cells of margin on every side.
  Rect inset(int pad) =>
      Rect(x + pad, y + pad, width - 2 * pad, height - 2 * pad);

  /// Whether the cell at [col]/[row] falls inside the rect.
  bool contains(int col, int row) =>
      col >= x && col < right && row >= y && row < bottom;
}
