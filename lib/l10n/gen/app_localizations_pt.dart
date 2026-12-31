// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Kanavella';

  @override
  String get tagline => 'Borde as suas memórias.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get close => 'Fechar';

  @override
  String get next => 'Seguinte';

  @override
  String get undo => 'Desfazer';

  @override
  String get redo => 'Refazer';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get apply => 'Aplicar';

  @override
  String get rename => 'Mudar o nome';

  @override
  String get share => 'Partilhar';

  @override
  String get saveToDevice => 'Guardar no dispositivo';

  @override
  String errorGeneric(Object detail) {
    return 'Algo correu mal: $detail';
  }

  @override
  String get cancelled => 'Cancelado';

  @override
  String get testLabel => 'TESTE';

  @override
  String get homeContinue => 'Continuar a bordar';

  @override
  String get homeNewFromPhoto => 'Escolher uma foto';

  @override
  String get homeNewText => 'Nome ou data';

  @override
  String get homeTrySample => 'Experimentar um exemplo';

  @override
  String get homeSampleFree => 'Papagaio · 60 × 40 · grátis';

  @override
  String get homeSamplePro => 'Papagaio · 84 × 56 · demo Pro';

  @override
  String get homeSampleNote =>
      'Os exemplos não contam como o seu projeto ativo.';

  @override
  String get homeProjects => 'Projetos';

  @override
  String get homeArchive => 'Concluídos e arquivados';

  @override
  String get homeEmpty =>
      'Ainda não há projetos. Comece com uma foto, um nome ou um exemplo.';

  @override
  String lastBackup(Object date) {
    return 'Última cópia: $date';
  }

  @override
  String get neverBackedUp => 'Ainda sem cópia de segurança';

  @override
  String progressPercent(Object percent) {
    return '$percent% feito';
  }

  @override
  String percentValue(Object value) {
    return '$value%';
  }

  @override
  String get noStitchesToDo => 'Não há pontos para bordar';

  @override
  String stitchesLabel(Object count) {
    return 'Pontos: $count';
  }

  @override
  String colorsLabel(Object count) {
    return 'Cores: $count';
  }

  @override
  String sizeLabel(Object w, Object h) {
    return '$w × $h pontos';
  }

  @override
  String get sampleBadge => 'Exemplo';

  @override
  String get archivedBadge => 'Arquivado';

  @override
  String get completedBadge => 'Concluído';

  @override
  String get menuInventory => 'As minhas linhas';

  @override
  String get menuSettings => 'Definições';

  @override
  String get menuRestoreBackup => 'Restaurar cópia';

  @override
  String get webStorageWarning =>
      'Os dados do navegador podem ser apagados a qualquer momento. Exporte cópias regularmente.';

  @override
  String get deviceOnlyNote =>
      'Tudo fica neste dispositivo. Um ponto de controlo no dispositivo não protege contra a perda do dispositivo: exporte uma cópia.';

  @override
  String get cropTitle => 'Recortar';

  @override
  String get rotateLeft => 'Rodar para a esquerda';

  @override
  String get rotateRight => 'Rodar para a direita';

  @override
  String get aspectFree => 'Original';

  @override
  String get transparentAreas => 'Áreas transparentes';

  @override
  String get transparentEmpty => 'Deixar vazias';

  @override
  String get transparentFill => 'Preencher com cor';

  @override
  String get keepFullSource => 'Guardar a foto completa';

  @override
  String get keepFullSourceHint =>
      'Desativado por predefinição. Permite alterar o recorte mais tarde. A cópia não tem dados de localização e fica neste dispositivo.';

  @override
  String get colorProfileAssumed =>
      'Esta foto tem um perfil de cor que não foi possível converter; assumiu-se sRGB.';

  @override
  String imageTooLarge(Object size) {
    return 'Esta imagem é demasiado grande ($size). Escolha uma mais pequena.';
  }

  @override
  String get imageUnsupported =>
      'Formato de imagem não suportado. Use JPEG, PNG ou WebP.';

  @override
  String get imageCorrupt => 'Não foi possível ler a imagem.';

  @override
  String get readingPhoto => 'A ler a foto…';

  @override
  String get cropHint =>
      'Arraste e use dois dedos para enquadrar. A foto nunca é esticada.';

  @override
  String get setupTitle => 'Tecido e tamanho';

  @override
  String get fabricCount => 'Contagem do tecido';

  @override
  String get countCustom => 'Personalizada';

  @override
  String countValue(Object count) {
    return '$count ct';
  }

  @override
  String get sizeByStitches => 'Pontos';

  @override
  String get sizeByPhysical => 'Largura final';

  @override
  String get widthStitches => 'Largura (pontos)';

  @override
  String physicalWidth(Object unit) {
    return 'Largura ($unit)';
  }

  @override
  String get noExceed => 'Não ultrapassar este tamanho';

  @override
  String actualSize(Object w, Object h, Object unit) {
    return 'Real: $w × $h $unit';
  }

  @override
  String margin(Object unit) {
    return 'Margem por lado ($unit)';
  }

  @override
  String get patternSizeLabel => 'Tamanho do desenho';

  @override
  String get fabricCutLabel => 'Tecido a cortar';

  @override
  String get shoppingLabel => 'Compra sugerida';

  @override
  String get maxColors => 'Cores';

  @override
  String get cleanup => 'Limpeza de pontos soltos';

  @override
  String get cleanupDetailed => 'Detalhado';

  @override
  String get cleanupBalanced => 'Equilibrado';

  @override
  String get cleanupEasy => 'Fácil';

  @override
  String get optionsTitle => 'Comparar opções';

  @override
  String get modeDetailed => 'Detalhado';

  @override
  String get modeEconomic => 'Económico';

  @override
  String get modeOwned => 'As minhas linhas';

  @override
  String get modeDetailedHint =>
      'A correspondência mais próxima entre todas as cores';

  @override
  String modeEconomicHint(Object n) {
    return 'Parte das suas linhas e junta até $n códigos novos';
  }

  @override
  String get modeOwnedHint => 'Só as linhas marcadas com «Tenho»';

  @override
  String newCodesLabel(Object count) {
    return 'Códigos novos: $count';
  }

  @override
  String isolatedLabel(Object count) {
    return 'Pontos isolados: $count';
  }

  @override
  String rowChangesLabel(Object count) {
    return 'Mudanças de cor nas filas: $count';
  }

  @override
  String deltaDetails(Object mean, Object p95) {
    return 'ΔE00 média $mean · percentil 95 $p95';
  }

  @override
  String uniqueColorsNote(Object count) {
    return 'A imagem tem apenas $count cores diferentes.';
  }

  @override
  String get inventoryEmptyHint =>
      'A sua lista de linhas está vazia. Adicione linhas ou use a paleta de exemplo.';

  @override
  String get addThreads => 'Adicionar linhas';

  @override
  String get useSamplePalette => 'Usar paleta de exemplo';

  @override
  String get generating => 'A criar o desenho…';

  @override
  String get stageSampling => 'A amostrar a foto';

  @override
  String get stageQuantizing => 'A reduzir cores';

  @override
  String get stageMatching => 'A associar linhas';

  @override
  String get stageCleaning => 'A limpar';

  @override
  String get useThisOption => 'Usar esta opção';

  @override
  String get proPreview => 'Pré-visualização Pro';

  @override
  String get projectName => 'Nome do projeto';

  @override
  String get defaultProjectName => 'O meu desenho';

  @override
  String get economicNewLimit => 'Códigos novos permitidos';

  @override
  String get details => 'Detalhes';

  @override
  String timeEstimate(Object hours) {
    return 'Cerca de $hours h ao seu ritmo';
  }

  @override
  String get paywallTitle => 'Kanavella Pro';

  @override
  String paywallReasonSize(Object max) {
    return 'Desenhos com mais de $max pontos por lado precisam do Pro.';
  }

  @override
  String paywallReasonColors(Object max) {
    return 'Mais de $max cores precisam do Pro.';
  }

  @override
  String get paywallReasonProjects =>
      'A versão grátis mantém um projeto ativo. Os projetos concluídos continuam legíveis no arquivo.';

  @override
  String paywallReasonInventory(Object max) {
    return 'A lista grátis de linhas guarda $max entradas.';
  }

  @override
  String get paywallReasonPalette =>
      'Guardar paletas económicas e das minhas linhas precisa do Pro.';

  @override
  String get paywallReasonCleanup =>
      'A limpeza fácil e a máscara de proteção precisam do Pro.';

  @override
  String get paywallReasonPdf =>
      'Impressão grande, destaque de cores e CSV de compras precisam do Pro.';

  @override
  String get benefitSize => 'Até 500 × 500 pontos';

  @override
  String get benefitColors => 'Até 120 cores';

  @override
  String get benefitUnlimited => 'Sem limite fixo de projetos ou linhas';

  @override
  String get benefitPalettes => 'Paletas económicas e das minhas linhas';

  @override
  String get benefitCleanup => 'Máscara de proteção e limpeza fácil';

  @override
  String get benefitPdf =>
      'Impressão grande, destaque de cores, CSV de compras';

  @override
  String get paywallOneTime => 'Compra única. Sem subscrição.';

  @override
  String buyPro(Object price) {
    return 'Comprar Pro · $price';
  }

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get fitToFree => 'Reduzir aos limites grátis e continuar';

  @override
  String get notNow => 'Agora não';

  @override
  String archiveAndContinue(Object name) {
    return 'Arquivar «$name» e continuar';
  }

  @override
  String get purchasePending =>
      'Pagamento pendente. O seu trabalho continua igual.';

  @override
  String get purchaseFailed =>
      'A compra falhou. O seu trabalho continua igual.';

  @override
  String get purchaseCancelled =>
      'Compra cancelada. O seu trabalho continua igual.';

  @override
  String get purchaseSuccess => 'Pro desbloqueado. Obrigado!';

  @override
  String get purchaseRestoredNone =>
      'Não foi encontrada nenhuma compra para restaurar.';

  @override
  String get purchaseUnavailable =>
      'Não é possível aceder à loja neste momento. Verifique a ligação e tente novamente.';

  @override
  String get paywallNoStore =>
      'No navegador não é possível comprar. Pode pré-visualizar aqui as funções Pro. Uma compra feita na app móvel só é válida nessa app.';

  @override
  String get purchaseNotConfigured =>
      'O produto da loja ainda não está configurado. Nesta versão não é possível comprar.';

  @override
  String get purchaseRefunded =>
      'O Pro foi removido após um reembolso. Os seus projetos e marcas foram mantidos.';

  @override
  String get testStoreLabel => 'Compra de TESTE · sem pagamento real';

  @override
  String get testOutcome => 'Resultado do teste';

  @override
  String get tabPreview => 'Vista';

  @override
  String get tabEdit => 'Editar';

  @override
  String get tabStitch => 'Bordar';

  @override
  String get tabMaterials => 'Materiais';

  @override
  String get tabShare => 'Partilhar';

  @override
  String get viewPhoto => 'Foto';

  @override
  String get viewColors => 'Cores';

  @override
  String get viewSymbols => 'Símbolos';

  @override
  String get viewFabric => 'Bordado';

  @override
  String get viewHoop => 'Bastidor';

  @override
  String get fabricLight => 'Tecido claro';

  @override
  String get fabricDark => 'Tecido escuro';

  @override
  String get modeMove => 'Mover';

  @override
  String get modeMark => 'Marcar';

  @override
  String get toolPaint => 'Pintar';

  @override
  String get toolErase => 'Apagar';

  @override
  String get toolPick => 'Recolher cor';

  @override
  String get toolProtect => 'Proteger';

  @override
  String get toolUnprotect => 'Tirar proteção';

  @override
  String get replaceColor => 'Juntar a outra cor';

  @override
  String get changeThread => 'Mudar linha';

  @override
  String get selectColor => 'Escolher cor';

  @override
  String get beforeAfter => 'Antes / depois';

  @override
  String changedStitches(Object count) {
    return 'Pontos alterados: $count';
  }

  @override
  String get runCleanup => 'Limpar pontos soltos';

  @override
  String cleanupResult(Object count) {
    return 'Pontos limpos: $count';
  }

  @override
  String get focusColor => 'Focar cor';

  @override
  String get allColors => 'Todas as cores';

  @override
  String get markRow => 'Fila';

  @override
  String remainingLabel(Object count) {
    return 'Faltam: $count';
  }

  @override
  String lastPosition(Object x, Object y) {
    return 'Última posição: coluna $x, fila $y';
  }

  @override
  String get projectComplete => 'Desenho concluído!';

  @override
  String get revisionCreated =>
      'Foi criada uma nova revisão para manter o seu progresso.';

  @override
  String get revisions => 'Revisões';

  @override
  String get checkpoints => 'Pontos de controlo';

  @override
  String get restoreThis => 'Restaurar';

  @override
  String get currentLabel => 'Atual';

  @override
  String revisionReason(Object reason, Object date) {
    return '$reason · $date';
  }

  @override
  String get reasonCreate => 'Criado';

  @override
  String get reasonEdit => 'Editado';

  @override
  String get reasonRegenerate => 'Regenerado';

  @override
  String get reasonResize => 'Tamanho alterado';

  @override
  String get reasonCleanup => 'Limpeza';

  @override
  String get reasonRestore => 'Restaurado';

  @override
  String get reasonImport => 'Importado';

  @override
  String get reasonFirstChange => 'Primeira alteração';

  @override
  String get archive => 'Arquivar';

  @override
  String get makeActive => 'Tornar ativo';

  @override
  String get markCompleted => 'Marcar como concluído';

  @override
  String get deleteProject => 'Eliminar projeto';

  @override
  String deleteConfirm(Object name) {
    return 'Eliminar «$name» e todo o progresso? Não é possível anular.';
  }

  @override
  String get changeSizeOrColors => 'Mudar tamanho ou cores';

  @override
  String get readOnlyHint =>
      'As funções Pro estão bloqueadas. Pode continuar a ver, marcar e guardar uma cópia deste projeto.';

  @override
  String get archivedReadOnly =>
      'Este projeto está no arquivo. Pode vê-lo, exportar o PDF e guardar uma cópia. Torne-o ativo para continuar a trabalhar nele.';

  @override
  String get zoomIn => 'Aproximar';

  @override
  String get zoomOut => 'Afastar';

  @override
  String get fitView => 'Ajustar';

  @override
  String get keyboardHint =>
      'Teclas: setas movem, + e − aproximam, Espaço marca, Ctrl+Z desfaz, N grupo seguinte, F ecrã inteiro, P deixa a linha';

  @override
  String get materialsTitle => 'Linhas deste desenho';

  @override
  String needLabel(Object m) {
    return 'Precisa de $m m';
  }

  @override
  String get statusEnough => 'Suficiente';

  @override
  String statusShort(Object m) {
    return 'Faltam $m m';
  }

  @override
  String get statusUnknown => 'Quantidade desconhecida';

  @override
  String get statusNotOwned => 'Não tem';

  @override
  String buySkeins(Object count) {
    return 'Comprar $count';
  }

  @override
  String get capacityUnknown => 'Tamanho da meada desconhecido: só pontos';

  @override
  String get roughEstimate =>
      'Estimativa aproximada. Calibre o seu consumo de linha para um valor melhor.';

  @override
  String get calibratedEstimate => 'Com base na sua calibração.';

  @override
  String get markOwned => 'Tenho';

  @override
  String get markNotOwned => 'Não tenho';

  @override
  String get setAmount => 'Indicar quantidade';

  @override
  String get demoNotice =>
      'Cores DEMO: não são códigos de linha que se possam comprar.';

  @override
  String get screenColorNotice =>
      'As cores no ecrã podem diferir da linha real.';

  @override
  String get exportShoppingCsv => 'Lista de compras (CSV)';

  @override
  String totalPrice(Object amount) {
    return 'Total conhecido: $amount';
  }

  @override
  String priceUnknownItems(Object count) {
    return 'Artigos sem preço: $count';
  }

  @override
  String get noShoppingNeeded =>
      'Pelas quantidades conhecidas não há nada a comprar.';

  @override
  String get inventoryTitle => 'As minhas linhas';

  @override
  String get addFromCatalog => 'Adicionar do catálogo';

  @override
  String get importCsv => 'Importar CSV';

  @override
  String get undoImport => 'Anular a alteração em bloco';

  @override
  String get searchHint => 'Procurar código ou nome';

  @override
  String get ownedLabel => 'Tenho';

  @override
  String get amountLabel => 'Quantidade (metros de um fio)';

  @override
  String get amountUnknown => 'Desconhecida';

  @override
  String get skeinLength => 'Comprimento da meada (m)';

  @override
  String get skeinStrands => 'Fios por meada';

  @override
  String get separable => 'Os fios podem separar-se';

  @override
  String get unitPrice => 'Preço unitário';

  @override
  String get currency => 'Moeda';

  @override
  String get csvPreviewTitle => 'Pré-visualização da importação';

  @override
  String csvRowsOk(Object count) {
    return 'Entradas prontas: $count';
  }

  @override
  String csvRowsBad(Object count) {
    return 'Entradas com problemas: $count';
  }

  @override
  String csvRowsUpdate(Object count) {
    return 'Já na sua lista, serão atualizadas: $count';
  }

  @override
  String csvErrorLine(Object line, Object problem) {
    return 'Linha $line: $problem';
  }

  @override
  String get csvErrBrand => 'falta a marca';

  @override
  String get csvErrCode => 'falta o código';

  @override
  String csvErrColor(Object value) {
    return 'cor inválida «$value»';
  }

  @override
  String get csvErrNumber => 'número inválido';

  @override
  String csvErrDuplicate(Object value) {
    return 'duplicado «$value»';
  }

  @override
  String get csvErrColumns => 'número de colunas errado';

  @override
  String csvHeaderMissing(Object name) {
    return 'Falta a coluna «$name». Esperado: brand, code, name, hex, lengthM, strands, unitPrice, currency';
  }

  @override
  String csvImported(Object count) {
    return 'Linhas importadas: $count';
  }

  @override
  String get calibration => 'Consumo de linha';

  @override
  String get calPer100 => 'Comprimento por 100 pontos (m)';

  @override
  String get calStrands => 'Fios usados';

  @override
  String get calWaste => 'Desperdício (%)';

  @override
  String get calBackTravel => 'Fator do avesso';

  @override
  String get calAllowance => 'Margem de início e fim (m)';

  @override
  String get calNotSet => 'Não calibrado';

  @override
  String get stitchesPerHour => 'O meu ritmo (pontos por hora)';

  @override
  String inventoryLimit(Object count, Object max) {
    return 'Lista grátis: $count de $max';
  }

  @override
  String get pdfTitle => 'Desenho em PDF';

  @override
  String get paperSize => 'Papel';

  @override
  String get cellsPerPage => 'Pontos por página';

  @override
  String get largePrint => 'Impressão grande';

  @override
  String get colorCells => 'Células coloridas';

  @override
  String get highlightColor => 'Destacar uma cor';

  @override
  String pdfContents(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas do desenho',
      one: '1 página do desenho',
    );
    return 'Contém: capa, legenda e $_temp0. Sem foto, localização ou notas pessoais.';
  }

  @override
  String get pdfPreview => 'Pré-visualizar e partilhar';

  @override
  String get pdfPreparing => 'A preparar o PDF…';

  @override
  String pdfMissingGlyph(Object symbol) {
    return 'Falta um símbolo na fonte do PDF ($symbol). Exportação interrompida.';
  }

  @override
  String get pdfDuplicate => 'Há símbolos duplicados. Exportação interrompida.';

  @override
  String get pdfEmpty => 'Não há pontos para exportar.';

  @override
  String get backupTitle => 'Cópia do projeto';

  @override
  String get backupIncludePhoto => 'Incluir a foto';

  @override
  String threadOptions(Object thread) {
    return 'Opções de $thread';
  }

  @override
  String backupContents(int revisions) {
    String _temp0 = intl.Intl.pluralLogic(
      revisions,
      locale: localeName,
      other: '$revisions revisões',
      one: '1 revisão',
    );
    return 'Contém: $_temp0, grelha, marcas, cópia da paleta e definições.';
  }

  @override
  String get backupPhotoIncluded => 'A foto está incluída.';

  @override
  String get backupPhotoExcluded =>
      'A foto original não está incluída (a cópia mantém uma pré-visualização de cores do tamanho do desenho). Para regenerar a partir da foto mais tarde, escolha-a de novo.';

  @override
  String get backupExport => 'Exportar cópia';

  @override
  String get backupSaved => 'Cópia guardada.';

  @override
  String backupImported(Object name) {
    return 'Importado como novo projeto: $name';
  }

  @override
  String get backupImportedArchived =>
      'Importado para o arquivo porque a versão grátis mantém um projeto ativo.';

  @override
  String get backupErrTooLarge => 'O ficheiro é demasiado grande.';

  @override
  String get backupErrNotArchive => 'Não é uma cópia do Kanavella.';

  @override
  String get backupErrManifest => 'A cópia não tem um manifesto válido.';

  @override
  String get backupErrVersion =>
      'Esta cópia foi feita por uma versão mais recente e não pode ser aberta.';

  @override
  String get backupErrPath => 'A cópia contém um caminho de ficheiro inválido.';

  @override
  String get backupErrIntegrity =>
      'A cópia está danificada (a verificação de integridade falhou).';

  @override
  String get backupErrGrid => 'A cópia contém um desenho inválido.';

  @override
  String get backupErrData => 'A cópia contém dados inválidos.';

  @override
  String get backupUnchanged =>
      'Os seus projetos existentes não foram alterados.';

  @override
  String get noEntitlementFromBackup => 'As cópias nunca transferem compras.';

  @override
  String get textTitle => 'Nome ou data';

  @override
  String get textLine1 => 'Linha 1';

  @override
  String get textLine2 => 'Linha 2 (opcional)';

  @override
  String get textSize => 'Tamanho da letra';

  @override
  String get textSizeSmall => 'Pequeno';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textColor => 'Cor do texto';

  @override
  String get background => 'Fundo';

  @override
  String get backgroundEmpty => 'Deixar vazio';

  @override
  String get frame => 'Moldura';

  @override
  String unsupportedChars(Object chars) {
    return 'Estes caracteres não são suportados: $chars';
  }

  @override
  String get createPattern => 'Criar desenho';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do dispositivo';

  @override
  String get appearance => 'Aspeto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get units => 'Unidades';

  @override
  String get unitCm => 'cm';

  @override
  String get unitInch => 'pol.';

  @override
  String get proStatus => 'Pro';

  @override
  String get proActive => 'O Pro está ativo';

  @override
  String get freeVersion => 'Versão grátis';

  @override
  String get privacy => 'Privacidade';

  @override
  String get privacyText =>
      'Sem conta, sem anúncios e sem processamento remoto de fotos. Fotos, desenhos e notas não saem do seu dispositivo a menos que os partilhe. Nunca são enviados para análises ou relatórios de erros.';

  @override
  String get catalogSources => 'Fontes do catálogo de linhas';

  @override
  String get licenses => 'Licenças de código aberto';

  @override
  String get errorStorage =>
      'Não foi possível guardar. Liberte espaço e tente de novo. Os seus dados anteriores não mudaram.';

  @override
  String get completeHint =>
      'Todos os pontos estão marcados. Mover para projetos concluídos?';

  @override
  String get noSourcePhoto =>
      'Não há foto guardada para este projeto. Escolha a foto de novo para continuar.';

  @override
  String get checkpointHint =>
      'Guardado automaticamente antes de grandes alterações. Restaurar cria uma nova revisão.';

  @override
  String demoCatalogSource(Object count, Object date) {
    return '$count cores demo originais criadas para o Kanavella ($date). Não são códigos reais de linha e não podem ser compradas.';
  }

  @override
  String get fontSource =>
      'Fonte do PDF: Noto Sans, SIL Open Font License 1.1. Letras em píxeis: fonte original do Kanavella.';

  @override
  String get pdfKey => 'Legenda';

  @override
  String get pdfSymbol => 'Símbolo';

  @override
  String get pdfBrand => 'Marca';

  @override
  String get pdfCode => 'Código';

  @override
  String get pdfName => 'Nome';

  @override
  String get pdfStitches => 'Pontos';

  @override
  String get pdfColors => 'Cores';

  @override
  String get pdfStitchesUnit => 'pontos';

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
    return 'Colunas $c0–$c1 · Filas $r0–$r1';
  }

  @override
  String get pdfPageMap => 'Páginas do esquema';

  @override
  String pdfPageShort(Object page) {
    return 'p. $page';
  }

  @override
  String get pdfCreatedWith => 'Criado com Kanavella';

  @override
  String pdfHighlightOf(Object color) {
    return 'Destacado: $color';
  }

  @override
  String get pdfSaved => 'PDF guardado.';

  @override
  String get pdfNoPreview =>
      'A pré-visualização não está disponível aqui. Ainda pode guardar ou partilhar o PDF.';

  @override
  String get focusProtect => 'Proteger área de foco';

  @override
  String get focusHint =>
      'Arraste a moldura para os olhos, um rosto ou um texto e use dois dedos para mudar o tamanho. A limpeza não altera os pontos lá dentro.';

  @override
  String get moveImage => 'Mover foto';

  @override
  String get moveFocus => 'Mover moldura';

  @override
  String get focusActive => 'Área de foco protegida';

  @override
  String get focusRemove => 'Remover área de foco';

  @override
  String get resultOutdated =>
      'As definições mudaram. Os desenhos apresentados são das definições anteriores.';

  @override
  String get updatePreview => 'Atualizar pré-visualização';

  @override
  String shortCodesLabel(Object count) {
    return 'Linha insuficiente: $count';
  }

  @override
  String unknownCodesLabel(Object count) {
    return 'Quantidade desconhecida: $count';
  }

  @override
  String get groupMissing => 'Cores em falta';

  @override
  String get groupShort => 'Linha insuficiente';

  @override
  String get groupUnknown => 'Quantidade desconhecida';

  @override
  String get groupEnough => 'Suficiente';

  @override
  String get shoppingUncertain =>
      'Algumas quantidades são desconhecidas, por isso não é certo que tenha o suficiente. Indique as quantidades para verificar.';

  @override
  String get errorFileRead =>
      'Não foi possível ler o ficheiro. Verifique se ainda está disponível e se o acesso é permitido.';

  @override
  String backupOmitted(Object count) {
    return 'Revisões mais antigas omitidas devido ao limite de tamanho: $count';
  }

  @override
  String a11yCell(Object row, Object col) {
    return 'Fila $row, coluna $col';
  }

  @override
  String get a11yEmpty => 'vazio';

  @override
  String get a11yDone => 'feito';

  @override
  String get a11yLeft => 'Ir para a esquerda';

  @override
  String get a11yRight => 'Ir para a direita';

  @override
  String get a11yUp => 'Ir para cima';

  @override
  String get a11yDown => 'Ir para baixo';

  @override
  String markRowN(Object n) {
    return 'Marcar fila $n';
  }

  @override
  String unmarkRowN(Object n) {
    return 'Desmarcar fila $n';
  }

  @override
  String get recrop => 'Alterar recorte';

  @override
  String get errorEngine =>
      'Não foi possível criar o desenho. Tente um tamanho menor ou menos cores.';

  @override
  String get startupError =>
      'O Kanavella não conseguiu abrir os dados. Verifique se há espaço livre no dispositivo e tente de novo. Os seus dados guardados não foram alterados.';

  @override
  String get saveFailedBanner =>
      'As suas últimas alterações ainda não foram guardadas. Liberte espaço no dispositivo e não feche a app.';

  @override
  String get dataSetAside =>
      'O ficheiro de dados estava danificado e não pôde ser lido, por isso o Kanavella começou vazio. O ficheiro danificado foi mantido no dispositivo. Pode restaurar os seus projetos a partir de uma cópia de segurança.';

  @override
  String get colorSource => 'Cores a usar';

  @override
  String get colorSourceDemo => 'Cores demo';

  @override
  String colorSourceOwn(Object count) {
    return 'A minha lista ($count)';
  }

  @override
  String get colorSourceOwnHint =>
      'Só são usadas as cores das linhas que adicionou.';

  @override
  String get csvOwnHint =>
      'Adicione a sua marca de linha com «Adicionar várias» (códigos e cores) ou com um ficheiro CSV (brand, code, name, hex). Os desenhos poderão usar essas cores em vez das cores demo.';

  @override
  String get csvMarkOwned => 'Tenho estas linhas';

  @override
  String get csvMarkOwnedHint =>
      'Desative para as adicionar apenas como lista de cores.';

  @override
  String get policyTitle => 'Política de privacidade';

  @override
  String policyDate(Object date) {
    return 'Última atualização: $date';
  }

  @override
  String get policySummaryTitle => 'Em resumo';

  @override
  String get policySummaryBody =>
      'O Kanavella funciona no seu dispositivo. Não há conta, publicidade, análises nem rastreio. O programador não recebe as suas fotos, os seus desenhos nem quaisquer outros dados pessoais.';

  @override
  String get policyPhotosTitle => 'Fotos';

  @override
  String get policyPhotosBody =>
      'Cada foto é escolhida por si no seletor do sistema; a app não tem acesso ao resto da galeria. A foto é convertida no dispositivo. Com o projeto só é guardada uma cópia pequena e recortada, sem dados de localização. A foto completa só é mantida se ativar essa opção.';

  @override
  String get policyStorageTitle => 'O que é guardado no dispositivo';

  @override
  String get policyStorageBody =>
      'Projetos, marcas de pontos (com o dia e a ordem), a sua lista de linhas, definições e o estado de uma compra Pro. Eliminar um projeto elimina os seus dados. Remover a app, ou limpar os dados do site na versão web, elimina tudo.';

  @override
  String get policySharingTitle => 'Partilha e cópias de segurança';

  @override
  String get policySharingBody =>
      'Imagens, vídeos, PDF e cópias de segurança só saem da app quando os guarda ou partilha, e só vão para onde os enviar. Um PDF não contém foto, localização nem notas. O vídeo do progresso mostra só o desenho e, se não os desativar, a data e a percentagem. No Android, os dados da app ficam fora da cópia na nuvem da Google. No iPhone e no iPad podem fazer parte da cópia do seu próprio dispositivo, conforme as definições da Apple.';

  @override
  String get policyPurchaseTitle => 'Compras';

  @override
  String get policyPurchaseBody =>
      'O Pro e os pacotes de desenhos são comprados através do Google Play ou da App Store. A loja processa o pagamento segundo a sua própria política de privacidade. A app recebe apenas o produto, o número da transação e o estado, e guarda-os no dispositivo. Nunca vê os dados do seu cartão. É o único motivo pelo qual a app móvel usa a rede.';

  @override
  String get policyWebTitle => 'Versão web';

  @override
  String get policyWebBody =>
      'As fotos e os projetos ficam no armazenamento do seu navegador e não são enviados. Como em qualquer site, o servidor que disponibiliza a app pode manter registos técnicos de acesso habituais, como o endereço IP.';

  @override
  String get policyRightsTitle => 'Os seus direitos e as crianças';

  @override
  String get policyRightsBody =>
      'Como o programador não tem dados pessoais seus, o controlo é todo seu: pode exportá-los, alterá-los ou eliminá-los na app. A app não se destina a crianças e não recolhe dados de ninguém, incluindo crianças.';

  @override
  String get policyContactTitle => 'Perguntas e alterações';

  @override
  String get policyContactStore =>
      'Se tiver perguntas, use o contacto do programador indicado na página da app na loja. Se esta política mudar, a nova versão aparece aqui com nova data.';

  @override
  String policyContactMail(Object contact) {
    return 'Perguntas: $contact. Se esta política mudar, a nova versão aparece aqui com nova data.';
  }

  @override
  String get noneOwnedHint =>
      'Nenhuma linha da sua lista está marcada com «Tenho». Marque as que tem.';

  @override
  String get sampleProjectName => 'Papagaio';

  @override
  String get modeArea => 'Área';

  @override
  String get nextCluster => 'Grupo seguinte';

  @override
  String get fullScreen => 'Ecrã inteiro';

  @override
  String get exitFullScreen => 'Sair do ecrã inteiro';

  @override
  String workedToday(Object today, Object week) {
    return 'Hoje: $today · Últimos 7 dias: $week';
  }

  @override
  String get timerStart => 'Cronometrar';

  @override
  String timerStop(Object time) {
    return 'Parar · $time';
  }

  @override
  String get timerHint =>
      'Se cronometrar, o tempo restante é calculado com o seu próprio ritmo.';

  @override
  String measuredPace(Object count) {
    return 'O seu ritmo medido: $count pontos por hora';
  }

  @override
  String get keepScreenOn => 'Manter o ecrã ligado ao bordar';

  @override
  String get keepScreenOnHint =>
      'Só no separador Bordar. Após 15 minutos sem toque, o ecrã volta ao normal.';

  @override
  String get clearColor => 'Deixar esta cor por bordar';

  @override
  String clearColorHint(Object count) {
    return '$count pontos não são bordados e aí vê-se o tecido. Pode desfazer.';
  }

  @override
  String get photoAdjust => 'Ajustes da foto';

  @override
  String get adjustBrightness => 'Brilho';

  @override
  String get adjustContrast => 'Contraste';

  @override
  String get adjustSaturation => 'Saturação';

  @override
  String get adjustHint => 'Só afeta as cores do desenho; a sua foto não muda.';

  @override
  String get resetAdjust => 'Repor';

  @override
  String get imageTitle => 'Partilhar como imagem';

  @override
  String get imageHint =>
      'Mostra só o desenho; a sua foto e o nome do projeto não aparecem na imagem.';

  @override
  String get imageProgress => 'Progresso';

  @override
  String get imageSaved => 'Imagem guardada.';

  @override
  String backupSuggest(Object count, Object name) {
    return 'Marcou $count pontos em «$name» desde a última cópia.';
  }

  @override
  String get backupNow => 'Fazer cópia';

  @override
  String get backupLater => 'Mais tarde';

  @override
  String get exportCsv => 'Exportar CSV';

  @override
  String get listSaved => 'Lista guardada.';

  @override
  String get csvOwnedInFile =>
      'As linhas que tem e as quantidades são lidas do ficheiro.';

  @override
  String get menuBackupAll => 'Cópia de todos os projetos';

  @override
  String get backupScreenTitle => 'Cópia de segurança';

  @override
  String get backupAllTitle => 'Todos os projetos num ficheiro';

  @override
  String get backupAllIntro =>
      'Os seus projetos, marcas e lista de linhas são guardados num ficheiro. Ao mudar de telemóvel, restaure-o no novo.';

  @override
  String backupAllContents(num projects, num threads) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects projetos',
      one: '1 projeto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      threads,
      locale: localeName,
      other: '$threads linhas',
      one: '1 linha',
    );
    return 'Contém: $_temp0, $_temp1.';
  }

  @override
  String get backupAllPhotos => 'Incluir as fotos';

  @override
  String get backupAllPhotosOn =>
      'As fotos estão incluídas; o ficheiro fica maior.';

  @override
  String get backupAllPhotosOff => 'As fotos originais não estão incluídas.';

  @override
  String get backupAllRun => 'Fazer cópia de tudo';

  @override
  String backupAllPreparing(Object done, Object total) {
    return 'A preparar: $done / $total';
  }

  @override
  String backupAllSaved(num projects, Object size) {
    String _temp0 = intl.Intl.pluralLogic(
      projects,
      locale: localeName,
      other: '$projects projetos',
      one: '1 projeto',
    );
    return 'Cópia guardada: $_temp0, $size.';
  }

  @override
  String backupAllFailed(Object names) {
    return 'Não foi possível ler e não está na cópia: $names';
  }

  @override
  String backupAllPhotosOmitted(Object count) {
    return 'Projetos guardados sem foto devido ao limite de tamanho: $count';
  }

  @override
  String get backupAllTooLarge =>
      'Os seus projetos não cabem num ficheiro. Faça a cópia dos grandes em separado no separador Partilhar.';

  @override
  String get backupAllEmpty => 'Não há projetos para copiar.';

  @override
  String backupSuggestMany(Object count) {
    return 'Marcou muitos pontos novos em $count projetos desde a última cópia.';
  }

  @override
  String get restoreIntro =>
      'Escolha o ficheiro de cópia de um projeto ou de todos. Os projetos deste dispositivo não mudam.';

  @override
  String restoreSetDate(Object date) {
    return 'Data da cópia: $date';
  }

  @override
  String get restoreSetIntro =>
      'O que escolher é adicionado como projetos novos. Os projetos deste dispositivo não mudam.';

  @override
  String get restoreSelectAll => 'Selecionar tudo';

  @override
  String restoreOnDevice(Object progress) {
    return 'Já está neste dispositivo ($progress).';
  }

  @override
  String get restoreDamaged =>
      'A cópia no ficheiro está danificada e não pode ser restaurada.';

  @override
  String get restoreThreads => 'Lista de linhas';

  @override
  String restoreThreadsNew(Object count) {
    return 'São adicionadas as linhas que faltam na sua lista: $count. As existentes não mudam.';
  }

  @override
  String get restoreThreadsNone => 'Todas estas linhas já estão na sua lista.';

  @override
  String get restoreLimitProjects =>
      'A versão grátis mantém um projeto ativo; os outros vão para o arquivo e nada se perde.';

  @override
  String restoreLimitThreads(Object count) {
    return 'A versão grátis guarda até $count linhas; as restantes não são adicionadas.';
  }

  @override
  String get restoreProFirst => 'Se comprou o Pro, restaure primeiro a compra.';

  @override
  String get restoreRun => 'Restaurar a seleção';

  @override
  String restoreRunning(Object done, Object total) {
    return 'A restaurar: $done / $total';
  }

  @override
  String restoreDone(Object count) {
    return 'Projetos restaurados: $count';
  }

  @override
  String restoreDoneArchived(Object count) {
    return 'Adicionados ao arquivo devido ao limite grátis: $count';
  }

  @override
  String restoreDoneThreads(Object count) {
    return 'Linhas adicionadas: $count';
  }

  @override
  String restoreThreadsSkipped(Object count) {
    return 'Linhas não adicionadas devido ao limite grátis: $count';
  }

  @override
  String restoreFailed(Object names) {
    return 'Não foi possível restaurar: $names';
  }

  @override
  String get parkThread => 'Deixar a linha';

  @override
  String get parkHint =>
      'Toque no ponto onde vai continuar; a linha fica marcada aí.';

  @override
  String get parkOnlyOpen => 'Escolha um ponto que ainda não esteja feito.';

  @override
  String get parkOnlyFocus =>
      'O foco de cor está ativo: só pode deixar a linha dessa cor.';

  @override
  String get parkedThreads => 'Linhas à espera';

  @override
  String get parkedHint => 'A marca desaparece quando marcar o ponto.';

  @override
  String get parkRemove => 'Remover a marca';

  @override
  String get a11yParked => 'linha à espera aqui';

  @override
  String showAllCount(Object count) {
    return 'Mostrar tudo ($count)';
  }

  @override
  String get padAdd => 'Adicionar espaço';

  @override
  String get padHint =>
      'A foto fica inteira e o resto da moldura é espaço vazio. Arraste e use dois dedos para a colocar.';

  @override
  String get paddedAreas => 'Áreas adicionadas';

  @override
  String maxHeight(Object unit) {
    return 'Altura máxima ($unit)';
  }

  @override
  String get maxHeightHint => 'Deixe vazia para limitar apenas a largura.';

  @override
  String limitTooSmall(Object count) {
    return 'O desenho não cabe neste tamanho: precisa de pelo menos $count pontos de largura.';
  }

  @override
  String get frameSize => 'Tamanho da moldura';

  @override
  String get frameSizeHint =>
      'Escreva a medida interior visível da moldura. O desenho não a ultrapassa.';

  @override
  String physicalHeight(Object unit) {
    return 'Altura ($unit)';
  }

  @override
  String get swapSides => 'Trocar largura e altura';

  @override
  String sizeRange(Object min, Object max, Object unit) {
    return 'Escreva um valor entre $min e $max $unit.';
  }

  @override
  String get filmTitle => 'Vídeo do progresso';

  @override
  String get filmHint =>
      'Os seus pontos aparecem pela ordem em que os bordou. Só se vê o desenho; a sua foto e o nome do projeto não aparecem no vídeo.';

  @override
  String get filmEmpty =>
      'À medida que marca pontos, a sua ordem fica guardada e o vídeo vai-se formando aqui.';

  @override
  String get filmWatch => 'Ver o vídeo';

  @override
  String get filmPlay => 'Reproduzir';

  @override
  String get filmPause => 'Pausar';

  @override
  String get filmReplay => 'Reproduzir de novo';

  @override
  String get filmPosition => 'Posição no vídeo';

  @override
  String get filmSquare => 'Quadrado';

  @override
  String get filmTall => 'Vertical';

  @override
  String filmSeconds(Object count) {
    return '$count s';
  }

  @override
  String filmSample(Object count) {
    return 'Amostra · $count s';
  }

  @override
  String get filmCaption => 'Mostrar a data e a percentagem';

  @override
  String filmPercent(Object percent) {
    return '$percent%';
  }

  @override
  String filmEarlier(Object count) {
    return 'Os pontos cuja ordem não se conhece veem-se desde o início do vídeo: $count.';
  }

  @override
  String filmFreeNote(Object count) {
    return 'Aqui pode ver todas as durações. A versão gratuita guarda a amostra de $count segundos; os vídeos mais longos em alta resolução precisam do Pro.';
  }

  @override
  String get filmPreparing => 'A preparar o vídeo… Mantenha a app aberta.';

  @override
  String get filmSaved => 'Vídeo guardado.';

  @override
  String get filmFailed =>
      'Não foi possível preparar o vídeo. Mantenha a app aberta e tente de novo.';

  @override
  String get filmUnsupported =>
      'Este navegador não consegue criar um ficheiro de vídeo. Pode ver o vídeo aqui.';

  @override
  String get paywallReasonVideo =>
      'Os vídeos do progresso mais longos em alta resolução precisam do Pro.';

  @override
  String get benefitVideo => 'Vídeo do progresso até 60 segundos';

  @override
  String get framedTitle => 'Ver emoldurado';

  @override
  String get framedHint =>
      'O desenho aparece terminado e com as proporções reais. A sua foto e o nome do projeto não aparecem na imagem.';

  @override
  String get framedView => 'Vista';

  @override
  String get framedClose => 'De perto';

  @override
  String get framedWall => 'Numa divisão';

  @override
  String framedMugScale(String size) {
    return 'A caneca ao lado tem $size de altura.';
  }

  @override
  String framedSofaScale(String size) {
    return 'O sofá por baixo tem $size de largura.';
  }

  @override
  String get framedAuto => 'À medida do desenho';

  @override
  String framedInner(String size) {
    return 'Medida interior: $size';
  }

  @override
  String framedOuter(String size) {
    return 'Medida exterior: $size';
  }

  @override
  String get framedMat => 'Passe-partout';

  @override
  String get framedNoMat => 'Nesta medida não há espaço para o passe-partout.';

  @override
  String get framedLightWood => 'Madeira clara';

  @override
  String get framedDarkWood => 'Madeira escura';

  @override
  String get framedBlack => 'Preto';

  @override
  String get framedWhite => 'Branco';

  @override
  String get framedWallColor => 'Parede';

  @override
  String get framedWallLight => 'Clara';

  @override
  String get framedWallGreen => 'Verde';

  @override
  String get framedWallDark => 'Escura';

  @override
  String get framedFabric => 'Tecido';

  @override
  String get bulkTitle => 'Adicionar várias';

  @override
  String get bulkHint =>
      'Toque nas cores que tem ou escreva os códigos. Cada marca é guardada de imediato.';

  @override
  String get bulkCodes => 'Códigos de linha';

  @override
  String bulkExample(String example) {
    return 'Exemplo: $example';
  }

  @override
  String get bulkMark => 'Marcar códigos';

  @override
  String bulkMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas marcadas',
      one: '1 linha marcada',
      zero: 'Estes códigos já estão marcados',
    );
    return '$_temp0';
  }

  @override
  String bulkUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas desmarcadas',
      one: '1 linha desmarcada',
    );
    return '$_temp0';
  }

  @override
  String bulkNotFound(String codes) {
    return 'Não constam desta lista de cores: $codes';
  }

  @override
  String get bulkOtherHint =>
      'As cores demo não são códigos de linha reais. Com «Outra marca» pode adicionar os códigos da sua marca com as respetivas cores.';

  @override
  String get bulkOtherBrand => 'Outra marca';

  @override
  String get bulkBrandName => 'Nome da marca';

  @override
  String bulkPending(int count) {
    return 'Códigos sem cor ($count)';
  }

  @override
  String get bulkPendingHint =>
      'Toque num código e escolha a cor; só então é adicionado à sua lista.';

  @override
  String bulkPickColor(String code) {
    return 'Escolher cor para $code';
  }

  @override
  String get bulkAll => 'Marcar todas';

  @override
  String get bulkNone => 'Remover marcas';

  @override
  String bulkCount(int owned, int total) {
    return 'Tenho: $owned de $total';
  }

  @override
  String get colorHue => 'Matiz';

  @override
  String get colorLightness => 'Luminosidade';

  @override
  String get colorHex => 'Código da cor (#RRGGBB)';

  @override
  String get materialsAllOwned => 'Tenho todas';

  @override
  String get portraitTitle => 'Modelo de retrato';

  @override
  String portraitActive(String shape) {
    return 'Modelo: $shape';
  }

  @override
  String get portraitHint =>
      'Só é bordada a parte da foto que fica dentro da forma. Por baixo pode acrescentar um nome e uma data.';

  @override
  String get portraitShape => 'Forma';

  @override
  String get portraitFull => 'Retângulo';

  @override
  String get portraitOval => 'Oval';

  @override
  String get portraitCircle => 'Círculo';

  @override
  String get portraitHeart => 'Coração';

  @override
  String get portraitArch => 'Arco';

  @override
  String get portraitName => 'Nome (opcional)';

  @override
  String get portraitDate => 'Data ou 2.ª linha (opcional)';

  @override
  String get portraitMotif => 'Enfeite ao lado do texto';

  @override
  String get portraitMotifNone => 'Sem enfeite';

  @override
  String get portraitPaw => 'Pata';

  @override
  String get portraitFlower => 'Flor';

  @override
  String get portraitStar => 'Estrela';

  @override
  String get portraitOutline => 'Contorno da forma';

  @override
  String get portraitInk => 'Cor do texto, do enfeite e do contorno';

  @override
  String get portraitInkHint =>
      'Se as linhas permitidas não incluírem esta cor, é usada a mais próxima.';

  @override
  String get portraitRemove => 'Remover modelo';

  @override
  String get portraitEditText => 'Alterar o texto do modelo';

  @override
  String get portraitCropHint =>
      'Coloque a foto dentro da forma: arraste e amplie.';

  @override
  String get portraitOutside => 'Fora da forma';

  @override
  String portraitTextTooSmall(int width, int height) {
    return 'O texto não cabe neste tamanho. O desenho precisa de pelo menos $width × $height pontos, ou encurte o texto.';
  }

  @override
  String get portraitTextTooLong =>
      'Com este recorte, o texto não cabe nem no maior desenho. Encurte-o ou escolha um recorte mais largo.';

  @override
  String portraitResize(int width, int height) {
    return 'Alterar o tamanho para $width × $height';
  }

  @override
  String get portraitMotifDropped =>
      'O enfeite foi omitido porque não cabe ao lado do texto neste tamanho.';

  @override
  String get designsTitle => 'Desenhos prontos';

  @override
  String get designsIntro =>
      'Desenhos originais criados para o Kanavella. Um em cada pacote é gratuito e pode acrescentar um nome e uma data a qualquer um.';

  @override
  String packCount(Object count) {
    return 'Desenhos: $count';
  }

  @override
  String get packOwned => 'Desbloqueado';

  @override
  String get packUnlock => 'Desbloquear pacote';

  @override
  String packBuy(Object price) {
    return 'Comprar pacote · $price';
  }

  @override
  String get designFree => 'Grátis';

  @override
  String get designLocked => 'Bloqueado';

  @override
  String get designText => 'Acrescentar nome ou data (opcional)';

  @override
  String get designLine2 => 'Linha 2';

  @override
  String get designTextTooLong =>
      'Esta palavra é demasiado longa para o desenho. Encurte-a ou divida-a com um espaço.';

  @override
  String designMerged(Object count) {
    return 'A sua lista tem poucas cores parecidas, por isso alguns tons ficaram com a mesma linha: $count';
  }

  @override
  String packBenefitDesigns(Object count) {
    return 'Desenhos originais: $count, cada um até 60 × 60 pontos';
  }

  @override
  String get packBenefitText =>
      'Acrescente um nome e uma data por baixo do desenho';

  @override
  String get packBenefitPro =>
      'Funciona sem o Pro. Os pacotes e o Pro são vendidos em separado; nenhum inclui o outro.';

  @override
  String get packNoStore =>
      'No navegador não é possível comprar. Pode usar aqui os desenhos grátis e pré-visualizar os outros.';

  @override
  String get purchasePackSuccess => 'Pacote desbloqueado. Obrigado!';

  @override
  String get purchasePackRefunded =>
      'O pacote foi bloqueado após um reembolso. Os projetos que criou foram mantidos.';

  @override
  String get purchaseRestoredSame => 'As suas compras já estão ativas.';
}
