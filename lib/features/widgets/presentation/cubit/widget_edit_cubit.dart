import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qurb/features/widgets/domain/widget_settings.dart';
import 'package:qurb/features/widgets/domain/widget_use_cases.dart';
import 'package:qurb/features/widgets/presentation/cubit/widget_edit_state.dart';

class WidgetEditCubit extends Cubit<WidgetEditState> {
  WidgetEditCubit({
    required this._getWidgets,
    required this._getPicture,
    required this._saveWidget,
  }) : super(const WidgetEditState());

  final GetWidgetsUseCase _getWidgets;
  final GetWidgetPictureUseCase _getPicture;
  final SaveWidgetUseCase _saveWidget;
  bool _isDrawing = false;

  Future<void> load() async {
    final result = await _getWidgets();
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(failure: failure)), (widgets) {
      final isStillThere = widgets.any((item) => item.id == state.selectedId);
      emit(
        state.copyWith(
          widgets: widgets,
          selectedId: isStillThere ? state.selectedId : widgets.firstOrNull?.id,
          failure: null,
        ),
      );
    });
    await _draw();
  }

  Future<void> select(int id) async {
    emit(state.copyWith(selectedId: id));
    await _draw();
  }

  Future<void> change(WidgetSettings settings) async {
    final id = state.selectedId;
    if (id == null) return;
    emit(state.copyWith(drafts: {...state.drafts, id: settings}));
    await _draw();
  }

  /// False when the phone did not save it. The draft stays.
  Future<bool> save() async {
    final id = state.selectedId;
    final settings = state.settings;
    if (id == null || settings == null) return false;
    final isSaved = (await _saveWidget(id, settings)).isRight();
    if (isClosed || !isSaved) return isSaved;
    emit(
      state.copyWith(
        widgets: [
          for (final item in state.widgets ?? const <PlacedWidget>[])
            item.id == id ? item.copyWith(settings: settings) : item,
        ],
      ),
    );
    return true;
  }

  /// One picture at a time. While a slider moves, only the newest settings are drawn next.
  Future<void> _draw() async {
    if (_isDrawing) return;
    _isDrawing = true;
    try {
      while (!isClosed) {
        final id = state.selectedId;
        final settings = state.settings;
        if (id == null || settings == null) return;
        final result = await _getPicture(id, settings);
        if (isClosed) return;
        if (state.selectedId != id || state.settings != settings) continue;
        result.fold(
          (failure) => emit(state.copyWith(failure: failure, picture: null)),
          (picture) => emit(
            state.copyWith(
              picture: picture,
              isPlaceUnknown: picture == null,
              failure: null,
            ),
          ),
        );
        return;
      }
    } finally {
      _isDrawing = false;
    }
  }
}
