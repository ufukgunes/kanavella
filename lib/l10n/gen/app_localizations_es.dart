// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Kanavella';

  @override
  String get tagline => 'Borda tus recuerdos.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'Aceptar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Cerrar';

  @override
  String get next => 'Siguiente';

  @override
  String get undo => 'Deshacer';

  @override
  String get redo => 'Rehacer';

  @override
  String get retry => 'Reintentar';

  @override
  String get apply => 'Aplicar';

  @override
  String get rename => 'Renombrar';

  @override
  String get share => 'Compartir';

  @override
  String get saveToDevice => 'Guardar en el dispositivo';

  @override
  String errorGeneric(Object detail) {
    return 'Algo salió mal: $detail';
  }

  @override
  String get cancelled => 'Cancelado';

  @override
  String get testLabel => 'PRUEBA';

  @override
  String get homeContinue => 'Seguir bordando';

  @override
  String get homeNewFromPhoto => 'Elegir una foto';

  @override
  String get homeNewText => 'Nombre o fecha';

  @override
  String get homeTrySample => 'Probar un ejemplo';

  @override
  String get homeSampleFree => 'Loro · 60 × 40 · gratis';

  @override
  String get homeSamplePro => 'Loro · 84 × 56 · demo Pro';

  @override
  String get homeSampleNote =>
      'Los ejemplos no cuentan como tu proyecto activo.';

  @override
  String get homeProjects => 'Proyectos';

  @override
  String get homeArchive => 'Terminados y archivados';

  @override
  String get homeEmpty =>
      'Aún no hay proyectos. Empieza con una foto, un nombre o un ejemplo.';

  @override
  String lastBackup(Object date) {
    return 'Última copia: $date';
  }

  @override
  String get neverBackedUp => 'Sin copia de seguridad';

  @override
  String progressPercent(Object percent) {
    return '$percent % hecho';
  }

  @override
  String percentValue(Object value) {
    return '$value %';
  }

  @override
  String get noStitchesToDo => 'No hay puntadas que bordar';

  @override
  String stitchesLabel(Object count) {
    return 'Puntadas: $count';
  }

  @override
  String colorsLabel(Object count) {
    return 'Colores: $count';
  }

  @override
  String sizeLabel(Object w, Object h) {
    return '$w × $h puntadas';
  }

  @override
  String get sampleBadge => 'Ejemplo';

  @override
  String get archivedBadge => 'Archivado';

  @override
  String get completedBadge => 'Terminado';

  @override
  String get menuInventory => 'Mis hilos';

  @override
  String get menuSettings => 'Ajustes';

  @override
  String get menuRestoreBackup => 'Restaurar copia';

  @override
  String get webStorageWarning =>
      'Los datos del navegador pueden borrarse en cualquier momento. Exporta copias con regularidad.';

  @override
  String get deviceOnlyNote =>
      'Todo se queda en este dispositivo. Un punto de control en el dispositivo no protege si lo pierdes: exporta una copia.';

  @override
  String get cropTitle => 'Recortar';

  @override
  String get rotateLeft => 'Girar a la izquierda';

  @override
  String get rotateRight => 'Girar a la derecha';

  @override
  String get aspectFree => 'Original';

  @override
  String get transparentAreas => 'Zonas transparentes';

  @override
  String get transparentEmpty => 'Dejar vacías';

  @override
  String get transparentFill => 'Rellenar con color';

  @override
  String get keepFullSource => 'Guardar la foto completa';

  @override
  String get keepFullSourceHint =>
      'Desactivado por defecto. Te permite cambiar el recorte más tarde. La copia no tiene datos de ubicación y se queda en este dispositivo.';

  @override
  String get colorProfileAssumed =>
      'Esta foto tiene un perfil de color que no se pudo convertir; se asumió sRGB.';

  @override
  String imageTooLarge(Object size) {
    return 'Esta imagen es demasiado grande ($size). Elige una más pequeña.';
  }

  @override
  String get imageUnsupported =>
      'Formato de imagen no compatible. Usa JPEG, PNG o WebP.';

  @override
  String get imageCorrupt => 'No se pudo leer la imagen.';

  @override
  String get readingPhoto => 'Leyendo la foto…';

  @override
  String get cropHint =>
      'Arrastra y pellizca para encuadrar. La foto nunca se deforma.';

  @override
  String get setupTitle => 'Tela y tamaño';

  @override
  String get fabricCount => 'Cuenta de la tela';

  @override
  String get countCustom => 'Personalizada';

  @override
  String countValue(Object count) {
    return '$count ct';
  }

  @override
  String get sizeByStitches => 'Puntadas';

  @override
  String get sizeByPhysical => 'Ancho final';

  @override
  String get widthStitches => 'Ancho (puntadas)';

  @override
  String physicalWidth(Object unit) {
    return 'Ancho ($unit)';
  }

  @override
  String get noExceed => 'No superar este tamaño';

  @override
  String actualSize(Object w, Object h, Object unit) {
    return 'Real: $w × $h $unit';
  }

  @override
  String margin(Object unit) {
    return 'Margen por lado ($unit)';
  }

  @override
  String get patternSizeLabel => 'Tamaño del diseño';

  @override
  String get fabricCutLabel => 'Tela a cortar';

  @override
  String get shoppingLabel => 'Compra sugerida';

  @override
  String get maxColors => 'Colores';

  @override
  String get cleanup => 'Limpieza de puntadas sueltas';

  @override
  String get cleanupDetailed => 'Detallado';

  @override
  String get cleanupBalanced => 'Equilibrado';

  @override
  String get cleanupEasy => 'Fácil';

  @override
  String get optionsTitle => 'Comparar opciones';

  @override
  String get modeDetailed => 'Detallado';

  @override
  String get modeEconomic => 'Económico';

  @override
  String get modeOwned => 'Mis hilos';

  @override
  String get modeDetailedHint =>
      'La mejor coincidencia entre todos los colores';

  @override
  String modeEconomicHint(Object n) {
    return 'Parte de tus hilos y añade hasta $n códigos nuevos';
  }

  @override
  String get modeOwnedHint => 'Solo los hilos marcados con «Lo tengo»';

  @override
  String newCodesLabel(Object count) {
    return 'Códigos nuevos: $count';
  }

  @override
  String isolatedLabel(Object count) {
    return 'Puntadas aisladas: $count';
  }

  @override
  String rowChangesLabel(Object count) {
    return 'Cambios de color por fila: $count';
  }

  @override
  String deltaDetails(Object mean, Object p95) {
    return 'ΔE00 media $mean · percentil 95 $p95';
  }

  @override
  String uniqueColorsNote(Object count) {
    return 'La imagen solo tiene $count colores distintos.';
  }

  @override
  String get inventoryEmptyHint =>
      'Tu lista de hilos está vacía. Añade hilos o usa la paleta de ejemplo.';

  @override
  String get addThreads => 'Añadir hilos';

  @override
  String get useSamplePalette => 'Usar paleta de ejemplo';

  @override
  String get generating => 'Creando el diseño…';

  @override
  String get stageSampling => 'Muestreando la foto';

  @override
  String get stageQuantizing => 'Reduciendo colores';

  @override
  String get stageMatching => 'Asignando hilos';

  @override
  String get stageCleaning => 'Limpiando';

  @override
  String get useThisOption => 'Usar esta opción';

  @override
  String get proPreview => 'Vista previa Pro';

  @override
  String get projectName => 'Nombre del proyecto';

  @override
  String get defaultProjectName => 'Mi diseño';

  @override
  String get economicNewLimit => 'Códigos nuevos permitidos';

  @override
  String get details => 'Detalles';

  @override
  String timeEstimate(Object hours) {
    return 'Unas $hours h a tu ritmo';
  }

  @override
  String get paywallTitle => 'Kanavella Pro';

  @override
  String paywallReasonSize(Object max) {
    return 'Los diseños de más de $max puntadas por lado necesitan Pro.';
  }

  @override
  String paywallReasonColors(Object max) {
    return 'Más de $max colores necesitan Pro.';
  }

  @override
  String get paywallReasonProjects =>
      'La versión gratuita mantiene un proyecto activo. Los proyectos terminados siguen legibles en el archivo.';

  @override
  String paywallReasonInventory(Object max) {
    return 'La lista gratuita de hilos admite $max entradas.';
  }

  @override
  String get paywallReasonPalette =>
      'Guardar paletas económicas y de mis hilos necesita Pro.';

  @override
  String get paywallReasonCleanup =>
      'La limpieza fácil y la máscara de protección necesitan Pro.';

  @override
  String get paywallReasonPdf =>
      'La impresión grande, el resaltado de colores y el CSV de compra necesitan Pro.';

  @override
  String get benefitSize => 'Hasta 500 × 500 puntadas';

  @override
  String get benefitColors => 'Hasta 120 colores';

  @override
  String get benefitUnlimited => 'Sin límite fijo de proyectos o hilos';

  @override
  String get benefitPalettes => 'Paletas económicas y de mis hilos';

  @override
  String get benefitCleanup => 'Máscara de protección y limpieza fácil';

  @override
  String get benefitPdf =>
      'Impresión grande, resaltado de colores, CSV de compra';

  @override
  String get paywallOneTime => 'Compra única. Sin suscripción.';

  @override
  String buyPro(Object price) {
    return 'Comprar Pro · $price';
  }

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get fitToFree => 'Reducir a los límites gratuitos y continuar';

  @override
  String get notNow => 'Ahora no';

  @override
  String archiveAndContinue(Object name) {
    return 'Archivar «$name» y continuar';
  }

  @override
  String get purchasePending => 'Pago pendiente. Tu trabajo sigue igual.';

  @override
  String get purchaseFailed => 'La compra falló. Tu trabajo sigue igual.';

  @override
  String get purchaseCancelled => 'Compra cancelada. Tu trabajo sigue igual.';

  @override
  String get purchaseSuccess => 'Pro desbloqueado. ¡Gracias!';

  @override
  String get purchaseRestoredNone =>
      'No se encontró ninguna compra para restaurar.';

  @override
  String get purchaseUnavailable =>
      'Ahora no se puede acceder a la tienda. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get paywallNoStore =>
      'En el navegador no se pueden hacer compras. Aquí puedes ver las funciones Pro. Una compra hecha en la app móvil solo vale para esa app.';

  @override
  String get purchaseNotConfigured =>
      'El producto de la tienda aún no está configurado. En esta versión no se puede comprar.';

  @override
  String get purchaseRefunded =>
      'Pro se retiró tras un reembolso. Tus proyectos y marcas se conservan.';

  @override
  String get testStoreLabel => 'Compra de PRUEBA · sin pago real';

  @override
  String get testOutcome => 'Resultado de prueba';

  @override
  String get tabPreview => 'Vista';

  @override
  String get tabEdit => 'Editar';

  @override
  String get tabStitch => 'Bordar';

  @override
  String get tabMaterials => 'Materiales';

  @override
  String get tabShare => 'Compartir';

  @override
  String get viewPhoto => 'Foto';

  @override
  String get viewColors => 'Colores';

  @override
  String get viewSymbols => 'Símbolos';

  @override
  String get viewFabric => 'Bordado';

  @override
  String get viewHoop => 'Bastidor';

  @override
  String get fabricLight => 'Tela clara';

  @override
  String get fabricDark => 'Tela oscura';

  @override
  String get modeMove => 'Mover';

  @override
  String get modeMark => 'Marcar';

  @override
  String get toolPaint => 'Pintar';

  @override
  String get toolErase => 'Borrar';

  @override
  String get toolPick => 'Tomar color';

  @override
  String get toolProtect => 'Proteger';

  @override
  String get toolUnprotect => 'Quitar protección';

  @override
  String get replaceColor => 'Unir con otro color';

  @override
  String get changeThread => 'Cambiar hilo';

  @override
  String get selectColor => 'Elegir color';

  @override
  String get beforeAfter => 'Antes / después';

  @override
  String changedStitches(Object count) {
    return 'Puntadas cambiadas: $count';
  }

  @override
  String get runCleanup => 'Limpiar puntadas sueltas';

  @override
  String cleanupResult(Object count) {
    return 'Puntadas limpiadas: $count';
  }

  @override
  String get focusColor => 'Enfocar color';

  @override
  String get allColors => 'Todos los colores';

  @override
  String get markRow => 'Fila';

  @override
  String remainingLabel(Object count) {
    return 'Faltan: $count';
  }

  @override
  String lastPosition(Object x, Object y) {
    return 'Última posición: columna $x, fila $y';
  }

  @override
  String get projectComplete => '¡Diseño terminado!';

  @override
  String get revisionCreated =>
      'Se creó una nueva revisión para conservar tu progreso.';

  @override
  String get revisions => 'Revisiones';

  @override
  String get checkpoints => 'Puntos de control';

  @override
  String get restoreThis => 'Restaurar';

  @override
  String get currentLabel => 'Actual';

  @override
  String revisionReason(Object reason, Object date) {
    return '$reason · $date';
  }

  @override
  String get reasonCreate => 'Creado';

  @override
  String get reasonEdit => 'Editado';

  @override
  String get reasonRegenerate => 'Regenerado';

  @override
  String get reasonResize => 'Tamaño cambiado';

  @override
  String get reasonCleanup => 'Limpieza';

  @override
  String get reasonRestore => 'Restaurado';

  @override
  String get reasonImport => 'Importado';

  @override
  String get reasonFirstChange => 'Primer cambio';

  @override
  String get archive => 'Archivar';

  @override
  String get makeActive => 'Activar';

  @override
  String get markCompleted => 'Marcar como terminado';

  @override
  String get deleteProject => 'Eliminar proyecto';

  @override
  String deleteConfirm(Object name) {
    return '¿Eliminar «$name» y todo su progreso? No se puede deshacer.';
  }

  @override
  String get changeSizeOrColors => 'Cambiar tamaño o colores';

  @override
  String get readOnlyHint =>
      'Las funciones Pro están bloqueadas. Aún puedes ver, marcar y guardar una copia de este proyecto.';

  @override
  String get archivedReadOnly =>
      'Este proyecto está en el archivo. Puedes verlo, exportar el PDF y guardar una copia. Actívalo para seguir trabajando en él.';

  @override
  String get zoomIn => 'Acercar';

  @override
  String get zoomOut => 'Alejar';

  @override
  String get fitView => 'Ajustar';

  @override
  String get keyboardHint =>
      'Teclas: flechas mueven, + y − acercan, Espacio marca, Ctrl+Z deshace, N siguiente grupo, F pantalla completa, P deja el hilo';

  @override
  String get materialsTitle => 'Hilos de este diseño';

  @override
  String needLabel(Object m) {
    return 'Necesitas $m m';
  }

  @override
  String get statusEnough => 'Suficiente';

  @override
  String statusShort(Object m) {
    return 'Faltan $m m';
  }

  @override
  String get statusUnknown => 'Cantidad desconocida';

  @override
  String get statusNotOwned => 'No lo tienes';

  @override
  String buySkeins(Object count) {
    return 'Comprar $count';
  }

  @override
  String get capacityUnknown => 'Tamaño de madeja desconocido: solo puntadas';

  @override
  String get roughEstimate =>
      'Estimación aproximada. Calibra tu consumo de hilo para mejorar la cifra.';

  @override
  String get calibratedEstimate => 'Basado en tu propia calibración.';

  @override
  String get markOwned => 'Lo tengo';

  @override
  String get markNotOwned => 'No lo tengo';

  @override
  String get setAmount => 'Indicar cantidad';

  @override
  String get demoNotice =>
      'Colores DEMO: no son códigos de hilo que se puedan comprar.';

  @override
  String get screenColorNotice =>
      'Los colores en pantalla pueden diferir del hilo real.';

  @override
  String get exportShoppingCsv => 'Lista de compra (CSV)';

  @override
  String totalPrice(Object amount) {
    return 'Total conocido: $amount';
  }

  @override
  String priceUnknownItems(Object count) {
    return 'Artículos sin precio: $count';
  }

  @override
  String get noShoppingNeeded =>
      'Según las cantidades conocidas no hay nada que comprar.';

  @override
  String get inventoryTitle => 'Mis hilos';

  @override
  String get addFromCatalog => 'Añadir del catálogo';

  @override
  String get importCsv => 'Importar CSV';

  @override
  String get undoImport => 'Deshacer el cambio en bloque';

  @override
  String get searchHint => 'Buscar código o nombre';

  @override
  String get ownedLabel => 'Lo tengo';

  @override
  String get amountLabel => 'Cantidad (metros de una hebra)';

  @override
  String get amountUnknown => 'Desconocida';

  @override
  String get skeinLength => 'Largo de la madeja (m)';

  @override
  String get skeinStrands => 'Hebras por madeja';

  @override
  String get separable => 'Las hebras se pueden separar';

  @override
  String get unitPrice => 'Precio por unidad';

  @override
  String get currency => 'Moneda';

  @override
  String get csvPreviewTitle => 'Vista previa de importación';

  @override
  String csvRowsOk(Object count) {
    return 'Filas listas: $count';
  }

  @override
  String csvRowsBad(Object count) {
    return 'Filas con problemas: $count';
  }

  @override
  String csvRowsUpdate(Object count) {
    return 'Ya en tu lista, se actualizarán: $count';
  }

  @override
  String csvErrorLine(Object line, Object problem) {
    return 'Línea $line: $problem';
  }

  @override
  String get csvErrBrand => 'falta la marca';

  @override
  String get csvErrCode => 'falta el código';

  @override
  String csvErrColor(Object value) {
    return 'color no válido «$value»';
  }

  @override
  String get csvErrNumber => 'número no válido';

  @override
  String csvErrDuplicate(Object value) {
    return 'duplicado «$value»';
  }

  @override
  String get csvErrColumns => 'número de columnas incorrecto';

  @override
  String csvHeaderMissing(Object name) {
    return 'Falta la columna «$name». Se espera: brand, code, name, hex, lengthM, strands, unitPrice, currency';
  }

  @override
  String csvImported(Object count) {
    return 'Hilos importados: $count';
  }

  @override
  String get calibration => 'Consumo de hilo';

  @override
  String get calPer100 => 'Largo por 100 puntadas (m)';

  @override
  String get calStrands => 'Hebras usadas';

  @override
  String get calWaste => 'Desperdicio (%)';

  @override
  String get calBackTravel => 'Factor del reverso';

  @override
  String get calAllowance => 'Margen de inicio y final (m)';

  @override
  String get calNotSet => 'Sin calibrar';

  @override
  String get stitchesPerHour => 'Mi ritmo (puntadas por hora)';

  @override
  String inventoryLimit(Object count, Object max) {
    return 'Lista gratuita: $count de $max';
  }

  @override
  String get pdfTitle => 'Diseño en PDF';

  @override
  String get paperSize => 'Papel';

  @override
  String get cellsPerPage => 'Puntadas por página';

  @override
  String get largePrint => 'Impresión grande';

  @override
  String get colorCells => 'Celdas de color';

  @override
  String get highlightColor => 'Resaltar un color';

  @override
  String pdfContents(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas del diseño',
      one: '1 página del diseño',
    );
    return 'Contiene: portada, leyenda y $_temp0. Sin foto, ubicación ni notas personales.';
  }

  @override
  String get pdfPreview => 'Vista previa y compartir';

  @override
  String get pdfPreparing => 'Preparando el PDF…';

  @override
  String pdfMissingGlyph(Object symbol) {
    return 'Falta un símbolo en la fuente del PDF ($symbol). Exportación detenida.';
  }

  @override
  String get pdfDuplicate => 'Hay símbolos duplicados. Exportación detenida.';

  @override
  String get pdfEmpty => 'No hay puntadas que exportar.';

  @override
  String get backupTitle => 'Copia del proyecto';

  @override
  String get backupIncludePhoto => 'Incluir la foto';

  @override
  String threadOptions(Object thread) {
    return 'Opciones de $thread';
  }

  @override
  String backupContents(int revisions) {
    String _temp0 = intl.Intl.pluralLogic(
      revisions,
      locale: localeName,
      other: '$revisions revisiones',
      one: '1 revisión',
    );
    return 'Contiene: $_temp0, cuadrícula, marcas, copia de la paleta y ajustes.';
  }

  @override
  String get backupPhotoIncluded => 'La foto está incluida.';

  @override
  String get backupPhotoExcluded =>
      'La foto original no está incluida (la copia conserva una vista de colores del tamaño del diseño). Para regenerar desde la foto más adelante, vuelve a elegirla.';

  @override
  String get backupExport => 'Exportar copia';

  @override
  String get backupSaved => 'Copia guardada.';

  @override
  String backupImported(Object name) {
    return 'Importado como proyecto nuevo: $name';
  }

  @override
  String get backupImportedArchived =>
      'Importado al archivo porque la versión gratuita mantiene un proyecto activo.';

  @override
  String get backupErrTooLarge => 'El archivo es demasiado grande.';

  @override
  String get backupErrNotArchive => 'No es una copia de Kanavella.';

  @override
  String get backupErrManifest => 'La copia no tiene un manifiesto válido.';

  @override
  String get backupErrVersion =>
      'Esta copia es de una versión más nueva y no se puede abrir.';

  @override
  String get backupErrPath =>
      'La copia contiene una ruta de archivo no válida.';

  @override
  String get backupErrIntegrity =>
      'La copia está dañada (falló la comprobación de integridad).';

  @override
  String get backupErrGrid => 'La copia contiene un diseño no válido.';

  @override
  String get backupErrData => 'La copia contiene datos no válidos.';

  @override
  String get backupUnchanged => 'Tus proyectos existentes no se modificaron.';

  @override
  String get noEntitlementFromBackup => 'Las copias nunca transfieren compras.';

  @override
  String get textTitle => 'Nombre o fecha';

  @override
  String get textLine1 => 'Línea 1';

  @override
  String get textLine2 => 'Línea 2 (opcional)';

  @override
  String get textSize => 'Tamaño de letra';

  @override
  String get textSizeSmall => 'Pequeño';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textColor => 'Color del texto';

  @override
  String get background => 'Fondo';

  @override
  String get backgroundEmpty => 'Dejar vacío';

  @override
  String get frame => 'Marco';

  @override
  String unsupportedChars(Object chars) {
    return 'Estos caracteres no son compatibles: $chars';
  }

  @override
  String get createPattern => 'Crear diseño';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del dispositivo';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get units => 'Unidades';

  @override
  String get unitCm => 'cm';

  @override
  String get unitInch => 'pulg.';

  @override
  String get proStatus => 'Pro';

  @override
  String get proActive => 'Pro está activo';

  @override
  String get freeVersion => 'Versión gratuita';

  @override
  String get privacy => 'Privacidad';

  @override
  String get privacyText =>
      'Sin cuenta, sin anuncios y sin procesar fotos en servidores. Las fotos, diseños y notas no salen de tu dispositivo salvo que tú los compartas. Nunca se envían a analíticas ni informes de errores.';

  @override
  String get catalogSources => 'Fuentes del catálogo de hilos';

  @override
  String get licenses => 'Licencias de código abierto';

  @override
  String get errorStorage =>
      'No se pudo guardar. Libera espacio e inténtalo de nuevo. Tus datos anteriores no cambiaron.';

  @override
  String get completeHint =>
      'Todas las puntadas están marcadas. ¿Mover a proyectos terminados?';

  @override
  String get noSourcePhoto =>
      'Este proyecto no tiene foto guardada. Vuelve a elegir la foto para continuar.';

  @override
  String get checkpointHint =>
      'Se guarda automáticamente antes de cambios grandes. Restaurar crea una nueva revisión.';

  @override
  String demoCatalogSource(Object count, Object date) {
    return '$count colores demo originales creados para Kanavella ($date). No son códigos de hilo reales ni se pueden comprar.';
  }

  @override
  String get fontSource =>
      'Fuente del PDF: Noto Sans, SIL Open Font License 1.1. Letras de píxel: fuente original de Kanavella.';

  @override
  String get pdfKey => 'Leyenda';

  @override
  String get pdfSymbol => 'Símbolo';

  @override
  String get pdfBrand => 'Marca';

  @override
  String get pdfCode => 'Código';

  @override
  String get pdfName => 'Nombre';

  @override
  String get pdfStitches => 'Puntadas';

  @override
  String get pdfColors => 'Colores';

  @override
  String get pdfStitchesUnit => 'puntadas';

  @override
  String pdfPageOf(Object page, Object total) {
    return 'Página $page de $total';
  }

  @override
  String pdfChartPage(Object index, Object total) {
    return 'Esquema $index / $total';
  }

  @override
  String pdfColumnsRows(Object c0, Object c1, Object r0, Object r1) {
    return 'Columnas $c0–$c1 · Filas $r0–$r1';
  }

  @override
  String get pdfPageMap => 'Páginas del esquema';

  @override
  String pdfPageShort(Object page) {
    return 'p. $page';
  }

  @override
  String get pdfCreatedWith => 'Creado con Kanavella';

  @override
  String pdfHighlightOf(Object color) {
    return 'Resaltado: $color';
  }

  @override
  String get pdfSaved => 'PDF guardado.';

  @override
  String get pdfNoPreview =>
      'La vista previa no está disponible aquí. Aun así puedes guardar o compartir el PDF.';

  @override
  String get focusProtect => 'Proteger zona de enfoque';

  @override
  String get focusHint =>
      'Arrastra el marco sobre los ojos, una cara o un texto y pellizca para cambiar su tamaño. La limpieza no cambia las puntadas de dentro.';

  @override
  String get moveImage => 'Mover foto';

  @override
  String get moveFocus => 'Mover marco';

  @override
  String get focusActive => 'Zona de enfoque protegida';

  @override
  String get focusRemove => 'Quitar zona de enfoque';

  @override
  String get resultOutdated =>
      'Los ajustes han cambiado. Los diseños mostrados son de los ajustes anteriores.';

  @override
  String get updatePreview => 'Actualizar vista previa';

  @override
  String shortCodesLabel(Object count) {
    return 'Hilo insuficiente: $count';
  }

  @override
  String unknownCodesLabel(Object count) {
    return 'Cantidad desconocida: $count';
  }

  @override
  String get groupMissing => 'Colores que faltan';

  @override
  String get groupShort => 'Hilo insuficiente';

  @override
  String get groupUnknown => 'Cantidad desconocida';

  @override
  String get groupEnough => 'Suficiente';

  @override
  String get shoppingUncertain =>
      'Algunas cantidades son desconocidas, así que no es seguro que tengas suficiente. Introduce las cantidades para comprobarlo.';

  @override
  String get errorFileRead =>
      'No se pudo leer el archivo. Comprueba que sigue disponible y que el acceso está permitido.';

  @override
  String backupOmitted(Object count) {
    return 'Revisiones más antiguas omitidas por el límite de tamaño: $count';
  }

  @override
  String a11yCell(Object row, Object col) {
    return 'Fila $row, columna $col';
  }

  @override
  String get a11yEmpty => 'vacío';

  @override
  String get a11yDone => 'hecho';

  @override
  String get a11yLeft => 'Ir a la izquierda';

  @override
  String get a11yRight => 'Ir a la derecha';

  @override
  String get a11yUp => 'Ir arriba';

  @override
  String get a11yDown => 'Ir abajo';

  @override
  String markRowN(Object n) {
    return 'Marcar fila $n';
  }

  @override
  String unmarkRowN(Object n) {
    return 'Desmarcar fila $n';
  }

  @override
  String get recrop => 'Cambiar recorte';

  @override
  String get errorEngine =>
      'No se pudo crear el diseño. Prueba con un tamaño menor o menos colores.';

  @override
  String get startupError =>
      'Kanavella no pudo abrir sus datos. Comprueba que haya espacio libre en el dispositivo e inténtalo de nuevo. Tus datos guardados no han cambiado.';

  @override
  String get saveFailedBanner =>
      'Tus últimos cambios aún no se han guardado. Libera espacio en el dispositivo y no cierres la app.';

  @override
  String get dataSetAside =>
      'El archivo de datos estaba dañado y no se pudo leer, así que Kanavella empezó vacío. El archivo dañado se conserva en el dispositivo. Puedes restaurar tus proyectos desde una copia de seguridad.';

  @override
  String get colorSource => 'Colores que se usan';

  @override
  String get colorSourceDemo => 'Colores demo';

  @override
  String colorSourceOwn(Object count) {
    return 'Mi lista ($count)';
  }

  @override
  String get colorSourceOwnHint =>
      'Solo se usan los colores de los hilos que añadiste tú.';

  @override
  String get csvOwnHint =>
      'Añade tu propia marca de hilo con «Añadir varios» (códigos y colores) o con un archivo CSV (brand, code, name, hex). Los diseños podrán usar esos colores en lugar de los de demostración.';

  @override
  String get csvMarkOwned => 'Tengo estos hilos';

  @override
  String get csvMarkOwnedHint =>
      'Desactívalo para añadirlos solo como lista de colores.';

  @override
  String get policyTitle => 'Política de privacidad';

  @override
  String policyDate(Object date) {
    return 'Última actualización: $date';
  }

  @override
  String get policySummaryTitle => 'En resumen';

  @override
  String get policySummaryBody =>
      'Kanavella funciona en tu dispositivo. No hay cuenta, publicidad, analítica ni seguimiento. El desarrollador no recibe tus fotos, tus diseños ni ningún otro dato personal.';

  @override
  String get policyPhotosTitle => 'Fotos';

  @override
  String get policyPhotosBody =>
      'Eliges cada foto con el selector del sistema; la app no tiene acceso al resto de tu galería. La foto se convierte en el dispositivo. Con el proyecto solo se guarda una copia pequeña y recortada, sin datos de ubicación. La foto completa solo se conserva si activas esa opción.';

  @override
  String get policyStorageTitle => 'Qué se guarda en el dispositivo';

  @override
  String get policyStorageBody =>
      'Proyectos, marcas de puntadas (con su día y su orden), tu lista de hilos, ajustes y el estado de una compra Pro. Al eliminar un proyecto se eliminan sus datos. Al desinstalar la app, o al borrar los datos del sitio en la versión web, se elimina todo.';

  @override
  String get policySharingTitle => 'Compartir y copias de seguridad';

  @override
  String get policySharingBody =>
      'Las imágenes, los vídeos, los PDF y las copias salen de la app solo cuando los guardas o compartes, y van solo a donde los envías. Un PDF no contiene foto, ubicación ni notas. El vídeo del progreso muestra solo el diseño y, si no los desactivas, la fecha y el porcentaje. En Android los datos de la app quedan fuera de la copia en la nube de Google. En iPhone y iPad pueden formar parte de la copia de tu propio dispositivo, según tus ajustes de Apple.';

  @override
  String get policyPurchaseTitle => 'Compras';

  @override
  String get policyPurchaseBody =>
      'Pro y los paquetes de diseños se compran en Google Play o en App Store. La tienda procesa el pago según su propia política de privacidad. La app solo recibe el producto, el número de transacción y el estado, y los guarda en el dispositivo. Nunca ve los datos de tu tarjeta. Es el único motivo por el que la app móvil usa la red.';

  @override
  String get policyWebTitle => 'Versión web';

  @override
  String get policyWebBody =>
      'Las fotos y los proyectos se quedan en el almacenamiento de tu navegador y no se suben. Como en cualquier sitio web, el servidor que entrega la app puede guardar registros técnicos de acceso habituales, como la dirección IP.';

  @override
  String get policyRightsTitle => 'Tus derechos y los menores';

  @override
  String get policyRightsBody =>
      'Como el desarrollador no tiene datos personales tuyos, el control es totalmente tuyo: puedes exportarlos, cambiarlos o eliminarlos en la app. La app no está dirigida a menores y no recoge datos de nadie, tampoco de menores.';

  @override
  String get policyContactTitle => 'Preguntas y cambios';

  @override
  String get policyContactStore =>
      'Si tienes preguntas, usa el contacto del desarrollador que aparece en la página de la app en la tienda. Si esta política cambia, la nueva versión aparecerá aquí con otra fecha.';

  @override
  String policyContactMail(Object contact) {
    return 'Preguntas: $contact. Si esta política cambia, la nueva versión aparecerá aquí con otra fecha.';
  }

  @override
  String get noneOwnedHint =>
      'Ningún hilo de tu lista está marcado con «Lo tengo». Marca los que tienes.';

  @override
  String get sampleProjectName => 'Loro';

  @override
  String get modeArea => 'Área';

  @override
  String get nextCluster => 'Siguiente grupo';

  @override
  String get fullScreen => 'Pantalla completa';

  @override
  String get exitFullScreen => 'Salir de pantalla completa';

  @override
  String workedToday(Object today, Object week) {
    return 'Hoy: $today · Últimos 7 días: $week';
  }

  @override
  String get timerStart => 'Cronometrar';

  @override
  String timerStop(Object time) {
    return 'Parar · $time';
  }

  @override
  String get timerHint =>
      'Si cronometras, el tiempo restante se calcula con tu propio ritmo.';

  @override
  String measuredPace(Object count) {
    return 'Tu ritmo medido: $count puntadas por hora';
  }

  @override
  String get keepScreenOn => 'Mantener la pantalla encendida al bordar';

  @override
  String get keepScreenOnHint =>
      'Solo en la pestaña Bordar. Tras 15 minutos sin tocar, la pantalla vuelve a lo normal.';

  @override
  String get clearColor => 'Dejar este color sin bordar';

  @override
  String clearColorHint(Object count) {
    return '$count puntadas no se bordan y ahí se ve la tela. Puedes deshacerlo.';
  }

  @override
  String get photoAdjust => 'Ajustes de la foto';

  @override
  String get adjustBrightness => 'Brillo';

  @override
  String get adjustContrast => 'Contraste';

  @override
  String get adjustSaturation => 'Saturación';

  @override
  String get adjustHint =>
      'Solo afecta a los colores del diseño; tu foto no cambia.';

  @override
  String get resetAdjust => 'Restablecer';

  @override
  String get imageTitle => 'Compartir como imagen';

  @override
  String get imageHint =>
      'Muestra solo el diseño; tu foto y el nombre del proyecto no aparecen en la imagen.';

  @override
  String get imageProgress => 'Progreso';

  @override
  String get imageSaved => 'Imagen guardada.';

  @override
  String backupSuggest(Object count, Object name) {
    return 'Has marcado $count puntadas en «$name» desde la última copia.';
  }

  @override
  String get backupNow => 'Hacer copia';

  @override
  String get backupLater => 'Más tarde';

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String get listSaved => 'Lista guardada.';

  @override
  String get csvOwnedInFile =>
      'Los hilos que tienes y sus cantidades se toman del archivo.';

  @override
  String get menuBackupAll => 'Copia de todos los proyectos';

  @override
  String get backupScreenTitle => 'Copia de seguridad';

  @override
  String get backupAllTitle => 'Todos los proyectos en un archivo';

  @override
  String get backupAllIntro =>
      'Tus proyectos, marcas y lista de hilos se guardan en un archivo. Al cambiar de teléfono, restáuralo en el nuevo.';

  @override
  String backupAllContents(num projects, num threads) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects proyectos',
      one: '1 proyecto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: '$threads hilos',
      one: '1 hilo',
    );
    return 'Contiene: $_temp0, $_temp1.';
  }

  @override
  String get backupAllPhotos => 'Incluir las fotos';

  @override
  String get backupAllPhotosOn =>
      'Las fotos están incluidas; el archivo ocupa más.';

  @override
  String get backupAllPhotosOff => 'Las fotos originales no están incluidas.';

  @override
  String get backupAllRun => 'Hacer copia de todo';

  @override
  String backupAllPreparing(Object done, Object total) {
    return 'Preparando: $done / $total';
  }

  @override
  String backupAllSaved(num projects, Object size) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects proyectos',
      one: '1 proyecto',
    );
    return 'Copia guardada: $_temp0, $size.';
  }

  @override
  String backupAllFailed(Object names) {
    return 'No se pudo leer y no está en la copia: $names';
  }

  @override
  String backupAllPhotosOmitted(Object count) {
    return 'Proyectos guardados sin foto por el límite de tamaño: $count';
  }

  @override
  String get backupAllTooLarge =>
      'Tus proyectos no caben en un archivo. Haz la copia de los grandes por separado en su pestaña Compartir.';

  @override
  String get backupAllEmpty => 'No hay proyectos para copiar.';

  @override
  String backupSuggestMany(Object count) {
    return 'Has marcado muchas puntadas nuevas en $count proyectos desde la última copia.';
  }

  @override
  String get restoreIntro =>
      'Elige el archivo de copia de un proyecto o de todos. Los proyectos de este dispositivo no cambian.';

  @override
  String restoreSetDate(Object date) {
    return 'Fecha de la copia: $date';
  }

  @override
  String get restoreSetIntro =>
      'Lo que elijas se añade como proyectos nuevos. Los proyectos de este dispositivo no cambian.';

  @override
  String get restoreSelectAll => 'Seleccionar todo';

  @override
  String restoreOnDevice(Object progress) {
    return 'Ya está en este dispositivo ($progress).';
  }

  @override
  String get restoreDamaged =>
      'Su copia en el archivo está dañada y no se puede restaurar.';

  @override
  String get restoreThreads => 'Lista de hilos';

  @override
  String restoreThreadsNew(Object count) {
    return 'Se añaden los hilos que faltan en tu lista: $count. Los existentes no cambian.';
  }

  @override
  String get restoreThreadsNone => 'Todos estos hilos ya están en tu lista.';

  @override
  String get restoreLimitProjects =>
      'La versión gratuita mantiene un proyecto activo; los demás se añaden al archivo y no se pierde nada.';

  @override
  String restoreLimitThreads(Object count) {
    return 'La versión gratuita guarda hasta $count hilos; el resto no se añade.';
  }

  @override
  String get restoreProFirst => 'Si compraste Pro, restaura antes la compra.';

  @override
  String get restoreRun => 'Restaurar la selección';

  @override
  String restoreRunning(Object done, Object total) {
    return 'Restaurando: $done / $total';
  }

  @override
  String restoreDone(Object count) {
    return 'Proyectos restaurados: $count';
  }

  @override
  String restoreDoneArchived(Object count) {
    return 'Añadidos al archivo por el límite gratuito: $count';
  }

  @override
  String restoreDoneThreads(Object count) {
    return 'Hilos añadidos: $count';
  }

  @override
  String restoreThreadsSkipped(Object count) {
    return 'Hilos no añadidos por el límite gratuito: $count';
  }

  @override
  String restoreFailed(Object names) {
    return 'No se pudo restaurar: $names';
  }

  @override
  String get parkThread => 'Dejar el hilo';

  @override
  String get parkHint =>
      'Toca la puntada donde continuarás; el hilo se marca ahí.';

  @override
  String get parkOnlyOpen => 'Elige una puntada que aún no esté hecha.';

  @override
  String get parkOnlyFocus =>
      'El enfoque de color está activo: solo se puede dejar el hilo de ese color.';

  @override
  String get parkedThreads => 'Hilos en espera';

  @override
  String get parkedHint => 'La marca desaparece al marcar la puntada.';

  @override
  String get parkRemove => 'Quitar la marca';

  @override
  String get a11yParked => 'hilo en espera aquí';

  @override
  String showAllCount(Object count) {
    return 'Mostrar todo ($count)';
  }

  @override
  String get padAdd => 'Añadir espacio';

  @override
  String get padHint =>
      'La foto queda entera y el resto del marco es espacio vacío. Arrastra y pellizca para colocarla.';

  @override
  String get paddedAreas => 'Zonas añadidas';

  @override
  String maxHeight(Object unit) {
    return 'Altura máxima ($unit)';
  }

  @override
  String get maxHeightHint => 'Déjala vacía para limitar solo el ancho.';

  @override
  String limitTooSmall(Object count) {
    return 'El diseño no cabe en este tamaño: necesita al menos $count puntadas de ancho.';
  }

  @override
  String get frameSize => 'Tamaño del marco';

  @override
  String get frameSizeHint =>
      'Escribe la medida interior visible del marco. El diseño no la superará.';

  @override
  String physicalHeight(Object unit) {
    return 'Altura ($unit)';
  }

  @override
  String get swapSides => 'Intercambiar ancho y alto';

  @override
  String sizeRange(Object min, Object max, Object unit) {
    return 'Escribe un valor entre $min y $max $unit.';
  }

  @override
  String get filmTitle => 'Vídeo del progreso';

  @override
  String get filmHint =>
      'Tus puntadas aparecen en el orden en que las bordaste. Se ve solo el diseño; tu foto y el nombre del proyecto no aparecen en el vídeo.';

  @override
  String get filmEmpty =>
      'Al marcar puntadas se guarda su orden y aquí se va formando el vídeo.';

  @override
  String get filmWatch => 'Ver el vídeo';

  @override
  String get filmPlay => 'Reproducir';

  @override
  String get filmPause => 'Pausar';

  @override
  String get filmReplay => 'Reproducir de nuevo';

  @override
  String get filmPosition => 'Posición en el vídeo';

  @override
  String get filmSquare => 'Cuadrado';

  @override
  String get filmTall => 'Vertical';

  @override
  String filmSeconds(Object count) {
    return '$count s';
  }

  @override
  String filmSample(Object count) {
    return 'Muestra · $count s';
  }

  @override
  String get filmCaption => 'Mostrar la fecha y el porcentaje';

  @override
  String filmPercent(Object percent) {
    return '$percent %';
  }

  @override
  String filmEarlier(Object count) {
    return 'Las puntadas cuyo orden no se conoce se ven desde el principio del vídeo: $count.';
  }

  @override
  String filmFreeNote(Object count) {
    return 'Aquí puedes ver todas las duraciones. La versión gratuita guarda la muestra de $count segundos; los vídeos más largos en alta resolución necesitan Pro.';
  }

  @override
  String get filmPreparing => 'Preparando el vídeo… Mantén la app abierta.';

  @override
  String get filmSaved => 'Vídeo guardado.';

  @override
  String get filmFailed =>
      'No se pudo preparar el vídeo. Mantén la app abierta e inténtalo de nuevo.';

  @override
  String get filmUnsupported =>
      'Este navegador no puede crear un archivo de vídeo. Puedes ver el vídeo aquí.';

  @override
  String get paywallReasonVideo =>
      'Los vídeos del progreso más largos en alta resolución necesitan Pro.';

  @override
  String get benefitVideo => 'Vídeo del progreso de hasta 60 segundos';

  @override
  String get framedTitle => 'Ver enmarcado';

  @override
  String get framedHint =>
      'El diseño se muestra terminado y con sus proporciones reales. Tu foto y el nombre del proyecto no aparecen en la imagen.';

  @override
  String get framedView => 'Vista';

  @override
  String get framedClose => 'De cerca';

  @override
  String get framedWall => 'En una habitación';

  @override
  String framedMugScale(String size) {
    return 'La taza de al lado mide $size de alto.';
  }

  @override
  String framedSofaScale(String size) {
    return 'El sofá de abajo mide $size de ancho.';
  }

  @override
  String get framedAuto => 'A medida del diseño';

  @override
  String framedInner(String size) {
    return 'Medida interior: $size';
  }

  @override
  String framedOuter(String size) {
    return 'Medida exterior: $size';
  }

  @override
  String get framedMat => 'Paspartú';

  @override
  String get framedNoMat => 'En esta medida no hay espacio para el paspartú.';

  @override
  String get framedLightWood => 'Madera clara';

  @override
  String get framedDarkWood => 'Madera oscura';

  @override
  String get framedBlack => 'Negro';

  @override
  String get framedWhite => 'Blanco';

  @override
  String get framedWallColor => 'Pared';

  @override
  String get framedWallLight => 'Clara';

  @override
  String get framedWallGreen => 'Verde';

  @override
  String get framedWallDark => 'Oscura';

  @override
  String get framedFabric => 'Tela';

  @override
  String get bulkTitle => 'Añadir varios';

  @override
  String get bulkHint =>
      'Toca los colores que tienes o escribe sus códigos. Cada marca se guarda al instante.';

  @override
  String get bulkCodes => 'Códigos de hilo';

  @override
  String bulkExample(String example) {
    return 'Ejemplo: $example';
  }

  @override
  String get bulkMark => 'Marcar códigos';

  @override
  String bulkMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hilos marcados',
      one: '1 hilo marcado',
      zero: 'Estos códigos ya están marcados',
    );
    return '$_temp0';
  }

  @override
  String bulkUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hilos desmarcados',
      one: '1 hilo desmarcado',
    );
    return '$_temp0';
  }

  @override
  String bulkNotFound(String codes) {
    return 'No están en esta lista de colores: $codes';
  }

  @override
  String get bulkOtherHint =>
      'Los colores de demostración no son códigos de hilo reales. Con «Otra marca» puedes añadir los códigos de tu marca con sus colores.';

  @override
  String get bulkOtherBrand => 'Otra marca';

  @override
  String get bulkBrandName => 'Nombre de la marca';

  @override
  String bulkPending(int count) {
    return 'Códigos sin color ($count)';
  }

  @override
  String get bulkPendingHint =>
      'Toca un código y elige su color; solo entonces se añade a tu lista.';

  @override
  String bulkPickColor(String code) {
    return 'Elegir color para $code';
  }

  @override
  String get bulkAll => 'Marcar todos';

  @override
  String get bulkNone => 'Quitar marcas';

  @override
  String bulkCount(int owned, int total) {
    return 'Tengo: $owned de $total';
  }

  @override
  String get colorHue => 'Tono';

  @override
  String get colorLightness => 'Luminosidad';

  @override
  String get colorHex => 'Código de color (#RRGGBB)';

  @override
  String get materialsAllOwned => 'Los tengo todos';

  @override
  String get portraitTitle => 'Plantilla de retrato';

  @override
  String portraitActive(String shape) {
    return 'Plantilla: $shape';
  }

  @override
  String get portraitHint =>
      'Solo se borda la parte de la foto que queda dentro de la forma. Debajo puedes añadir un nombre y una fecha.';

  @override
  String get portraitShape => 'Forma';

  @override
  String get portraitFull => 'Rectángulo';

  @override
  String get portraitOval => 'Óvalo';

  @override
  String get portraitCircle => 'Círculo';

  @override
  String get portraitHeart => 'Corazón';

  @override
  String get portraitArch => 'Arco';

  @override
  String get portraitName => 'Nombre (opcional)';

  @override
  String get portraitDate => 'Fecha o 2.ª línea (opcional)';

  @override
  String get portraitMotif => 'Adorno junto al texto';

  @override
  String get portraitMotifNone => 'Sin adorno';

  @override
  String get portraitPaw => 'Huella';

  @override
  String get portraitFlower => 'Flor';

  @override
  String get portraitStar => 'Estrella';

  @override
  String get portraitOutline => 'Línea alrededor de la forma';

  @override
  String get portraitInk => 'Color del texto, el adorno y la línea';

  @override
  String get portraitInkHint =>
      'Si los hilos permitidos no incluyen este color, se usa el más parecido.';

  @override
  String get portraitRemove => 'Quitar plantilla';

  @override
  String get portraitEditText => 'Cambiar el texto de la plantilla';

  @override
  String get portraitCropHint =>
      'Coloca la foto dentro de la forma: arrastra y amplía.';

  @override
  String get portraitOutside => 'Fuera de la forma';

  @override
  String portraitTextTooSmall(int width, int height) {
    return 'El texto no cabe en este tamaño. El diseño necesita al menos $width × $height puntadas, o acorta el texto.';
  }

  @override
  String get portraitTextTooLong =>
      'Con este encuadre, el texto no cabe ni en el diseño más grande. Acórtalo o elige un encuadre más ancho.';

  @override
  String portraitResize(int width, int height) {
    return 'Cambiar el tamaño a $width × $height';
  }

  @override
  String get portraitMotifDropped =>
      'El adorno se ha omitido porque no cabe junto al texto en este tamaño.';

  @override
  String get designsTitle => 'Diseños listos';

  @override
  String get designsIntro =>
      'Diseños originales dibujados para Kanavella. Uno de cada paquete es gratis y a todos puedes añadirles un nombre y una fecha.';

  @override
  String packCount(Object count) {
    return 'Diseños: $count';
  }

  @override
  String get packOwned => 'Desbloqueado';

  @override
  String get packUnlock => 'Desbloquear paquete';

  @override
  String packBuy(Object price) {
    return 'Comprar paquete · $price';
  }

  @override
  String get designFree => 'Gratis';

  @override
  String get designLocked => 'Bloqueado';

  @override
  String get designText => 'Añade un nombre o una fecha (opcional)';

  @override
  String get designLine2 => 'Línea 2';

  @override
  String get designTextTooLong =>
      'Esta palabra es demasiado larga para el diseño. Acórtala o divídela con un espacio.';

  @override
  String designMerged(Object count) {
    return 'Tu lista tiene pocos colores parecidos, así que algunos tonos usan el mismo hilo: $count';
  }

  @override
  String packBenefitDesigns(Object count) {
    return 'Diseños originales: $count, cada uno de hasta 60 × 60 puntadas';
  }

  @override
  String get packBenefitText => 'Añade un nombre y una fecha debajo del diseño';

  @override
  String get packBenefitPro =>
      'Funciona sin Pro. Los paquetes y Pro se venden por separado; ninguno incluye al otro.';

  @override
  String get packNoStore =>
      'En el navegador no se pueden hacer compras. Aquí puedes usar los diseños gratis y ver los demás.';

  @override
  String get purchasePackSuccess => 'Paquete desbloqueado. ¡Gracias!';

  @override
  String get purchasePackRefunded =>
      'El paquete se bloqueó tras un reembolso. Los proyectos que creaste se conservan.';

  @override
  String get purchaseRestoredSame => 'Tus compras ya están activas.';
}
