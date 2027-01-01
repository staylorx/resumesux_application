/// Unidirectional store: immutable-ish [AppState] reduced by [Action]s.
///
/// Widgets never mutate [AppState] directly; they emit [Action]s, the pure
/// [reduce] passes them into a new state, and the app shell repaints on change.
/// The store holds no I/O — adapters (see `data/`) feed rows in via
/// `Action.dataLoaded` / `Action.dataFailed`.
library;

import '../term/theme.dart';

/// Which screen collection is being examined.
enum ScreenId {
  /// Applicants / candidates screen.
  applicants('APPLICANTS', 'applicants'),

  /// Job requisitions screen.
  jobreqs('JOB REQS', 'jobreqs'),

  /// Applications screen.
  applications('APPLICATIONS', 'applications'),

  /// Gigs (work history) screen.
  gigs('GIGS', 'gigs'),

  /// Assets (licences, education, certifications) screen.
  assets('ASSETS', 'assets');

  /// Uppercase screen title shown on the frame border and header.
  final String title;

  /// Route slug for the screen (used in status messages).
  final String route;
  const ScreenId(this.title, this.route);
}

/// A single row cell: text plus the semantic color slot to paint it with.
class ViewCell {
  /// Cell text.
  final String text;

  /// Semantic colour slot for the text; null uses the default foreground.
  final ColorSlot? color;

  /// Creates a view cell with [text] and an optional [color].
  const ViewCell(this.text, {this.color});
}

/// A table column definition (header label + fixed width; flex if null).
class ColumnDef {
  /// Column label, drawn uppercase in the header.
  final String label;

  /// Fixed display width in cells; null lets the column flex.
  final int? width; // fixed display width; null = flex (share remaining)
  /// Creates a column definition.
  const ColumnDef(this.label, {this.width});
}

/// The load state of a view.
enum LoadState {
  /// Data has not been requested yet.
  idle,

  /// Data is being fetched.
  loading,

  /// Rows are loaded.
  loaded,

  /// Loaded successfully with zero rows.
  empty,

  /// The adapter reported a failure.
  error,
}

/// Per-screen collection + view state.
class ViewState {
  /// Screen this view state belongs to.
  final ScreenId screen;

  /// All rows for the screen, before filtering and sorting.
  final List<TableViewRow> rows;

  /// Current load state.
  final LoadState load;

  /// Error message when [load] is [LoadState.error].
  final String? error;

  /// Selected row index into [filteredRows].
  final int cursor;

  /// First visible row index (vertical scroll offset).
  final int scrollTop;

  /// Detail pane scroll offset.
  final int detailScroll; // the detail pane's own scroll offset
  /// Active filter query; null when unfiltered.
  final String? filter;

  /// Active sort direction.
  final Sorting sort;

  /// Creates a view state; defaults to an empty loading view.
  const ViewState({
    required this.screen,
    this.rows = const [],
    this.load = LoadState.loading,
    this.error,
    this.cursor = 0,
    this.scrollTop = 0,
    this.detailScroll = 0,
    this.filter,
    this.sort = Sorting.none,
  });

  /// Copy with the given fields replaced; null keeps the current value.
  ViewState copyWith({
    List<TableViewRow>? rows,
    LoadState? load,
    String? error,
    int? cursor,
    int? scrollTop,
    int? detailScroll,
    String? filter,
    Sorting? sort,
  }) {
    return ViewState(
      screen: screen,
      rows: rows ?? this.rows,
      load: load ?? this.load,
      error: error ?? this.error,
      cursor: cursor ?? this.cursor,
      scrollTop: scrollTop ?? this.scrollTop,
      detailScroll: detailScroll ?? this.detailScroll,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
    );
  }

  /// The rows to display after the current filter is applied (display-level
  /// transform of [rows]; the source collection is never mutated). When no
  /// filter is set this is identical to [rows].
  List<TableViewRow> get filteredRows {
    final f = filter;
    if (f == null || f.isEmpty) return rows;
    final q = f.toLowerCase();
    return [
      for (final r in rows)
        if (r.cells.any((c) => c.text.toLowerCase().contains(q))) r,
    ];
  }

  /// A copy of this view switched to the error state with [message].
  ViewState setError(String message) =>
      copyWith(load: LoadState.error, error: message);
}

/// Sorting descriptor.
enum Sorting {
  /// Unsorted (source order).
  none,

  /// Sorted ascending by the first column.
  asc,

  /// Sorted descending by the first column.
  desc,
}

/// A row of a table view, plus optional per-row accent color (e.g. status).
class TableViewRow {
  /// Cells of the row, in column order.
  final List<ViewCell> cells;

  /// Optional per-row accent colour (e.g. status).
  final ColorSlot? rowColor; // applied to the whole row (status)
  /// Underlying entity shown in the detail pane.
  final Object? detail; // the underlying entity for the detail pane
  /// Creates a table row from [cells].
  const TableViewRow(this.cells, {this.rowColor, this.detail});
}

/// Focus target within the shell.
enum PaneFocus {
  /// The table pane.
  table,

  /// The detail pane.
  detail,
}

/// Whether focus lives in a pane, the filter box, the command palette,
/// the modal, or the help view.
enum FocusMode {
  /// Normal pane navigation.
  pane,

  /// Typing into the filter box.
  filter,

  /// Command palette open.
  command,

  /// A modal dialog is up.
  modal,

  /// Help view open.
  help,
}

/// A modal dialog descriptor (confirmations / global errors).
class Modal {
  /// Modal title, drawn uppercase.
  final String title;

  /// Modal body message.
  final String message;

  /// Button labels, left to right.
  final List<String> buttons;

  /// Whether the action is destructive.
  final bool destructive;

  /// Creates a modal descriptor.
  const Modal(
    this.title,
    this.message,
    this.buttons, {
    this.destructive = false,
  });
}

/// App-level status dot.
enum StatusLevel {
  /// Ready / idle.
  ok,

  /// Long-running work in progress.
  working,

  /// A failure occurred.
  error,

  /// Informational note.
  info,

  /// Non-fatal warning.
  warning,
}

/// Command palette entry.
class Command {
  /// Command name as typed in the palette.
  final String name;

  /// Alternate names accepted for the command.
  final List<String> aliases;

  /// One-line description shown beside the name.
  final String hint;

  /// Creates a command entry.
  const Command(this.name, this.aliases, this.hint);
}

/// Immutable application state.
class AppState {
  /// Screen currently displayed.
  final ScreenId current;

  /// Per-screen collection and view state.
  final Map<ScreenId, ViewState> views;

  /// Which input mode currently owns the keyboard.
  final FocusMode focusMode;

  /// Which pane has focus.
  final PaneFocus paneFocus;

  /// Active modal dialog, if any.
  final Modal? modal;

  /// Text typed into the command palette.
  final String? commandQuery;

  /// Highlighted index into the sorted command match list.
  final int paletteHighlight; // index into the *sorted* command match list
  /// Focused modal button index.
  final int modalButton; // index of the focused modal button
  /// Commands registered for the palette.
  final List<Command> commands;

  /// Whether the help view is open.
  final bool helpOpen;

  /// Active theme.
  final Theme theme;

  /// App-level status level.
  final StatusLevel status;

  /// Status message shown in the status bar.
  final String? statusMessage;

  /// Whether the detail pane is visible.
  final bool detailVisible;

  /// Name of the active theme.
  final String themeName;

  /// Set when the app should quit.
  final bool quit;

  /// Creates an app state; [theme] is required.
  const AppState({
    this.current = ScreenId.applicants,
    this.views = const {},
    this.focusMode = FocusMode.pane,
    this.paneFocus = PaneFocus.table,
    this.modal,
    this.commandQuery,
    this.paletteHighlight = 0,
    this.modalButton = 0,
    this.commands = const [],
    this.helpOpen = false,
    required this.theme,
    this.status = StatusLevel.ok,
    this.statusMessage,
    this.detailVisible = true,
    this.themeName = k9sThemeName,
    this.quit = false,
  });

  /// View state for [s], defaulting to a fresh loading view.
  ViewState view(ScreenId s) => views[s] ?? ViewState(screen: s);

  /// View state for the current screen.
  ViewState get currentView => view(current);

  /// Copy with the given fields replaced; [clearModal]/[clearCommand] reset them.
  AppState copyWith({
    ScreenId? current,
    Map<ScreenId, ViewState>? views,
    FocusMode? focusMode,
    PaneFocus? paneFocus,
    Modal? modal,
    bool clearModal = false,
    String? commandQuery,
    bool clearCommand = false,
    int? paletteHighlight,
    int? modalButton,
    List<Command>? commands,
    bool? helpOpen,
    Theme? theme,
    StatusLevel? status,
    String? statusMessage,
    bool? detailVisible,
    String? themeName,
    bool? quit,
  }) {
    return AppState(
      current: current ?? this.current,
      views: views ?? this.views,
      focusMode: focusMode ?? this.focusMode,
      paneFocus: paneFocus ?? this.paneFocus,
      modal: clearModal ? null : (modal ?? this.modal),
      commandQuery: clearCommand ? null : (commandQuery ?? this.commandQuery),
      paletteHighlight: paletteHighlight ?? this.paletteHighlight,
      modalButton: modalButton ?? this.modalButton,
      commands: commands ?? this.commands,
      helpOpen: helpOpen ?? this.helpOpen,
      theme: theme ?? this.theme,
      status: status ?? this.status,
      statusMessage: statusMessage ?? this.statusMessage,
      detailVisible: detailVisible ?? this.detailVisible,
      themeName: themeName ?? this.themeName,
      quit: quit ?? this.quit,
    );
  }
}

/// Actions dispatched by widgets / the input loop.
sealed class Action {}

/// Switch the current screen.
class SetCurrentAction extends Action {
  /// Screen to switch to.
  final ScreenId screen;

  /// Creates the action.
  SetCurrentAction(this.screen);
}

/// Replace a screen's rows after a successful load.
class DataLoadedAction extends Action {
  /// Screen the rows belong to.
  final ScreenId screen;

  /// The loaded rows.
  final List<TableViewRow> rows;

  /// Creates the action.
  DataLoadedAction(this.screen, this.rows);
}

/// Mark a screen's load as failed.
class DataFailedAction extends Action {
  /// Screen that failed.
  final ScreenId screen;

  /// Error message to show.
  final String error;

  /// Creates the action.
  DataFailedAction(this.screen, this.error);
}

/// Mark a screen as loaded but empty.
class SetEmptyAction extends Action {
  /// Screen to mark empty.
  final ScreenId screen;

  /// Creates the action.
  SetEmptyAction(this.screen);
}

/// Move the cursor by [delta] rows.
class MoveCursorAction extends Action {
  /// Row delta to apply.
  final int delta;

  /// Creates the action.
  MoveCursorAction(this.delta);
}

/// Jump the cursor to the first or last row.
class JumpCursorAction extends Action {
  /// Jump to the last row when true, else the first.
  final bool toLast;

  /// Creates the action.
  JumpCursorAction({this.toLast = false});
}

/// Move the cursor by whole pages.
class PageCursorAction extends Action {
  /// Page delta to apply.
  final int pageDelta;

  /// Creates the action.
  PageCursorAction(this.pageDelta);
}

/// Focus the detail pane.
class OpenDetailAction extends Action {}

/// Show or hide the detail pane.
class ToggleDetailAction extends Action {}

/// Toggle focus between the table and detail panes.
class ToggleFocusAction extends Action {}

/// Set the current view's filter query.
class SetFilterAction extends Action {
  /// Filter query to apply.
  final String query;

  /// Creates the action.
  SetFilterAction(this.query);
}

/// Clear the current view's filter.
class ClearFilterAction extends Action {}

/// Set the command palette's query text.
class ApplyCommandQueryAction extends Action {
  /// Query text.
  final String query;

  /// Creates the action.
  ApplyCommandQueryAction(this.query);
}

/// Move the palette highlight by [delta].
class MovePaletteHighlightAction extends Action {
  /// Highlight delta to apply.
  final int delta;

  /// Creates the action.
  MovePaletteHighlightAction(this.delta);
}

/// Run the named command.
class RunCommandAction extends Action {
  /// Command name to run.
  final String name;

  /// Creates the action.
  RunCommandAction(this.name);
}

/// Close the command palette.
class CloseCommandAction extends Action {}

/// Open the command palette (focus mode -> command, fresh query).
class OpenCommandAction extends Action {}

/// Quit the app.
class QuitAppAction extends Action {}

/// Request a forced repaint; reduces to the same state (the shell repaints).
class RepaintAction extends Action {}

/// Request a view refresh / retry; the shell re-runs the adapter.
class RefreshViewAction extends Action {}

/// Cycle table sort: none -> asc -> desc -> none.
class CycleSortAction extends Action {}

/// Set an explicit sort direction on the current view (not a cycle).
class SetSortAction extends Action {
  /// Sort direction to apply.
  final Sorting sort;

  /// Creates the action.
  SetSortAction(this.sort);
}

/// Close filter mode and return to the pane (filter query is kept).
class ExitFilterAction extends Action {}

/// Run the focused modal button by index. The shell (and reducer in demo)
/// maps index 0 to the primary/confirm action, others to cancel.
class RunModalButtonAction extends Action {
  /// Index of the button to run.
  final int index;

  /// Creates the action.
  RunModalButtonAction(this.index);
}

/// Move the modal button focus by [delta].
class MoveModalButtonAction extends Action {
  /// Button delta to apply.
  final int delta;

  /// Creates the action.
  MoveModalButtonAction(this.delta);
}

/// Enter filter mode.
class BeginFilterAction extends Action {}

/// Append a character to the filter query.
class EnterFilterCharAction extends Action {
  /// Character typed.
  final String char;

  /// Creates the action.
  EnterFilterCharAction(this.char);
}

/// Delete the last character of the filter query.
class BackspaceFilterAction extends Action {}

/// Scroll a pane (wheel or h/l keys): scrollTop changes on the focused pane.
class ScrollPaneAction extends Action {
  /// Rows to scroll (positive scrolls down).
  final int delta; // rows to scroll (positive = down)
  /// Pane to scroll.
  final PaneFocus pane;

  /// Creates the action; defaults to the table pane.
  ScrollPaneAction(this.delta, {this.pane = PaneFocus.table});
}

/// Click a table row at [index]: sets cursor.
class ClickRowAction extends Action {
  /// Row index clicked.
  final int index;

  /// Creates the action.
  ClickRowAction(this.index);
}

/// Click a point in [pane]: moves focus there (no row target).
class ClickPaneAction extends Action {
  /// Pane clicked.
  final PaneFocus pane;

  /// Creates the action.
  ClickPaneAction(this.pane);
}

/// Open the help view.
class OpenHelpAction extends Action {}

/// Close the help view.
class CloseHelpAction extends Action {}

/// Open the delete-confirmation modal for the selection.
class ShowDeleteModalAction extends Action {}

/// Dismiss the active modal.
class DismissModalAction extends Action {}

/// User requested quit.
class QuitRequestedAction extends Action {}

/// Switch the active theme by name.
class SetThemeAction extends Action {
  /// Theme name ('k9s' or 'light').
  final String name;

  /// Creates the action.
  SetThemeAction(this.name);
}

/// Set the app-level status.
class SetStatusAction extends Action {
  /// Status level.
  final StatusLevel level;

  /// Status message text.
  final String message;

  /// Creates the action.
  SetStatusAction(this.level, this.message);
}

/// Pure reducer. Returns a new [AppState] for [state] + [action].
AppState reduce(AppState state, Action action) {
  switch (action) {
    case SetCurrentAction(:final screen):
      return state.copyWith(
        current: screen,
        status: StatusLevel.info,
        statusMessage: 'view: ${screen.route}',
      );

    case DataLoadedAction(:final screen, :final rows):
      final vs = state
          .view(screen)
          .copyWith(
            rows: rows,
            load: rows.isEmpty ? LoadState.empty : LoadState.loaded,
            cursor: 0,
            scrollTop: 0,
          );
      return state.copyWith(views: {...state.views, screen: vs});

    case DataFailedAction(:final screen, :final error):
      final vs = state.view(screen).setError(error);
      return state.copyWith(views: {...state.views, screen: vs});

    case SetEmptyAction(:final screen):
      final vs = state
          .view(screen)
          .copyWith(rows: const [], load: LoadState.empty);
      return state.copyWith(views: {...state.views, screen: vs});

    case MoveCursorAction(:final delta):
      return state.copyWith(
        views: {...state.views, state.current: _move(state.currentView, delta)},
      );

    case JumpCursorAction(:final toLast):
      final v = state.currentView;
      final n = v.filteredRows.length;
      final target = toLast ? n - 1 : 0;
      return state.copyWith(
        views: {
          ...state.views,
          state.current: v.copyWith(
            cursor: target.clamp(0, n - 1),
            scrollTop: 0,
          ),
        },
      );

    case PageCursorAction(:final pageDelta):
      // Page size is derived in the shell; here roughly 10 rows.
      final page = 10;
      return state.copyWith(
        views: {
          ...state.views,
          state.current: _move(state.currentView, pageDelta * page),
        },
      );

    case OpenDetailAction():
      return state.copyWith(
        paneFocus: PaneFocus.detail,
        statusMessage: 'detail',
      );

    case ToggleDetailAction():
      return state.copyWith(detailVisible: !state.detailVisible);

    case ToggleFocusAction():
      return state.copyWith(
        paneFocus: state.paneFocus == PaneFocus.table
            ? PaneFocus.detail
            : PaneFocus.table,
      );

    case SetFilterAction(:final query):
      return state.copyWith(
        views: {
          ...state.views,
          state.current: _withFilter(state.currentView, query),
        },
      );

    case ClearFilterAction():
      // Clearing the filter also returns focus to the pane (matches `/` Esc).
      return state.copyWith(
        focusMode: FocusMode.pane,
        views: {
          ...state.views,
          state.current: _withFilter(state.currentView, null),
        },
      );

    case ApplyCommandQueryAction(:final query):
      return state.copyWith(commandQuery: query);

    case RunCommandAction(:final name):
      final st = _runCommand(state, name);
      // Close the command bar (unless help opened or still modal).
      if (st.quit) return st.copyWith(clearCommand: true);
      if (st.helpOpen) {
        return st.copyWith(clearCommand: true, focusMode: FocusMode.help);
      }
      return st.copyWith(
        clearCommand: true,
        focusMode: FocusMode.pane,
        status: st.status,
        statusMessage: st.statusMessage,
      );

    case CloseCommandAction():
      return state.copyWith(
        clearCommand: true,
        focusMode: FocusMode.pane,
        status: StatusLevel.ok,
        statusMessage: null,
      );

    case OpenCommandAction():
      return state.copyWith(
        focusMode: FocusMode.command,
        commandQuery: '',
        paletteHighlight: 0,
      );

    case QuitAppAction():
      return state.copyWith(quit: true);

    case RepaintAction():
      return state; // no state change; the shell repaints on every dispatch

    case RefreshViewAction():
      // The shell owns the adapter; the reducer just surfaces a request via
      // status so the shell detects it and re-runs. We no-op here and let
      // the shell's bridge handle the actual refresh.
      return state;

    case CycleSortAction():
      final v = state.currentView;
      final next = switch (v.sort) {
        Sorting.none => Sorting.asc,
        Sorting.asc => Sorting.desc,
        Sorting.desc => Sorting.none,
      };
      return state.copyWith(
        views: {...state.views, state.current: _withSort(v, next)},
      );

    case SetSortAction(:final sort):
      return state.copyWith(
        views: {
          ...state.views,
          state.current: _withSort(state.currentView, sort),
        },
      );

    case ExitFilterAction():
      return state.copyWith(focusMode: FocusMode.pane);

    case RunModalButtonAction():
      // In the demo both confirm and cancel end the modal; a real adapter
      // would act on the confirmed action.
      return state.copyWith(clearModal: true, focusMode: FocusMode.pane);

    case OpenHelpAction():
      return state.copyWith(helpOpen: true, focusMode: FocusMode.help);

    case CloseHelpAction():
      return state.copyWith(helpOpen: false, focusMode: FocusMode.pane);

    case ShowDeleteModalAction():
      final v = state.currentView;
      final frows = v.filteredRows;
      final sel = frows.isNotEmpty
          ? frows[v.cursor].cells.first.text
          : 'selection';
      return state.copyWith(
        modal: Modal(
          'delete',
          'Delete $sel? This also removes linked documents.',
          const ['confirm', 'cancel'],
          destructive: true,
        ),
        focusMode: FocusMode.modal,
      );

    case DismissModalAction():
      return state.copyWith(clearModal: true, focusMode: FocusMode.pane);

    case QuitRequestedAction():
      return state.copyWith(status: StatusLevel.ok, statusMessage: null);

    case SetThemeAction(:final name):
      final newTheme = buildTheme(name, state.theme.cap);
      return state.copyWith(
        theme: newTheme,
        themeName: name,
        status: StatusLevel.info,
        statusMessage: 'theme: $name',
      );

    case SetStatusAction(:final level, :final message):
      return state.copyWith(status: level, statusMessage: message);

    case MovePaletteHighlightAction(:final delta):
      // Clamp against the current fuzzy match list length.
      final n = _paletteMatchCount(state);
      final next = (state.paletteHighlight + delta).clamp(
        0,
        n - 1 < 0 ? 0 : n - 1,
      );
      return state.copyWith(paletteHighlight: next);

    case MoveModalButtonAction(:final delta):
      final n = state.modal?.buttons.length ?? 1;
      final next = (state.modalButton + delta).clamp(0, n - 1);
      return state.copyWith(modalButton: next);

    case BeginFilterAction():
      return state.copyWith(focusMode: FocusMode.filter);

    case EnterFilterCharAction(:final char):
      final current = state.currentView.filter ?? '';
      final q = current + char;
      return state.copyWith(
        focusMode: FocusMode.filter,
        views: {
          ...state.views,
          state.current: _withFilter(state.currentView, q),
        },
      );

    case BackspaceFilterAction():
      final current = state.currentView.filter ?? '';
      final q = current.isEmpty ? '' : current.substring(0, current.length - 1);
      if (q.isEmpty) {
        return state.copyWith(
          views: {
            ...state.views,
            state.current: _withFilter(state.currentView, null),
          },
        );
      }
      return state.copyWith(
        views: {
          ...state.views,
          state.current: _withFilter(state.currentView, q),
        },
      );

    case ScrollPaneAction(:final delta, :final pane):
      final v = state.currentView;
      if (pane == PaneFocus.table) {
        // Keep the pane's selection row visible; nudge scrollTop by delta.
        final maxScroll = (v.filteredRows.length - 10).clamp(
          0,
          v.filteredRows.length,
        );
        final next = (v.scrollTop + delta).clamp(0, maxScroll);
        return state.copyWith(
          views: {
            ...state.views,
            state.current: v.copyWith(scrollTop: next),
          },
          paneFocus: pane,
        );
      }
      // Detail pane scrolls its own offset (capped generously; the widget
      // clamps against its content height when it renders).
      final nextD = (v.detailScroll + delta).clamp(0, 1 << 30);
      return state.copyWith(
        views: {
          ...state.views,
          state.current: v.copyWith(detailScroll: nextD),
        },
        paneFocus: pane,
      );

    case ClickRowAction(:final index):
      return state.copyWith(
        views: {
          ...state.views,
          state.current: state.currentView.copyWith(cursor: index),
        },
        paneFocus: PaneFocus.table,
      );

    case ClickPaneAction(:final pane):
      return state.copyWith(paneFocus: pane);
  }
}

/// Number of fuzzy-matching commands given the current query.
int _paletteMatchCount(AppState state) => paletteMatches(state).length;

/// The current fuzzy-sorted command match list. Single source of truth used by
/// the keymap (Enter runs the highlighted command), the palette widget (renders
/// the same list), and the store (highlight clamping) — they must never
/// disagree on order or count.
List<Command> paletteMatches(AppState state) {
  final q = state.commandQuery ?? '';
  final scored = <(int, Command)>[];
  for (final c in state.commands) {
    int best = -1;
    for (final n in [c.name, ...c.aliases]) {
      final s = _fuzzyScore(q, n);
      if (s >= 0 && s > best) best = s;
    }
    if (best >= 0) scored.add((best, c));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final s in scored) s.$2];
}

/// fzf-style subsequence scoring: -1 when [query] isn't a subsequence of
/// [candidate], else a match-length bonus (longer/better alignments win).
int _fuzzyScore(String query, String candidate) {
  if (query.isEmpty) return 0;
  var qi = 0;
  var bonus = 0;
  for (var i = 0; i < candidate.length && qi < query.length; i++) {
    if (candidate[i].toLowerCase() == query[qi].toLowerCase()) {
      bonus += 1;
      qi++;
    }
  }
  return qi == query.length ? bonus : -1;
}

ViewState _move(ViewState v, int delta) {
  final n = v.filteredRows.length;
  if (n == 0) return v;
  final next = (v.cursor + delta).clamp(0, n - 1);
  return v.copyWith(cursor: next);
}

/// Build a copy of [v] with the filter updated (or cleared when null).
/// Constructs directly because [ViewState.copyWith] treats a null `filter`
/// argument as "keep the existing value", so clearing must not go through it.
ViewState _withFilter(ViewState v, String? filter) => ViewState(
  screen: v.screen,
  rows: v.rows,
  load: v.load,
  error: v.error,
  cursor: v.cursor,
  scrollTop: v.scrollTop,
  filter: filter,
  sort: v.sort,
);

/// Sort [v.rows] by the target column (currently column 0, the spec's default
/// sort column) and set [v.sort], navigating the cursor to the matching row
/// when the sort direction changes. Sorting is a display-level transform of
/// the source rows.
ViewState _withSort(ViewState v, Sorting sort) {
  final rows = [...v.rows];
  if (sort == Sorting.asc) {
    rows.sort((a, b) => _cellText(a).compareTo(_cellText(b)));
  } else if (sort == Sorting.desc) {
    rows.sort((a, b) => _cellText(b).compareTo(_cellText(a)));
  }
  return ViewState(
    screen: v.screen,
    rows: rows,
    load: v.load,
    error: v.error,
    cursor: 0,
    scrollTop: 0,
    detailScroll: v.detailScroll,
    filter: v.filter,
    sort: sort,
  );
}

/// The first cell's text is the default sort key (matches the header caret).
String _cellText(TableViewRow r) =>
    r.cells.isNotEmpty ? r.cells.first.text : '';

AppState _runCommand(AppState state, String name) {
  final n = name.trim();
  // theme command with optional arg
  if (n == 'theme' || n.startsWith('theme ')) {
    final arg = n.split(' ').length > 1 ? n.split(' ')[1] : 'k9s';
    if (arg == 'light' || arg == 'k9s') {
      return reduce(state, SetThemeAction(arg));
    }
  }
  // filter <q>: set the current view's filter. RunCommandAction's tail returns
  // focus to the pane with the filter applied (query already fully specified).
  if (n == 'filter' || n.startsWith('filter ')) {
    final q = n.split(' ').length > 1 ? n.split(' ').skip(1).join(' ') : '';
    if (q.isEmpty) return reduce(state, BeginFilterAction());
    return reduce(state, SetFilterAction(q));
  }
  // sort <col>: set the sort direction (column 0 is the only sortable column
  // in v1); 'sort' alone cycles.
  if (n == 'sort' || n.startsWith('sort ')) {
    final arg = n.split(' ').length > 1 ? n.split(' ')[1] : '';
    if (arg == 'asc') return reduce(state, _sortTo(state, Sorting.asc));
    if (arg == 'desc') return reduce(state, _sortTo(state, Sorting.desc));
    if (arg == 'none' || arg == 'off') {
      return reduce(state, _sortTo(state, Sorting.none));
    }
    return reduce(state, CycleSortAction());
  }
  switch (n) {
    case 'applicants' || 'app':
      return reduce(state, SetCurrentAction(ScreenId.applicants));
    case 'jobreqs' || 'jobs':
      return reduce(state, SetCurrentAction(ScreenId.jobreqs));
    case 'applications' || 'apps':
      return reduce(state, SetCurrentAction(ScreenId.applications));
    case 'gigs' || 'g':
      return reduce(state, SetCurrentAction(ScreenId.gigs));
    case 'assets' || 'a':
      return reduce(state, SetCurrentAction(ScreenId.assets));
    case 'help' || 'h' || '?':
      return reduce(state, OpenHelpAction());
    case 'quit' || 'q':
      return state.copyWith(quit: true);
    case 'clear':
      return reduce(state, ClearFilterAction());
    case 'generate' || 'gen':
      return state.copyWith(
        status: StatusLevel.working,
        statusMessage: 'generating resume for ${_selectedName(state)}…',
      );
    default:
      return state.copyWith(
        status: StatusLevel.warning,
        statusMessage: 'unknown command: $n',
      );
  }
}

/// Apply a specific sort direction to the current view.
Action _sortTo(AppState state, Sorting sort) {
  final v = state.currentView;
  if (v.sort == sort) return CycleSortAction();
  return SetSortAction(sort);
}

/// The selected row's first cell (used by generate/delete messages).
String _selectedName(AppState state) {
  final v = state.currentView;
  final frows = v.filteredRows;
  if (frows.isEmpty) return 'selection';
  final idx = v.cursor.clamp(0, frows.length - 1);
  return frows[idx].cells.isNotEmpty
      ? frows[idx].cells.first.text
      : 'selection';
}
