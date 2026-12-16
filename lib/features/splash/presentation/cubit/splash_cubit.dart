import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../services/database_service.dart';
import '../../../form134_print/data/services/pdf_generator_service.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  Future<void> initializeApp({Duration minDuration = const Duration(milliseconds: 2000)}) async {
    emit(SplashLoading());
    try {
      // Ensure database and PDF fonts/logo are copied and pre-cached in memory during splash screen
      await Future.wait([
        DatabaseService().database,
        PdfGeneratorService.preloadAssets(),
        Future.delayed(minDuration),
      ]);
      emit(SplashCompleted());
    } catch (e) {
      emit(SplashCompleted());
    }
  }
}
