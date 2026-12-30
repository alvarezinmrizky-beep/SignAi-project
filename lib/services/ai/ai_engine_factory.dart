import 'ai_engine_interface.dart';
import 'ai_engine_mobile.dart'
    if (dart.library.js_interop) 'ai_engine_web.dart' as platform; 

AiEngine createAiEngine() => platform.createAiEngine(); 
