// Sistema de localización para la app - Español y Quechua
enum AppLanguage { spanish, quechua }

class AppLocalizations {
  static AppLanguage _currentLanguage = AppLanguage.spanish;

  static AppLanguage get currentLanguage => _currentLanguage;

  static void setLanguage(AppLanguage language) {
    _currentLanguage = language;
  }

  static bool get _isSpanish => _currentLanguage == AppLanguage.spanish;

  // Método para obtener textos según el idioma actual
  static String get(String key) {
    return _currentLanguage == AppLanguage.spanish
        ? _spanishTexts[key] ?? key
        : _quechuaTexts[key] ?? key;
  }

  // Textos en español
  static const Map<String, String> _spanishTexts = {
    // Pantalla principal
    'detected_text': 'Texto detectado:',
    'meaning': 'Significado:',
    'press_to_write': 'Presione para escribir',
    'press_to_record': 'Presione para grabar',
    'stop_recording': 'Detener grabación',
    'cancel': 'Cancelar',
    'listening': 'Escuchando…',
    'write_in_quechua': 'Escribe en quechua',
    'translate': 'Traducir',

    // Mensajes de estado
    'translation_found':
        '¡Traducción encontrada! Listo para ejecutar el gesto.',
    'gesture_executed': '¡Gesto ejecutado!',
    'arm_to_initial': 'Brazo a posición inicial',
    'no_connection': 'No hay conexión con el brazo.',
    'no_movements': 'No hay movimientos seleccionados',
    'not_registered': 'no está registrado en el dataset',
    'ready_to_execute': '¡Traducción lista! Puedes ejecutar el gesto.',
    'write_something': 'Escribe algo en quechua para traducir',

    // Errores
    'recording_error': 'Error al iniciar la grabación',
    'stop_recording_error': 'Error al detener la grabación',
    'transcription_error': 'Error en transcripción',
    'no_transcription_response': 'No se recibió respuesta de transcripción',
    'translation_error': 'Error al traducir',
    'gesture_execution_error': 'Error ejecutando gesto',
    'reset_position_error': 'Error reseteando posición',
    'dataset_loading_error': 'Error cargando dataset',

    // Panel de servos
    'servo_test_panel': 'Panel de test de servos',
    'initial': 'Inicial',
    'word_to_save': 'Palabra para guardar',
    'save_gesture': 'Guardar gesto',
    'sequence_optional': 'Secuencia (opcional)',
    'sequence_format': 'Formato de secuencia',
    'understood': 'Entendido',
    'must_write_word': 'Debes escribir una palabra',
    'gesture_saved': 'Gesto guardado para',
    'saving_error': 'Error guardando',
    'how_to_write_sequence': '¿Cómo escribir la secuencia?',

    // Configuraciones
    'settings': 'Configuraciones',
    'language': 'Idioma',
    'spanish': 'Español',
    'quechua': 'Quechua',
    'change_language': 'Cambiar idioma',

    // HomeScreen
    'how_to_connect': '¿Cómo \ndeseas\nconectar?',
    'bluetooth': 'Bluetooth',
    'usb': 'USB',
    'trying_to_connect': 'Intentando conectar por',
    'connection_error': 'Error: No se pudo conectar por',
    'connect_error': 'Error al conectar por',
    'no_bluetooth_devices': 'No hay robots emparejados por Bluetooth.',
    'no_usb_devices': 'No hay dispositivos USB conectados.',
    'connected_successfully': '¡Conectado exitosamente por',
    'welcome': 'Bienvenido',
    'welcome_description':
        'a la app que traduce el lenguaje de señas\ncon tecnología.',
    'start': 'Comenzar',

    // Settings Screen
    'dictionary': 'Diccionario',
    'write': 'Escribir',
    'about': 'Acerca de',
    'servo_test': 'Test de servos',
    'adjustments': 'Ajustes',
    'about_title': 'Acerca de',
    'app_name': 'App de Traducción de Lenguaje de Señas',
    'university': 'Universidad Católica de Cuenca\nFacultad de Ingeniería',
    'version': 'Versión 1.0.0',
    'close': 'Cerrar',

    // Dictionary Screen
    'search_word': 'Buscar palabra...',
    'select_first_letter': 'Selecciona la primera letra',
    'results': 'Resultados',
    'words': 'palabras',
  };

  // Textos en quechua
  static const Map<String, String> _quechuaTexts = {
    // Pantalla principal
    'detected_text': 'Tarikusqa qillqa:',
    'meaning': 'Simi:',
    'press_to_write': 'Qillqanapaq ñit\'iy',
    'press_to_record': 'Grabanapaq ñit\'iy',
    'stop_recording': 'Grabayta sayachiy',
    'cancel': 'Hark\'ay',
    'listening': 'Uyariysan…',
    'write_in_quechua': 'Quechuapi qillqay',
    'translate': 'T\'ikray',

    // Mensajes de estado
    'translation_found': '¡T\'ikray tarikurqa! Ruwanapaq wakana.',
    'gesture_executed': '¡Ruway rurakurqa!',
    'arm_to_initial': 'Maki qallariy kaqman',
    'no_connection': 'Mana makiwan tinkisqa.',
    'no_movements': 'Mana kuyuykuna kanchu',
    'not_registered': 'mana churasqa willaykunapi',
    'ready_to_execute': '¡T\'ikray wakana! Ruwayta atinki.',
    'write_something': 'Imatapas quechuapi qillqay t\'ikranaykipaq',

    // Errores
    'recording_error': 'Grabayta qallariypi pantay',
    'stop_recording_error': 'Grabayta sayachiypi pantay',
    'transcription_error': 'Qillqaman tikraypi pantay',
    'no_transcription_response':
        'Mana qillqaman tikraypa kutichiynin chayamurqa',
    'translation_error': 'T\'ikraypi pantay',
    'gesture_execution_error': 'Ruwayta ruraqtiyki pantay',
    'reset_position_error': 'Qallariy kaqman kutichipi pantay',
    'dataset_loading_error': 'Willaykunata aparqaqtiyki pantay',

    // Panel de servos
    'servo_test_panel': 'Servo pruebaykuna panel',
    'initial': 'Qallariy',
    'word_to_save': 'Waqaychana simi',
    'save_gesture': 'Ruwayta waqaychay',
    'sequence_optional': 'Secuencia (munasqanman hina)',
    'sequence_format': 'Secuencia formato',
    'understood': 'Hamut\'ani',
    'must_write_word': 'Huk simita qillqanahiki',
    'gesture_saved': 'Ruway waqaychasqa kayraypaq',
    'saving_error': 'Waqaychaypi pantay',
    'how_to_write_sequence': '¿Imaynatan secuenciata qillqana?',

    // Configuraciones
    'settings': 'Churanakuna',
    'language': 'Simi',
    'spanish': 'Kastilla simi',
    'quechua': 'Runasimi',
    'change_language': 'Simita tikray',

    // HomeScreen
    'how_to_connect': '¿Imayna \ntinkiyta\nmunanki?',
    'bluetooth': 'Bluetooth',
    'usb': 'USB',
    'trying_to_connect': 'Tinkiyta munaykunay',
    'connection_error': 'Pantay: Mana tinkiyta atirqanichu',
    'connect_error': 'Tinkiypi pantay',
    'no_bluetooth_devices': 'Mana Bluetooth robot tinkisqakuna kanchu.',
    'no_usb_devices': 'Mana USB yanapanakuna tinkisqa kanchu.',
    'connected_successfully': '¡Sumaqta tinkisqa',
    'welcome': 'Allin hamusqayki',
    'welcome_description': 'señakuna simita tikraq app-man\nteknologiawan.',
    'start': 'Qallariy',

    // Settings Screen
    'dictionary': 'Simikuna',
    'write': 'Qillqay',
    'about': 'Kaypi kaqmanta',
    'servo_test': 'Servo pruebaykuna',
    'adjustments': 'Churanakuna',
    'about_title': 'Kaypi kaqmanta',
    'app_name': 'Señakuna simita tikraq app',
    'university': 'Universidad Católica de Cuenca\nIngeniería Facultad',
    'version': 'Versión 1.0.0',
    'close': 'Wichqay',

    // Dictionary Screen
    'search_word': 'Simita maskay...',
    'select_first_letter': 'Ñawpaq qillqata akllay',
    'results': 'Ruwana',
    'words': 'simikuna',
  };

  // Getters para acceso rápido a textos comunes
  static String get detectedText => get('detected_text');
  static String get meaning => get('meaning');
  static String get pressToWrite => get('press_to_write');
  static String get pressToRecord => get('press_to_record');
  static String get stopRecording => get('stop_recording');
  static String get cancel => get('cancel');
  static String get listening => get('listening');
  static String get writeInQuechua => get('write_in_quechua');
  static String get translate => get('translate');

  static String get translationFound => get('translation_found');
  static String get gestureExecuted => get('gesture_executed');
  static String get armToInitial => get('arm_to_initial');
  static String get noConnection => get('no_connection');
  static String get noMovements => get('no_movements');
  static String get notRegistered => get('not_registered');
  static String get readyToExecute => get('ready_to_execute');
  static String get writeSomething => get('write_something');

  static String get recordingError => get('recording_error');
  static String get stopRecordingError => get('stop_recording_error');
  static String get transcriptionError => get('transcription_error');
  static String get noTranscriptionResponse => get('no_transcription_response');
  static String get translationError => get('translation_error');
  static String get gestureExecutionError => get('gesture_execution_error');
  static String get resetPositionError => get('reset_position_error');
  static String get datasetLoadingError => get('dataset_loading_error');

  static String get servoTestPanel => get('servo_test_panel');
  static String get initial => get('initial');
  static String get wordToSave => get('word_to_save');
  static String get saveGesture => get('save_gesture');
  static String get sequenceOptional => get('sequence_optional');
  static String get sequenceFormat => get('sequence_format');
  static String get understood => get('understood');
  static String get mustWriteWord => get('must_write_word');
  static String get gestureSaved => get('gesture_saved');
  static String get savingError => get('saving_error');
  static String get howToWriteSequence => get('how_to_write_sequence');

  static String get settings => get('settings');
  static String get language => get('language');
  static String get spanish => get('spanish');
  static String get quechua => get('quechua');
  static String get changeLanguage => get('change_language');

  static String get howToConnect => get('how_to_connect');
  static String get bluetooth => get('bluetooth');
  static String get usb => get('usb');
  static String get tryingToConnect => get('trying_to_connect');
  static String get connectionError => get('connection_error');
  static String get connectError => get('connect_error');
  static String get noBluetoothDevices => get('no_bluetooth_devices');
  static String get noUsbDevices => get('no_usb_devices');
  static String get connectedSuccessfully => get('connected_successfully');
  static String get welcome => get('welcome');
  static String get welcomeDescription => get('welcome_description');
  static String get start => get('start');

  static String get dictionary => get('dictionary');
  static String get write => get('write');
  static String get about => get('about');
  static String get servoTest => get('servo_test');
  static String get adjustments => get('adjustments');
  static String get aboutTitle => get('about_title');
  static String get appName => get('app_name');
  static String get university => get('university');
  static String get version => get('version');
  static String get close => get('close');

  static String get searchWord => get('search_word');
  static String get selectFirstLetter => get('select_first_letter');
  static String get results => get('results');
  static String get words => get('words');
}
