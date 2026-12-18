// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'med_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class MedL10nEs extends MedL10n {
  MedL10nEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'MedBridge';

  @override
  String get tagline => 'Sus medicinas del alta, claras.';

  @override
  String get tabToday => 'Hoy';

  @override
  String get tabScan => 'Escanear';

  @override
  String get tabMyMeds => 'Mis medicinas';

  @override
  String get tabQuestions => 'Preguntas';

  @override
  String get statusKeep => 'Continuar';

  @override
  String get statusChanged => 'Cambió';

  @override
  String get statusStop => 'Dejar';

  @override
  String get statusNew => 'Nueva';

  @override
  String get statusHold => 'Pausar';

  @override
  String get statusDuplicate => 'Duplicada';

  @override
  String get statusUnknown => 'Desconocida';

  @override
  String get sevOk => 'Todo bien';

  @override
  String get sevInfo => 'Para su información';

  @override
  String get sevAmber => 'Revise esto';

  @override
  String get sevRed => 'Requiere atención';

  @override
  String get msgLowConfidence =>
      'No pudimos leer esto bien. Agréguelo a sus preguntas.';

  @override
  String get msgPlanStop =>
      'Su equipo de salud suspendió esta medicina. No la tome. Apártela.';

  @override
  String msgPlanHold(String when) {
    return 'Pause esta medicina hasta $when.';
  }

  @override
  String msgNewDirections(String sig) {
    return 'La misma medicina, nuevas instrucciones: $sig';
  }

  @override
  String get msgOldStrength =>
      'Su dosis cambió. No use este frasco hasta que un farmacéutico lo confirme.';

  @override
  String msgMatch(String sig) {
    return 'Siga tomándola como antes: $sig';
  }

  @override
  String get msgMismatch =>
      'Este frasco no coincide con su plan. Pregunte a su farmacéutico antes de tomarla.';

  @override
  String msgNewMed(String sig) {
    return 'Esta es una medicina nueva: $sig';
  }

  @override
  String get msgNewMedMismatch =>
      'No coincide con la medicina nueva de su plan. Pregunte a su farmacéutico.';

  @override
  String msgDuplicate(String planMed) {
    return 'Puede hacer lo mismo que $planMed. No tome ambas. Pregunte a su equipo de salud.';
  }

  @override
  String get msgNotOnPlan =>
      'No está en su plan de alta. Pregunte antes de tomarla.';

  @override
  String get msgComboPartial =>
      'Este frasco tiene más de una medicina. Pregunte a su farmacéutico antes de tomarla.';

  @override
  String get msgSigUnsupported =>
      'Estas instrucciones son complejas. Pregunte a su farmacéutico cómo tomarla.';

  @override
  String get askPharmacist => 'Pregunte a su farmacéutico';

  @override
  String get fromYourPapers => 'De sus papeles del alta:';

  @override
  String get readAloud => 'Leer en voz alta';

  @override
  String get addToQuestions => 'Agregar a mis preguntas';

  @override
  String get scanNext => 'Escanear otro';

  @override
  String get setAside => 'Ya aparté este frasco';

  @override
  String get emptyToday =>
      'Preparemos sus medicinas. Escanee sus papeles del alta para empezar.';

  @override
  String get scanPapers => 'Escanear papeles del alta';

  @override
  String get scanHint =>
      'Sostenga el frasco dentro del recuadro. Gírelo despacio.';

  @override
  String get lowConfidenceRead =>
      'No pudimos leer esto bien. Intente de nuevo o escríbalo.';

  @override
  String get markedTaken => 'Marcada como tomada.';

  @override
  String get undo => 'Deshacer';

  @override
  String missedPrompt(String time) {
    return 'No ha marcado sus medicinas de las $time. ¿Tomarlas ahora u omitirlas?';
  }

  @override
  String get offline =>
      'Está sin conexión. Todo sigue funcionando en este teléfono.';

  @override
  String get savedOnPhone => 'Guardado en este teléfono';

  @override
  String get stopShort => 'No tome esto. Su equipo de salud la suspendió.';

  @override
  String needsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicinas requieren atención',
      one: '1 medicina requiere atención',
    );
    return '$_temp0';
  }

  @override
  String get review => 'Revisar';

  @override
  String get nextDose => 'Próxima dosis';

  @override
  String get taken => 'Tomada';

  @override
  String get skip => 'Omitir';

  @override
  String get skipped => 'Omitida';

  @override
  String takenOfTotal(int taken, int total) {
    return '$taken de $total tomadas hoy';
  }

  @override
  String get slotMorning => 'Mañana';

  @override
  String get slotNoon => 'Mediodía';

  @override
  String get slotAfternoon => 'Tarde';

  @override
  String get slotEvening => 'Noche';

  @override
  String get slotBedtime => 'Al acostarse';

  @override
  String asNeededMax(int n) {
    return 'Si es necesario, no más de $n al día';
  }

  @override
  String get asNeeded => 'Si es necesario';

  @override
  String get reviewPlan => 'Revise su plan';

  @override
  String get looksRight => 'Está bien';

  @override
  String get checkThis => 'Revise esto';

  @override
  String get linesWeCouldntRead => 'Líneas que no pudimos leer';

  @override
  String get chipNew => 'Nuevas';

  @override
  String get chipChanged => 'Cambiadas';

  @override
  String get chipKeep => 'Siga tomando';

  @override
  String get chipPaused => 'En pausa';

  @override
  String get chipStopped => 'Suspendidas';

  @override
  String get isThisYourMedicine => '¿Es esta su medicina?';

  @override
  String get yes => 'Sí';

  @override
  String get notThisOne => 'No es esta';

  @override
  String get whichOne => '¿Cuál medicina es esta?';

  @override
  String get neither => 'Ninguna';

  @override
  String get typeItInstead => 'Escribirlo';

  @override
  String bottlesChecked(int checked, int total) {
    return '$checked de $total frascos revisados';
  }

  @override
  String get scanned => 'Escaneado ✓';

  @override
  String get notScannedYet => 'Aún no escaneado';

  @override
  String get pickUpFromPharmacy => 'Recoger en la farmacia';

  @override
  String get addedForYou => 'Agregada para usted';

  @override
  String get addQuestion => 'Agregar una pregunta';

  @override
  String get shareWithDoctor => 'Compartir con mi médico';

  @override
  String get answered => 'Respondida';

  @override
  String get waitingForAnswer => 'Esperando respuesta';

  @override
  String get careTeam => 'Equipo de salud';

  @override
  String get invite => 'Invitar';

  @override
  String get remove => 'Quitar';

  @override
  String inviteCodeIs(String code) {
    return 'Comparta este código: $code';
  }

  @override
  String get enterInviteCode => 'Escriba un código de invitación';

  @override
  String viewingMeds(String name) {
    return 'Viendo las medicinas de $name';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get language => 'Idioma';

  @override
  String get speechRate => 'Velocidad de lectura';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeHighContrast => 'Alto contraste';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String stepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get chooseLanguage => 'Elija su idioma';

  @override
  String get whoAreYou => '¿Quién usa MedBridge?';

  @override
  String get rolePatient => 'Soy el paciente';

  @override
  String get roleCaregiver => 'Ayudo a alguien';

  @override
  String get yourFirstName => 'Su nombre';

  @override
  String get textSizePreview => 'Así se verá el texto.';

  @override
  String get cameraPrimer =>
      'Usamos la cámara solo para leer etiquetas. Nunca guardamos fotos.';

  @override
  String get notificationPrimer =>
      'Le recordaremos cuando sea hora de sus medicinas. Los recordatorios no muestran nombres de medicinas a menos que usted lo elija.';

  @override
  String get allergiesOptional => '¿Alguna alergia? (opcional)';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get back => 'Atrás';

  @override
  String get done => 'Listo';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get addPage => 'Agregar página';

  @override
  String pages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get pasteOrType => 'Escriba o pegue el texto de sus papeles';

  @override
  String get useSampleR => 'Usar los papeles de ejemplo (R. Doe)';

  @override
  String get pendingTranslatorReview =>
      'El texto en español es un borrador pendiente de revisión por un traductor médico.';

  @override
  String get verified => 'Revisado por un farmacéutico';

  @override
  String get unverified => 'Aún no revisado por un farmacéutico';

  @override
  String get errorGeneric =>
      'Algo salió mal. Su plan sigue funcionando en este teléfono.';

  @override
  String get noInternet =>
      'Sin internet. Su plan sigue funcionando en este teléfono.';

  @override
  String get highRiskBadge => 'Medicina de alto riesgo';

  @override
  String interactionBanner(String detail) {
    return 'Puede interactuar con otra medicina: $detail';
  }

  @override
  String get allergyBlock =>
      'Alerta de alergia. No la tome hasta que su equipo de salud diga que es seguro.';

  @override
  String get lasaBadge => 'El nombre se parece al de otra medicina';

  @override
  String get writeStopOnCap => 'Consejo: escriba ALTO en la tapa.';

  @override
  String get untilFollowUp => 'su próxima cita';

  @override
  String get dashPatients => 'Pacientes';

  @override
  String get dashFlags => 'Escaneos marcados';

  @override
  String get dashInbox => 'Preguntas';

  @override
  String get dashVerify => 'Verificar plan';

  @override
  String get dashSummary => 'Resumen';

  @override
  String redCount(int n) {
    return '$n rojo';
  }

  @override
  String amberCount(int n) {
    return '$n ámbar';
  }

  @override
  String get answer => 'Responder';

  @override
  String get verify => 'Verificar';

  @override
  String get resolve => 'Marcar revisado';

  @override
  String get density => 'Filas compactas';

  @override
  String get sessionExpired => 'Sesión cerrada tras 15 minutos de inactividad.';

  @override
  String get dashTitle => 'MedBridge para equipos de salud';

  @override
  String get dashNotClinician =>
      'Este panel es para farmacéuticos, clínicos y médicos. Pacientes y cuidadores usan la app MedBridge.';

  @override
  String get dashNoPatients =>
      'Aún no hay pacientes. Un paciente lo vincula compartiendo un código de invitación.';

  @override
  String get dashSearch => 'Buscar pacientes';

  @override
  String dashNoMatch(String query) {
    return 'Ningún paciente coincide con \"$query\".';
  }

  @override
  String get dashClearSearch => 'Borrar búsqueda';

  @override
  String dashBorn(int year) {
    return 'Nacido en $year';
  }

  @override
  String dashOpenQuestions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n preguntas abiertas',
      one: '1 pregunta abierta',
      zero: 'Sin preguntas abiertas',
    );
    return '$_temp0';
  }

  @override
  String get dashNoPlan => 'Aún no hay plan de alta.';

  @override
  String get dashSourceLines => 'De los papeles del alta';

  @override
  String get dashExtracted => 'Lo que leyó MedBridge';

  @override
  String dashAllergies(String list) {
    return 'Alergias: $list';
  }

  @override
  String get dashNoAllergies => 'Sin alergias registradas';

  @override
  String get dashEditItem => 'Editar elemento';

  @override
  String get dashMedicine => 'Medicina';

  @override
  String get dashStrength => 'Concentración';

  @override
  String get dashDirections => 'Instrucciones';

  @override
  String get dashAction => 'Acción del plan';

  @override
  String get dashOnlyPharmacist =>
      'Solo un farmacéutico puede verificar o editar el plan.';

  @override
  String get dashShortcuts => 'Teclas: J siguiente · K anterior · V verificar';

  @override
  String get dashNoFlags =>
      'No hay escaneos marcados. Los resultados rojos y ámbar aparecen aquí.';

  @override
  String get dashNoQuestions => 'Aún no hay preguntas.';

  @override
  String get dashReviewNote => 'Nota de revisión';

  @override
  String dashReviewed(String note) {
    return 'Revisado: $note';
  }

  @override
  String get dashYourAnswer => 'Su respuesta';

  @override
  String get dashScans => 'Frascos escaneados';

  @override
  String dashPatientSaw(String message) {
    return 'El paciente vio: $message';
  }

  @override
  String get dashAutoQuestion => 'Agregada automáticamente';

  @override
  String get dashSaved => 'Guardado.';

  @override
  String get dashAuditNote => 'Cada vista de paciente queda registrada.';

  @override
  String get dashLoadFailed =>
      'No se pudo cargar. Revise su conexión e intente de nuevo.';

  @override
  String get dashLoading => 'Cargando';

  @override
  String get dashPlanVerified => 'Plan verificado.';

  @override
  String get dashSaveFailed => 'No se pudo guardar. Intente de nuevo.';

  @override
  String get dashStrengthUnreadable =>
      'Escriba una concentración como 25 mg o 0.5 mg.';

  @override
  String get dashNameLocked =>
      'Para cambiar la medicina, pida al paciente que vuelva a escanear sus papeles.';

  @override
  String get dashHoldNote => 'Pausar hasta';

  @override
  String get dashOpenPatient => 'Abrir paciente';

  @override
  String get dashLowConfidence => 'Lectura de baja confianza';

  @override
  String get dashWriteSomething => 'Escriba algo primero.';

  @override
  String get demoTitle => 'Demostración en el navegador';

  @override
  String demoBody(String code) {
    return 'Todo funciona en este navegador con datos inventados. No se envía ningún correo: escriba una cuenta de abajo y luego el código $code.';
  }

  @override
  String get demoPatients => 'Pacientes';

  @override
  String get demoCareTeam => 'Equipo de atención';

  @override
  String get demoReset => 'Restablecer datos de demostración';

  @override
  String get demoResetDone => 'Datos de demostración restablecidos.';

  @override
  String get scanPhoto => 'Escanear una foto de la etiqueta';

  @override
  String get scanPhotoHint =>
      'Tome una foto cercana y nítida de la etiqueta con buena luz. El texto leído aparece abajo: revíselo y corrija lo que esté mal antes de continuar.';

  @override
  String get scanReading => 'Leyendo la etiqueta…';

  @override
  String get scanPhotoFailed =>
      'No se pudo leer la etiqueta. Pruebe una foto más cercana con buena luz, o escríbala.';

  @override
  String get declineButton => 'No pienso tomar esta medicina';

  @override
  String get declineTitle => '¿Por qué no piensa tomarla?';

  @override
  String get declineReasonSideEffects => 'Efectos secundarios';

  @override
  String get declineReasonCost => 'Cuesta demasiado';

  @override
  String get declineReasonNotNeeded => 'Creo que no la necesito';

  @override
  String get declineReasonOther => 'Otra razón';

  @override
  String get declineNoteHint => '¿Algo más para su equipo de salud? (opcional)';

  @override
  String get declineCaution =>
      'Algunas medicinas no se deben dejar de golpe. Avisaremos a su equipo de salud y se pondrán en contacto con usted.';

  @override
  String get declineConfirm => 'Avisar a mi equipo de salud';

  @override
  String get declineSaved => 'Su equipo de salud fue avisado.';

  @override
  String get declinedNotice =>
      'Usted decidió no tomar esta medicina. Su equipo de salud fue avisado.';

  @override
  String declinedReason(String reason) {
    return 'Razón: $reason';
  }

  @override
  String get declineUndo => 'Sí la voy a tomar';

  @override
  String get declineUndone => 'Los recordatorios están activos otra vez.';

  @override
  String dashDeclined(String reason) {
    return 'El paciente decidió no tomarla: $reason';
  }

  @override
  String dashDeclinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicinas rechazadas',
      one: '1 medicina rechazada',
    );
    return '$_temp0';
  }

  @override
  String get dashAskKeepTaking => 'Pedir que siga tomándola';

  @override
  String get dashAgreeStop => 'Aceptar suspenderla';

  @override
  String get dashMarkContacted => 'Marcar como contactado';

  @override
  String get dashKeepTakingTitle => 'Pedir al paciente que siga tomándola';

  @override
  String get dashKeepTakingField =>
      '¿Por qué debe seguir tomándola? El paciente verá esto.';

  @override
  String get dashAgreeStopTitle => '¿Suspender esta medicina en el plan?';

  @override
  String get dashAgreeStopBody =>
      'El plan dirá Suspendida y se avisará al paciente.';

  @override
  String get dashNoteOptional => 'Nota para el paciente (opcional)';

  @override
  String get dashSend => 'Enviar';

  @override
  String dashResponseKeep(String note) {
    return 'El equipo pidió que siga tomándola: $note';
  }

  @override
  String get dashResponseContacted => 'El equipo marcó esto como contactado';

  @override
  String get dashResponded => 'Respuesta enviada.';

  @override
  String declineCareTeamKeep(String note) {
    return 'Su equipo de salud le pide que siga tomándola: $note';
  }

  @override
  String get declineAcceptKeep => 'Está bien, la voy a tomar';

  @override
  String get declineCareTeamSeen => 'Su equipo de salud ya vio esto.';

  @override
  String get groupBloodPressure => 'Presión arterial';

  @override
  String get groupHeart => 'Corazón';

  @override
  String get groupWaterPills => 'Pastillas para el agua (exceso de líquido)';

  @override
  String get groupCholesterol => 'Colesterol';

  @override
  String get groupBloodSugar => 'Azúcar en la sangre (diabetes)';

  @override
  String get groupBloodThinner => 'Anticoagulantes (evitan coágulos)';

  @override
  String get groupPain => 'Dolor';

  @override
  String get groupBreathing => 'Respiración';

  @override
  String get groupInfection => 'Infecciones';

  @override
  String get groupThyroid => 'Tiroides';

  @override
  String get groupSteroids => 'Esteroides (calman la inflamación)';

  @override
  String get groupMood => 'Ánimo, preocupación y sueño';

  @override
  String get groupNerves => 'Cerebro y nervios';

  @override
  String get groupAllergy => 'Alergias';

  @override
  String get groupVitamins => 'Vitaminas y minerales';

  @override
  String get groupBones => 'Huesos';

  @override
  String get groupGout => 'Gota';

  @override
  String get groupBladder => 'Vejiga y próstata';

  @override
  String get groupHormones => 'Hormonas';

  @override
  String get groupImmune => 'Sistema inmunitario';

  @override
  String get groupStomach => 'Estómago e intestinos';

  @override
  String get groupEyes => 'Ojos';

  @override
  String get groupSkin => 'Piel';

  @override
  String get groupOther => 'Otras medicinas';

  @override
  String get groupNote =>
      'Agrupadas según su uso más común. La suya puede ser distinta.';
}
