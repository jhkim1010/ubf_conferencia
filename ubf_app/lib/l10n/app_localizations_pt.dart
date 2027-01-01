// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Mana';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Usar o idioma do aparelho';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionConfirm => 'Confirmar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionAdd => 'Adicionar';

  @override
  String get actionNext => 'Próximo';

  @override
  String get actionPrevious => 'Voltar';

  @override
  String get actionRetry => 'Tentar de novo';

  @override
  String get actionClose => 'Fechar';

  @override
  String get actionLogout => 'Sair';

  @override
  String get commonLoading => 'Carregando…';

  @override
  String get commonError => 'Algo deu errado';

  @override
  String get commonRequired => 'Obrigatório';

  @override
  String get commonOptional => 'Opcional';

  @override
  String get setupTitle => 'Preparação';

  @override
  String get setupTabRooms => 'Hospedagem';

  @override
  String get setupTabGroups => 'Grupos de estudo bíblico';

  @override
  String get appTagline => 'Sistema de inscrição do retiro';

  @override
  String get authSignInGoogle => 'Entrar com o Google';

  @override
  String get authSignInDev => 'Login de teste (dev@test.com)';

  @override
  String get authTermsNotice => 'Ao entrar, você aceita os Termos de Serviço.';

  @override
  String authGoogleFailed(String error) {
    return 'Falha ao entrar com o Google: $error';
  }

  @override
  String get authSignInApple => 'Entrar com a Apple';

  @override
  String authAppleFailed(String error) {
    return 'Falha ao entrar com a Apple: $error';
  }

  @override
  String get accountDelete => 'Excluir conta';

  @override
  String get accountDeleteTitle => 'Excluir sua conta?';

  @override
  String get accountDeleteBody =>
      'Sua conta e todas as suas inscrições, registros de pagamento, acompanhantes, atribuições de quarto e grupo e seu cartão de contato serão excluídos. Isso não pode ser desfeito.';

  @override
  String get accountDeleteConfirm => 'Excluir';

  @override
  String get accountDeleteDone => 'Sua conta foi excluída.';

  @override
  String get accountDeleteBlockedOwner =>
      'Você criou uma conferência, por isso esta conta não pode ser excluída. Exclua a conferência primeiro ou fale com os responsáveis.';

  @override
  String authDevFailed(String error) {
    return 'Falha no login de teste: $error';
  }

  @override
  String get profileTitle => 'Configuração do perfil';

  @override
  String get profileSubtitle =>
      'Informe os dados básicos usados na inscrição.\nVocê só precisa fazer isso uma vez.';

  @override
  String get profileNameLabel => 'Nome *';

  @override
  String get profileNameHint => 'Digite seu nome real';

  @override
  String get profileNameRequired => 'Digite seu nome';

  @override
  String get profileAgeLabel => 'Idade *';

  @override
  String get profileAgeHint => 'ex.: 28';

  @override
  String get profileAgeInvalid => 'Digite uma idade válida';

  @override
  String get profileRegionLabel => 'País de residência *';

  @override
  String get profileRegionHint => 'Busque e selecione um país';

  @override
  String get profileRegionRequired => 'Selecione seu país';

  @override
  String get profileSaveStart => 'Salvar e começar';

  @override
  String profileSaveFailed(String error) {
    return 'Falha ao salvar: $error';
  }

  @override
  String get homeLogoutConfirmBody =>
      'Deseja sair?\nVocê pode entrar com outra conta.';

  @override
  String get homeDirectorMode => 'Modo diretor';

  @override
  String get homeManageMenu => 'Gerenciamento';

  @override
  String get homeCreateProgram => 'Criar programa';

  @override
  String get homeCreateProgramSub => 'Gera um UUID e configura um programa';

  @override
  String get homeProgramList => 'Meus programas';

  @override
  String get homeProgramListDirectorSub =>
      'Gerencie os programas que você criou';

  @override
  String get homeProgramListAdminSub =>
      'Gerencie os programas sob sua responsabilidade';

  @override
  String get homeAssignAdmins => 'Designar administradores';

  @override
  String get homeAssignAdminsSub => 'Defina um administrador por programa';

  @override
  String get homeDirectorInfo =>
      'O diretor gerencia todos os programas e pode designar administradores.';

  @override
  String get homeAdminMode => 'Modo administrador';

  @override
  String get homeAdminInfo =>
      'Depois de criar o programa, compartilhe o UUID com os participantes.';

  @override
  String get homeJoinTitle => 'Entrar em um programa';

  @override
  String get homeJoinSub =>
      'Digite o UUID que seu líder enviou para entrar no programa.';

  @override
  String get homeUuidLabel => 'UUID do programa';

  @override
  String get homeJoinButton => 'Entrar';

  @override
  String get homeRecentPrograms => 'Acessados recentemente';

  @override
  String get homeRemoveFromList => 'Remover da lista';

  @override
  String get homeBecomeLeader => 'Você é líder? Mudar para o modo líder';

  @override
  String get homeLeaderCheckTitle => 'Verificação de líder';

  @override
  String homeLeaderCheckBody(String email) {
    return 'O e-mail com que você entrou ($email) está registrado como líder deste capítulo:';
  }

  @override
  String homeLeaderContinent(String value) {
    return 'Continente: $value';
  }

  @override
  String homeLeaderNation(String value) {
    return 'País: $value';
  }

  @override
  String homeLeaderChapter(String value) {
    return 'Capítulo: $value';
  }

  @override
  String get homeLeaderCheckPrompt =>
      'Deseja se registrar como líder de capítulo?';

  @override
  String get homeLeaderDeclineParticipant => 'Não, continuar como participante';

  @override
  String get homeLeaderConfirmRegister => 'Sim, registrar como líder';

  @override
  String get commonSaved => 'Salvo';

  @override
  String commonErrorDetail(String error) {
    return 'Erro: $error';
  }

  @override
  String get sectionDisabled => 'Esta seção está desativada';

  @override
  String get flightSkipTitle => 'Dados de voo dispensados';

  @override
  String flightSkipBody(String dir) {
    return 'Você mora no país anfitrião, então os dados do voo de $dir são dispensados. Se vier de avião, informe abaixo.';
  }

  @override
  String get flightSkipAdd => 'Adicionar dados do voo';

  @override
  String get flightSkipCollapse => 'Dispensar voo';

  @override
  String get regTitle => 'Inscrição';

  @override
  String get regInvalidProgram => 'UUID de programa inválido';

  @override
  String get regScheduleTooltip => 'Programação';

  @override
  String get regSaveDraft => 'Salvar rascunho';

  @override
  String get regReviewSummary => 'Revisar resumo';

  @override
  String get regStepPersonal => 'Dados pessoais';

  @override
  String get regStepArrival => 'Voo de chegada';

  @override
  String get regStepDeparture => 'Voo de volta';

  @override
  String get regStepFood => 'Refeições';

  @override
  String get regStepOptions => 'Passeios / opções';

  @override
  String get regStepRoommate => 'Colega de quarto';

  @override
  String get regStepVolunteer => 'Voluntariado';

  @override
  String get roommateQuestion =>
      'Há alguém com quem você gostaria de dividir o quarto?';

  @override
  String get roommateHelp =>
      'Informe o nome (nome bíblico ou nome real) da pessoa com quem deseja dividir o quarto.\nFaremos o possível para atender.';

  @override
  String get roommateFieldLabel => 'Preferência de colega de quarto (opcional)';

  @override
  String get roommateFieldHint =>
      'ex.: Pedro, João (mesmo quarto)\nou escreva \"Nenhum\"';

  @override
  String get roommateNotice =>
      'A distribuição dos quartos pode ser ajustada a critério do líder.';

  @override
  String get optionsNone => 'Este programa não tem opções especiais';

  @override
  String get optionsSelectPrompt =>
      'Selecione os programas de que vai participar (pode escolher vários)';

  @override
  String get optionsFree => 'Grátis';

  @override
  String get optionsSelectedTotal => 'Total das opções escolhidas';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Feminino';

  @override
  String get regContinent => 'Continente *';

  @override
  String get regContinentHint => 'Selecione um continente';

  @override
  String get regNation => 'País *';

  @override
  String get regNationHint => 'Selecione um país';

  @override
  String get regNationDisabled => 'Selecione primeiro um continente';

  @override
  String get regChapter => 'Capítulo *';

  @override
  String get regChapterHint => 'Selecione um capítulo';

  @override
  String get regChapterNoneHint =>
      'Não há capítulos registrados para este país. Digite abaixo.';

  @override
  String get regChapterManualHint => 'Se não estiver na lista, digite abaixo';

  @override
  String get regBranch => 'Nome da sede *';

  @override
  String get regBranchHint => 'ex.: São Paulo, Chicago';

  @override
  String get regRealName => 'Nome real *';

  @override
  String get regBibleName => 'Nome bíblico';

  @override
  String get regBibleNameHint => 'ex.: Pedro, Maria';

  @override
  String get regGender => 'Sexo';

  @override
  String get regAge => 'Idade *';

  @override
  String get foodMedicalTitle => 'Condições de saúde';

  @override
  String get foodMedicalHint =>
      'Informe condições como diabetes, hipertensão, alergias (deixe em branco se não houver)';

  @override
  String get foodRestrictionTitle => 'Alimentos que você não pode comer';

  @override
  String get foodRestrictionHelp => 'Escolha abaixo ou escreva o seu';

  @override
  String get foodRestrictionInputHint =>
      'Escreva os alimentos que você não pode comer';

  @override
  String get foodVegetarian => 'Vegetariano';

  @override
  String get foodVegan => 'Vegano';

  @override
  String get foodHalal => 'Halal';

  @override
  String get foodKosher => 'Kosher';

  @override
  String get foodGluten => 'Intolerância a glúten';

  @override
  String get foodPeanut => 'Alergia a amendoim';

  @override
  String get foodDairy => 'Alergia a laticínios';

  @override
  String get foodSeafood => 'Alergia a frutos do mar';

  @override
  String get foodNone => 'Nenhum';

  @override
  String get foodBreakfastTitle => 'Café da manhã';

  @override
  String get foodSkipBreakfast => 'Normalmente não tomo café da manhã';

  @override
  String get foodSkipBreakfastSub => 'Usado para estimar o número de refeições';

  @override
  String get flightArrival => 'chegada';

  @override
  String get flightDeparture => 'volta';

  @override
  String flightInfoTitle(String dir) {
    return 'Dados do voo de $dir';
  }

  @override
  String flightDateLabel(String dir) {
    return 'Data de $dir *';
  }

  @override
  String flightAirportLabel(String dir) {
    return 'Aeroporto de $dir';
  }

  @override
  String flightTimeLabel(String dir) {
    return 'Horário previsto de $dir';
  }

  @override
  String get flightPickDate => 'Selecione uma data';

  @override
  String get flightPickTime => 'Selecione o horário (hora local do aeroporto)';

  @override
  String get flightNumber => 'Número do voo';

  @override
  String get flightNumberHint => 'ex.: KE123, OZ456';

  @override
  String get flightAutoSearch => 'Buscar voo automaticamente';

  @override
  String get flightNotFound =>
      'Não encontramos os dados do voo. Digite manualmente.';

  @override
  String flightStatus(String value) {
    return 'Situação: $value';
  }

  @override
  String get flightAutoFillHint =>
      'Preenchido automaticamente ao buscar pelo número do voo';

  @override
  String get volQuestion => 'Você pode ajudar na realização do programa?';

  @override
  String get volHelp => 'Marque tudo o que se aplica. (Opcional)';

  @override
  String get volOtherLabel => 'Outras formas de ajudar (opcional)';

  @override
  String get volOtherHint =>
      'Escreva talentos ou recursos que não estejam na lista';

  @override
  String get volPiano => 'Piano';

  @override
  String get volGuitar => 'Violão';

  @override
  String get volBass => 'Baixo';

  @override
  String get volDrums => 'Bateria';

  @override
  String get volViolin => 'Violino';

  @override
  String get volWorshipLead => 'Direção de louvor';

  @override
  String get volVocals => 'Vocal';

  @override
  String get volTranslation => 'Interpretação/Tradução';

  @override
  String get volPhotography => 'Foto/Vídeo';

  @override
  String get volSound => 'Som';

  @override
  String get volDesign => 'Design';

  @override
  String get volIt => 'TI/Tecnologia';

  @override
  String get volChildcare => 'Cuidado de crianças';

  @override
  String get volCooking => 'Cozinha';

  @override
  String get volDriving => 'Motorista';

  @override
  String get volMedical => 'Saúde/Primeiros socorros';

  @override
  String get summaryTitle => 'Resumo da inscrição';

  @override
  String get summarySectionProgram => 'Programa';

  @override
  String get summaryName => 'Nome';

  @override
  String get summaryLocation => 'Local';

  @override
  String get summaryPeriod => 'Datas';

  @override
  String get summaryCountry => 'País';

  @override
  String get summaryBranch => 'Sede';

  @override
  String get summaryRealName => 'Nome real';

  @override
  String get summaryBibleName => 'Nome bíblico';

  @override
  String get summaryAge => 'Idade';

  @override
  String get summaryFlightNo => 'Voo';

  @override
  String get summaryArrAirport => 'Aeroporto de chegada';

  @override
  String get summaryArrTime => 'Chegada prevista';

  @override
  String get summaryDepAirport => 'Aeroporto de saída';

  @override
  String get summaryDepTime => 'Saída prevista';

  @override
  String get summarySectionFood => 'Necessidades alimentares';

  @override
  String get summarySectionOptions => 'Programas escolhidos';

  @override
  String get summarySectionRoommate => 'Preferência de colega de quarto';

  @override
  String get summaryTotalCost => 'Total a pagar';

  @override
  String summaryCoveredBy(String name) {
    return 'Pago junto com a inscrição de $name';
  }

  @override
  String get summaryNoPaidOptions => 'Nenhuma opção paga selecionada';

  @override
  String get summaryViewImmigration => 'Ver cartão de imigração';

  @override
  String get summarySubmit => 'Enviar';

  @override
  String get summaryEditBtn => 'Editar';

  @override
  String get summarySubmitConfirm =>
      'Deseja enviar sua inscrição?\nDepois do envio, a edição pode ficar restrita.';

  @override
  String get summarySubmitDone => 'Enviado';

  @override
  String get summarySubmitDoneMsg =>
      'Sua inscrição foi enviada com sucesso.\nUm organizador entrará em contato após a análise.';

  @override
  String summarySubmitFailed(String error) {
    return 'Falha ao enviar: $error';
  }

  @override
  String get commonNoName => 'Sem nome';

  @override
  String unitPeople(int count) {
    return '$count pessoas';
  }

  @override
  String unitCases(int count) {
    return '$count';
  }

  @override
  String get dashTitle => 'Painel';

  @override
  String get dashExport => 'Exportar';

  @override
  String get dashExportExcel => 'Exportar para Excel';

  @override
  String get dashExportCsv => 'Exportar para CSV';

  @override
  String get dashEditSettings => 'Editar configurações do programa';

  @override
  String get dashSetupSubtitle =>
      'Defina hospedagem e grupos de estudo (etapa antes da distribuição)';

  @override
  String get dashPendingPayments => 'Pagamentos a confirmar';

  @override
  String get dashViewAll => 'Ver tudo';

  @override
  String get dashNoPendingPayments => 'Nenhum pagamento aguardando confirmação';

  @override
  String get dashAttendeeList => 'Participantes';

  @override
  String get dashNoAttendees => 'Ainda não há participantes inscritos';

  @override
  String get dashSendNotice => 'Enviar aviso ao grupo';

  @override
  String get dashNoStats => 'Sem estatísticas';

  @override
  String get dashStatTotal => 'Total de inscritos';

  @override
  String dashStatTotalWithCompanions(int count) {
    return 'Inscritos · mais $count acompanhantes';
  }

  @override
  String get dashStatSubmitted => 'Concluídos';

  @override
  String get dashStatFoodRestriction => 'Restrições alimentares';

  @override
  String get dashStatPendingPayment => 'Pagamento pendente';

  @override
  String get dashStatArrival => 'Voos de chegada';

  @override
  String get dashStatConfirmedPayment => 'Pagamento confirmado';

  @override
  String get dashPaymentPending => 'Aguardando confirmação';

  @override
  String get dashStatusDone => 'Concluído';

  @override
  String get dashStatusInProgress => 'Em andamento';

  @override
  String get pcTitle => 'Programa criado';

  @override
  String get pcHeading => 'Seu programa foi criado!';

  @override
  String get pcShareUuid => 'Compartilhe o UUID abaixo com os participantes';

  @override
  String get pcCopy => 'Copiar';

  @override
  String get pcCopied => 'UUID copiado';

  @override
  String get pcInfo =>
      'Os participantes podem se inscrever informando este UUID no aplicativo.';

  @override
  String get pcGoDashboard => 'Ir para o painel';

  @override
  String get pcGoHome => 'Início';

  @override
  String get cpProgramType => 'Tipo de programa';

  @override
  String get cpTypeLocal => 'Retiro local';

  @override
  String get cpTypeInternational => 'Retiro internacional';

  @override
  String get cpLocalNote =>
      'Retiro local: as seções de voo e passeio são desativadas automaticamente';

  @override
  String get cpBasicInfo => 'Informações básicas';

  @override
  String get cpNameLabel => 'Nome do programa *';

  @override
  String get cpNameHint => 'ex.: Retiro de Verão 2025';

  @override
  String get cpNameRequired => 'Digite o nome do programa';

  @override
  String get cpLocationLabel => 'Local *';

  @override
  String get cpLocationHint => 'ex.: Centro de Convenções de Jeju';

  @override
  String get cpLocationRequired => 'Digite o local';

  @override
  String get cpStartDate => 'Selecionar data de início';

  @override
  String get cpEndDate => 'Selecionar data de término';

  @override
  String get cpPeriod => 'Selecionar período (início ~ fim)';

  @override
  String get cpHostCountry => 'País anfitrião';

  @override
  String get cpHostCountryHint => 'Busque e selecione um país';

  @override
  String get cpHostCountryHelp =>
      'Participantes que moram no país anfitrião não precisam informar voo';

  @override
  String get cpImmigrationInfo => 'Informações de imigração';

  @override
  String get cpImmigrationDesc =>
      'Informações que os participantes podem mostrar ao agente de imigração na chegada (opcional)';

  @override
  String get cpNearestAirport => 'Aeroporto mais próximo';

  @override
  String get cpAirportHint => 'ex.: Aeroporto Intl. de Incheon (ICN)';

  @override
  String get cpContacts => 'Contatos no local (2)';

  @override
  String get cpName1 => 'Nome 1';

  @override
  String get cpName1Hint => 'João Silva';

  @override
  String get cpPhone1 => 'Telefone 1';

  @override
  String get cpName2 => 'Nome 2';

  @override
  String get cpName2Hint => 'Maria Souza';

  @override
  String get cpPhone2 => 'Telefone 2';

  @override
  String get cpSectionsTitle => 'Ativar seções da inscrição';

  @override
  String get cpSectionsDesc => 'Escolha quais itens os participantes verão';

  @override
  String get cpSecVolunteer =>
      'Recursos de apoio ao programa (instrumentos, tradução etc.)';

  @override
  String get cpSpecialOptions => 'Programas especiais / opções de passeio';

  @override
  String get cpOptionsDesc =>
      'Defina um custo por opção para que os participantes possam escolher';

  @override
  String cpOptionCost(String value) {
    return 'Custo: $value';
  }

  @override
  String get cpOptionName => 'Nome da opção';

  @override
  String get cpOptionNameHint => 'Passeio Jeju Roteiro A';

  @override
  String get cpOptionCostLabel => 'Custo';

  @override
  String get cpCreateButton => 'Criar programa (gerar UUID)';

  @override
  String get cpDupTitle => 'O programa já existe';

  @override
  String get cpDupBody =>
      'Já existe um programa com o mesmo nome e data de início.\nIr para a tela de UUID do programa existente?';

  @override
  String get cpDupGoExisting => 'Ir para o programa existente';

  @override
  String cpCreateFailed(String error) {
    return 'Falha ao criar o programa: $error';
  }

  @override
  String get epSaved => 'Configurações salvas';

  @override
  String get epNotFound => 'Programa não encontrado';

  @override
  String get epTourLocked =>
      'O retiro já começou, então as opções de passeio não podem ser editadas';

  @override
  String epOptionContact(String value) {
    return 'Responsável: $value';
  }

  @override
  String get epAddOption => 'Adicionar opção';

  @override
  String get epEditOption => 'Editar opção';

  @override
  String get epSaveChanges => 'Salvar alterações';

  @override
  String get epOptionNameReq => 'Nome da opção *';

  @override
  String get epOptionCostNum => 'Custo (número)';

  @override
  String get epOptionContactName => 'Nome do responsável';

  @override
  String get epOptionDesc => 'Descrição (opcional)';

  @override
  String get epPickDate => 'Selecionar data';

  @override
  String epPhotos(int count) {
    return 'Fotos ($count/6)';
  }

  @override
  String get epPhotoUrlTitle => 'Adicionar URL da foto';

  @override
  String get epPhotoUrlLabel => 'URL da imagem';

  @override
  String get epCapacity => 'Vagas';

  @override
  String get epSignupDeadline => 'Prazo de inscrição';

  @override
  String get epBrochureUrl => 'Link do folheto';

  @override
  String get epVideoUrl => 'Link do vídeo de apresentação';

  @override
  String get tourCapacityLabel => 'Vagas restantes';

  @override
  String tourRemaining(int remaining, int capacity) {
    return '$remaining / $capacity';
  }

  @override
  String get tourFull => 'Esgotado';

  @override
  String get tourClosed => 'Encerrado';

  @override
  String tourDeadline(String date) {
    return 'Prazo: $date';
  }

  @override
  String get linkCopied => 'Link copiado';

  @override
  String get blTitle => 'Registrar-se como líder';

  @override
  String get blInfo =>
      'Registrar-se como líder permite criar programas de retiro e gerenciar participantes.';

  @override
  String get blLoginAccount => 'Conta conectada';

  @override
  String get blLeaderName => 'Nome do líder *';

  @override
  String get blLeaderNameHint => 'Nome que os participantes verão';

  @override
  String get blRegisterButton => 'Registrar e criar um evento';

  @override
  String blLeaderRegFailed(String error) {
    return 'Falha ao registrar o líder: $error';
  }

  @override
  String get sosTitle => 'SOS de emergência';

  @override
  String get sosHealth => '🚑 Emergência médica/de saúde';

  @override
  String get sosSafety => '🆘 Ameaça à segurança pessoal';

  @override
  String get sosLost => '🗺️ Estou perdido';

  @override
  String get sosGpsOff => 'O GPS está desligado. Ative-o nas configurações.';

  @override
  String get sosPermDenied =>
      'Permissão de localização negada. Enviando SOS sem localização.';

  @override
  String sosLocationError(String error) {
    return 'Não foi possível obter a localização: $error';
  }

  @override
  String get sosSentTitle => 'SOS enviado';

  @override
  String get sosSentMsg =>
      'Um alerta de emergência foi enviado aos organizadores.\nAguarde um momento.';

  @override
  String sosSendFailed(String error) {
    return 'Falha ao enviar: $error';
  }

  @override
  String get sosBanner =>
      'Um alerta é enviado aos organizadores imediatamente.\nUse somente em emergência.';

  @override
  String get sosSelectType => 'Selecione o tipo de situação';

  @override
  String get sosMessageLabel => 'Mensagem adicional (opcional)';

  @override
  String get sosMessageHint => 'Descreva brevemente sua situação';

  @override
  String sosGpsConfirmed(String value) {
    return 'Localização GPS confirmada $value';
  }

  @override
  String get sosGpsChecking => 'Verificando a localização GPS...';

  @override
  String get sosSending => 'Enviando...';

  @override
  String get sosSend => 'Enviar SOS';

  @override
  String get sosFabConfirm =>
      'Enviar um alerta de emergência aos organizadores?';

  @override
  String schLoadFailed(String error) {
    return 'Falha ao carregar a programação: $error';
  }

  @override
  String get schAddTitle => 'Adicionar evento';

  @override
  String get schTitleLabel => 'Título *';

  @override
  String get schTitleHint => 'Culto de abertura';

  @override
  String get schDescLabel => 'Descrição (opcional)';

  @override
  String get schPickTime => 'Selecionar horário';

  @override
  String get schTimezone => 'Fuso horário';

  @override
  String get schTzAuto => 'Definido automaticamente pelo fuso do seu aparelho';

  @override
  String get schTzReset => 'Voltar ao fuso do aparelho';

  @override
  String get schAllRequired => 'Informe título, data e horário';

  @override
  String schAddFailed(String error) {
    return 'Falha ao adicionar: $error';
  }

  @override
  String get schTzChangeTitle => 'Alterar fuso horário';

  @override
  String get schTzUseDevice => 'Usar o fuso do meu aparelho';

  @override
  String get schTzExamples =>
      'ex.: Asia/Seoul, America/Sao_Paulo, Europe/London';

  @override
  String schTzChangeFailed(String error) {
    return 'Falha ao alterar o fuso horário: $error';
  }

  @override
  String get schDeleteTitle => 'Excluir evento';

  @override
  String get schDeleteConfirm => 'Excluir este evento?';

  @override
  String schDeleteFailed(String error) {
    return 'Falha ao excluir: $error';
  }

  @override
  String get schEmpty => 'Nenhum evento programado';

  @override
  String get immTitle => 'Cartão de imigração';

  @override
  String get immFullscreenTooltip => 'Tela cheia (mostrar ao agente)';

  @override
  String get immNotFound => 'Informações do programa não encontradas.';

  @override
  String get immBanner =>
      'Toque no botão de tela cheia no canto superior direito para mostrar ao agente.';

  @override
  String get immCardPurpose => 'PURPOSE OF VISIT / Motivo da viagem';

  @override
  String get immCardConference =>
      'Religious Conference / Conferência religiosa';

  @override
  String get immCardVenue => 'VENUE / Local';

  @override
  String get immCardDate => 'DATE / Data';

  @override
  String get immCardAirport => 'NEAREST AIRPORT / Aeroporto mais próximo';

  @override
  String get immCardContact => 'ON-SITE CONTACT / Contato no local';

  @override
  String get immCardFooter =>
      'I am attending the above religious conference as a participant.\nParticipo da conferência religiosa acima como participante.';

  @override
  String get immExitHint =>
      'Tap anywhere to exit fullscreen\nToque em qualquer lugar para sair da tela cheia';

  @override
  String setupRoomsMade(int count) {
    return 'Quartos criados · $count';
  }

  @override
  String get setupRoomsEmpty =>
      'Ainda não há quartos.\nUse o botão no canto inferior direito para criá-los em lote.';

  @override
  String get setupBulkAddRooms => 'Criar quartos em lote';

  @override
  String setupRoomsAdded(int count) {
    return '$count quartos criados';
  }

  @override
  String get setupReconcileTitle => 'Inscritos x capacidade';

  @override
  String get setupMale => 'Homens';

  @override
  String get setupFemale => 'Mulheres';

  @override
  String setupMixedSeats(int count) {
    return 'Quartos de casal/família: $count vagas (distribuídas por família)';
  }

  @override
  String setupRegVsSeats(int regs, int seats) {
    return 'Inscritos $regs · Capacidade $seats';
  }

  @override
  String setupSeatShortage(int count) {
    return 'Faltam $count vagas';
  }

  @override
  String setupRoomCapacity(int count) {
    return '$count pessoas';
  }

  @override
  String get setupCouple => 'Quarto de casal';

  @override
  String get setupCoupleSub => '2 pessoas · misto';

  @override
  String get setupFamily => 'Quarto de família';

  @override
  String get setupFamilySub => '3–4 pessoas · misto';

  @override
  String get setupDorm => 'Quarto coletivo';

  @override
  String get setupDormSub => '5+ · um só sexo';

  @override
  String get setupMixed => 'Família (misto)';

  @override
  String get setupRoomType => 'Tipo de quarto';

  @override
  String get setupNameRule => 'Padrão de nome';

  @override
  String get setupNameRuleHint => 'ex.: 3A 3##';

  @override
  String get setupStartNum => 'Início nº';

  @override
  String get setupCount => 'Quantidade';

  @override
  String get setupCapacity => 'Capacidade';

  @override
  String get setupFloor => 'Andar (opcional)';

  @override
  String get setupMixedNotAllowed => 'Misto não permitido';

  @override
  String get setupFamilyAuto => 'Unidade familiar (mista) — automático';

  @override
  String get setupBulkValidation =>
      'Confira o padrão de nome, a quantidade e a capacidade';

  @override
  String setupGroupsMade(int count) {
    return 'Grupos criados · $count';
  }

  @override
  String get setupGroupsEmpty =>
      'Ainda não há grupos.\nUse o botão no canto inferior direito para criá-los.';

  @override
  String get setupMakeGroups => 'Criar grupos';

  @override
  String get setupMakeGroupsPrompt =>
      'Quantos grupos? (Grupo 1, Grupo 2 … criados automaticamente)';

  @override
  String get setupGroupCount => 'Número de grupos';

  @override
  String get setupGroupCountSuffix => '';

  @override
  String get setupMake => 'Criar';

  @override
  String setupGroupsCreated(int count) {
    return '$count grupos criados';
  }

  @override
  String get setupMakeGroupsFirst => 'Crie os grupos primeiro';

  @override
  String setupEvenPerGroup(int count) {
    return 'Cerca de $count por grupo, equilibrado';
  }

  @override
  String setupUnevenPerGroup(int remCount, int bigger, int base) {
    return '$remCount grupos ficam com $bigger, os demais com $base';
  }

  @override
  String get setupGroupSummary => 'Resumo dos grupos';

  @override
  String setupRegAndGroups(int total, int groups) {
    return '$total inscritos · $groups grupos';
  }

  @override
  String setupBalancePreview(String preview) {
    return 'Com equilíbrio de idade/sexo — $preview';
  }

  @override
  String setupLeaderless(int count) {
    return '$count sem líder';
  }

  @override
  String get setupNoPassageLocation => 'Sem passagem/local';

  @override
  String get setupNoLeader => 'Sem líder';

  @override
  String get setupEditGroupMenu => 'Editar líder/passagem/local';

  @override
  String setupEditGroupTitle(String name) {
    return 'Editar $name';
  }

  @override
  String get setupGroupName => 'Nome do grupo';

  @override
  String get setupLeaderName => 'Nome do líder (pastor)';

  @override
  String get setupLeaderPhone => 'Telefone do líder';

  @override
  String get setupPassage => 'Passagem (ex.: João 10)';

  @override
  String get setupLocation => 'Local do encontro';

  @override
  String get expColNo => 'N.º';

  @override
  String get expArrFlight => 'Voo de chegada';

  @override
  String get expArrTime => 'Data/hora de chegada';

  @override
  String get expDepFlight => 'Voo de volta';

  @override
  String get expDepTime => 'Data/hora de saída';

  @override
  String get expOptions => 'Opções escolhidas';

  @override
  String get expTotalCost => 'Custo total';

  @override
  String get expPaymentStatus => 'Situação do pagamento';

  @override
  String get expSubmittedCol => 'Inscrição concluída';

  @override
  String get expUnregistered => 'Não inscrito';

  @override
  String get expIncomplete => 'Incompleto';

  @override
  String get expRoster => 'Lista de participantes';

  @override
  String get regStepCompanion => 'Acompanhantes';

  @override
  String get regStepBuddy => 'Pedidos de companhia';

  @override
  String get buddyTitle => 'Pessoas com quem você quer ficar';

  @override
  String get buddyDesc =>
      'Ao escolher alguém, um pedido é enviado. Só vale quando a pessoa aceita.';

  @override
  String get buddyRoommateSection => 'Pedidos de colega de quarto';

  @override
  String get buddyGroupSection => 'Pedidos de grupo de estudo';

  @override
  String get buddySearchHint => 'Busque por nome ou nome bíblico…';

  @override
  String get buddySendRoommate => 'Pedir como colega de quarto';

  @override
  String get buddySendGroup => 'Pedir o mesmo grupo';

  @override
  String get buddySentSection => 'Pedidos que você enviou';

  @override
  String get buddyReceivedSection => 'Pedidos que você recebeu';

  @override
  String get buddyStatusPending => 'Pendente';

  @override
  String get buddyStatusAccepted => 'Aceito';

  @override
  String get buddyStatusDeclined => 'Recusado';

  @override
  String get buddyAccept => 'Aceitar';

  @override
  String get buddyDecline => 'Recusar';

  @override
  String get buddyKindRoommate => 'Colega de quarto';

  @override
  String get buddyKindGroup => 'Grupo';

  @override
  String get buddyReqSent => 'Pedido enviado';

  @override
  String get buddyRoommateSameGenderNote =>
      'Pedidos de colega de quarto só podem ser enviados a pessoas do mesmo sexo ou à família que viaja com você.';

  @override
  String get buddyReceivedEmpty => 'Nenhum pedido recebido';

  @override
  String get buddyNoCandidates =>
      'Ainda não há outros participantes para escolher';

  @override
  String buddyRequestLine(String kind) {
    return 'Pedido de $kind';
  }

  @override
  String get companionTitle => 'Acompanhantes (casal/família)';

  @override
  String get companionDesc =>
      'Se vier com cônjuge ou família, adicione aqui. Cada um conta para o número de vagas e para o transporte.';

  @override
  String get companionAdd => 'Adicionar acompanhante';

  @override
  String get companionEmpty => 'Deixe vazio se você vem sozinho.';

  @override
  String get companionLanguage => 'Idioma';

  @override
  String get companionSameFlight => 'Mesmo voo que o meu';

  @override
  String get companionArrivalFlightNo => 'Voo de chegada do acompanhante';

  @override
  String get companionDepartureFlightNo => 'Voo de volta do acompanhante';

  @override
  String get companionNeedsPickup => 'Precisa de transporte';

  @override
  String companionCount(int count) {
    return '$count acompanhante(s)';
  }

  @override
  String get companionAddTitle => 'Adicionar acompanhante';

  @override
  String get companionEditTitle => 'Editar acompanhante';

  @override
  String get asnTitle => 'Distribuição';

  @override
  String get asnAutoAssign => 'Distribuir automaticamente';

  @override
  String asnAutoRoomsDone(int count) {
    return 'Quartos distribuídos — $count alocados';
  }

  @override
  String asnAutoGroupsDone(int count) {
    return 'Grupos distribuídos — $count alocados';
  }

  @override
  String asnUnplaced(int count) {
    return '$count não puderam ser alocados';
  }

  @override
  String get asnUnassigned => 'Sem distribuição';

  @override
  String asnUnassignedCount(int count) {
    return '$count sem distribuição';
  }

  @override
  String get asnPickRoom => 'Escolher quarto';

  @override
  String get asnPickGroup => 'Escolher grupo';

  @override
  String get asnNoRooms => 'Crie os quartos em Preparação primeiro';

  @override
  String get asnNoGroups => 'Crie os grupos em Preparação primeiro';

  @override
  String get asnAllAssigned => 'Todos foram distribuídos';

  @override
  String get dashAssignSubtitle =>
      'Distribua quartos e grupos de estudo bíblico';

  @override
  String get dashDispatchSubtitle =>
      'Lista de motoristas e distribuição automática das vans';

  @override
  String get dspTitle => 'Transporte';

  @override
  String get dspTabArrival => 'Busca na chegada';

  @override
  String get dspTabDeparture => 'Leva na volta';

  @override
  String get dspAddVan => 'Adicionar van';

  @override
  String get dspAutoDispatch => 'Distribuir automaticamente';

  @override
  String get dspNoRuns => 'Cadastre primeiro uma van (motorista e capacidade)';

  @override
  String dspAutoDone(int assigned, int unassigned) {
    return '$assigned alocados · $unassigned sem van';
  }

  @override
  String dspUnassignedCount(int count) {
    return 'Sem van $count';
  }

  @override
  String get dspAllAssigned => 'Todos alocados';

  @override
  String get dspPickVan => 'Escolher van';

  @override
  String get dspDriverUnset => 'Sem motorista';

  @override
  String get dspNewVan => 'Nova van';

  @override
  String get dspEditVan => 'Editar van';

  @override
  String get dspAirport => 'Aeroporto';

  @override
  String get dspVehicle => 'Veículo';

  @override
  String get dspDriverName => 'Nome do motorista';

  @override
  String get dspDriverPhone => 'Telefone do motorista';

  @override
  String get dspCapacityLabel => 'Capacidade';

  @override
  String get dspMeetPoint => 'Ponto de encontro';

  @override
  String get dspDeleteVan => 'Excluir van';

  @override
  String get mtrTitle => 'Meu transporte';

  @override
  String get mtrArrival => 'Busca na chegada';

  @override
  String get mtrDeparture => 'Leva na volta';

  @override
  String mtrArrivalRoute(String airport) {
    return '$airport → Local do retiro';
  }

  @override
  String mtrDepartureRoute(String airport) {
    return 'Local do retiro → $airport';
  }

  @override
  String get mtrPending => 'O transporte será organizado em breve';

  @override
  String get mtrAssigned => 'Alocado';

  @override
  String get mtrPendingBadge => 'Pendente';

  @override
  String get mtrVehicle => 'Veículo';

  @override
  String get mtrDriver => 'Motorista';

  @override
  String get mtrCoPassengers => 'Com';

  @override
  String get mtrMeetPoint => 'Ponto de encontro';

  @override
  String get mtrSelfDrive => 'Vou por conta própria';

  @override
  String get mtrSelfDriveDesc => 'Desative se não precisar de transporte';

  @override
  String get mtrHostCountryTitle =>
      'Você não entra na lista de transporte do aeroporto';

  @override
  String get mtrHostCountryDesc =>
      'Você participa desde o país anfitrião, então não está na lista de transporte do aeroporto.';

  @override
  String get rdyTitle => 'Situação da preparação';

  @override
  String get rdySubtitle => 'O que está travado e com quem falar';

  @override
  String get rdySectionItems => 'Itens de preparação';

  @override
  String get rdySectionCohorts => 'Participantes do país e do exterior';

  @override
  String get rdySectionBlocked => 'Pessoas para contatar';

  @override
  String get rdyLodging => 'Hospedagem';

  @override
  String get rdyTransport => 'Vans de transporte';

  @override
  String get rdyFlights => 'Voos não informados';

  @override
  String get rdyMeals => 'Refeições';

  @override
  String get rdyPayment => 'Taxas';

  @override
  String get rdyRoles => 'Cargos na igreja';

  @override
  String get rdyDomestic => 'Do país anfitrião';

  @override
  String get rdyOverseas => 'Do exterior';

  @override
  String get rdySkipped => 'Dispensado';

  @override
  String get rdyUnspecified => 'Não informado';

  @override
  String get rdyStuckPersonal => 'Dados pessoais';

  @override
  String get rdyStuckMeals => 'Refeições';

  @override
  String get rdyStuckFlight => 'Voo';

  @override
  String get rdyStuckLodging => 'Hospedagem';

  @override
  String get rdyStuckPayment => 'Taxas';

  @override
  String get rdyStatusOk => 'Em dia';

  @override
  String get rdyStatusWarn => 'Atenção';

  @override
  String get rdyStatusStop => 'Insuficiente';

  @override
  String get rdyStatusIdle => 'Não configurado';

  @override
  String get rdyNoBlocked => 'Está todo mundo em dia';

  @override
  String get rdyRolesUnreliable => 'Mais da metade está sem cargo registrado';

  @override
  String get rdyOpenCard => 'Ver situação da preparação';

  @override
  String get rdyOpenCardSub =>
      'O que está travado e com quem falar, de relance';

  @override
  String get privacyTitle => 'Como usamos seus dados';

  @override
  String get privacySummary =>
      'O que você informa aqui é usado apenas para organizar o retiro.';

  @override
  String get privacyWhatTitle => 'O que coletamos';

  @override
  String get privacyWhat =>
      'Nome, nome bíblico, sexo, idade, país de residência e sede; dados do voo; restrições alimentares; condições de saúde; preferência de colega de quarto; situação do pagamento. Se você usar o SOS, sua localização naquele momento também é enviada.';

  @override
  String get privacyWhyTitle => 'Para quê';

  @override
  String get privacyWhy =>
      'Para distribuir quartos e grupos, organizar o transporte do aeroporto, preparar as refeições e atender emergências. Nada além disso.';

  @override
  String get privacyWhoTitle => 'Quem pode ver';

  @override
  String get privacyWho =>
      'Os organizadores do retiro. Os outros participantes veem apenas o que você compartilha pelo QR — seu versículo, seus motivos de oração e os contatos que você ativar. As informações de saúde nunca são compartilhadas com participantes; não aparecem nas listas, um organizador as abre por pessoa quando é necessário, e esse acesso fica registrado.';

  @override
  String get privacyWhereTitle => 'Onde ficam guardados';

  @override
  String get privacyWhere =>
      'Os dados ficam em um banco de dados na nuvem localizado nos Estados Unidos. Isso significa que eles saem do seu país de residência.';

  @override
  String get privacyKeepTitle => 'Por quanto tempo';

  @override
  String get privacyKeep =>
      'Guardados por até um ano após o fim do retiro e depois excluídos.';

  @override
  String get privacyRightsTitle => 'Suas opções';

  @override
  String get privacyRights =>
      'Você pode alterar o que informou a qualquer momento. No compartilhamento por QR, você pode desativar cada item, cortar quem salvou seu cartão ou criar um QR novo para que os códigos antigos parem de funcionar. Para excluir seus dados, peça a um organizador.';

  @override
  String get privacyAgree => 'Li estas informações';

  @override
  String get privacyMore => 'Ver mais';

  @override
  String get privacyLess => 'Ver menos';

  @override
  String get regStepFee => 'Taxa';

  @override
  String get feePrompt => 'Escolha um nível de taxa.';

  @override
  String get feeTierBasic => 'Padrão';

  @override
  String get feeTierPremium => 'Premium';

  @override
  String get feeNotSet => 'A taxa ainda não foi definida.';

  @override
  String get discountTitle => 'Pedido de desconto';

  @override
  String get discountPrompt =>
      'Se alguma destas situações for a sua, escolha-a.';

  @override
  String get discountNone => 'Sem pedido de desconto';

  @override
  String get discountReasonLabel => 'Observação (opcional)';

  @override
  String get discountReasonHint => 'Algo que os organizadores precisem saber';

  @override
  String get discountStatusPending => 'Aguardando a análise dos organizadores.';

  @override
  String discountStatusApproved(String amount) {
    return 'Aprovado — $amount de desconto';
  }

  @override
  String get discountStatusRejected => 'Não aprovado.';

  @override
  String discountAdminNote(String note) {
    return 'Observação do organizador: $note';
  }

  @override
  String get cohortSection => 'Equipes de estudo bíblico';

  @override
  String get cohortHint =>
      'As equipes são divididas primeiro por idioma e depois por idade. Adulto 20+ · Junior até 19.';

  @override
  String get cohortMinSize => 'Tamanho mínimo da equipe';

  @override
  String get cohortKeep => 'Deixar como está';

  @override
  String get cohortKeepSub =>
      'Se nenhuma equipe servir, ficam sem equipe para você decidir';

  @override
  String get cohortAbsorb => 'Passar para a equipe Adulto do mesmo idioma';

  @override
  String get cohortAbsorbSub => 'Dá prioridade ao idioma que eles compartilham';

  @override
  String get cohortMerge => 'Juntar com a mesma faixa etária de outro idioma';

  @override
  String get cohortMergeSub => 'Dá prioridade a ficar com gente da mesma idade';

  @override
  String get studyLangTitle => 'Em que idioma você quer estudar a Bíblia?';

  @override
  String get studyLangBody =>
      'As equipes de estudo bíblico são formadas por este idioma.';

  @override
  String get studyLangNote => 'Você pode mudar isso depois, na sua inscrição.';

  @override
  String get regStepStudyLang => 'Estudo bíblico';

  @override
  String get discountNoOptions =>
      'Este retiro não oferece pedidos de desconto.';

  @override
  String discountDomesticOnly(String country) {
    return 'Só podem pedir desconto os participantes que vêm de $country.';
  }

  @override
  String get cpFeeSection => 'Taxa';

  @override
  String get cpFeeBasic => 'Taxa padrão';

  @override
  String get cpFeePremium => 'Taxa premium';

  @override
  String get cpFeeBasicDesc => 'O que a taxa padrão inclui';

  @override
  String get cpFeePremiumDesc => 'O que a taxa premium inclui';

  @override
  String get cpFeeHint => 'Deixe vazio se você não oferece esse nível.';

  @override
  String get cpFeeInvalid => 'Digite um número igual ou maior que 0.';

  @override
  String get cpDiscountSection => 'Opções de desconto';

  @override
  String get cpDiscountHint =>
      'Motivos que os participantes podem escolher ao pedir desconto — por exemplo, \"Participo só um dia\".';

  @override
  String get cpDiscountLabel => 'Texto que os participantes verão';

  @override
  String get cpDiscountAmount => 'Valor do desconto (opcional)';

  @override
  String get cpDiscountAmountHint => 'Deixe vazio para decidir caso a caso.';

  @override
  String get cpDiscountAdd => 'Adicionar opção de desconto';

  @override
  String get cpDiscountRemove => 'Remover';

  @override
  String get cpDiscountEmpty => 'Ainda não há opções de desconto.';

  @override
  String get adDiscountTitle => 'Pedidos de desconto';

  @override
  String get adDiscountNone => 'Nenhum pedido de desconto.';

  @override
  String get adDiscountApprove => 'Aprovar';

  @override
  String get adDiscountReject => 'Recusar';

  @override
  String get adDiscountAmount => 'Valor do desconto';

  @override
  String get adDiscountNote => 'Observação (opcional)';

  @override
  String get adDiscountAmountReq => 'É preciso informar um valor para aprovar.';

  @override
  String get adDiscountSaved => 'Salvo.';

  @override
  String get adDiscountPending => 'Pendente';

  @override
  String get adDiscountApproved => 'Aprovado';

  @override
  String get adDiscountRejected => 'Recusado';

  @override
  String get myProgramsTitle => 'Meus retiros';

  @override
  String get myProgramsEmpty =>
      'Você ainda não criou nenhum retiro.\nUse o botão abaixo para criar um.';

  @override
  String get myProgramsEdit => 'Editar';

  @override
  String myProgramsRegistered(int count) {
    return '$count inscritos';
  }

  @override
  String get cpCurrency => 'Moeda';

  @override
  String get cpCurrencyHint =>
      'Todos os participantes deste retiro veem os valores nesta moeda. Não há conversão de câmbio.';

  @override
  String cpCurrencyFixed(String code) {
    return 'Retiros internacionais são cobrados em $code. Os participantes vêm de vários países, então a moeda é a mesma para todos.';
  }

  @override
  String get flightNotBookedYet => 'Ainda não comprei minha passagem';

  @override
  String get flightNotBookedYetHint =>
      'Informe apenas a data prevista. Você pode acrescentar o voo depois.';

  @override
  String get flightEstimatedNotice =>
      'Isto fica registrado como previsão, não como voo confirmado. Volte e informe o voo assim que comprar.';

  @override
  String get expFlightEstimated => '(previsão — sem passagem)';

  @override
  String get buddyFamilyTitle => 'Vocês viajam juntos?';

  @override
  String get buddyFamilyBody =>
      'Esta pessoa é de outro sexo. Por padrão os quartos são do mesmo sexo; só podem dividir se forem família viajando junta (cônjuge, pai e filho e assim por diante). A pessoa também precisa aceitar.';

  @override
  String get buddyFamilyConfirm => 'Sim, somos família';

  @override
  String get myProgramsDelete => 'Excluir';

  @override
  String get myProgramsDeleteTitle => 'Excluir este retiro?';

  @override
  String myProgramsDeleteBody(String name) {
    return '\"$name\" deixará de aparecer para todos. As inscrições e distribuições são mantidas — peça a um administrador se precisar recuperá-lo.';
  }

  @override
  String myProgramsDeleteHasRegistrations(int count) {
    return '$count pessoas já se inscreveram. Digite o nome do retiro para confirmar.';
  }

  @override
  String get myProgramsDeleteTypeName => 'Nome do retiro';

  @override
  String get myProgramsDeleted => 'Excluído.';

  @override
  String get mealsTitle => 'Restrições alimentares';

  @override
  String get mealsSubtitle => 'Quem não pode comer o quê — para a cozinha';

  @override
  String get mealsEmpty => 'Ninguém informou restrição alimentar.';

  @override
  String get mealsRestriction => 'Não pode comer · observações';

  @override
  String get mealsSkipsBreakfast => 'não toma café da manhã';

  @override
  String mealsSummary(int restricted, int total) {
    return '$restricted de $total participantes';
  }

  @override
  String mealsPdfSummary(int restricted, int total) {
    return '$restricted de $total participantes inscritos informaram restrição alimentar.';
  }

  @override
  String get mealsPdfNote =>
      'Compilado a partir do que cada participante escreveu. Confirme com a pessoa antes de supor que uma alergia é leve.';

  @override
  String get mealsDownloadPdf => 'Baixar PDF';

  @override
  String get mealsHint => 'Toque duas vezes para ver quem não pode comer o quê';

  @override
  String get mealsNotSubmitted => 'não enviado';

  @override
  String mealsDownloadFailed(String detail) {
    return 'Não foi possível salvar o PDF: $detail';
  }

  @override
  String get regStepHotel => 'Hotel';

  @override
  String get hotelTitle => 'Você fica antes ou depois?';

  @override
  String get hotelBody =>
      'Se chegar antes ou ficar depois do passeio, você vai precisar de hotel. Escolha o nível e quantas noites.';

  @override
  String get hotelNoOptions =>
      'Os organizadores ainda não definiram os níveis de hotel. Você pode voltar aqui mais tarde.';

  @override
  String get hotelNone => 'Não preciso de hotel';

  @override
  String hotelPerNight(String amount) {
    return '$amount / noite';
  }

  @override
  String get hotelPriceTbd => 'A definir';

  @override
  String get hotelNightsBefore => 'Noites antes do retiro';

  @override
  String get hotelNightsAfter => 'Noites depois do passeio';

  @override
  String hotelNightsCount(int count) {
    return '$count';
  }

  @override
  String get hotelEstimate => 'Custo estimado do hotel';

  @override
  String get hotelNotInFee =>
      'Não está incluído na taxa do retiro. O pagamento é feito à parte.';

  @override
  String get hotelBeforeSelf =>
      'Antes do retiro, eu mesmo cuido da hospedagem (Airbnb etc.)';

  @override
  String hotelSelfNote(int nights) {
    return 'Não cobramos hospedagem por essas $nights noite(s).';
  }

  @override
  String hotelBeforeSelfSummary(int nights) {
    return '$nights noite(s) antes por conta própria · sem cobrança de hospedagem';
  }

  @override
  String rosterHotelBeforeSelf(int n) {
    return '$n antes: por conta própria';
  }

  @override
  String get hotelAfterSelf =>
      'Depois do retiro, eu mesmo cuido da hospedagem (Airbnb etc.)';

  @override
  String hotelAfterSelfSummary(int nights) {
    return '$nights noite(s) depois por conta própria · sem cobrança de hospedagem';
  }

  @override
  String rosterHotelAfterSelf(int n) {
    return '$n depois: por conta própria';
  }

  @override
  String get hotelSectionTitle => 'Níveis de hotel (antes / depois)';

  @override
  String get hotelSectionHelp =>
      'Só os participantes que vêm do exterior veem isto. Eles escolhem o nível e a quantidade de noites.';

  @override
  String get hotelLevelKo => 'Nível (coreano)';

  @override
  String get hotelLevelEn => 'Nível (inglês)';

  @override
  String get hotelLevelEs => 'Nível (espanhol)';

  @override
  String get hotelPricePerNightLabel => 'Preço por noite';

  @override
  String get hotelAddLevel => 'Adicionar nível';

  @override
  String get hotelNoLevelsYet => 'Nenhum nível adicionado ainda';

  @override
  String get summarySectionHotel => 'Hotel antes / depois';

  @override
  String summaryHotelNights(int before, int after) {
    return '$before antes · $after depois';
  }

  @override
  String hotelComputed(int before, int after) {
    return 'Você precisa de $before noite(s) antes do retiro e $after noite(s) depois.';
  }

  @override
  String hotelComputedBeforeOnly(int before) {
    return 'Você precisa de $before noite(s) antes do retiro. Não deu para calcular as noites depois — falta o voo de volta.';
  }

  @override
  String hotelComputedAfterOnly(int after) {
    return 'Você precisa de $after noite(s) depois. Não deu para calcular as noites antes — falta o voo de chegada.';
  }

  @override
  String get hotelComputedNone =>
      'Seus voos chegam e saem dentro do período do retiro, então você não precisa de hotel.';

  @override
  String get hotelNoFlightYet =>
      'Informe seus voos e calcularemos de quantas noites você precisa. Você também pode definir abaixo.';

  @override
  String get hotelPickPrompt => 'Escolha a opção que você prefere:';

  @override
  String get hotelAdjustHint =>
      'Calculado com seus voos e as datas do retiro. Corrija abaixo se não bater.';

  @override
  String get hotelRecalc => 'Recalcular pelos meus voos';

  @override
  String get pcInviteLink => 'Link de convite';

  @override
  String get pcInviteLinkHelp =>
      'Envie isto no lugar do UUID. Ao abrir, a pessoa entra direto neste retiro — sem digitar código nenhum.';

  @override
  String get pcCopyLink => 'Copiar link';

  @override
  String get pcLinkCopied => 'Link de convite copiado';

  @override
  String get tgSectionTitle => 'Avisos pelo Telegram';

  @override
  String get tgSectionHelp =>
      'As novas inscrições e alterações deste retiro são enviadas para o seu Telegram. Deixe vazio para usar o bot padrão.';

  @override
  String get tgBotToken => 'Token do bot';

  @override
  String get tgBotTokenHint => '123456789:AA…  (do @BotFather)';

  @override
  String get tgChatId => 'ID do chat';

  @override
  String get tgChatIdHint => 'ex.: -1001234567890 (grupo) ou seu ID de usuário';

  @override
  String get tgConfigured => 'Este retiro já tem um bot configurado';

  @override
  String get tgTokenHidden =>
      'O token salvo não é mostrado de novo. Deixe vazio para mantê-lo; digite um novo para substituir.';

  @override
  String get tgClearToken => 'Remover o bot';

  @override
  String get tgInvalidToken =>
      'Isso não parece um token de bot (ex.: 123456789:AA…)';

  @override
  String get tgHowTo =>
      'No Telegram, fale com o @BotFather → /newbot → copie o token. Adicione o bot ao seu grupo e use o ID desse grupo.';

  @override
  String get hotelLevelPt => 'Nível (português)';

  @override
  String get libTitle => 'Biblioteca';

  @override
  String get libSubtitle =>
      'Materiais compartilhados no retiro — abra quando quiser';

  @override
  String get libEmpty => 'Ainda não há materiais.';

  @override
  String get libEmptyAdmin =>
      'Ainda não há materiais. Use o botão abaixo para adicionar um PDF.';

  @override
  String get libOpen => 'Abrir';

  @override
  String get libAdd => 'Adicionar material';

  @override
  String get libPickPdf => 'Escolher um PDF';

  @override
  String get libPickOnWeb =>
      'Os PDFs são adicionados pelo navegador de um computador. Acesse ubf.coolsistema.com e entre por lá.';

  @override
  String get libItemTitle => 'Título';

  @override
  String get libItemTitleHint => 'ex.: Lição 1 — João 10';

  @override
  String get libItemDesc => 'Observação (opcional)';

  @override
  String get libPublished => 'Visível para os participantes';

  @override
  String get libHidden => 'Oculto';

  @override
  String get libUploading => 'Enviando…';

  @override
  String libUploadFailed(String detail) {
    return 'Não foi possível enviar: $detail';
  }

  @override
  String get libDeleteTitle => 'Excluir este material?';

  @override
  String libDeleteBody(String title) {
    return '\"$title\" vai sumir para todos e o arquivo será excluído.';
  }

  @override
  String libSize(int kb) {
    return '$kb KB';
  }

  @override
  String libOpenFailed(String detail) {
    return 'Não foi possível abrir o arquivo: $detail';
  }

  @override
  String get libTitleRequired => 'Digite um título';

  @override
  String get dashLibrarySubtitle =>
      'Compartilhe os PDFs das lições com os participantes';

  @override
  String get homeLibrary => 'Biblioteca do retiro';

  @override
  String get photoPick => 'Escolher do aparelho';

  @override
  String get photoUploading => 'Enviando…';

  @override
  String photoUploadFailed(String detail) {
    return 'Não foi possível enviar a foto: $detail';
  }

  @override
  String get photoOrUrl => 'ou cole o endereço de uma imagem';

  @override
  String get cardTitle => 'Meu cartão';

  @override
  String get cardShareTitle => 'Compartilhar por QR';

  @override
  String get cardShareIntro =>
      'Troque versículos, motivos de oração e contatos com quem você conhece.';

  @override
  String get cardPhoto => 'Foto';

  @override
  String get cardChangePhoto => 'Trocar foto';

  @override
  String get cardVerseRef => 'Versículo';

  @override
  String get cardVerseRefHint => 'ex.: João 10:10';

  @override
  String get cardVerseText => 'Texto do versículo (opcional)';

  @override
  String get cardPrayerTopics => 'Motivos de oração · até 3';

  @override
  String get cardPrayerHint => 'Um por linha';

  @override
  String get cardContacts => 'Contatos — só aparece o que você ativar';

  @override
  String get cardChannels => 'Canais';

  @override
  String get cardEmail => 'E-mail';

  @override
  String get cardWhatsapp => 'WhatsApp';

  @override
  String get cardPhone => 'Telefone';

  @override
  String get cardInstagram => 'Instagram';

  @override
  String get cardX => 'X';

  @override
  String get cardYoutube => 'YouTube';

  @override
  String get cardJuniorLocked =>
      'Você tem 19 anos ou menos, então os contatos ficam desativados. Você ainda pode compartilhar versículo, motivos de oração e canais.';

  @override
  String get cardShowQr => 'Mostrar meu QR';

  @override
  String get cardScan => 'Ler um QR';

  @override
  String get cardQrHint => 'Quando alguém ler, seu cartão abre.';

  @override
  String get cardQrRotate => 'Criar um QR novo';

  @override
  String get cardQrRotateWarn =>
      'O código antigo para de funcionar na hora. Quem você já salvou continua na sua lista.';

  @override
  String get cardQrRotated => 'Um QR novo foi criado';

  @override
  String get cardScanUnsupported =>
      'Ler exige câmera. Use o celular ou abra o site no navegador.';

  @override
  String get cardScanPoint => 'Aponte para o QR da outra pessoa';

  @override
  String get cardSaveFriend => 'Salvar como amigo';

  @override
  String get cardDontSave => 'Não salvar';

  @override
  String get cardSaved => 'Salvo nos seus amigos';

  @override
  String get cardAlreadySaved => 'Já está nos seus amigos';

  @override
  String get cardSelfScan => 'Esse é o seu próprio cartão';

  @override
  String get cardExpiredCode => 'Esse código expirou ou não existe';

  @override
  String get friendsTitle => 'Amigos';

  @override
  String get friendsEmpty =>
      'Ainda ninguém. Leia o QR de alguém depois de conversar.';

  @override
  String get friendsSearch => 'Busque por nome ou país…';

  @override
  String friendsMetOn(String date) {
    return 'Conheceram-se em $date';
  }

  @override
  String get friendsNote => 'Minha nota (só você vê)';

  @override
  String get friendsRemove => 'Remover da minha lista';

  @override
  String get friendsOtherPrograms => 'Outros retiros';

  @override
  String get cardPrivacyTitle => 'Configurações de compartilhamento';

  @override
  String get cardWhoCanSee => 'Quem pode abrir meu cartão';

  @override
  String get cardVisToken => 'Quem ler meu QR';

  @override
  String get cardVisProgram => 'Todos do mesmo retiro';

  @override
  String get cardVisProgramNote =>
      'Com isso ativado, é possível abrir seu cartão pela lista de participantes sem QR. Vem desativado.';

  @override
  String cardSavedBy(int count) {
    return 'Pessoas que salvaram meu cartão · $count';
  }

  @override
  String get cardSavedByEmpty => 'Ainda ninguém salvou seu cartão.';

  @override
  String get cardRevoke => 'Cortar';

  @override
  String get cardRevokeDone => 'Essa pessoa não vê mais seu cartão';

  @override
  String get cardSaveBack => 'Salvar também';

  @override
  String get cardOpenWhatsapp => 'WhatsApp';

  @override
  String get cardOpenEmail => 'E-mail';

  @override
  String get cardNoContacts => 'Essa pessoa não compartilhou contatos.';

  @override
  String get homeQrShare => 'Compartilhar por QR';

  @override
  String get homeQrShareSub =>
      'Seu cartão, seu QR e as pessoas que você conheceu';

  @override
  String get companionSameBranch => 'Mesma sede que a minha';

  @override
  String get companionSameBranchSub => 'Desative se for de outra sede';

  @override
  String get companionMustRegister =>
      'A família que chega com você no mesmo voo fica inscrita por esta tabela. Uma pessoa por linha.';

  @override
  String get companionWhy =>
      'Basta informar nome, idade, sexo, quarto e grupo de estudo. O custo somado aparece abaixo. Escolha \"Inscreve-se por conta própria\" só para quem vai se inscrever com a própria conta.';

  @override
  String get homeAlsoAttending => 'Eu também participo';

  @override
  String get homeAlsoAttendingSub =>
      'Inscreva-se ou abra a inscrição que você já preencheu';

  @override
  String get homePickMyProgram => 'Entrar direto em um dos meus retiros';

  @override
  String get homeOrEnterUuid => 'Ou digite o UUID do retiro de outra pessoa';

  @override
  String chapterNoticeTitle(String leader) {
    return 'O líder da sua sede $leader criou um retiro';
  }

  @override
  String get chapterNoticeAsk => 'Você gostaria de participar?';

  @override
  String get chapterNoticeJoin => 'Sim, quero me inscrever';

  @override
  String get chapterNoticeLater => 'Agora não';

  @override
  String get cpFeeDescHint => 'ex.: quarto coletivo, 3 refeições';

  @override
  String get cpFeeDescLooksLikeAmount =>
      'Isto parece um valor. Escreva o número no campo de taxa à esquerda; este campo é para o que está incluído.';

  @override
  String get cpFeeNoneWarning =>
      'Não há taxa definida, então os participantes não veem a tela de taxa. Deixe vazio só se o retiro for gratuito.';

  @override
  String get rdyFeeTier => 'Nível de taxa';

  @override
  String feeBackfillTitle(int count) {
    return '$count pessoas não escolheram o nível de taxa';
  }

  @override
  String get feeBackfillWhy =>
      'Elas se inscreveram antes de a taxa ser definida, então não viram essa tela. O total delas não inclui a taxa do retiro.';

  @override
  String get feeBackfillAction => 'Definir todas como…';

  @override
  String feeBackfillConfirm(int count, String tier) {
    return 'Definir $count pessoas como $tier e recalcular seus totais? Quem já escolheu não é alterado.';
  }

  @override
  String feeBackfillDone(int count) {
    return '$count pessoas atualizadas';
  }

  @override
  String get feeBackfillNotSet =>
      'Esse nível ainda não tem valor. Defina a taxa primeiro.';

  @override
  String get studyLangMulti =>
      'Escolha todos os idiomas em que você pode estudar';

  @override
  String get studyLangPrimary => 'Principal';

  @override
  String get studyLangPrimaryNote =>
      'O primeiro que você escolher é o idioma principal: sua equipe de estudo é formada por ele. Os outros ajudam a alocar você quando uma equipe fica pequena.';

  @override
  String get regStepPickup => 'Transporte';

  @override
  String get pickupTitle => 'Precisa de carona até o local?';

  @override
  String get pickupBody =>
      'Você vem de dentro do país anfitrião, então não precisamos do seu voo. Só precisamos saber se buscamos você e onde.';

  @override
  String get pickupNeed => 'Preciso de carona';

  @override
  String get pickupNeedNo => 'Vou por conta própria';

  @override
  String get pickupFromLabel => 'Onde buscamos você?';

  @override
  String get pickupFromHint => 'ex.: rodoviária do Retiro, em frente à sede';

  @override
  String get pickupFromRequired => 'Escreva onde devemos buscar você';

  @override
  String get cpFeeMoveTitle => 'Os valores estão nos campos de descrição';

  @override
  String get cpFeeMoveBody =>
      'Como os campos de valor estão vazios, os participantes não veem a tela de taxa. Mover?';

  @override
  String get cpFeeMoveAction => 'Mover para os campos de taxa';

  @override
  String get cpFeeMoveDone => 'Pronto. Toque em Salvar para manter.';

  @override
  String get tblTitle => 'Detalhe';

  @override
  String tblCount(int count) {
    return '$count linhas';
  }

  @override
  String get tblEmpty => 'Não há nada para mostrar.';

  @override
  String get tblExportPdf => 'PDF';

  @override
  String get tblExportExcel => 'Excel';

  @override
  String tblExportFailed(String detail) {
    return 'Não foi possível exportar: $detail';
  }

  @override
  String get tblHint => 'Toque duas vezes para ver a lista';

  @override
  String get colGenderAge => 'Sexo / Idade';

  @override
  String get colStatus => 'Situação';

  @override
  String get colFlight => 'Voo de chegada';

  @override
  String get colPayment => 'Pagamento';

  @override
  String get colFee => 'Taxa';

  @override
  String get colLanguages => 'Idiomas';

  @override
  String get tblAllAttendees => 'Todos os participantes';

  @override
  String epPlanDocs(int count) {
    return 'Documentos do plano ($count)';
  }

  @override
  String get epPlanUpload => 'Enviar um PDF';

  @override
  String get epPlanName => 'Qual é este documento?';

  @override
  String get epPlanNameHint => 'ex.: Itinerário, Custos, Inscrição';

  @override
  String get epPlanRemove => 'Remover este documento';

  @override
  String epPlanFull(int max) {
    return 'Até $max documentos.';
  }

  @override
  String get tourPlanOpen => 'Abrir';

  @override
  String get tourOpenFailed => 'Não foi possível abrir; o link foi copiado.';

  @override
  String get dashStatTours => 'Inscrições nos tours';

  @override
  String get tblTourSignups => 'Inscrições nos tours';

  @override
  String get colTour => 'Tour';

  @override
  String get colSignups => 'Inscritos';

  @override
  String get colRemaining => 'Restam';

  @override
  String get colDeadline => 'Encerra';

  @override
  String get tourNoLimit => 'sem limite';

  @override
  String get tourNobody => 'Ainda ninguém se inscreveu';

  @override
  String tourSignupSummary(int signed) {
    return '$signed inscritos';
  }

  @override
  String get tblUnfinishedNote =>
      'Uma linha creme significa que ainda não concluiu o cadastro.';

  @override
  String get asnTabService => 'Serviço';

  @override
  String svcNeeded(int filled, int needed) {
    return '$filled de $needed';
  }

  @override
  String svcNoLimit(int filled) {
    return '$filled · sem meta';
  }

  @override
  String svcShort(int count) {
    return 'faltam $count';
  }

  @override
  String get svcNobody => 'Ainda ninguém';

  @override
  String get svcNominate => 'Pedir a alguém';

  @override
  String get svcPickPerson => 'A quem vamos pedir?';

  @override
  String svcAsked(String name) {
    return 'Pedimos a $name';
  }

  @override
  String get svcSetLead => 'Tornar responsável';

  @override
  String get svcLead => 'Responsável';

  @override
  String get svcConfirm => 'Confirmar';

  @override
  String get svcReject => 'Recusar';

  @override
  String get svcEditRoles => 'Adicionar funções · definir quantidades';

  @override
  String get svcAddRole => 'Adicionar uma função';

  @override
  String get svcRoleName => 'Nome da função';

  @override
  String get svcRoleNameHint => 'ex.: Guia do ônibus para Foz';

  @override
  String get svcNeedCount => 'Quantos?';

  @override
  String get svcNeedsApproval => 'Requer aprovação';

  @override
  String get svcStatusInvited => 'Aguardando resposta';

  @override
  String get svcStatusApplied => 'Se ofereceu';

  @override
  String get svcStatusApproval => 'Aguardando aprovação';

  @override
  String get svcStatusConfirmed => 'Confirmado';

  @override
  String get svcStatusRejected => 'Recusado';

  @override
  String get svcStatusDeclined => 'Disse que não';

  @override
  String get svcRoleSpecialSong => 'Canto especial';

  @override
  String get svcRoleMc => 'Apresentador';

  @override
  String get svcRolePickup => 'Traslados';

  @override
  String get svcRoleCleaning => 'Limpeza';

  @override
  String get svcRoleTourGuide => 'Guia do tour';

  @override
  String get svcRoleMealPrep => 'Preparar refeições';

  @override
  String get svcRoleLodgingBackup => 'Apoio de hospedagem';

  @override
  String get svcRoleRegistrationDesk => 'Mesa de inscrição';

  @override
  String get svcRoleInterpreter => 'Intérprete';

  @override
  String get svcRolePhotoVideo => 'Foto e vídeo';

  @override
  String get svcRoleMedical => 'Saúde';

  @override
  String get svcRoleGroupStudyLeader => 'Líder do grupo de estudo';

  @override
  String get svcRoleOther => 'Outro';

  @override
  String get svcInviteTitle => 'Pediram sua ajuda';

  @override
  String svcInviteBody(String role) {
    return 'Você poderia cuidar de $role?';
  }

  @override
  String get svcAccept => 'Sim, posso';

  @override
  String get svcDecline => 'Desculpe, não posso';

  @override
  String get svcThanks => 'Obrigado.';

  @override
  String get admTitle => 'Quem pode administrar';

  @override
  String get admSubtitle =>
      'Veem o painel, a lista de participantes e as atribuições.';

  @override
  String get admOwner => 'Criou';

  @override
  String get admAdd => 'Adicionar alguém';

  @override
  String get admPickPerson => 'Escolher da lista';

  @override
  String get admByEmail => 'Não está na lista? Use o e-mail';

  @override
  String get admEmailLabel => 'O e-mail com que faz login';

  @override
  String get admRemove => 'Remover';

  @override
  String admRemoveAsk(String name) {
    return 'Remover $name dos administradores?';
  }

  @override
  String admAdded(String name) {
    return '$name já pode administrar';
  }

  @override
  String get admOwnerLocked => 'Quem criou não pode ser removido.';

  @override
  String get dashAdmins => 'Administradores';

  @override
  String get dashAdminsSub => 'Dê acesso à lista e às atribuições';

  @override
  String get svcRolesTitle => 'Funções desta conferência';

  @override
  String svcRoleCount(int count, int max) {
    return '$count de $max funções';
  }

  @override
  String get svcSectionCustom => 'Funções que você criou';

  @override
  String get svcSectionBuiltIn => 'Funções prontas';

  @override
  String svcRoleFull(int max) {
    return 'Até $max funções.';
  }

  @override
  String get svcDeleteRole => 'Excluir esta função';

  @override
  String get svcNeedShort => 'precisa';

  @override
  String dashMoreCount(int count) {
    return 'Ver os outros $count →';
  }

  @override
  String get dashSeeAll => 'Abrir a tabela →';

  @override
  String get dashByTour => 'Ver tour a tour →';

  @override
  String get dashPreviewEmpty => 'Ainda nada';

  @override
  String get dashTourNobody => 'sem inscritos';

  @override
  String get dashTourRoom => 'há vaga';

  @override
  String get dashTourFull => 'lotado';

  @override
  String dashUnitPeopleShort(int count) {
    return '$count';
  }

  @override
  String epContacts(int count) {
    return 'Contatos no local ($count)';
  }

  @override
  String get epAddContact => 'Adicionar contato';

  @override
  String get epContactName => 'Nome';

  @override
  String get epContactPhone => 'Telefone';

  @override
  String get epRemoveContact => 'Remover este contato';

  @override
  String epContactsFull(int max) {
    return 'Até $max contatos.';
  }

  @override
  String get epPaymentWhen => 'Quando é pago?';

  @override
  String get epFeeWhen => 'Taxa da conferência';

  @override
  String get epTourWhen => 'Custo dos tours';

  @override
  String get epPrepaid => 'Antecipado';

  @override
  String get epOnsite => 'Na chegada';

  @override
  String get epPaymentNote =>
      'Se ambos forem pagos na chegada, o cartão de pagamentos some do painel.';

  @override
  String get dashStatPayments => 'Pagamentos';

  @override
  String get dashPayConfirmed => 'pago';

  @override
  String get dashPayPending => 'aguardando';

  @override
  String get dashPayNone => 'não pago';

  @override
  String get tblPayments => 'Pagamentos';

  @override
  String get setupExtraBed => 'Lugar extra';

  @override
  String get setupExtraBedHint =>
      'Cabe mais uma pessoa. Só é usada quando as camas normais acabam.';

  @override
  String asnRoomWithExtra(int used, int cap, int extra) {
    return '$used/$cap (+$extra)';
  }

  @override
  String setupExtraSeats(int count) {
    return 'extra $count';
  }

  @override
  String get dashStatVolunteers => 'Voluntários';

  @override
  String dashRoleFilled(int filled, int needed) {
    return '$filled/$needed';
  }

  @override
  String get dashOpenService => 'Abrir o painel de serviço →';

  @override
  String dashStatRooms(int count) {
    return 'Hospedagem · $count quartos';
  }

  @override
  String get dashOpenRooms => 'Abrir distribuição de quartos →';

  @override
  String dashStatGroups(int count) {
    return 'Grupos · $count grupos';
  }

  @override
  String get dashOpenGroups => 'Abrir distribuição de grupos →';

  @override
  String svcOffered(int count) {
    return 'Se ofereceram ($count)';
  }

  @override
  String get svcOfferedNote =>
      'O que disseram que podem fazer. Quem faz o quê continua sendo sua decisão.';

  @override
  String get svcCanDo => 'pode';

  @override
  String get svcCallSend => 'Pedir ajuda a todos';

  @override
  String svcCallSent(int short) {
    return 'Pedido · faltam $short';
  }

  @override
  String get svcCallClose => 'Parar de pedir';

  @override
  String get svcCallDone => 'Enviado a todos';

  @override
  String get svcCallTooSoon => 'Você já pediu há pouco. Espere algumas horas.';

  @override
  String get svcCallFilled => 'Esta função já está coberta.';

  @override
  String get svcCallNoTarget => 'Defina primeiro quantos você precisa.';

  @override
  String get svcOpenTitle => 'Precisamos de ajuda';

  @override
  String svcOpenBody(String role, int short) {
    return '$role — faltam $short';
  }

  @override
  String get svcIllDoIt => 'Eu faço';

  @override
  String get svcAppliedThanks => 'Obrigado. O organizador vai confirmar.';

  @override
  String get annTitle => 'Enviar um aviso';

  @override
  String get annSubtitle => 'Chega aos celulares, não só ao grupo';

  @override
  String get annBody => 'O que você quer dizer?';

  @override
  String get annSend => 'Enviar';

  @override
  String get annTo => 'Quem recebe';

  @override
  String get annToAll => 'Todos';

  @override
  String get annToRoom => 'Um quarto';

  @override
  String get annToGroup => 'Um grupo de estudo';

  @override
  String get annToUnsub => 'Não concluíram o cadastro';

  @override
  String get annToUnpaid => 'Ainda não pagaram';

  @override
  String get annPickRoom => 'Qual quarto?';

  @override
  String get annPickGroup => 'Qual grupo?';

  @override
  String annSent(int count) {
    return 'Enviado para $count pessoas';
  }

  @override
  String get annPast => 'Avisos anteriores';

  @override
  String get annNoneYet => 'Você ainda não enviou nada';

  @override
  String get dashAnnounce => 'Avisar os participantes';

  @override
  String get dashAnnounceSub => 'A todos, ou só a um quarto ou grupo';

  @override
  String get dspPlanTitle => 'O que é preciso';

  @override
  String dspPlanNeed(int need, int add) {
    return '$need necessários · faltam $add';
  }

  @override
  String dspPlanOk(int have) {
    return '$have · coberto';
  }

  @override
  String dspPlanPeople(int count) {
    return '$count pessoas';
  }

  @override
  String dspMakeVans(int count) {
    return 'Criar $count van(s)';
  }

  @override
  String get dspPlanNone => 'Ainda não há horários';

  @override
  String get dspUnassignedFlight => 'sem van';

  @override
  String get schServiceLabel => 'Serviço necessário (opcional)';

  @override
  String get schServiceNone => 'Nenhum';

  @override
  String get schServiceHint =>
      'O lembrete dirá quantos faltam, só quando faltarem.';

  @override
  String svcAssignTo(String name) {
    return 'Pedir a $name que ajude com';
  }

  @override
  String get svcSuggested => 'combina com o que ofereceu';

  @override
  String get dashNotAssigned => 'ainda sem tarefa';

  @override
  String dashAssignedCount(int count) {
    return 'atribuído a $count';
  }

  @override
  String get asnNoRoomLeader => 'sem responsável de quarto';

  @override
  String asnRoomLeaderIs(String name) {
    return 'Responsável do quarto: $name';
  }

  @override
  String get asnNoGroupLeader => 'sem líder';

  @override
  String asnGroupLeaderIs(String name) {
    return 'Líder: $name';
  }

  @override
  String get asnGroupLeaderTapHint =>
      'sem líder · toque no nome de um membro para torná-lo líder';

  @override
  String get setupLeaderPickHint =>
      'O líder é escolhido na tela de grupos tocando no nome de um membro.';

  @override
  String get svcMineTitle => 'Em que eu ajudo';

  @override
  String get tgOffer => 'Receber avisos também pelo Telegram';

  @override
  String get tgOpen => 'Abrir o Telegram';

  @override
  String get tgCheck => 'Já fiz';

  @override
  String get tgLinked => 'O Telegram está conectado';

  @override
  String get tgNotYet =>
      'Ainda não — abra o link, toque em Iniciar e tente de novo';

  @override
  String get tgUnlink => 'Desconectar';

  @override
  String svcAskThem(int count) {
    return 'Pedir ($count)';
  }

  @override
  String get epRoutes => 'Outras formas de chegar';

  @override
  String get epRoutesDesc =>
      'Nem todos chegam pelo mesmo aeroporto. Indique as outras rotas.';

  @override
  String get epRouteAirport => 'Aeroporto';

  @override
  String get epRouteNote => 'Como se chega de lá';

  @override
  String get epRouteNoteHint => 'ex.: Buenos Aires e 4 horas de ônibus';

  @override
  String get epAddRoute => 'Adicionar rota';

  @override
  String get epRemoveRoute => 'Remover esta rota';

  @override
  String get flightNoteLabel => 'Algo a acrescentar (opcional)';

  @override
  String get flightNoteHint => 'ex.: chego em EZE e sigo de ônibus';

  @override
  String get immCardOtherRoute => 'OTHER ROUTE / outra rota';

  @override
  String get svcWillConfirm => 'ofereceu-se para isto — atribuído na hora';

  @override
  String get svcWillAsk => 'não se ofereceu — vamos perguntar';

  @override
  String get setupGroupLanguage => 'Idioma em que este grupo estuda';

  @override
  String get setupAnyLanguage => 'Não definido';

  @override
  String get setupCoupleRooms => 'Quartos de casal · família';

  @override
  String get setupDormRooms => 'Quartos compartilhados';

  @override
  String get setupRoomsMadeName => 'Nome do quarto';

  @override
  String get setupGroupCapacityHint =>
      'Deixe vazio e a atribuição automática divide por igual';

  @override
  String get tblAmountDue => 'Valor a pagar';

  @override
  String get tblSubmittedHint => 'Ative se você anotou o formulário no papel';

  @override
  String get annToService => 'Uma equipe de serviço';

  @override
  String get annPickService => 'Para qual equipe?';

  @override
  String get payUnpaid => 'Não pago';

  @override
  String get payPartial => 'Pago parcial';

  @override
  String get payPaid => 'Pago';

  @override
  String get payPending => 'A verificar';

  @override
  String get tblAmountPaid => 'Valor recebido';

  @override
  String get sumWanting => 'Vão vir';

  @override
  String get sumCollected => 'Arrecadado';

  @override
  String get sumRemaining => 'Falta receber';

  @override
  String get ledgerTitle => 'Caixa';

  @override
  String get ledgerAdd => 'Adicionar lançamento';

  @override
  String get ledgerEmpty => 'Ainda não há nada anotado';

  @override
  String get ledgerIncome => 'Entrou';

  @override
  String get ledgerExpense => 'Saiu';

  @override
  String get ledgerWhat => 'Referente a';

  @override
  String get ledgerAmount => 'Valor';

  @override
  String get ledgerNote => 'Observação (opcional)';

  @override
  String get ledgerCollected => 'Inscrições recebidas';

  @override
  String get ledgerSupport => 'Apoio recebido';

  @override
  String get ledgerSpent => 'Gasto';

  @override
  String get ledgerBalance => 'Em caixa';

  @override
  String get ledgerExpected => 'Se todos pagarem';

  @override
  String ledgerOwedNote(String amount) {
    return 'Falta receber $amount';
  }

  @override
  String get dashLedgerSub => 'Apoios, gastos e o que sobra';

  @override
  String get ledgerAddExpense => 'Anotar gasto';

  @override
  String get ledgerAddIncome => 'Anotar apoio';

  @override
  String ledgerCount(int count) {
    return '$count lançamentos';
  }

  @override
  String ledgerLocalAmount(String code) {
    return 'Valor em $code';
  }

  @override
  String ledgerRate(String code, String base) {
    return '$code por 1 $base';
  }

  @override
  String get ledgerRateBlue => 'dólar blue de hoje — altere se usou outro';

  @override
  String get ledgerRateMarket => 'cotação de hoje — altere se usou outra';

  @override
  String get ledgerRateUnavailable =>
      'Não foi possível obter a cotação. Digite a que usou.';

  @override
  String get rosterNoName => 'Nome não preenchido';

  @override
  String rosterAccountName(String name) {
    return '$name (nome da conta)';
  }

  @override
  String get regNameFromAccount =>
      'Preenchido pela sua conta — corrija se não estiver certo';

  @override
  String get statByCountry => 'POR PAÍS';

  @override
  String get statByGender => 'POR SEXO';

  @override
  String get statByAge => 'POR IDADE';

  @override
  String get statByStudyLang => 'POR IDIOMA DE ESTUDO';

  @override
  String get studyLangPick => 'Escolher';

  @override
  String get statUnknown => 'Não informado';

  @override
  String get statAgeUnder10 => 'Menos de 10';

  @override
  String statAgeDecade(int from, int to) {
    return '$from–$to';
  }

  @override
  String get tblFindName => 'Procurar um nome';

  @override
  String get statShowAll => 'Ver todos';

  @override
  String get commonClear => 'Limpar';

  @override
  String get scopeTransport => 'Traslados';

  @override
  String get scopeTransportHint =>
      'Vans, chegadas e saídas do aeroporto, pedidos de traslado';

  @override
  String get scopeRooms => 'Alojamento';

  @override
  String get scopeRoomsHint =>
      'Quartos e vagas, designação, responsável do quarto';

  @override
  String get scopeGroups => 'Estudo bíblico';

  @override
  String get scopeGroupsHint => 'Grupos, idioma e vagas, designação';

  @override
  String get scopeLedger => 'Dinheiro';

  @override
  String get scopeLedgerHint =>
      'Livro de contas, taxas recebidas, aprovar pagamentos e descontos';

  @override
  String get scopeService => 'Serviço';

  @override
  String get scopeServiceHint =>
      'Equipes de serviço, pedir ajuda, lista de voluntários';

  @override
  String get scopeRegistration => 'Inscrições';

  @override
  String get scopeRegistrationHint =>
      'Lista, marcar inscrição concluída, preencher por outro';

  @override
  String get scopeComms => 'Avisos';

  @override
  String get scopeCommsHint => 'Avisos e materiais';

  @override
  String get scopeSchedule => 'Programação';

  @override
  String get scopeScheduleHint => 'Programa e horários';

  @override
  String get scopeMedical => 'Saúde e segurança';

  @override
  String get scopeMedicalHint =>
      'Alertas SOS e dados de saúde. O mais privado que existe aqui.';

  @override
  String get scopeAll => 'Tudo — vê o mesmo que eu';

  @override
  String get scopeAllHint =>
      'Não precisa escolher um a um. Editar e apagar o retiro fica com quem o criou.';

  @override
  String get scopeTitle => 'Do que ele cuida?';

  @override
  String get scopeSaved => 'Salvo. Vamos avisar.';

  @override
  String get scopeNone => 'Escolha ao menos uma área';

  @override
  String get scopeEdit => 'Mudar as áreas';

  @override
  String get scopeNotYours => 'Essa área não está a seu cargo';

  @override
  String get epTourLodging => 'A hospedagem está incluída no passeio';

  @override
  String get epTourLodgingOn => 'As noites do passeio já estão pagas';

  @override
  String get epTourLodgingOff => 'Essas noites são cobradas como hotel';

  @override
  String get colHotel => 'Hotel';

  @override
  String rosterHotelNights(int n) {
    return '$n noite(s)';
  }

  @override
  String get epTourNotIncluded => 'Não incluído no preço do passeio';

  @override
  String get epTourNotIncludedHelp =>
      'Marque o que cada participante paga à parte e quanto custa aproximadamente. Se ainda não souber, deixe o valor em branco — em branco significa \"a confirmar\", não \"nada\".';

  @override
  String get epTourNoMeals => 'Refeições não incluídas';

  @override
  String get epTourNoLodging => 'Hotel não incluído';

  @override
  String get epTourNoAirfare => 'Passagem aérea não incluída';

  @override
  String get epTourEstimate => 'Valor estimado';

  @override
  String get epTourEstimateUnknown => 'a confirmar';

  @override
  String get regExtrasTitle => 'Não incluído no preço do passeio';

  @override
  String get regExtrasMeals => 'Refeições';

  @override
  String get regExtrasLodging => 'Hotel';

  @override
  String get regExtrasAirfare => 'Passagem aérea';

  @override
  String get regExtrasTbd => 'a confirmar';

  @override
  String summaryPlusEstimated(String amount) {
    return 'Além disso, cerca de $amount que você paga à parte';
  }

  @override
  String summaryPlusEstimatedSome(String amount) {
    return 'Além disso, cerca de $amount à parte, e ainda há valores a confirmar';
  }

  @override
  String get summaryPlusUnknownOnly =>
      'Há mais gastos à parte — o valor ainda não foi confirmado';

  @override
  String get summaryExtrasHelp =>
      'São estimativas e não fazem parte da taxa que você nos envia. Traga esse dinheiro à parte.';

  @override
  String get epTourYesMeals => 'Refeições incluídas';

  @override
  String get epTourYesLodging => 'Hotel incluído';

  @override
  String get epTourYesAirfare => 'Passagem aérea incluída';

  @override
  String get regExtrasCoverage => 'O que o preço do passeio cobre';

  @override
  String get epTourAddItem => 'Adicionar um item';

  @override
  String get epTourItemName => 'O que é';

  @override
  String get epTourItemHint => 'ex. Entrada do parque';

  @override
  String get epTourItemRemove => 'Remover este item';

  @override
  String epTourItemsFull(int max) {
    return 'Até $max itens';
  }

  @override
  String get optionsWhoSignedUp => 'Quem se inscreveu';

  @override
  String get optionsNobodyYet => 'Ainda ninguém — você seria o primeiro';

  @override
  String get optionsSignupsFailed => 'Não foi possível carregar a lista';

  @override
  String get epTourMinSignups => 'Mínimo';

  @override
  String get epTourMinSignupsHelp =>
      'Pessoas necessárias para o passeio acontecer. 1 significa que sempre acontece.';

  @override
  String optionsNeedsMore(int min, int now) {
    return 'São necessárias $min pessoas — há $now';
  }

  @override
  String optionsWillRun(int now) {
    return 'Vai acontecer ($now inscritos)';
  }

  @override
  String get flightStaleTitle =>
      'Ainda há dados de voo salvos, embora você não venha de avião.';

  @override
  String get flightStaleClear => 'Remover';

  @override
  String get flightStaleDone => 'Dados de voo removidos';

  @override
  String hotelMustPick(int nights) {
    return 'Você fica $nights noite(s) fora do retiro, então precisa escolher um quarto.';
  }

  @override
  String get hotelDefaultNote =>
      'Escolhemos o quarto mais barato. Troque se preferir outro.';

  @override
  String get regStepOverview => 'Esta conferência';

  @override
  String get ovTitle => 'Você participa desta conferência';

  @override
  String get ovSubtitle => 'Confira as datas e o valor antes de continuar.';

  @override
  String ovNights(int count) {
    return '$count noites';
  }

  @override
  String get feeUpgradePremium => 'Mudar para premium';

  @override
  String feeUpgradeExtra(String amount) {
    return '+$amount';
  }

  @override
  String feeUpgradeTotal(String amount) {
    return '$amount';
  }

  @override
  String get costBarDue => 'O que você paga até agora';

  @override
  String get costBarLodgingPending =>
      'A hospedagem entra quando você escolher o nível do quarto';

  @override
  String get cpVenueUrlLabel => 'Site do local';

  @override
  String get cpVenueUrlHelp =>
      'Os participantes abrem ao tocar no local. A página do hotel, um mapa, o que ajudar.';

  @override
  String costBarPlus(String amount) {
    return '+ cerca de $amount';
  }

  @override
  String get costBarExtraKindMeals => 'refeições';

  @override
  String get costBarExtraKindLodging => 'hospedagem';

  @override
  String get costBarExtraKindAirfare => 'passagem aérea';

  @override
  String get costBarExtraKindOther => 'outros';

  @override
  String costBarExtraNote(String kinds) {
    return 'Não incluído no preço do passeio: $kinds. Você paga por conta própria.';
  }

  @override
  String get summaryExtrasTitle => 'Não incluído no preço do passeio';

  @override
  String summaryExtrasItem(String tour, String what) {
    return '$tour · $what';
  }

  @override
  String get hotelPriceMinLabel => 'Por noite, mínimo';

  @override
  String get hotelPriceMaxLabel => 'Máximo (opcional)';

  @override
  String get hotelPriceRangeHelp =>
      'Deixe a segunda caixa vazia se a diária for fixa.';

  @override
  String hotelPerNightRange(String low, String high) {
    return 'por noite $low – $high';
  }

  @override
  String costBarRange(String low, String high) {
    return '$low – $high';
  }

  @override
  String get hotelNeedAsk =>
      'Você precisa de hotel fora das datas da conferência?';

  @override
  String get hotelNeedNo => 'Não, volto para casa';

  @override
  String get hotelNeedYes => 'Sim, preciso de quarto';

  @override
  String get hotelNightsSelfNote =>
      'Como você não voa, informe as noites você mesmo.';

  @override
  String get costBarLodgingNeedsFlight =>
      'A hospedagem entra quando você informar o voo de volta';

  @override
  String get cpThemeTitleLabel => 'Mensagem da conferência';

  @override
  String get cpThemeTitleHint => 'Vós sois a luz do mundo';

  @override
  String get cpThemeVerseLabel => 'Passagem bíblica';

  @override
  String get cpThemeVerseHint => 'Mateus 5:14-16';

  @override
  String get regPhone => 'Telefone (opcional)';

  @override
  String get regPhoneHint => '+54 9 11 1234 5678';

  @override
  String get regPhoneFromBefore =>
      'Veio do que você informou antes — mude se não for mais esse';

  @override
  String get companionRegistersQ => 'Como esta pessoa vai se inscrever?';

  @override
  String get companionRegistersYes => 'Inscreve-se por conta própria';

  @override
  String get companionRegistersNo => 'Inscrever aqui comigo';

  @override
  String get companionRegistersHint =>
      'Inscrita aqui, esta ficha é a inscrição dela: conta para quarto, refeições e grupo de estudo, e o custo é somado ao seu. Se escolher \"por conta própria\", ela precisará se inscrever com a própria conta.';

  @override
  String get companionBedQ => 'Precisa de cama?';

  @override
  String get companionBedYes => 'Sim';

  @override
  String get companionBedNo => 'Não — dorme comigo';

  @override
  String get companionBedHint =>
      'Se ocupa um lugar no quarto. Vem marcado pela idade; pode mudar.';

  @override
  String rosterWithCompanion(String names) {
    return '＋ $names';
  }

  @override
  String get expCompanionsCol => 'Acompanhantes';

  @override
  String mealsPlusCompanions(int count) {
    return 'além de $count crianças que os acompanham';
  }

  @override
  String annTranslated(String langs) {
    return 'tradução automática · $langs';
  }

  @override
  String get annNotTranslated => 'enviado como foi escrito';

  @override
  String get cpThemeVerseWhy =>
      'Preencha esta caixa em cada idioma — uma máquina transforma \"1Pedro 5:2a\" em algo sem sentido.';

  @override
  String companionFeeBand(int min, int max, int pct) {
    return 'De $min a $max anos pagam $pct% da inscrição.';
  }

  @override
  String get companionFeeNone => 'Nesta idade não se cobra inscrição.';

  @override
  String companionFeeShare(int pct, String amount) {
    return '$pct% da inscrição — $amount';
  }

  @override
  String companionFeeSharePending(int pct) {
    return '$pct% da inscrição. Escolha um nível para ver o valor.';
  }

  @override
  String companionFeeFull(String amount) {
    return 'Inscrição completa — $amount';
  }

  @override
  String get companionFeeFullPending =>
      'Inscrição completa. Escolha um nível para ver o valor.';

  @override
  String get cpChildFeeTitle => 'Inscrição de crianças';

  @override
  String get cpChildFeeHint =>
      'As crianças nesta faixa pagam uma parte do nível escolhido pelo responsável. As mais novas não pagam; as mais velhas pagam integral.';

  @override
  String get cpChildFeeFrom => 'De (idade)';

  @override
  String get cpChildFeeTo => 'Até (idade)';

  @override
  String get cpChildFeePct => 'Paga';

  @override
  String get cpChildFeeBandInvalid =>
      'Deve ser igual ou maior que a idade inicial';

  @override
  String get cpChildFeePctInvalid => '100 ou menos';

  @override
  String cpChildFeeBand(int min, int max, int pct) {
    return 'De $min a $max anos pagam $pct% da inscrição.';
  }

  @override
  String cpChildFeeNone(int min, int max) {
    return 'De $min a $max anos não pagam inscrição.';
  }

  @override
  String cpChildFeePreview(int min, int max, int pct, String amount) {
    return 'De $min a $max anos pagam $pct% — $amount no nível básico.';
  }

  @override
  String cpChildFeeFullFrom(int age) {
    return 'A partir dos $age anos, a inscrição completa de adulto.';
  }

  @override
  String summaryChildFee(int count) {
    return 'Inscrição de crianças ($count)';
  }

  @override
  String costBarChildFee(int count, String amount) {
    return 'Inclui $amount por $count crianças acompanhantes';
  }

  @override
  String withForeign(String base, int foreign) {
    return '$base ($foreign do exterior)';
  }

  @override
  String get cancelAttend => 'Cancelar minha presença';

  @override
  String get cancelAttendKeep => 'Manter';

  @override
  String get cancelAttendConfirm =>
      'Sua cama, seu grupo de estudo e seu lugar no transporte ficarão livres para outra pessoa. O que você preencheu fica guardado: se puder vir, é só enviar de novo. O valor já pago não é devolvido automaticamente; o organizador entrará em contato.';

  @override
  String get cancelAttendReason => 'Motivo (opcional)';

  @override
  String get cancelAttendDone => 'Sua presença foi cancelada.';

  @override
  String get cancelledBanner =>
      'Você cancelou sua presença. Se puder vir, envie de novo abaixo.';

  @override
  String cancelAdminConfirm(String name) {
    return 'Cancelar a presença de $name? A cama, o grupo de estudo e o lugar no transporte ficam livres. A inscrição e os pagamentos ficam guardados, e você pode restaurar depois.';
  }

  @override
  String get cancelledListTitle => 'Cancelados';

  @override
  String get cancelledListEmpty => 'Ninguém cancelou.';

  @override
  String get cancelRestore => 'Restaurar';

  @override
  String get cancelRestoreHint =>
      'Ao restaurar, volta à lista, mas é preciso atribuir de novo cama, grupo e transporte.';

  @override
  String get cancelledBySelf => 'A própria pessoa cancelou';

  @override
  String cancelledBy(String name) {
    return '$name cancelou';
  }

  @override
  String cancelledPaid(String amount) {
    return 'Pagou $amount: verificar reembolso';
  }

  @override
  String get travelEdit => 'Editar voos e hospedagem';

  @override
  String get travelEstimated => 'Ainda não reservado (data prevista)';

  @override
  String get travelRemoveFlight => 'Remover este voo';

  @override
  String get travelNoFlight => 'Sem voo';

  @override
  String get travelAddFlight => 'Adicionar voo';

  @override
  String get travelSelfBefore =>
      'Providencia a própria hospedagem antes do retiro';

  @override
  String get travelSelfAfter =>
      'Providencia a própria hospedagem depois do retiro';

  @override
  String get travelNightsFromFlights =>
      'As noites e o valor devido são recalculados pelos voos ao salvar.';

  @override
  String travelSaved(int before, int after, String total) {
    return 'Salvo · antes $before noites · depois $after noites · a pagar $total';
  }

  @override
  String get travelHotelDropped =>
      'O nível de hospedagem escolhido não pôde ser usado e foi limpo. Verifique o país de residência ou o nível.';

  @override
  String get travelTimeNone => 'Sem horário';

  @override
  String get companionRoomQ => 'Vai dividir o quarto com você?';

  @override
  String get companionRoomSame => 'Sim, o mesmo quarto';

  @override
  String get companionRoomOther => 'Não, outro quarto';

  @override
  String get companionRoomHint =>
      'O custo é o mesmo — a hospedagem é cobrada por pessoa por noite. Os organizadores vão providenciar o outro quarto.';

  @override
  String get companionRoomSameTag => 'Mesmo quarto';

  @override
  String get companionRoomOtherTag => 'Outro quarto';

  @override
  String familyCostTitle(int count) {
    return 'Total do seu grupo ($count pessoas)';
  }

  @override
  String familyFeeRow(String self, String others) {
    return 'Você $self + acompanhantes $others';
  }

  @override
  String familyHotelTitle(int heads) {
    return 'Hospedagem antes/depois ($heads pessoas)';
  }

  @override
  String familyHotelPerNight(String each, int heads, String all) {
    return '$each por noite × $heads = $all';
  }

  @override
  String familyHotelNights(int nights, String total) {
    return '$nights noites: $total';
  }

  @override
  String get familyHotelNoNights =>
      'As noites são calculadas quando os voos forem informados.';

  @override
  String get familyNow => 'Total com as escolhas atuais';

  @override
  String familySeparateNote(int count) {
    return 'Quem se inscreve separadamente ($count) paga na própria inscrição.';
  }

  @override
  String hotelEstimateHeads(int count) {
    return 'Hospedagem estimada ($count pessoas)';
  }

  @override
  String get companionStudyQ => 'Vai estudar no mesmo grupo que você?';

  @override
  String get companionStudySame => 'Mesmo grupo';

  @override
  String get companionStudyOther => 'Outro grupo';

  @override
  String get companionStudyNone => 'Nenhum';

  @override
  String get companionStudyHint =>
      'Crianças de até 5 anos ficam em \"Nenhum\". Se for outro grupo, os organizadores vão definir.';

  @override
  String get companionMore =>
      'Mais dados (nome bíblico, idioma, sede, traslado)';

  @override
  String get companionColName => 'Nome';

  @override
  String get companionColAge => 'Idade';

  @override
  String get companionColRoom => 'Mesmo quarto';

  @override
  String get companionColBed => 'Cama';

  @override
  String get companionColStudy => 'Estudo bíblico';

  @override
  String get companionColFlight => 'Mesmo voo';

  @override
  String get companionColFlightNo => 'Voo de chegada';

  @override
  String get companionColFee => 'Valor';

  @override
  String get companionSelfRow => 'Eu (titular)';

  @override
  String companionSelfRowNamed(String name) {
    return '$name (titular)';
  }

  @override
  String get companionReference => 'Referência';

  @override
  String get companionOwnRegistration => 'Inscrição própria';

  @override
  String get companionRegisteredSeparately => 'Inscrito à parte';

  @override
  String get companionNotRegisteredYet => 'Ainda não inscrito';

  @override
  String get companionMakeJoint => 'Inscrever juntos';

  @override
  String companionMakeJointTitle(String name) {
    return 'Incluir $name nesta inscrição?';
  }

  @override
  String get companionMakeJointBody =>
      'Faça isso só se esta pessoa não se inscreveu por conta própria; se se inscreveu, pagaria duas vezes. Depois você poderá editar aqui idade, sexo, quarto, grupo de estudo e voo, e a taxa será somada a esta inscrição.';

  @override
  String get companionMakeJointConfirm => 'Alterar';

  @override
  String get companionRemoveRow => 'Remover linha';

  @override
  String get companionMaleShort => 'M';

  @override
  String get companionFemaleShort => 'F';

  @override
  String get companionRoomSameShort => 'Mesmo';

  @override
  String get companionRoomOtherShort => 'Outro';

  @override
  String get companionBedOwnRoom => 'Própria (outro quarto)';

  @override
  String get companionBedUses => 'Própria';

  @override
  String get companionBedShares => 'Divide';

  @override
  String get companionFlightSame => 'Mesmo';

  @override
  String get companionFlightOther => 'Outro';

  @override
  String get companionFeeNeedAge => 'Falta a idade';

  @override
  String get companionFeeFree => 'Grátis';

  @override
  String get companionAddRow => 'Adicionar linha';

  @override
  String get companionTableHint =>
      'Pressione Enter na última linha para adicionar outra. Ao informar a idade, cama, grupo e valor já vêm escolhidos. As alterações são salvas enquanto você digita.';

  @override
  String get tourCompanionsQ => 'Seus acompanhantes também vão a este tour?';

  @override
  String get tourCompanionsHint =>
      'Marque só quem vai. O valor do tour é cobrado por pessoa que vai.';

  @override
  String tourCompanionsGoing(String names) {
    return 'Vão com você: $names';
  }

  @override
  String get tourCompanionsNone => 'Nenhum acompanhante vai a este tour';

  @override
  String get tourCompanionsChange => 'Alterar';

  @override
  String tourCompanionsAge(int age) {
    return '$age anos';
  }

  @override
  String tourCostTimes(String price, int count, String total) {
    return '$price × $count pessoas = $total';
  }

  @override
  String get peTabBasic => 'Dados';

  @override
  String get peTabCompanions => 'Acompanhantes';

  @override
  String get peTabTours => 'Tours';

  @override
  String get peTabTravel => 'Voos e hospedagem';

  @override
  String get pePayment => 'Pagamento e status';

  @override
  String get peNothingChanged => 'Nada foi alterado';

  @override
  String peSavedTotal(String amount) {
    return 'Salvo — a pagar $amount';
  }

  @override
  String get peTourCompanions => 'Acompanhantes que vão';

  @override
  String get peArrival => 'Chegada';

  @override
  String get peDeparture => 'Partida';

  @override
  String get peLodging => 'Hospedagem extra';

  @override
  String get peNights => 'Noites';

  @override
  String peNightsValue(int before, int after) {
    return '$before antes · $after depois do retiro';
  }

  @override
  String get peTotal => 'A pagar';

  @override
  String get peOpen => 'Abrir para editar';

  @override
  String get regStepTourFlights => 'Viagens do passeio';

  @override
  String tfIntro(String tours) {
    return 'Seus passeios: $tours. Anote também os voos de ida e volta do passeio. Se ainda não comprou a passagem, basta a data. Se o passeio for de ônibus, pode deixar em branco.';
  }

  @override
  String get tfKindOut => 'Voo para o passeio';

  @override
  String get tfKindReturn => 'Voo de volta do passeio';

  @override
  String get tfKindOther => 'Outro voo';

  @override
  String get tfArrivalLeg => 'Voo para a conferência';

  @override
  String get tfHomeLeg => 'Voo para casa';

  @override
  String get tfHomeNextStep => 'Você anota no próximo passo';

  @override
  String get tfHomeFromTourHint =>
      'No próximo passo, anote o voo que sai do aeroporto do passeio';

  @override
  String get tfNotEntered => 'Ainda não anotado';

  @override
  String get tfDirectHome => 'Volto para casa direto do passeio';

  @override
  String get tfDirectHomeSub => 'Não volto para a cidade da conferência';

  @override
  String get tfAddOut => 'Anotar voo para o passeio';

  @override
  String get tfAddReturn => 'Anotar voo de volta';

  @override
  String get tfAddOther => 'Adicionar outro voo (escala, nacional…)';

  @override
  String get tfConfirmed => 'Confirmado';

  @override
  String get tfNoTicket => 'Sem passagem ainda';

  @override
  String get tfTapToEdit => 'Toque para editar';

  @override
  String get tfSheetTitle => 'Voo';

  @override
  String get tfWhichKind => 'Qual voo é?';

  @override
  String get tfTour => 'Passeio';

  @override
  String get tfDate => 'Data';

  @override
  String get tfTime => 'Hora (ex.: 08:10)';

  @override
  String get tfFrom => 'De (aeroporto)';

  @override
  String get tfTo => 'Para (aeroporto)';

  @override
  String get tfNotBooked =>
      'Ainda não comprei a passagem — por enquanto só a data';

  @override
  String get tfNote => 'Observação (como chega do aeroporto etc.)';

  @override
  String get tfWithCompanions => 'Meus acompanhantes estão no mesmo voo';

  @override
  String get tfDeleteLeg => 'Remover voo';

  @override
  String get tfNeedSomething => 'Anote uma data ou um número de voo';

  @override
  String get tfSaved => 'Viagens do passeio salvas';

  @override
  String get tfNoLegs => 'Nenhum voo anotado';

  @override
  String get tfmTitle => 'Viagens dos passeios';

  @override
  String get tfmAll => 'Todos';

  @override
  String get tfmDirect => 'Direto para casa';

  @override
  String tfmMissing(int total, int ret, int home) {
    return 'De $total inscritos em passeios, $ret não anotaram o voo de volta e $home não anotaram o voo para casa.';
  }

  @override
  String get tfmShowNames => 'Ver quem';

  @override
  String tfmDirectFrom(String airport) {
    return 'Sai de $airport · sem transfer';
  }

  @override
  String get tfmDateOnly => 'Só a data · hora desconhecida';

  @override
  String get tfmNoDate => 'Data desconhecida';

  @override
  String get tfmEmpty => 'Ninguém anotou ainda um voo de passeio.';

  @override
  String get tfmMissingReturn => 'Sem voo de volta';

  @override
  String get tfmMissingHome => 'Sem voo para casa';

  @override
  String get dashRosterMenu => 'Participantes · editar dados';

  @override
  String get dashRosterMenuSub =>
      'Abra qualquer pessoa para corrigir nome, acompanhantes, passeios e voos';

  @override
  String get peOpenHint => 'Toque um nome para editar os dados';

  @override
  String get cxTitle => 'Cancelar sua participação?';

  @override
  String cxTitleAdmin(String name) {
    return 'Cancelar a participação de $name?';
  }

  @override
  String get cxWho => 'Quem não pode vir?';

  @override
  String cxWhoAll(int count) {
    return 'Todos ($count pessoas)';
  }

  @override
  String get cxWhoSome => 'Só alguns acompanhantes';

  @override
  String get cxWhoSomeHint =>
      'Se só alguns não podem vir, não cancele: edite a inscrição e remova-os. O total também diminui.';

  @override
  String get cxWhoSomeHintAdmin =>
      'Se só alguns não podem vir, não cancele: remova-os na aba Acompanhantes.';

  @override
  String get cxGoEdit => 'Editar a inscrição';

  @override
  String get cxWhatHappens => 'Se cancelar';

  @override
  String get cxEffectSeats =>
      'O quarto, o grupo de estudo e os assentos reservados passam para outros.';

  @override
  String get cxEffectKeep =>
      'O que você escreveu fica guardado. Se puder vir, toque em \"Participar de novo\".';

  @override
  String get cxEffectKeepAdmin =>
      'A inscrição e o pagamento ficam guardados e podem ser restaurados depois.';

  @override
  String cxEffectMoney(String amount) {
    return 'Os $amount que você pagou não são devolvidos automaticamente. Um organizador entrará em contato.';
  }

  @override
  String cxEffectMoneyAdmin(String amount) {
    return 'Pagou $amount. Depois de devolver, toque em \"Reembolsado\" em Cancelados.';
  }

  @override
  String get cxReasonTitle => 'Motivo (opcional)';

  @override
  String get cxReasonHealth => 'Saúde';

  @override
  String get cxReasonSchedule => 'Conflito de datas';

  @override
  String get cxReasonCost => 'Custo';

  @override
  String get cxReasonVisa => 'Visto / passaporte';

  @override
  String get cxReasonFamily => 'Família';

  @override
  String get cxReasonOther => 'Outro';

  @override
  String get cxNoteLabel => 'Mensagem para os organizadores';

  @override
  String get cxNoteLabelAdmin => 'Nota';

  @override
  String cxConfirm(int count) {
    return 'Cancelar para $count';
  }

  @override
  String cxDoneAdmin(String name) {
    return 'A participação de $name foi cancelada.';
  }

  @override
  String get myRegTitle => 'Minhas conferências';

  @override
  String get myRegSubmitted => 'Enviada';

  @override
  String get myRegDraft => 'Ainda não enviada';

  @override
  String get myRegPayConfirmed => 'Pagamento confirmado';

  @override
  String get myRegPayPending => 'Pagamento em análise';

  @override
  String myRegHeads(int count) {
    return '$count pessoas';
  }

  @override
  String get myRegOpen => 'Ver · editar inscrição';

  @override
  String get myRegCantGo => 'Não pode ir?';

  @override
  String myRegCancelled(String date) {
    return 'Cancelada · $date';
  }

  @override
  String myRegReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String myRegRefundWaiting(String amount) {
    return 'Pagou $amount — reembolso pendente';
  }

  @override
  String myRegRefunded(String amount, String date) {
    return '$amount reembolsado · $date';
  }

  @override
  String get myRegRejoin => 'Participar de novo';

  @override
  String get myRegRejoinHint =>
      'Sua inscrição é enviada de novo como estava. Os organizadores vão atribuir de novo quarto, grupo e veículo.';

  @override
  String get myRegRejoinDone => 'Você voltou a participar.';

  @override
  String get cxlToRefund => 'A reembolsar';

  @override
  String cxlToRefundSub(int count) {
    return 'Faltam $count';
  }

  @override
  String get cxlFreed => 'Lugares liberados';

  @override
  String cxlPaidWaiting(String amount) {
    return 'Pagou $amount · sem reembolso';
  }

  @override
  String cxlRefunded(String amount, String date) {
    return '$amount reembolsado · $date';
  }

  @override
  String get cxlMarkRefund => 'Reembolsado';

  @override
  String get cxlMarkRefundTitle => 'Marcar como reembolsado';

  @override
  String get cxlRefundAmount => 'Valor devolvido';

  @override
  String get cxlUndoRefund => 'Desfazer marca de reembolso';

  @override
  String get cxlLog => 'Histórico';

  @override
  String get cxlLogEmpty => 'Ainda não há registros.';

  @override
  String get cxlActCancel => 'cancelou';

  @override
  String get cxlActRestore => 'restaurou';

  @override
  String get cxlActResubmit => 'enviou de novo';

  @override
  String cxlActRefund(String amount) {
    return 'marcou reembolso $amount';
  }

  @override
  String get cxlActRefundUndo => 'desfez a marca de reembolso';

  @override
  String get cxlRoleSelf => 'a própria pessoa';

  @override
  String get cxlRoleOwner => 'criador';

  @override
  String get cxlRoleCoAdmin => 'coadministrador';

  @override
  String get cxlRoleDirector => 'diretor';

  @override
  String get dashCancelledMenu => 'Cancelados · histórico';

  @override
  String get dashCancelledMenuSub => 'Reembolsos, restaurar e quem cancelou';

  @override
  String get arrSumTitle => 'Pessoas que chegam';

  @override
  String get arrSumHeadsNote => 'Inclui acompanhantes no mesmo voo.';

  @override
  String get arrSumConfirmed => 'Passagem confirmada';

  @override
  String get arrSumEstimated => 'Estimado (sem passagem)';

  @override
  String arrSumEstShort(int count) {
    return '$count est.';
  }

  @override
  String arrSumOtherFlight(int count) {
    return '$count acompanhantes vêm em outro voo e não são contados.';
  }

  @override
  String get arrSumByAirport => 'Por aeroporto';

  @override
  String get arrSumByDay => 'Por data';

  @override
  String get arrSumNoAirport => 'Sem aeroporto';

  @override
  String get arrSumNoDay => 'Sem data';

  @override
  String sumWantingBreakdown(int regs, int companions) {
    return '$regs inscrições · $companions acompanhantes';
  }

  @override
  String dashStatTotalInclCompanions(int regs, int companions) {
    return '$regs inscrições + $companions acompanhantes';
  }

  @override
  String get xlsMenuAll => 'Todas as tabelas em um só Excel';

  @override
  String get xlsMenuAllSub => 'Uma planilha por tabela';

  @override
  String get xlsMenuOne => 'Uma tabela por vez';

  @override
  String get xlsMaking => 'Criando o arquivo Excel…';

  @override
  String get xlsSheetSummary => 'Resumo';

  @override
  String get xlsSheetCompanions => 'Acompanhantes';

  @override
  String get xlsSheetServiceRoles => 'Funções de serviço';

  @override
  String get xlsSheetDeparture => 'Voos de partida';

  @override
  String get xlsColPrimary => 'Titular';

  @override
  String get xlsColSeparate => 'Inscreve-se à parte';

  @override
  String get xlsColSameFlight => 'Mesmo voo';

  @override
  String get xlsColPaid => 'Pago';

  @override
  String get xlsColTour => 'Passeio';

  @override
  String get xlsColKind => 'Tipo';

  @override
  String get xlsKindSelf => 'Titular';

  @override
  String get xlsKindCompanion => 'Acompanhante';

  @override
  String get xlsColResources => 'Pode ajudar com';

  @override
  String get xlsColNote => 'Nota';

  @override
  String get xlsColRole => 'Função';

  @override
  String get xlsColStatus => 'Status';

  @override
  String get xlsColLead => 'Líder';

  @override
  String get xlsColHeads => 'Pessoas';

  @override
  String get xlsColFlight => 'Voo';

  @override
  String get xlsColAirport => 'Aeroporto';

  @override
  String get xlsColAirportAsTyped => 'Aeroporto (como digitado)';

  @override
  String get xlsColTime => 'Horário';

  @override
  String get xlsColTicket => 'Passagem';

  @override
  String get xlsColCancelledAt => 'Cancelado em';

  @override
  String get xlsColCancelledBy => 'Cancelado por';

  @override
  String get xlsColReason => 'Motivo';

  @override
  String get xlsColRefunded => 'Reembolsado';

  @override
  String get xlsColItem => 'Item';

  @override
  String get xlsColValue => 'Valor';

  @override
  String get xlsSumPeople => 'Total de pessoas (com acompanhantes)';

  @override
  String get xlsSumRegs => 'Inscrições';

  @override
  String get xlsSumCompanions => 'Acompanhantes';

  @override
  String get xlsSumForeign => 'Do exterior (com acompanhantes)';

  @override
  String get xlsYes => 'Sim';

  @override
  String xlsSumTour(String name) {
    return 'Passeio · $name';
  }

  @override
  String xlsSumArrAirport(String name) {
    return 'Aeroporto de chegada · $name';
  }

  @override
  String xlsSumArrDay(String name) {
    return 'Data de chegada · $name';
  }

  @override
  String get rosterTitle => 'Participantes';

  @override
  String get rosterAddTitle => 'Criar uma inscrição';

  @override
  String get rosterAddBody =>
      'Cria a inscrição de alguém que não consegue usar o aplicativo. Preencha país, filial, voos, acompanhantes e pagamento na janela que se abre em seguida.';

  @override
  String get rosterAddEmail => 'E-mail (opcional)';

  @override
  String get rosterAddEmailHint =>
      'Se informado, esta inscrição passa para a conta da pessoa quando ela entrar com este e-mail.';

  @override
  String get rosterAddCreate => 'Criar';

  @override
  String rosterAddDupTitle(String name) {
    return '$name já tem uma inscrição';
  }

  @override
  String get rosterAddDupBody =>
      'Criar a mesma pessoa de novo conta ela e a taxa duas vezes. Crie uma nova só se for outra pessoa com o mesmo nome.';

  @override
  String get rosterAddDupOpen => 'Abrir essa inscrição';

  @override
  String get rosterAddDupCreate => 'É outra pessoa, criar';

  @override
  String get rosterAddAccountExists =>
      'A conta com este e-mail já está inscrita. Abrindo essa inscrição.';

  @override
  String get rosterViewAll => 'Todos';

  @override
  String get rosterViewArrival => 'Chegadas';

  @override
  String get rosterViewDeparture => 'Partidas';

  @override
  String get rosterViewPayments => 'Pagamentos';

  @override
  String get rosterViewMeals => 'Refeições';

  @override
  String get depSumTitle => 'Pessoas que partem';

  @override
  String rosterHostExcluded(String country, int count) {
    return '$count do país anfitrião ($country) ficam fora desta tabela.';
  }

  @override
  String get flxTotal => 'Total';

  @override
  String get flxColDate => 'Data';

  @override
  String get flxColAirports => 'Por aeroporto';

  @override
  String get flxSheetBySlot => 'Por data e hora';

  @override
  String get flxColPeople => 'Pessoas';

  @override
  String get flxNoTime => 'Sem horário';

  @override
  String get flxSheetList => 'Lista';

  @override
  String get annToCountry => 'Um país';

  @override
  String get annPickCountry => 'Qual país?';

  @override
  String get annWhere =>
      'Eles leem em Avisos, na tela inicial do app. Celulares com notificações ativadas também recebem um push.';

  @override
  String annReadOf(int read, int total) {
    return '$read de $total leram';
  }

  @override
  String annPushed(int count) {
    return 'push para $count aparelhos';
  }

  @override
  String get inboxTitle => 'Avisos';

  @override
  String inboxNew(int count) {
    return '$count novos';
  }

  @override
  String get inboxMarkAll => 'Marcar tudo como lido';

  @override
  String inboxShowAll(int count) {
    return 'Ver todos ($count)';
  }

  @override
  String get svcByTask => 'Por tarefa';

  @override
  String get svcByPerson => 'Por pessoa';

  @override
  String svcTaskCount(int count) {
    return '$count pessoas';
  }

  @override
  String get annStepWho => 'Para quem';

  @override
  String get annStepWhat => 'O quê';

  @override
  String get annGroupEveryone => 'Todos';

  @override
  String get annGroupPick => 'Escolher';

  @override
  String get annGroupTodo => 'Com algo pendente';

  @override
  String annWillReach(String who, int count) {
    return '$who · vai para $count';
  }

  @override
  String annPushNote(int count) {
    return '$count recebem alerta no celular · os demais leem nos avisos do app';
  }

  @override
  String get annNobody => 'Ninguém receberia';

  @override
  String get annPickFirst => 'Escolha para quem enviar';

  @override
  String get annAutoTranslate =>
      'Traduzido automaticamente para o idioma de cada um';

  @override
  String get annPreviewTitle => 'Assim eles verão';

  @override
  String get annPreviewEmpty => 'Seu aviso aparece aqui';

  @override
  String get annPreviewFrom => 'Mana · Aviso · agora';

  @override
  String annSendTo(int count) {
    return 'Enviar para $count';
  }

  @override
  String rtDday(int days) {
    return 'D-$days';
  }

  @override
  String rtStartsOn(String date) {
    return 'Começa em $date';
  }

  @override
  String get rtSeeYou => 'Até breve!';

  @override
  String rtDayOf(int day) {
    return 'Dia $day';
  }

  @override
  String get rtRoom => 'Meu quarto';

  @override
  String get rtGroup => 'Meu grupo';

  @override
  String get rtService => 'Meu serviço';

  @override
  String get rtNotYet => 'Ainda não';

  @override
  String get rtRoommates => 'Dividem o quarto';

  @override
  String rtFloor(String floor) {
    return 'Andar $floor';
  }

  @override
  String rtGroupMeetsAt(String place) {
    return 'Local do grupo: $place';
  }

  @override
  String get myHomeButton => 'Ver minha tela inicial';

  @override
  String get myHomeButtonSub => 'Meu programa, grupo e quarto';

  @override
  String get myHomeTitle => 'Minha tela inicial';

  @override
  String get myHomeEmpty => 'Você ainda não se inscreveu em um retiro próximo.';

  @override
  String get rtRoomAlone => 'Ainda não há mais ninguém neste quarto';

  @override
  String rtRoomFloor(String floor) {
    return 'Andar $floor';
  }

  @override
  String get rtGroupMembers => 'Membros do grupo';

  @override
  String get rtGroupAlone => 'Ainda não há mais ninguém neste grupo';

  @override
  String get rtGroupLeader => 'Líder';

  @override
  String get rtGroupPlace => 'Local';

  @override
  String get rtTapTwiceHint =>
      'Toque duas vezes num botão para ver colegas de quarto ou do grupo';

  @override
  String get rtProgram => 'Programa do retiro';

  @override
  String get rtFullSchedule => 'Programação completa';

  @override
  String get rtNoSchedule => 'A programação ainda não foi publicada';

  @override
  String get rtAssignPending =>
      'Seu quarto e seu grupo de estudo aparecerão aqui quando forem publicados';

  @override
  String get crqButton => 'Pedir uma mudança';

  @override
  String get crqTitle => 'O que você gostaria de mudar?';

  @override
  String get crqPrivacyNote =>
      'Só os organizadores veem. A pessoa que você indicar não é avisada.';

  @override
  String get crqSectionGroup => 'Estudo bíblico';

  @override
  String get crqSectionRoom => 'Hospedagem';

  @override
  String get crqLanguage => 'Quero mudar de idioma';

  @override
  String get crqWith => 'Quero ficar com alguém';

  @override
  String get crqLanguagePick => 'Escolha o idioma em que quer estudar';

  @override
  String get crqWithName => 'Nome da pessoa';

  @override
  String get crqNote => 'Mensagem (opcional)';

  @override
  String get crqSend => 'Enviar';

  @override
  String get crqSent => 'Enviado aos organizadores';

  @override
  String get crqMine => 'Seus pedidos';

  @override
  String get crqStatusOpen => 'Ainda não revisado';

  @override
  String get crqStatusDone => 'Feito';

  @override
  String get crqStatusDismissed => 'Não aplicado';

  @override
  String get crqWithdraw => 'Retirar';

  @override
  String crqSummaryLanguage(String languages) {
    return 'Idioma do estudo → $languages';
  }

  @override
  String crqSummaryWithGroup(String name) {
    return 'Grupo de estudo: com $name';
  }

  @override
  String crqSummaryWithRoom(String name) {
    return 'Hospedagem: com $name';
  }

  @override
  String get crqNeedLanguage => 'Escolha pelo menos um idioma';

  @override
  String get crqNeedName => 'Escreva um nome';

  @override
  String get asnPublish => 'Publicar';

  @override
  String get asnPublished => 'Publicado';

  @override
  String get asnUnpublish => 'Despublicar';

  @override
  String get asnPublishTitle => 'Mostrar grupos e quartos aos participantes?';

  @override
  String get asnPublishBody =>
      'Os participantes verão logo na tela inicial seu grupo, os colegas de grupo, o quarto e com quem o dividem, mesmo antes dos dois dias que antecedem o retiro.';

  @override
  String get asnUnpublishTitle => 'Despublicar?';

  @override
  String get asnUnpublishBody =>
      'Os grupos e quartos deixarão de aparecer na tela inicial dos participantes.';

  @override
  String get asnRequestsTitle => 'Pedidos de mudança';

  @override
  String get asnRequestsHint =>
      'Pedidos deixados pelos participantes. A pessoa indicada não é avisada. Você só vê os pedidos da sua área (grupos ou quartos).';

  @override
  String get asnRequestsEmpty => 'Ainda não há pedidos';

  @override
  String get asnMultiLangPick => 'Vários idiomas — escolha você';

  @override
  String get rtArrivalMissingTitle => 'Falta o seu horário de chegada';

  @override
  String rtArrivalMissingBody(String date) {
    return 'Informe a que horas você chega em $date para que alguém espere por você no aeroporto.';
  }

  @override
  String get rtArrivalFix => 'Adicionar horário de chegada';

  @override
  String get rtSchedule => 'Programação';

  @override
  String get rtLibrary => 'Materiais';

  @override
  String get rtGettingThere => 'Como chegar';

  @override
  String get rtToday => 'Hoje';

  @override
  String get rtNext => 'A seguir';

  @override
  String get rtNow => 'Acontecendo agora';

  @override
  String rtInMinutes(int minutes) {
    return 'Começa em $minutes min';
  }

  @override
  String get rtDoneToday => 'Por hoje é só';

  @override
  String get annSpecialToggle => 'Mostrar em tela cheia e pedir “Entendi”';

  @override
  String get annSpecialHint =>
      'Cobre o app até cada pessoa tocar em Entendi. Use só para o que todos precisam saber.';

  @override
  String get annSpecialBadge => 'Mensagem especial';

  @override
  String annAckOf(int ack, int total) {
    return '$ack de $total confirmaram';
  }

  @override
  String annShowUnacked(int count) {
    return 'Ver os $count que faltam';
  }

  @override
  String get annUnackedTitle => 'Ainda não confirmaram';

  @override
  String spHeader(String program) {
    return 'Mensagem especial · $program';
  }

  @override
  String get spGotIt => 'Entendi';

  @override
  String get spGotItNote => 'Os organizadores verão que você confirmou.';

  @override
  String get rtArrivalDay => 'Dia de chegada';

  @override
  String get rtDepartureDay => 'Dia de partida';

  @override
  String rtLands(String time) {
    return 'Chega às $time';
  }

  @override
  String rtTakesOff(String time) {
    return 'Parte às $time';
  }

  @override
  String get rtTimeUnknown => 'horário não definido';

  @override
  String rtRideLeaves(String time) {
    return 'Seu veículo sai às $time';
  }

  @override
  String get rtMeetPoint => 'Ponto de encontro';

  @override
  String get rtVehicle => 'Veículo';

  @override
  String get rtDriver => 'Motorista';

  @override
  String rtRidingWith(int count) {
    return 'Mais $count no mesmo veículo';
  }

  @override
  String get rtCallDriver => 'Ligar para o motorista';

  @override
  String get rtNoRideYet =>
      'Seu veículo ainda não foi definido. Avisaremos você.';

  @override
  String get colArrDate => 'Data de chegada';

  @override
  String get colArrTime => 'Hora de chegada';

  @override
  String get colDepDate => 'Data de partida';

  @override
  String get colDepTime => 'Hora de partida';

  @override
  String get colFlightNo => 'Voo';

  @override
  String get colArrivalCare => 'Recepção · Hospedagem';

  @override
  String get carePickupBy => 'Recebe';

  @override
  String get careLodging => 'Hospedagem';

  @override
  String careEditTitle(String name) {
    return 'Recepção e hospedagem: $name';
  }

  @override
  String get carePickupHint => 'Quem vai ao aeroporto';

  @override
  String get careLodgingHint => 'Hotel, casa de família, local do retiro…';

  @override
  String get careSaveFailed => 'Não foi possível salvar. Tente novamente.';

  @override
  String rosterCompanionOf(String name) {
    return 'acompanha $name';
  }

  @override
  String asnDemandCouple(int people, int units) {
    return 'Quarto de casal/família: $people pessoas ($units famílias)';
  }

  @override
  String asnDemandDorm(int people) {
    return 'Quarto compartilhado: $people pessoas';
  }

  @override
  String asnCoupleRoomCount(int count, int beds) {
    return 'Quartos de casal: $count ($beds camas)';
  }

  @override
  String asnFamilyRoomCount(int count, int beds) {
    return 'Quartos de família: $count ($beds camas)';
  }

  @override
  String asnMixedShort(int beds) {
    return 'Faltam $beds camas de casal/família';
  }

  @override
  String get colGreeter => 'Recebe';

  @override
  String get colPickupBy => 'Busca';

  @override
  String get colAfterLodging => 'Hospedagem após o retiro';

  @override
  String get careTapToWrite => 'Toque para escrever';

  @override
  String get colDepartureDriver => 'Até o aeroporto';

  @override
  String get colDepartureNote => 'Observações';

  @override
  String get colBeforeLodging => 'Hospedagem antes do retiro';

  @override
  String asnRosterTitle(int count) {
    return '$count participantes';
  }

  @override
  String get asnRosterSearch => 'Buscar por nome, capítulo, país ou idioma';

  @override
  String get asnRoomSearch => 'Procurar quarto pelo nome';

  @override
  String get asnSearchNoHit =>
      'Nenhum quarto ou grupo tem esse nome; todos são mostrados';

  @override
  String get asnFilterAll => 'Todos';

  @override
  String get asnFilterAssigned => 'Atribuídos';

  @override
  String get asnRosterDragHint =>
      'Arraste um nome para um grupo ou toque nele para escolher';

  @override
  String get asnRosterNoMatch => 'Ninguém corresponde';

  @override
  String asnMovedTo(String name, String group) {
    return '$name → $group';
  }

  @override
  String get asnRemoveFromGroup => 'Tirar do grupo';

  @override
  String get colStudyLang => 'Idioma de estudo';

  @override
  String get colStudyGroup => 'Grupo de estudo';

  @override
  String get colRoom => 'Quarto';

  @override
  String get bioSignIn => 'Entrar com digital ou rosto';

  @override
  String get bioReasonSignIn => 'Entrar no Mana';

  @override
  String get bioReasonEnable => 'Ativar a entrada com digital ou rosto';

  @override
  String get bioPromptTitle => 'Confirme que é você';

  @override
  String get bioOfferTitle => 'Entrar com digital ou rosto da próxima vez?';

  @override
  String get bioOfferBody =>
      'Neste aparelho você entrará com sua digital ou rosto, sem usar de novo sua conta Google ou Apple. Ao sair, isso é desativado.';

  @override
  String get bioOfferLater => 'Mais tarde';

  @override
  String get bioOfferEnable => 'Ativar';

  @override
  String get bioMenuOn => 'Ativar entrada com digital/rosto';

  @override
  String get bioMenuOff => 'Desativar entrada com digital/rosto';

  @override
  String get bioEnabled => 'Entrada com digital/rosto ativada';

  @override
  String get bioDisabled => 'Entrada com digital/rosto desativada';

  @override
  String get bioFailed =>
      'Não foi possível entrar com digital ou rosto. Entre com Google ou Apple.';
}
