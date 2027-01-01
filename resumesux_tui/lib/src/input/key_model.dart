/// Normalised input model shared by the keymap and widgets.
///
/// Kept framework-agnostic so parsing and routing are testable without a real
/// terminal.
library;

/// Semantic control keys (a subset; see [TermKey]).
enum Ctrl {
  /// Not a control key.
  none,

  /// Up arrow.
  up,

  /// Down arrow.
  down,

  /// Left arrow.
  left,

  /// Right arrow.
  right,

  /// Page up.
  pageUp,

  /// Page down.
  pageDown,

  /// Home key.
  home,

  /// End key.
  end,

  /// Escape.
  esc,

  /// Enter / return.
  enter,

  /// Tab.
  tab,

  /// Shift+Tab (reverse pane focus).
  shiftTab,

  /// Backspace.
  backspace,

  /// Forward delete.
  delete,

  /// Ctrl+C (quit).
  ctrlC,

  /// Ctrl+L (redraw).
  ctrlL,

  /// Ctrl+B (page up).
  ctrlB,

  /// Ctrl+F (page down).
  ctrlF,

  /// Ctrl+R (refresh).
  ctrlR,

  /// Ctrl+U (page up).
  ctrlU,

  /// Ctrl+N (next).
  ctrlN,

  /// Ctrl+P (previous).
  ctrlP,
}

/// A key read from the terminal: either a printable [char] or a [Ctrl] code.
class InputKey {
  /// Whether this key is a control code rather than a printable glyph.
  final bool isControl;

  /// The printable character, or empty for control keys.
  final String char;

  /// The semantic control code for control keys.
  final Ctrl code;

  /// Creates a printable key carrying [char].
  const InputKey.printable(this.char) : isControl = false, code = Ctrl.none;

  /// Creates a control key for [code].
  const InputKey.control(this.code) : isControl = true, char = '';

  /// Whether this is the Escape key.
  bool get isEsc => isControl && code == Ctrl.esc;

  /// Whether this is the Enter key.
  bool get isEnter => isControl && code == Ctrl.enter;

  /// Whether this is the Tab key.
  bool get isTab => isControl && code == Ctrl.tab;

  /// Whether this is Backspace (or Delete).
  bool get isBackspace =>
      isControl && (code == Ctrl.backspace || code == Ctrl.delete);
}
