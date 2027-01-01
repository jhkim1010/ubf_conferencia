// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Mana';

  @override
  String get languageTitle => '언어';

  @override
  String get languageSystem => '기기 언어 따르기';

  @override
  String get actionCancel => '취소';

  @override
  String get actionSave => '저장';

  @override
  String get actionConfirm => '확인';

  @override
  String get actionDelete => '삭제';

  @override
  String get actionEdit => '편집';

  @override
  String get actionAdd => '추가';

  @override
  String get actionNext => '다음';

  @override
  String get actionPrevious => '이전';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionClose => '닫기';

  @override
  String get actionLogout => '로그아웃';

  @override
  String get commonLoading => '불러오는 중…';

  @override
  String get commonError => '문제가 발생했습니다';

  @override
  String get commonRequired => '필수';

  @override
  String get commonOptional => '선택';

  @override
  String get setupTitle => '편성 준비';

  @override
  String get setupTabRooms => '숙소';

  @override
  String get setupTabGroups => '말씀조';

  @override
  String get appTagline => '수양회 참가자 등록 시스템';

  @override
  String get authSignInGoogle => '구글 어카운트로 로그인하기';

  @override
  String get authSignInDev => '테스트 로그인 (dev@test.com)';

  @override
  String get authTermsNotice => '로그인하면 이용약관에 동의하는 것으로 간주합니다.';

  @override
  String authGoogleFailed(String error) {
    return '구글 로그인 실패: $error';
  }

  @override
  String get authSignInApple => 'Apple로 로그인';

  @override
  String authAppleFailed(String error) {
    return 'Apple 로그인 실패: $error';
  }

  @override
  String get accountDelete => '계정 삭제';

  @override
  String get accountDeleteTitle => '계정을 지우시겠습니까?';

  @override
  String get accountDeleteBody =>
      '계정과 함께 모든 수양회 등록, 입금 기록, 동반자, 방·조 배정, 명함이 지워집니다. 되돌릴 수 없습니다.';

  @override
  String get accountDeleteConfirm => '지우기';

  @override
  String get accountDeleteDone => '계정을 지웠습니다.';

  @override
  String get accountDeleteBlockedOwner =>
      '수양회를 만든 사람이라 지울 수 없습니다. 먼저 수양회를 지우거나 담당자에게 문의해 주십시오.';

  @override
  String authDevFailed(String error) {
    return '테스트 로그인 실패: $error';
  }

  @override
  String get profileTitle => '프로필 설정';

  @override
  String get profileSubtitle => '참가 등록에 사용할 기본 정보를 입력하세요.\n한 번만 입력하면 됩니다.';

  @override
  String get profileNameLabel => '이름 *';

  @override
  String get profileNameHint => '실명을 입력하세요';

  @override
  String get profileNameRequired => '이름을 입력하세요';

  @override
  String get profileAgeLabel => '나이 *';

  @override
  String get profileAgeHint => '예: 28';

  @override
  String get profileAgeInvalid => '올바른 나이를 입력하세요';

  @override
  String get profileRegionLabel => '거주 국가 *';

  @override
  String get profileRegionHint => '국가를 검색·선택하세요';

  @override
  String get profileRegionRequired => '거주 국가를 선택하세요';

  @override
  String get profileSaveStart => '저장하고 시작하기';

  @override
  String profileSaveFailed(String error) {
    return '저장 실패: $error';
  }

  @override
  String get homeLogoutConfirmBody => '로그아웃하시겠습니까?\n다른 계정으로 로그인할 수 있습니다.';

  @override
  String get homeDirectorMode => 'Director 모드';

  @override
  String get homeManageMenu => '관리 메뉴';

  @override
  String get homeCreateProgram => '새 프로그램 생성';

  @override
  String get homeCreateProgramSub => 'UUID를 생성하고 프로그램을 설정합니다';

  @override
  String get homeProgramList => '내 프로그램 목록';

  @override
  String get homeProgramListDirectorSub => '생성한 프로그램을 관리합니다';

  @override
  String get homeProgramListAdminSub => '담당 프로그램을 관리합니다';

  @override
  String get homeAssignAdmins => '관리자 배정';

  @override
  String get homeAssignAdminsSub => '프로그램별 admin을 지정합니다';

  @override
  String get homeDirectorInfo => 'Director는 모든 프로그램을 관리하고 admin을 지정할 수 있습니다.';

  @override
  String get homeAdminMode => '관리자(Admin) 모드';

  @override
  String get homeAdminInfo => '프로그램 생성 후 UUID를 참가자들에게 공유하세요.';

  @override
  String get homeJoinTitle => '프로그램 참가';

  @override
  String get homeJoinSub => '리더에게 받은 UUID를 입력하여 프로그램에 참가하세요.';

  @override
  String get homeUuidLabel => '프로그램 UUID';

  @override
  String get homeJoinButton => '참가하기';

  @override
  String get homeRecentPrograms => '최근 참가한 프로그램';

  @override
  String get homeRemoveFromList => '목록에서 제거';

  @override
  String get homeBecomeLeader => '리더이신가요? 리더로 전환하기';

  @override
  String get homeLeaderCheckTitle => '지부장 확인';

  @override
  String homeLeaderCheckBody(String email) {
    return '로그인하신 이메일($email)이 다음 챕터의 지부장으로 등록되어 있습니다:';
  }

  @override
  String homeLeaderContinent(String value) {
    return '대륙: $value';
  }

  @override
  String homeLeaderNation(String value) {
    return '국가: $value';
  }

  @override
  String homeLeaderChapter(String value) {
    return '챕터: $value';
  }

  @override
  String get homeLeaderCheckPrompt => '지부장(리더)으로 등록하시겠습니까?';

  @override
  String get homeLeaderDeclineParticipant => '아니오, 참가자로 계속';

  @override
  String get homeLeaderConfirmRegister => '예, 리더로 등록';

  @override
  String get commonSaved => '저장되었습니다';

  @override
  String commonErrorDetail(String error) {
    return '오류: $error';
  }

  @override
  String get sectionDisabled => '이 섹션은 비활성화되어 있습니다';

  @override
  String get flightSkipTitle => '항공편 입력 생략';

  @override
  String flightSkipBody(String dir) {
    return '개최 국가와 동일한 국가에 거주하셔서 $dir 항공편 입력이 생략됩니다. 비행기로 오시면 아래에서 추가하세요.';
  }

  @override
  String get flightSkipAdd => '항공편 정보 추가';

  @override
  String get flightSkipCollapse => '항공편 생략';

  @override
  String get regTitle => '등록';

  @override
  String get regInvalidProgram => '유효하지 않은 프로그램 UUID입니다';

  @override
  String get regScheduleTooltip => '프로그램 일정';

  @override
  String get regSaveDraft => '임시저장';

  @override
  String get regReviewSummary => '요약 확인';

  @override
  String get regStepPersonal => '개인 정보';

  @override
  String get regStepArrival => '도착 비행기';

  @override
  String get regStepDeparture => '출발 비행기';

  @override
  String get regStepFood => '음식';

  @override
  String get regStepOptions => '투어/옵션';

  @override
  String get regStepRoommate => '룸메이트';

  @override
  String get regStepVolunteer => '자원봉사';

  @override
  String get roommateQuestion => '같이 머물고 싶은 분이 있으신가요?';

  @override
  String get roommateHelp =>
      '룸메이트 희망자의 이름(성경이름 또는 본명)을 입력해 주세요.\n최대한 반영하도록 노력하겠습니다.';

  @override
  String get roommateFieldLabel => '룸메이트 희망 (선택)';

  @override
  String get roommateFieldHint => '예: 베드로, 요한 (같은 방 희망)\n또는 \"없음\"으로 입력';

  @override
  String get roommateNotice => '룸메이트 배정은 리더의 재량으로 조정될 수 있습니다.';

  @override
  String get optionsNone => '이 프로그램에는 특별 옵션이 없습니다';

  @override
  String get optionsSelectPrompt => '참여할 프로그램을 선택하세요 (복수 선택 가능)';

  @override
  String get optionsFree => '무료';

  @override
  String get optionsSelectedTotal => '선택한 옵션 합계';

  @override
  String get genderMale => '남';

  @override
  String get genderFemale => '여';

  @override
  String get regContinent => '대륙 *';

  @override
  String get regContinentHint => '대륙 선택';

  @override
  String get regNation => '국가 *';

  @override
  String get regNationHint => '국가 선택';

  @override
  String get regNationDisabled => '대륙을 먼저 선택하세요';

  @override
  String get regChapter => '챕터 *';

  @override
  String get regChapterHint => '챕터 선택';

  @override
  String get regChapterNoneHint => '해당 국가에 등록된 챕터가 없습니다. 아래에 직접 입력하세요.';

  @override
  String get regChapterManualHint => '목록에 없으면 아래에 직접 입력하세요';

  @override
  String get regBranch => '지부명 *';

  @override
  String get regBranchHint => '예: Tokyo, Chicago';

  @override
  String get regRealName => '본명 *';

  @override
  String get regBibleName => '성경 이름';

  @override
  String get regBibleNameHint => '예: 베드로, 마리아';

  @override
  String get regGender => '성별';

  @override
  String get regAge => '나이 *';

  @override
  String get foodMedicalTitle => '질병 유무';

  @override
  String get foodMedicalHint => '당뇨, 고혈압, 알레르기 등 특이 질환을 입력하세요 (없으면 비워두세요)';

  @override
  String get foodRestrictionTitle => '섭취 불가능한 음식';

  @override
  String get foodRestrictionHelp => '아래에서 선택하거나 직접 입력하세요';

  @override
  String get foodRestrictionInputHint => '섭취 불가능한 음식을 입력하세요';

  @override
  String get foodVegetarian => '채식주의자 (Vegetarian)';

  @override
  String get foodVegan => '비건 (Vegan)';

  @override
  String get foodHalal => '할랄 (Halal)';

  @override
  String get foodKosher => '코셔 (Kosher)';

  @override
  String get foodGluten => '글루텐 불내증';

  @override
  String get foodPeanut => '땅콩 알레르기';

  @override
  String get foodDairy => '유제품 알레르기';

  @override
  String get foodSeafood => '해산물 알레르기';

  @override
  String get foodNone => '없음';

  @override
  String get foodBreakfastTitle => '아침 식사';

  @override
  String get foodSkipBreakfast => '아침 식사를 주로 하지 않습니다';

  @override
  String get foodSkipBreakfastSub => '식사 준비 인원 파악에 사용됩니다';

  @override
  String get flightArrival => '도착';

  @override
  String get flightDeparture => '출발';

  @override
  String flightInfoTitle(String dir) {
    return '$dir 비행기 정보';
  }

  @override
  String flightDateLabel(String dir) {
    return '$dir 날짜 *';
  }

  @override
  String flightAirportLabel(String dir) {
    return '$dir 공항';
  }

  @override
  String flightTimeLabel(String dir) {
    return '$dir 예정 시각';
  }

  @override
  String get flightPickDate => '날짜를 선택하세요';

  @override
  String get flightPickTime => '시각을 선택하세요 (공항 현지 시각)';

  @override
  String get flightNumber => '항공편 번호';

  @override
  String get flightNumberHint => '예: KE123, OZ456';

  @override
  String get flightAutoSearch => '항공편 자동 조회';

  @override
  String get flightNotFound => '항공편 정보를 찾을 수 없습니다. 직접 입력해 주세요.';

  @override
  String flightStatus(String value) {
    return '상태: $value';
  }

  @override
  String get flightAutoFillHint => '항공편 번호 검색 시 자동 입력';

  @override
  String get volQuestion => '프로그램 진행에 도움을 드릴 수 있나요?';

  @override
  String get volHelp => '해당되는 항목을 모두 선택해 주세요. (선택 사항)';

  @override
  String get volOtherLabel => '기타 도움 가능한 내용 (선택)';

  @override
  String get volOtherHint => '위 목록에 없는 재능이나 자원을 적어주세요';

  @override
  String get volPiano => '피아노';

  @override
  String get volGuitar => '기타';

  @override
  String get volBass => '베이스';

  @override
  String get volDrums => '드럼';

  @override
  String get volViolin => '바이올린';

  @override
  String get volWorshipLead => '워십 인도';

  @override
  String get volVocals => '보컬';

  @override
  String get volTranslation => '통역/번역';

  @override
  String get volPhotography => '사진/영상';

  @override
  String get volSound => '음향';

  @override
  String get volDesign => '디자인';

  @override
  String get volIt => 'IT/기술';

  @override
  String get volChildcare => '어린이 돌봄';

  @override
  String get volCooking => '요리/주방';

  @override
  String get volDriving => '차량 운전';

  @override
  String get volMedical => '의료/구급';

  @override
  String get summaryTitle => '등록 요약';

  @override
  String get summarySectionProgram => '프로그램';

  @override
  String get summaryName => '이름';

  @override
  String get summaryLocation => '장소';

  @override
  String get summaryPeriod => '기간';

  @override
  String get summaryCountry => '국가';

  @override
  String get summaryBranch => '지부';

  @override
  String get summaryRealName => '본명';

  @override
  String get summaryBibleName => '성경이름';

  @override
  String get summaryAge => '나이';

  @override
  String get summaryFlightNo => '항공편';

  @override
  String get summaryArrAirport => '도착 공항';

  @override
  String get summaryArrTime => '도착 예정';

  @override
  String get summaryDepAirport => '출발 공항';

  @override
  String get summaryDepTime => '출발 예정';

  @override
  String get summarySectionFood => '음식 특별 사항';

  @override
  String get summarySectionOptions => '선택한 프로그램';

  @override
  String get summarySectionRoommate => '룸메이트 희망';

  @override
  String get summaryTotalCost => '총 납부 비용';

  @override
  String summaryCoveredBy(String name) {
    return '$name 님 등록에서 함께 냅니다';
  }

  @override
  String get summaryNoPaidOptions => '선택한 유료 옵션이 없습니다';

  @override
  String get summaryViewImmigration => '입국 안내 카드 보기';

  @override
  String get summarySubmit => '최종 제출';

  @override
  String get summaryEditBtn => '수정하기';

  @override
  String get summarySubmitConfirm =>
      '등록 정보를 최종 제출하시겠습니까?\n제출 후에는 수정이 제한될 수 있습니다.';

  @override
  String get summarySubmitDone => '제출 완료';

  @override
  String get summarySubmitDoneMsg => '등록이 성공적으로 제출되었습니다.\n담당자가 확인 후 연락드립니다.';

  @override
  String summarySubmitFailed(String error) {
    return '제출 실패: $error';
  }

  @override
  String get commonNoName => '이름 미입력';

  @override
  String unitPeople(int count) {
    return '$count명';
  }

  @override
  String unitCases(int count) {
    return '$count건';
  }

  @override
  String get dashTitle => '대시보드';

  @override
  String get dashExport => '내보내기';

  @override
  String get dashExportExcel => 'Excel로 내보내기';

  @override
  String get dashExportCsv => 'CSV로 내보내기';

  @override
  String get dashEditSettings => '프로그램 설정 편집';

  @override
  String get dashSetupSubtitle => '숙소·말씀조를 정의합니다 (배정 전 단계)';

  @override
  String get dashPendingPayments => '입금 확인 대기';

  @override
  String get dashViewAll => '전체 보기';

  @override
  String get dashNoPendingPayments => '입금 대기 중인 항목이 없습니다';

  @override
  String get dashAttendeeList => '참가자 목록';

  @override
  String get dashNoAttendees => '아직 등록된 참가자가 없습니다';

  @override
  String get dashSendNotice => '그룹 공지 전송';

  @override
  String get dashNoStats => '통계 데이터 없음';

  @override
  String get dashStatTotal => '총 등록';

  @override
  String dashStatTotalWithCompanions(int count) {
    return '총 등록 · 동반 $count명 별도';
  }

  @override
  String get dashStatSubmitted => '등록 완료';

  @override
  String get dashStatFoodRestriction => '식사 제한';

  @override
  String get dashStatPendingPayment => '입금 대기';

  @override
  String get dashStatArrival => '도착 비행';

  @override
  String get dashStatConfirmedPayment => '입금 확인';

  @override
  String get dashPaymentPending => '확인 대기';

  @override
  String get dashStatusDone => '완료';

  @override
  String get dashStatusInProgress => '진행중';

  @override
  String get pcTitle => '프로그램 생성 완료';

  @override
  String get pcHeading => '프로그램이 생성되었습니다!';

  @override
  String get pcShareUuid => '아래 UUID를 참가자들에게 공유하세요';

  @override
  String get pcCopy => '복사하기';

  @override
  String get pcCopied => 'UUID가 복사되었습니다';

  @override
  String get pcInfo => '참가자들은 이 UUID를 앱에 입력하여 등록할 수 있습니다.';

  @override
  String get pcGoDashboard => '대시보드로 이동';

  @override
  String get pcGoHome => '홈으로';

  @override
  String get cpProgramType => '프로그램 유형';

  @override
  String get cpTypeLocal => '지역 수양회';

  @override
  String get cpTypeInternational => '국제 수양회';

  @override
  String get cpLocalNote => '지역 수양회: 항공편·투어 섹션은 자동으로 비활성화됩니다';

  @override
  String get cpBasicInfo => '기본 정보';

  @override
  String get cpNameLabel => '프로그램 이름 *';

  @override
  String get cpNameHint => '예: 2025 여름 수양회';

  @override
  String get cpNameRequired => '프로그램 이름을 입력하세요';

  @override
  String get cpLocationLabel => '장소 *';

  @override
  String get cpLocationHint => '예: 제주도 국제 컨벤션 센터';

  @override
  String get cpLocationRequired => '장소를 입력하세요';

  @override
  String get cpStartDate => '시작일 선택';

  @override
  String get cpEndDate => '종료일 선택';

  @override
  String get cpPeriod => '기간 선택 (시작 ~ 종료)';

  @override
  String get cpHostCountry => '개최 국가';

  @override
  String get cpHostCountryHint => '국가를 검색·선택하세요';

  @override
  String get cpHostCountryHelp => '거주 국가가 개최 국가와 같은 참가자는 항공편 입력이 생략됩니다';

  @override
  String get cpImmigrationInfo => '입국 안내 정보';

  @override
  String get cpImmigrationDesc => '참가자가 공항 입국 시 감사관에게 보여줄 정보입니다 (선택)';

  @override
  String get cpNearestAirport => '가까운 공항';

  @override
  String get cpAirportHint => '예: 인천국제공항 (ICN)';

  @override
  String get cpContacts => '현장 대표 연락처 (2명)';

  @override
  String get cpName1 => '이름 1';

  @override
  String get cpName1Hint => '홍길동';

  @override
  String get cpPhone1 => '전화번호 1';

  @override
  String get cpName2 => '이름 2';

  @override
  String get cpName2Hint => '김철수';

  @override
  String get cpPhone2 => '전화번호 2';

  @override
  String get cpSectionsTitle => '등록 섹션 활성화';

  @override
  String get cpSectionsDesc => '참가자에게 보여줄 항목을 선택하세요';

  @override
  String get cpSecVolunteer => '프로그램 진행 도움 자원 (악기, 번역 etc)';

  @override
  String get cpSpecialOptions => '특별 프로그램/투어 옵션';

  @override
  String get cpOptionsDesc => '옵션별 비용을 설정하면 참가자가 선택할 수 있습니다';

  @override
  String cpOptionCost(String value) {
    return '비용: $value';
  }

  @override
  String get cpOptionName => '옵션명';

  @override
  String get cpOptionNameHint => '제주 투어 A코스';

  @override
  String get cpOptionCostLabel => '비용';

  @override
  String get cpCreateButton => '프로그램 생성 (UUID 발급)';

  @override
  String get cpDupTitle => '이미 존재하는 프로그램';

  @override
  String get cpDupBody =>
      '같은 이름과 시작일의 프로그램이 이미 있습니다.\n기존 프로그램의 UUID 화면으로 이동할까요?';

  @override
  String get cpDupGoExisting => '기존 프로그램으로';

  @override
  String cpCreateFailed(String error) {
    return '프로그램 생성 실패: $error';
  }

  @override
  String get epSaved => '설정이 저장되었습니다';

  @override
  String get epNotFound => '프로그램을 찾을 수 없습니다';

  @override
  String get epTourLocked => '수양회가 이미 시작되어 투어 옵션을 수정할 수 없습니다';

  @override
  String epOptionContact(String value) {
    return '담당: $value';
  }

  @override
  String get epAddOption => '옵션 추가';

  @override
  String get epEditOption => '옵션 편집';

  @override
  String get epSaveChanges => '변경사항 저장';

  @override
  String get epOptionNameReq => '옵션명 *';

  @override
  String get epOptionCostNum => '비용 (숫자)';

  @override
  String get epOptionContactName => '담당자 이름';

  @override
  String get epOptionDesc => '설명 (선택)';

  @override
  String get epPickDate => '날짜 선택';

  @override
  String epPhotos(int count) {
    return '사진 ($count/6)';
  }

  @override
  String get epPhotoUrlTitle => '사진 URL 추가';

  @override
  String get epPhotoUrlLabel => '이미지 주소';

  @override
  String get epCapacity => '정원';

  @override
  String get epSignupDeadline => '신청 마감';

  @override
  String get epBrochureUrl => '브로슈어 링크';

  @override
  String get epVideoUrl => '소개 영상 링크';

  @override
  String get tourCapacityLabel => '잔여 정원';

  @override
  String tourRemaining(int remaining, int capacity) {
    return '$remaining / $capacity명';
  }

  @override
  String get tourFull => '정원 마감';

  @override
  String get tourClosed => '신청 마감';

  @override
  String tourDeadline(String date) {
    return '마감 $date';
  }

  @override
  String get linkCopied => '링크가 복사되었습니다';

  @override
  String get blTitle => '리더 등록';

  @override
  String get blInfo => '리더로 등록하면 수양회 프로그램을 생성하고 참가자를 관리할 수 있습니다.';

  @override
  String get blLoginAccount => '로그인 계정';

  @override
  String get blLeaderName => '리더 이름 *';

  @override
  String get blLeaderNameHint => '참가자들에게 보여질 이름';

  @override
  String get blRegisterButton => '리더 등록 후 이벤트 생성하기';

  @override
  String blLeaderRegFailed(String error) {
    return '리더 등록 실패: $error';
  }

  @override
  String get sosTitle => '긴급 SOS';

  @override
  String get sosHealth => '🚑 건강/의료 응급';

  @override
  String get sosSafety => '🆘 신변 위협';

  @override
  String get sosLost => '🗺️ 길을 잃음';

  @override
  String get sosGpsOff => 'GPS가 꺼져 있습니다. 설정에서 활성화해 주세요.';

  @override
  String get sosPermDenied => '위치 권한이 거부되었습니다. 위치 없이 SOS를 전송합니다.';

  @override
  String sosLocationError(String error) {
    return '위치를 가져올 수 없습니다: $error';
  }

  @override
  String get sosSentTitle => 'SOS 전송 완료';

  @override
  String get sosSentMsg => '관리자에게 긴급 알림이 전송되었습니다.\n잠시만 기다려 주세요.';

  @override
  String sosSendFailed(String error) {
    return '전송 실패: $error';
  }

  @override
  String get sosBanner => '관리자에게 즉시 알림이 전송됩니다.\n긴급한 상황에서만 사용해 주세요.';

  @override
  String get sosSelectType => '상황 유형을 선택하세요';

  @override
  String get sosMessageLabel => '추가 메시지 (선택)';

  @override
  String get sosMessageHint => '현재 상황을 간단히 설명해 주세요';

  @override
  String sosGpsConfirmed(String value) {
    return 'GPS 위치 확인됨 $value';
  }

  @override
  String get sosGpsChecking => 'GPS 위치 확인 중...';

  @override
  String get sosSending => '전송 중...';

  @override
  String get sosSend => 'SOS 전송';

  @override
  String get sosFabConfirm => '관리자에게 긴급 알림을 전송하시겠습니까?';

  @override
  String schLoadFailed(String error) {
    return '일정 로드 실패: $error';
  }

  @override
  String get schAddTitle => '일정 추가';

  @override
  String get schTitleLabel => '제목 *';

  @override
  String get schTitleHint => '개회 예배';

  @override
  String get schDescLabel => '설명 (선택)';

  @override
  String get schPickTime => '시간 선택';

  @override
  String get schTimezone => '타임존';

  @override
  String get schTzAuto => '디바이스 타임존으로 자동 설정됨';

  @override
  String get schTzReset => '디바이스 타임존으로 초기화';

  @override
  String get schAllRequired => '제목, 날짜, 시간을 모두 입력하세요';

  @override
  String schAddFailed(String error) {
    return '추가 실패: $error';
  }

  @override
  String get schTzChangeTitle => '타임존 변경';

  @override
  String get schTzUseDevice => '내 디바이스 타임존 사용';

  @override
  String get schTzExamples => '예: Asia/Seoul, America/New_York, Europe/London';

  @override
  String schTzChangeFailed(String error) {
    return '타임존 변경 실패: $error';
  }

  @override
  String get schDeleteTitle => '일정 삭제';

  @override
  String get schDeleteConfirm => '이 일정을 삭제하시겠습니까?';

  @override
  String schDeleteFailed(String error) {
    return '삭제 실패: $error';
  }

  @override
  String get schEmpty => '등록된 일정이 없습니다';

  @override
  String get immTitle => '입국 안내 카드';

  @override
  String get immFullscreenTooltip => '전체화면 (감사관에게 보여주기)';

  @override
  String get immNotFound => '프로그램 정보를 찾을 수 없습니다.';

  @override
  String get immBanner => '우측 상단 전체화면 버튼을 눌러 감사관에게 보여주세요.';

  @override
  String get immCardPurpose => 'PURPOSE OF VISIT / 방문 목적';

  @override
  String get immCardConference => 'Religious Conference / 종교 수양회';

  @override
  String get immCardVenue => 'VENUE / 장소';

  @override
  String get immCardDate => 'DATE / 기간';

  @override
  String get immCardAirport => 'NEAREST AIRPORT / 가까운 공항';

  @override
  String get immCardContact => 'ON-SITE CONTACT / 현장 연락처';

  @override
  String get immCardFooter =>
      'I am attending the above religious conference as a participant.\n저는 위 종교 수양회 참가자입니다.';

  @override
  String get immExitHint =>
      'Tap anywhere to exit fullscreen\n화면을 탭하면 전체화면이 해제됩니다';

  @override
  String setupRoomsMade(int count) {
    return '만들어진 방 · $count개';
  }

  @override
  String get setupRoomsEmpty => '아직 방이 없습니다.\n우하단 버튼으로 방을 일괄 추가하세요.';

  @override
  String get setupBulkAddRooms => '방 일괄 추가';

  @override
  String setupRoomsAdded(int count) {
    return '방 $count개를 추가했습니다';
  }

  @override
  String get setupReconcileTitle => '정원 대비 등록';

  @override
  String get setupMale => '남자';

  @override
  String get setupFemale => '여자';

  @override
  String setupMixedSeats(int count) {
    return '부부·가족실 $count석 (가족 단위 배정)';
  }

  @override
  String setupRegVsSeats(int regs, int seats) {
    return '등록 $regs · 정원 $seats';
  }

  @override
  String setupSeatShortage(int count) {
    return '$count석 부족';
  }

  @override
  String setupRoomCapacity(int count) {
    return '$count인';
  }

  @override
  String get setupCouple => '부부실';

  @override
  String get setupCoupleSub => '2인·혼성';

  @override
  String get setupFamily => '가족실';

  @override
  String get setupFamilySub => '3~4인·혼성';

  @override
  String get setupDorm => '단체실';

  @override
  String get setupDormSub => '5인+·단일성별';

  @override
  String get setupMixed => '가족(혼성)';

  @override
  String get setupRoomType => '방 유형';

  @override
  String get setupNameRule => '이름 규칙';

  @override
  String get setupNameRuleHint => '예: 3층 3##호';

  @override
  String get setupStartNum => '시작#';

  @override
  String get setupCount => '개수';

  @override
  String get setupCapacity => '정원(인)';

  @override
  String get setupFloor => '층(선택)';

  @override
  String get setupMixedNotAllowed => '혼성 불가';

  @override
  String get setupFamilyAuto => '가족 단위 (혼성) — 자동';

  @override
  String get setupBulkValidation => '이름 규칙·개수·정원을 확인하세요';

  @override
  String setupGroupsMade(int count) {
    return '만들어진 조 · $count개';
  }

  @override
  String get setupGroupsEmpty => '아직 조가 없습니다.\n우하단 버튼으로 조를 만드세요.';

  @override
  String get setupMakeGroups => '조 만들기';

  @override
  String get setupMakeGroupsPrompt => '몇 개의 조를 만들까요? (1조, 2조 … 자동 생성)';

  @override
  String get setupGroupCount => '조 개수';

  @override
  String get setupGroupCountSuffix => '개';

  @override
  String get setupMake => '만들기';

  @override
  String setupGroupsCreated(int count) {
    return '조 $count개를 만들었습니다';
  }

  @override
  String get setupMakeGroupsFirst => '조를 먼저 만들어 주세요';

  @override
  String setupEvenPerGroup(int count) {
    return '조당 $count명씩 균등';
  }

  @override
  String setupUnevenPerGroup(int remCount, int bigger, int base) {
    return '$remCount개 조는 $bigger명, 나머지는 $base명';
  }

  @override
  String get setupGroupSummary => '편성 요약';

  @override
  String setupRegAndGroups(int total, int groups) {
    return '등록 $total명 · $groups개 조';
  }

  @override
  String setupBalancePreview(String preview) {
    return '연령·성비 균형 배정 시 — $preview';
  }

  @override
  String setupLeaderless(int count) {
    return '조장 미지정 $count개';
  }

  @override
  String get setupNoPassageLocation => '본문·장소 미입력';

  @override
  String get setupNoLeader => '조장 미지정';

  @override
  String get setupEditGroupMenu => '조장·본문·장소 편집';

  @override
  String setupEditGroupTitle(String name) {
    return '$name 편집';
  }

  @override
  String get setupGroupName => '조 이름';

  @override
  String get setupLeaderName => '조장(목자) 이름';

  @override
  String get setupLeaderPhone => '조장 연락처';

  @override
  String get setupPassage => '본문 (예: 요한복음 10장)';

  @override
  String get setupLocation => '모임 장소';

  @override
  String get expColNo => '번호';

  @override
  String get expArrFlight => '도착 항공편';

  @override
  String get expArrTime => '도착일시';

  @override
  String get expDepFlight => '출발 항공편';

  @override
  String get expDepTime => '출발일시';

  @override
  String get expOptions => '선택 옵션';

  @override
  String get expTotalCost => '총 비용';

  @override
  String get expPaymentStatus => '입금 상태';

  @override
  String get expSubmittedCol => '등록 완료';

  @override
  String get expUnregistered => '미등록';

  @override
  String get expIncomplete => '미완료';

  @override
  String get expRoster => '참가자 명단';

  @override
  String get regStepCompanion => '동반자';

  @override
  String get regStepBuddy => '함께하기 지목';

  @override
  String get buddyTitle => '함께하고 싶은 사람';

  @override
  String get buddyDesc => '지목하면 상대에게 요청이 갑니다. 상대가 수락해야 확정됩니다.';

  @override
  String get buddyRoommateSection => '룸메이트 요청';

  @override
  String get buddyGroupSection => '말씀조 요청';

  @override
  String get buddySearchHint => '이름·성경이름으로 검색…';

  @override
  String get buddySendRoommate => '룸메이트로 요청';

  @override
  String get buddySendGroup => '같은 조로 요청';

  @override
  String get buddySentSection => '내가 보낸 요청';

  @override
  String get buddyReceivedSection => '받은 요청';

  @override
  String get buddyStatusPending => '대기중';

  @override
  String get buddyStatusAccepted => '수락됨';

  @override
  String get buddyStatusDeclined => '거절됨';

  @override
  String get buddyAccept => '수락';

  @override
  String get buddyDecline => '거절';

  @override
  String get buddyKindRoommate => '룸메이트';

  @override
  String get buddyKindGroup => '말씀조';

  @override
  String get buddyReqSent => '요청을 보냈습니다';

  @override
  String get buddyRoommateSameGenderNote =>
      '룸메이트는 같은 성별 혹은 동반 가족에게만 요청할 수 있어요.';

  @override
  String get buddyReceivedEmpty => '받은 요청이 없습니다';

  @override
  String get buddyNoCandidates => '아직 지목할 다른 참가자가 없습니다';

  @override
  String buddyRequestLine(String kind) {
    return '$kind 요청';
  }

  @override
  String get companionTitle => '동반 가족/참석자';

  @override
  String get companionDesc => '부부·가족이 함께 오면 추가하세요. 인원수·픽업에 각각 반영됩니다.';

  @override
  String get companionAdd => '동반자 추가';

  @override
  String get companionEmpty => '혼자 참석하면 비워두세요.';

  @override
  String get companionLanguage => '사용 언어';

  @override
  String get companionSameFlight => '대표자와 같은 항공편';

  @override
  String get companionArrivalFlightNo => '동반자 도착 항공편';

  @override
  String get companionDepartureFlightNo => '동반자 출발 항공편';

  @override
  String get companionNeedsPickup => '픽업 필요';

  @override
  String companionCount(int count) {
    return '동반자 $count명';
  }

  @override
  String get companionAddTitle => '동반자 추가';

  @override
  String get companionEditTitle => '동반자 편집';

  @override
  String get asnTitle => '배정';

  @override
  String get asnAutoAssign => '자동 배정';

  @override
  String asnAutoRoomsDone(int count) {
    return '숙소 자동배정 완료 — $count명 배정';
  }

  @override
  String asnAutoGroupsDone(int count) {
    return '말씀조 자동배정 완료 — $count명 배정';
  }

  @override
  String asnUnplaced(int count) {
    return '미배치 $count명';
  }

  @override
  String get asnUnassigned => '미배정';

  @override
  String asnUnassignedCount(int count) {
    return '미배정 $count명';
  }

  @override
  String get asnPickRoom => '방 선택';

  @override
  String get asnPickGroup => '조 선택';

  @override
  String get asnNoRooms => '먼저 편성 준비에서 방을 만드세요';

  @override
  String get asnNoGroups => '먼저 편성 준비에서 조를 만드세요';

  @override
  String get asnAllAssigned => '모두 배정되었습니다';

  @override
  String get dashAssignSubtitle => '숙소·말씀조를 배정합니다';

  @override
  String get dashDispatchSubtitle => '기사 명부와 자동 배차';

  @override
  String get dspTitle => '운행 배차';

  @override
  String get dspTabArrival => '도착 픽업';

  @override
  String get dspTabDeparture => '출발 드롭';

  @override
  String get dspAddVan => '밴 추가';

  @override
  String get dspAutoDispatch => '자동 배차';

  @override
  String get dspNoRuns => '먼저 밴(기사·정원)을 등록하세요';

  @override
  String dspAutoDone(int assigned, int unassigned) {
    return '$assigned명 배차 · $unassigned명 미배차';
  }

  @override
  String dspUnassignedCount(int count) {
    return '미배차 $count명';
  }

  @override
  String get dspAllAssigned => '모두 배차되었습니다';

  @override
  String get dspPickVan => '밴 선택';

  @override
  String get dspDriverUnset => '기사 미정';

  @override
  String get dspNewVan => '새 밴 등록';

  @override
  String get dspEditVan => '밴 수정';

  @override
  String get dspAirport => '공항';

  @override
  String get dspVehicle => '차량';

  @override
  String get dspDriverName => '기사 이름';

  @override
  String get dspDriverPhone => '기사 전화';

  @override
  String get dspCapacityLabel => '정원';

  @override
  String get dspMeetPoint => '집결지';

  @override
  String get dspDeleteVan => '밴 삭제';

  @override
  String get mtrTitle => '내 이동 정보';

  @override
  String get mtrArrival => '도착 픽업';

  @override
  String get mtrDeparture => '출발 드롭';

  @override
  String mtrArrivalRoute(String airport) {
    return '$airport → 수양회장';
  }

  @override
  String mtrDepartureRoute(String airport) {
    return '수양회장 → $airport';
  }

  @override
  String get mtrPending => '곧 배차될 예정입니다';

  @override
  String get mtrAssigned => '배차 완료';

  @override
  String get mtrPendingBadge => '배차 예정';

  @override
  String get mtrVehicle => '차편';

  @override
  String get mtrDriver => '기사';

  @override
  String get mtrCoPassengers => '동승';

  @override
  String get mtrMeetPoint => '집결지';

  @override
  String get mtrSelfDrive => '자차로 이동해요';

  @override
  String get mtrSelfDriveDesc => '픽업이 필요 없으면 꺼주세요';

  @override
  String get mtrHostCountryTitle => '공항 픽업 대상이 아닙니다';

  @override
  String get mtrHostCountryDesc => '개최국에서 참석하시므로 공항 픽업 명단에 들어가지 않습니다.';

  @override
  String get rdyTitle => '준비 현황';

  @override
  String get rdySubtitle => '무엇이 막혀 있고 누구에게 연락해야 하는지';

  @override
  String get rdySectionItems => '준비 항목';

  @override
  String get rdySectionCohorts => '국내 · 해외 참석자';

  @override
  String get rdySectionBlocked => '연락이 필요한 사람';

  @override
  String get rdyLodging => '숙소';

  @override
  String get rdyTransport => '픽업 배차';

  @override
  String get rdyFlights => '항공편 미입력';

  @override
  String get rdyMeals => '식사';

  @override
  String get rdyPayment => '참가비';

  @override
  String get rdyRoles => '직분 분포';

  @override
  String get rdyDomestic => '국내';

  @override
  String get rdyOverseas => '해외';

  @override
  String get rdySkipped => '생략';

  @override
  String get rdyUnspecified => '미입력';

  @override
  String get rdyStuckPersonal => '인적사항';

  @override
  String get rdyStuckMeals => '식사';

  @override
  String get rdyStuckFlight => '항공편';

  @override
  String get rdyStuckLodging => '숙소';

  @override
  String get rdyStuckPayment => '참가비';

  @override
  String get rdyStatusOk => '양호';

  @override
  String get rdyStatusWarn => '주의';

  @override
  String get rdyStatusStop => '부족';

  @override
  String get rdyStatusIdle => '설정 안 됨';

  @override
  String get rdyNoBlocked => '모두 순조롭게 진행 중입니다';

  @override
  String get rdyRolesUnreliable => '직분 미입력이 절반을 넘습니다';

  @override
  String get rdyOpenCard => '준비 현황 보기';

  @override
  String get rdyOpenCardSub => '막힌 지점과 연락 대상을 한눈에';

  @override
  String get privacyTitle => '개인정보 수집·이용 안내';

  @override
  String get privacySummary => '등록에 입력하신 정보는 수양회 운영에만 사용됩니다.';

  @override
  String get privacyWhatTitle => '수집하는 정보';

  @override
  String get privacyWhat =>
      '이름·성경이름·성별·나이·거주 국가·지부, 항공편 정보, 식사 제한, 질병 유무, 룸메이트 희망, 참가비 납부 상태. SOS 기능을 사용하시면 그 시점의 위치가 함께 전송됩니다.';

  @override
  String get privacyWhyTitle => '이용 목적';

  @override
  String get privacyWhy =>
      '숙소·조 편성, 공항 픽업 배차, 식사 준비, 안전 대응에 사용합니다. 다른 목적으로 쓰지 않습니다.';

  @override
  String get privacyWhoTitle => '열람 범위';

  @override
  String get privacyWho =>
      '수양회 담당자입니다. 다른 참가자에게는 QR 나눔으로 직접 나눈 것만 보입니다 — 요절, 기도제목, 그리고 켜 둔 연락처입니다. 건강 정보는 참가자에게 절대 나가지 않습니다. 목록에도 나오지 않고, 담당자가 필요할 때 한 사람씩 열어 보며 그 기록이 남습니다.';

  @override
  String get privacyWhereTitle => '보관 위치';

  @override
  String get privacyWhere =>
      '데이터는 외부 클라우드 데이터베이스(미국)에 저장됩니다. 거주 국가 밖으로 이전됨을 알려드립니다.';

  @override
  String get privacyKeepTitle => '보관 기간';

  @override
  String get privacyKeep => '수양회 종료 후 1년까지 보관하며 이후 삭제합니다.';

  @override
  String get privacyRightsTitle => '권리';

  @override
  String get privacyRights =>
      '적으신 내용은 언제든 고치실 수 있습니다. QR 나눔은 항목마다 끌 수 있고, 내 명함을 저장한 사람을 하나씩 끊을 수 있으며, QR 을 새로 만들면 예전 코드는 모두 막힙니다. 삭제를 원하시면 담당자에게 말씀해 주십시오.';

  @override
  String get privacyAgree => '위 내용을 확인했습니다';

  @override
  String get privacyMore => '자세히 보기';

  @override
  String get privacyLess => '접기';

  @override
  String get regStepFee => '참가비';

  @override
  String get feePrompt => '참가비 등급을 선택하세요.';

  @override
  String get feeTierBasic => '기본';

  @override
  String get feeTierPremium => '프리미엄';

  @override
  String get feeNotSet => '참가비가 아직 정해지지 않았습니다.';

  @override
  String get discountTitle => '할인 신청';

  @override
  String get discountPrompt => '해당되는 경우 선택하세요.';

  @override
  String get discountNone => '할인 신청 안 함';

  @override
  String get discountReasonLabel => '보충 설명 (선택)';

  @override
  String get discountReasonHint => '담당자가 알아야 할 내용';

  @override
  String get discountStatusPending => '담당자 확인을 기다리는 중입니다.';

  @override
  String discountStatusApproved(String amount) {
    return '승인됨 — $amount 할인';
  }

  @override
  String get discountStatusRejected => '승인되지 않았습니다.';

  @override
  String discountAdminNote(String note) {
    return '담당자 메모: $note';
  }

  @override
  String get cohortSection => '성경공부 팀';

  @override
  String get cohortHint =>
      '팀은 사용 언어로 갈리고, 그 안에서 나이로 나뉩니다. Adulto 20세 이상 · Junior 19세 이하.';

  @override
  String get cohortMinSize => '한 팀 최소 인원';

  @override
  String get cohortKeep => '그대로 둔다';

  @override
  String get cohortKeepSub => '받을 팀이 없으면 미배정으로 남겨 직접 정합니다';

  @override
  String get cohortAbsorb => '같은 언어의 Adulto 팀으로 올린다';

  @override
  String get cohortAbsorbSub => '말이 통하는 쪽을 우선합니다';

  @override
  String get cohortMerge => '같은 나이대의 다른 언어 팀과 합친다';

  @override
  String get cohortMergeSub => '또래를 우선합니다';

  @override
  String get studyLangTitle => '말씀 공부를 어떤 언어로 하시겠습니까?';

  @override
  String get studyLangBody => '성경공부 팀이 이 언어로 나뉩니다.';

  @override
  String get studyLangNote => '나중에 등록 화면에서 바꾸실 수 있습니다.';

  @override
  String get regStepStudyLang => '말씀 공부';

  @override
  String get discountNoOptions => '이 수양회는 할인 신청을 받지 않습니다.';

  @override
  String discountDomesticOnly(String country) {
    return '할인은 $country 에서 참석하는 분만 신청할 수 있습니다.';
  }

  @override
  String get cpFeeSection => '참가비';

  @override
  String get cpFeeBasic => '기본 참가비';

  @override
  String get cpFeePremium => '프리미엄 참가비';

  @override
  String get cpFeeBasicDesc => '기본 등급에 포함되는 것';

  @override
  String get cpFeePremiumDesc => '프리미엄 등급에 포함되는 것';

  @override
  String get cpFeeHint => '비워 두면 그 등급을 제공하지 않습니다.';

  @override
  String get cpFeeInvalid => '0 이상의 숫자를 입력하세요.';

  @override
  String get cpDiscountSection => '할인 항목';

  @override
  String get cpDiscountHint => '등록자가 할인을 신청할 때 고를 수 있는 사유입니다. 예: \"1일만 참석\"';

  @override
  String get cpDiscountLabel => '등록자에게 보일 문구';

  @override
  String get cpDiscountAmount => '할인 금액 (선택)';

  @override
  String get cpDiscountAmountHint => '비워 두면 건마다 담당자가 정합니다.';

  @override
  String get cpDiscountAdd => '할인 항목 추가';

  @override
  String get cpDiscountRemove => '삭제';

  @override
  String get cpDiscountEmpty => '할인 항목이 없습니다.';

  @override
  String get adDiscountTitle => '할인 신청';

  @override
  String get adDiscountNone => '할인 신청이 없습니다.';

  @override
  String get adDiscountApprove => '승인';

  @override
  String get adDiscountReject => '반려';

  @override
  String get adDiscountAmount => '할인 금액';

  @override
  String get adDiscountNote => '메모 (선택)';

  @override
  String get adDiscountAmountReq => '승인하려면 금액이 필요합니다.';

  @override
  String get adDiscountSaved => '저장되었습니다.';

  @override
  String get adDiscountPending => '대기';

  @override
  String get adDiscountApproved => '승인';

  @override
  String get adDiscountRejected => '반려';

  @override
  String get myProgramsTitle => '내 프로그램 관리';

  @override
  String get myProgramsEmpty => '아직 만든 수양회가 없습니다.\n아래 버튼으로 새로 만드십시오.';

  @override
  String get myProgramsEdit => '수정';

  @override
  String myProgramsRegistered(int count) {
    return '등록 $count명';
  }

  @override
  String get cpCurrency => '통화';

  @override
  String get cpCurrencyHint => '이 수양회 등록자 전원이 이 통화로 금액을 봅니다. 환율 변환은 하지 않습니다.';

  @override
  String cpCurrencyFixed(String code) {
    return '국제 수양회의 금액은 $code 로 적습니다. 여러 나라에서 오므로 통화를 통일합니다.';
  }

  @override
  String get flightNotBookedYet => '아직 항공권을 예매하지 않았습니다';

  @override
  String get flightNotBookedYetHint => '예상 날짜만 적어 주십시오. 항공편은 나중에 추가할 수 있습니다.';

  @override
  String get flightEstimatedNotice =>
      '확정이 아니라 예상으로 기록됩니다. 예매한 뒤에 다시 들어와 항공편을 넣어 주십시오.';

  @override
  String get expFlightEstimated => '(예상 — 미예매)';

  @override
  String get buddyFamilyTitle => '함께 오시는 분입니까?';

  @override
  String get buddyFamilyBody =>
      '상대가 다른 성별입니다. 방은 기본적으로 같은 성별끼리 씁니다. 부부·부모자녀처럼 함께 오신 가족인 경우에만 같은 방을 쓸 수 있습니다. 상대의 수락도 필요합니다.';

  @override
  String get buddyFamilyConfirm => '예, 가족입니다';

  @override
  String get myProgramsDelete => '삭제';

  @override
  String get myProgramsDeleteTitle => '이 수양회를 삭제할까요?';

  @override
  String myProgramsDeleteBody(String name) {
    return '\"$name\" 이(가) 더 이상 아무에게도 보이지 않습니다. 등록·배정 기록은 남으므로 되살리려면 관리자에게 문의하십시오.';
  }

  @override
  String myProgramsDeleteHasRegistrations(int count) {
    return '이미 $count명이 등록했습니다. 확인을 위해 수양회 이름을 입력하십시오.';
  }

  @override
  String get myProgramsDeleteTypeName => '수양회 이름';

  @override
  String get myProgramsDeleted => '삭제되었습니다.';

  @override
  String get mealsTitle => '식사 제한';

  @override
  String get mealsSubtitle => '누가 무엇을 못 먹는지 — 주방 전달용';

  @override
  String get mealsEmpty => '식사 제한을 적어 낸 사람이 없습니다.';

  @override
  String get mealsRestriction => '못 먹는 것 · 비고';

  @override
  String get mealsSkipsBreakfast => '아침 거름';

  @override
  String mealsSummary(int restricted, int total) {
    return '참가자 $total명 중 $restricted명';
  }

  @override
  String mealsPdfSummary(int restricted, int total) {
    return '등록 참가자 $total명 중 $restricted명이 식사 제한을 적어 냈습니다.';
  }

  @override
  String get mealsPdfNote =>
      '참가자가 직접 적은 내용을 모은 것입니다. 알레르기가 가볍다고 단정하기 전에 본인에게 확인하십시오.';

  @override
  String get mealsDownloadPdf => 'PDF 내려받기';

  @override
  String get mealsHint => '두 번 누르면 누가 무엇을 못 먹는지 보입니다';

  @override
  String get mealsNotSubmitted => '미제출';

  @override
  String mealsDownloadFailed(String detail) {
    return 'PDF 를 저장하지 못했습니다: $detail';
  }

  @override
  String get regStepHotel => '숙박';

  @override
  String get hotelTitle => '수양회 전후에 머무십니까?';

  @override
  String get hotelBody =>
      '일찍 도착하시거나 투어가 끝난 뒤 더 머무시면 호텔이 필요합니다. 원하시는 수준과 박수를 골라 주십시오.';

  @override
  String get hotelNoOptions => '주최 측이 아직 숙소 수준을 정하지 않았습니다. 나중에 다시 오셔도 됩니다.';

  @override
  String get hotelNone => '호텔이 필요 없습니다';

  @override
  String hotelPerNight(String amount) {
    return '1박 $amount';
  }

  @override
  String get hotelPriceTbd => '금액 미정';

  @override
  String get hotelNightsBefore => '수양회 전 박수';

  @override
  String get hotelNightsAfter => '투어 후 박수';

  @override
  String hotelNightsCount(int count) {
    return '$count박';
  }

  @override
  String get hotelEstimate => '예상 숙박비';

  @override
  String get hotelNotInFee => '참가비에는 포함되지 않습니다. 숙박비는 따로 정산합니다.';

  @override
  String get hotelBeforeSelf => '수양회 이전 숙소는 에어비앤비 등으로 제가 직접 구하겠습니다';

  @override
  String hotelSelfNote(int nights) {
    return '그 $nights박은 숙박비를 받지 않습니다.';
  }

  @override
  String hotelBeforeSelfSummary(int nights) {
    return '전 $nights박은 직접 해결 · 숙박비 없음';
  }

  @override
  String rosterHotelBeforeSelf(int n) {
    return '전 $n박 직접';
  }

  @override
  String get hotelAfterSelf => '수양회 이후 숙소는 에어비앤비 등으로 제가 직접 구하겠습니다';

  @override
  String hotelAfterSelfSummary(int nights) {
    return '후 $nights박은 직접 해결 · 숙박비 없음';
  }

  @override
  String rosterHotelAfterSelf(int n) {
    return '후 $n박 직접';
  }

  @override
  String get hotelSectionTitle => '숙박 수준 (수양회 전후)';

  @override
  String get hotelSectionHelp => '외국에서 오는 참가자에게만 보입니다. 수준과 박수를 직접 고릅니다.';

  @override
  String get hotelLevelKo => '수준 (한국어)';

  @override
  String get hotelLevelEn => '수준 (영어)';

  @override
  String get hotelLevelEs => '수준 (스페인어)';

  @override
  String get hotelPricePerNightLabel => '1박 단가';

  @override
  String get hotelAddLevel => '수준 추가';

  @override
  String get hotelNoLevelsYet => '아직 추가한 수준이 없습니다';

  @override
  String get summarySectionHotel => '수양회 전후 숙박';

  @override
  String summaryHotelNights(int before, int after) {
    return '전 $before박 · 후 $after박';
  }

  @override
  String hotelComputed(int before, int after) {
    return '수양회 전 $before박, 수양회 이후 $after박이 더 필요합니다.';
  }

  @override
  String hotelComputedBeforeOnly(int before) {
    return '수양회 전 $before박이 더 필요합니다. 이후 박수는 돌아가는 항공편이 없어 계산하지 못했습니다.';
  }

  @override
  String hotelComputedAfterOnly(int after) {
    return '수양회 이후 $after박이 더 필요합니다. 전 박수는 오시는 항공편이 없어 계산하지 못했습니다.';
  }

  @override
  String get hotelComputedNone => '항공편이 수양회 기간 안에 오가므로 전후로 호텔이 필요하지 않습니다.';

  @override
  String get hotelNoFlightYet =>
      '항공편을 적어 주시면 몇 박이 필요한지 계산해 드립니다. 아래에서 직접 정하셔도 됩니다.';

  @override
  String get hotelPickPrompt => '다음 가격 옵션 중 원하시는 것을 선택해 주십시오.';

  @override
  String get hotelAdjustHint => '항공편과 수양회 일정으로 계산한 값입니다. 다르면 아래에서 고쳐 주십시오.';

  @override
  String get hotelRecalc => '항공편 기준으로 다시 계산';

  @override
  String get pcInviteLink => '초대 링크';

  @override
  String get pcInviteLinkHelp =>
      'UUID 대신 이것을 보내십시오. 링크를 누르면 이 수양회로 바로 들어갑니다 — 참가자가 코드를 옮겨 적을 필요가 없습니다.';

  @override
  String get pcCopyLink => '링크 복사';

  @override
  String get pcLinkCopied => '초대 링크를 복사했습니다';

  @override
  String get tgSectionTitle => '텔레그램 알림';

  @override
  String get tgSectionHelp =>
      '이 수양회의 새 등록과 정보 수정이 텔레그램으로 전송됩니다. 비워 두면 기본 봇을 씁니다.';

  @override
  String get tgBotToken => '봇 토큰';

  @override
  String get tgBotTokenHint => '123456789:AA…  (@BotFather 에서 발급)';

  @override
  String get tgChatId => '채팅 ID';

  @override
  String get tgChatIdHint => '예: -1001234567890 (그룹) 또는 본인 사용자 ID';

  @override
  String get tgConfigured => '이 수양회에 봇이 설정되어 있습니다';

  @override
  String get tgTokenHidden =>
      '저장된 토큰은 다시 보여주지 않습니다. 비워 두면 그대로 유지되고, 새로 입력하면 교체됩니다.';

  @override
  String get tgClearToken => '봇 설정 해제';

  @override
  String get tgInvalidToken => '봇 토큰 형식이 아닙니다 (예: 123456789:AA…)';

  @override
  String get tgHowTo =>
      '텔레그램에서 @BotFather 에게 /newbot → 받은 토큰을 복사합니다. 봇을 단톡방에 초대한 뒤 그 방의 채팅 ID 를 적으십시오.';

  @override
  String get hotelLevelPt => '수준 (포르투갈어)';

  @override
  String get libTitle => '자료실';

  @override
  String get libSubtitle => '수양회에서 나눈 자료 — 언제든 다시 보실 수 있습니다';

  @override
  String get libEmpty => '아직 올라온 자료가 없습니다.';

  @override
  String get libEmptyAdmin => '아직 자료가 없습니다. 아래 버튼으로 PDF 를 올리십시오.';

  @override
  String get libOpen => '열기';

  @override
  String get libAdd => '자료 올리기';

  @override
  String get libPickPdf => 'PDF 고르기';

  @override
  String get libPickOnWeb =>
      'PDF 는 컴퓨터 브라우저에서 올릴 수 있습니다. ubf.coolsistema.com 에 접속해 로그인하십시오.';

  @override
  String get libItemTitle => '제목';

  @override
  String get libItemTitleHint => '예: 1과 — 요한복음 10장';

  @override
  String get libItemDesc => '설명 (선택)';

  @override
  String get libPublished => '참가자에게 보임';

  @override
  String get libHidden => '숨김';

  @override
  String get libUploading => '올리는 중…';

  @override
  String libUploadFailed(String detail) {
    return '올리지 못했습니다: $detail';
  }

  @override
  String get libDeleteTitle => '이 자료를 지울까요?';

  @override
  String libDeleteBody(String title) {
    return '\"$title\" 이(가) 모두에게서 사라지고 파일도 지워집니다.';
  }

  @override
  String libSize(int kb) {
    return '$kb KB';
  }

  @override
  String libOpenFailed(String detail) {
    return '파일을 열지 못했습니다: $detail';
  }

  @override
  String get libTitleRequired => '제목을 입력하십시오';

  @override
  String get dashLibrarySubtitle => '교재 PDF 를 참가자에게 나눠 줍니다';

  @override
  String get homeLibrary => '수양회 자료실';

  @override
  String get photoPick => '기기에서 고르기';

  @override
  String get photoUploading => '올리는 중…';

  @override
  String photoUploadFailed(String detail) {
    return '사진을 올리지 못했습니다: $detail';
  }

  @override
  String get photoOrUrl => '또는 이미지 주소 붙여넣기';

  @override
  String get cardTitle => '내 명함';

  @override
  String get cardShareTitle => 'QR 나눔';

  @override
  String get cardShareIntro => '수양회에서 만난 분과 요절·기도제목·연락처를 나눕니다.';

  @override
  String get cardPhoto => '대표사진';

  @override
  String get cardChangePhoto => '사진 바꾸기';

  @override
  String get cardVerseRef => '요절';

  @override
  String get cardVerseRefHint => '예: 요한복음 10:10';

  @override
  String get cardVerseText => '요절 내용 (선택)';

  @override
  String get cardPrayerTopics => '기도제목 · 최대 3개';

  @override
  String get cardPrayerHint => '한 줄에 하나씩';

  @override
  String get cardContacts => '연락 — 켠 것만 보입니다';

  @override
  String get cardChannels => '채널';

  @override
  String get cardEmail => '이메일';

  @override
  String get cardWhatsapp => 'WhatsApp';

  @override
  String get cardPhone => '전화번호';

  @override
  String get cardInstagram => 'Instagram';

  @override
  String get cardX => 'X';

  @override
  String get cardYoutube => 'YouTube';

  @override
  String get cardJuniorLocked =>
      '19세 이하는 연락처를 나누지 않습니다. 요절·기도제목·채널은 나눌 수 있습니다.';

  @override
  String get cardShowQr => '내 QR 보여주기';

  @override
  String get cardScan => 'QR 읽기';

  @override
  String get cardQrHint => '상대가 이 코드를 읽으면 내 명함이 뜹니다.';

  @override
  String get cardQrRotate => 'QR 새로 만들기';

  @override
  String get cardQrRotateWarn => '예전 코드는 그 자리에서 막힙니다. 이미 저장한 친구는 그대로 남습니다.';

  @override
  String get cardQrRotated => 'QR 을 새로 만들었습니다';

  @override
  String get cardScanUnsupported => '읽기에는 카메라가 필요합니다. 폰을 쓰시거나 브라우저에서 열어 주십시오.';

  @override
  String get cardScanPoint => '상대의 QR 을 비추세요';

  @override
  String get cardSaveFriend => '친구로 저장';

  @override
  String get cardDontSave => '저장 안 함';

  @override
  String get cardSaved => '친구 목록에 저장했습니다';

  @override
  String get cardAlreadySaved => '이미 친구 목록에 있습니다';

  @override
  String get cardSelfScan => '내 명함입니다';

  @override
  String get cardExpiredCode => '만료되었거나 없는 코드입니다';

  @override
  String get friendsTitle => '나눔 친구';

  @override
  String get friendsEmpty => '아직 없습니다. 이야기를 나눈 뒤 상대의 QR 을 읽어 보십시오.';

  @override
  String get friendsSearch => '이름·나라로 찾기…';

  @override
  String friendsMetOn(String date) {
    return '$date 만남';
  }

  @override
  String get friendsNote => '내 메모 (나만 봅니다)';

  @override
  String get friendsRemove => '내 목록에서 지우기';

  @override
  String get friendsOtherPrograms => '다른 수양회';

  @override
  String get cardPrivacyTitle => '나눔 설정';

  @override
  String get cardWhoCanSee => '내 명함을 볼 수 있는 사람';

  @override
  String get cardVisToken => 'QR 을 읽은 사람';

  @override
  String get cardVisProgram => '같은 수양회 참가자 전체';

  @override
  String get cardVisProgramNote =>
      '이것을 켜면 QR 없이도 참가자 명단에서 내 명함을 열 수 있습니다. 기본은 꺼져 있습니다.';

  @override
  String cardSavedBy(int count) {
    return '나를 저장한 사람 · $count명';
  }

  @override
  String get cardSavedByEmpty => '아직 아무도 저장하지 않았습니다.';

  @override
  String get cardRevoke => '끊기';

  @override
  String get cardRevokeDone => '이제 그 사람은 내 명함을 볼 수 없습니다';

  @override
  String get cardSaveBack => '나도 저장';

  @override
  String get cardOpenWhatsapp => 'WhatsApp';

  @override
  String get cardOpenEmail => '메일';

  @override
  String get cardNoContacts => '이 분은 연락처를 나누지 않았습니다.';

  @override
  String get homeQrShare => 'QR 나눔';

  @override
  String get homeQrShareSub => '내 명함·QR·만난 사람들';

  @override
  String get companionSameBranch => '저와 같은 지부입니다';

  @override
  String get companionSameBranchSub => '다른 지부에서 오시면 꺼 주세요';

  @override
  String get companionMustRegister =>
      '같은 비행기로 함께 오시는 가족은 이 표에 적으면 등록이 끝납니다. 한 줄에 한 분씩 적어 주세요.';

  @override
  String get companionWhy =>
      '이름·나이·성별과 방·분반만 적어 주시면 됩니다. 비용은 아래에 합쳐서 보여 드립니다. 본인 계정으로 따로 등록하실 분만 \"본인이 따로 등록\"을 고르세요.';

  @override
  String get homeAlsoAttending => '저도 참석합니다';

  @override
  String get homeAlsoAttendingSub => '직접 등록하거나, 이미 적어 둔 내용을 열어 봅니다';

  @override
  String get homePickMyProgram => '내가 만든 수양회로 바로 들어가기';

  @override
  String get homeOrEnterUuid => '다른 분이 만든 수양회는 UUID 를 적어 주십시오';

  @override
  String chapterNoticeTitle(String leader) {
    return '지부장 $leader 님이 만든 수양회가 있습니다';
  }

  @override
  String get chapterNoticeAsk => '참석하시겠습니까?';

  @override
  String get chapterNoticeJoin => '예, 등록하겠습니다';

  @override
  String get chapterNoticeLater => '나중에';

  @override
  String get cpFeeDescHint => '예: 단체실, 하루 세 끼';

  @override
  String get cpFeeDescLooksLikeAmount =>
      '금액처럼 보입니다. 숫자는 왼쪽 참가비 칸에 적어 주십시오 — 이 칸은 무엇이 포함되는지 적는 곳입니다.';

  @override
  String get cpFeeNoneWarning =>
      '참가비가 비어 있어 참가자에게 참가비 화면이 나오지 않습니다. 무료 수양회일 때만 비워 두십시오.';

  @override
  String get rdyFeeTier => '참가비 등급';

  @override
  String feeBackfillTitle(int count) {
    return '참가비를 안 고른 사람이 $count명 있습니다';
  }

  @override
  String get feeBackfillWhy =>
      '참가비를 정하기 전에 등록해서 참가비 화면을 보지 못했습니다. 그분들 총액에는 참가비가 빠져 있습니다.';

  @override
  String get feeBackfillAction => '모두 이 등급으로 맞추기';

  @override
  String feeBackfillConfirm(int count, String tier) {
    return '$count명을 $tier 등급으로 맞추고 총액을 다시 계산할까요? 이미 고른 분은 건드리지 않습니다.';
  }

  @override
  String feeBackfillDone(int count) {
    return '$count명을 맞췄습니다';
  }

  @override
  String get feeBackfillNotSet => '그 등급의 참가비가 아직 없습니다. 참가비를 먼저 정해 주십시오.';

  @override
  String get studyLangMulti => '공부할 수 있는 언어를 모두 고르십시오';

  @override
  String get studyLangPrimary => '주 언어';

  @override
  String get studyLangPrimaryNote =>
      '가장 먼저 고른 것이 주 언어이고, 성경공부 팀은 그것으로 정해집니다. 나머지는 팀 인원이 적을 때 자리를 찾는 데 씁니다.';

  @override
  String get regStepPickup => '픽업';

  @override
  String get pickupTitle => '수양회장까지 태워 드릴까요?';

  @override
  String get pickupBody =>
      '개최국에서 오시므로 항공편은 필요하지 않습니다. 태워 드릴지, 태운다면 어디서인지만 알려 주십시오.';

  @override
  String get pickupNeed => '태워 주셨으면 합니다';

  @override
  String get pickupNeedNo => '제가 알아서 가겠습니다';

  @override
  String get pickupFromLabel => '어디서 태울까요?';

  @override
  String get pickupFromHint => '예: 레티로 버스터미널, 지부 앞';

  @override
  String get pickupFromRequired => '태울 곳을 적어 주십시오';

  @override
  String get cpFeeMoveTitle => '참가비 금액이 설명 칸에 들어가 있습니다';

  @override
  String get cpFeeMoveBody => '금액 칸이 비어 있어 참가자에게 참가비 화면이 나오지 않습니다. 옮길까요?';

  @override
  String get cpFeeMoveAction => '금액 칸으로 옮기기';

  @override
  String get cpFeeMoveDone => '옮겼습니다. 저장을 눌러 주십시오.';

  @override
  String get tblTitle => '세부 내용';

  @override
  String tblCount(int count) {
    return '$count건';
  }

  @override
  String get tblEmpty => '보여 드릴 것이 없습니다.';

  @override
  String get tblExportPdf => 'PDF';

  @override
  String get tblExportExcel => '엑셀';

  @override
  String tblExportFailed(String detail) {
    return '내보내지 못했습니다: $detail';
  }

  @override
  String get tblHint => '두 번 누르면 명단이 보입니다';

  @override
  String get colGenderAge => '성별 / 나이';

  @override
  String get colStatus => '상태';

  @override
  String get colFlight => '도착 항공편';

  @override
  String get colPayment => '입금';

  @override
  String get colFee => '참가비';

  @override
  String get colLanguages => '사용 언어';

  @override
  String get tblAllAttendees => '전체 참가자';

  @override
  String epPlanDocs(int count) {
    return '계획서 · 안내 자료 ($count)';
  }

  @override
  String get epPlanUpload => 'PDF 올리기';

  @override
  String get epPlanName => '이 자료의 이름';

  @override
  String get epPlanNameHint => '예: 일정표, 비용 안내, 신청서';

  @override
  String get epPlanRemove => '이 자료 빼기';

  @override
  String epPlanFull(int max) {
    return '자료는 $max개까지 올릴 수 있습니다.';
  }

  @override
  String get tourPlanOpen => '열기';

  @override
  String get tourOpenFailed => '열지 못해 링크를 대신 복사했습니다.';

  @override
  String get dashStatTours => '투어 신청 상황';

  @override
  String get tblTourSignups => '투어 신청 상황';

  @override
  String get colTour => '투어';

  @override
  String get colSignups => '신청';

  @override
  String get colRemaining => '잔여';

  @override
  String get colDeadline => '마감';

  @override
  String get tourNoLimit => '제한 없음';

  @override
  String get tourNobody => '아직 신청자가 없습니다';

  @override
  String tourSignupSummary(int signed) {
    return '신청 $signed명';
  }

  @override
  String get tblUnfinishedNote => '크림색 줄은 아직 등록을 완료하지 않은 사람입니다.';

  @override
  String get asnTabService => '봉사';

  @override
  String svcNeeded(int filled, int needed) {
    return '$needed명 중 $filled명';
  }

  @override
  String svcNoLimit(int filled) {
    return '$filled명 · 인원 미정';
  }

  @override
  String svcShort(int count) {
    return '$count명 부족';
  }

  @override
  String get svcNobody => '아직 아무도 없습니다';

  @override
  String get svcNominate => '참가자에게 부탁하기';

  @override
  String get svcPickPerson => '누구에게 부탁할까요?';

  @override
  String svcAsked(String name) {
    return '$name 님께 부탁했습니다';
  }

  @override
  String get svcSetLead => '책임자로';

  @override
  String get svcLead => '책임자';

  @override
  String get svcConfirm => '확정';

  @override
  String get svcReject => '반려';

  @override
  String get svcEditRoles => '역할 추가 · 인원 설정';

  @override
  String get svcAddRole => '역할 추가';

  @override
  String get svcRoleName => '역할 이름';

  @override
  String get svcRoleNameHint => '예: 이과수 버스 인솔';

  @override
  String get svcNeedCount => '필요 인원';

  @override
  String get svcNeedsApproval => '승인 필요';

  @override
  String get svcStatusInvited => '수락 대기';

  @override
  String get svcStatusApplied => '신청함';

  @override
  String get svcStatusApproval => '승인 대기';

  @override
  String get svcStatusConfirmed => '확정';

  @override
  String get svcStatusRejected => '반려';

  @override
  String get svcStatusDeclined => '어렵다고 답함';

  @override
  String get svcRoleSpecialSong => '특송';

  @override
  String get svcRoleMc => '사회';

  @override
  String get svcRolePickup => '픽업';

  @override
  String get svcRoleCleaning => '청소';

  @override
  String get svcRoleTourGuide => '투어 인솔';

  @override
  String get svcRoleMealPrep => '식사 준비';

  @override
  String get svcRoleLodgingBackup => '숙소 백업';

  @override
  String get svcRoleRegistrationDesk => '등록 접수';

  @override
  String get svcRoleInterpreter => '통역';

  @override
  String get svcRolePhotoVideo => '사진·영상';

  @override
  String get svcRoleMedical => '의무';

  @override
  String get svcRoleGroupStudyLeader => '말씀조 리더';

  @override
  String get svcRoleOther => '기타';

  @override
  String get svcInviteTitle => '봉사 부탁이 왔습니다';

  @override
  String svcInviteBody(String role) {
    return '$role 을(를) 맡아 주시겠습니까?';
  }

  @override
  String get svcAccept => '수락';

  @override
  String get svcDecline => '어렵습니다';

  @override
  String get svcThanks => '감사합니다.';

  @override
  String get admTitle => '이 수양회를 관리할 사람';

  @override
  String get admSubtitle => '대시보드·참가자 명단·배정 화면을 함께 봅니다.';

  @override
  String get admOwner => '만든 사람';

  @override
  String get admAdd => '관리자 추가';

  @override
  String get admPickPerson => '참가자 명단에서 고르기';

  @override
  String get admByEmail => '목록에 없으면 이메일로';

  @override
  String get admEmailLabel => '구글 로그인에 쓰는 이메일';

  @override
  String get admRemove => '빼기';

  @override
  String admRemoveAsk(String name) {
    return '$name 님을 관리자에서 뺄까요?';
  }

  @override
  String admAdded(String name) {
    return '$name 님이 함께 관리합니다';
  }

  @override
  String get admOwnerLocked => '만든 사람은 뺄 수 없습니다.';

  @override
  String get dashAdmins => '관리자';

  @override
  String get dashAdminsSub => '명단·배정을 함께 볼 사람을 세웁니다';

  @override
  String get svcRolesTitle => '이 수양회의 봉사 역할';

  @override
  String svcRoleCount(int count, int max) {
    return '역할 $count/$max';
  }

  @override
  String get svcSectionCustom => '직접 만든 역할';

  @override
  String get svcSectionBuiltIn => '기본 역할';

  @override
  String svcRoleFull(int max) {
    return '역할은 $max개까지 만들 수 있습니다.';
  }

  @override
  String get svcDeleteRole => '이 역할 지우기';

  @override
  String get svcNeedShort => '필요';

  @override
  String dashMoreCount(int count) {
    return '나머지 $count명 보기 →';
  }

  @override
  String get dashSeeAll => '표로 보기 →';

  @override
  String get dashByTour => '투어별로 보기 →';

  @override
  String get dashPreviewEmpty => '아직 없습니다';

  @override
  String get dashTourNobody => '신청 없음';

  @override
  String get dashTourRoom => '정원 여유';

  @override
  String get dashTourFull => '정원 참';

  @override
  String dashUnitPeopleShort(int count) {
    return '$count명';
  }

  @override
  String epContacts(int count) {
    return '현장 대표 연락처 ($count명)';
  }

  @override
  String get epAddContact => '연락처 추가';

  @override
  String get epContactName => '이름';

  @override
  String get epContactPhone => '전화번호';

  @override
  String get epRemoveContact => '이 연락처 빼기';

  @override
  String epContactsFull(int max) {
    return '연락처는 $max명까지 넣을 수 있습니다.';
  }

  @override
  String get epPaymentWhen => '언제 받습니까?';

  @override
  String get epFeeWhen => '수양회 참가비';

  @override
  String get epTourWhen => '투어 비용';

  @override
  String get epPrepaid => '선불';

  @override
  String get epOnsite => '현장';

  @override
  String get epPaymentNote => '둘 다 현장에서 받으면 대시보드에서 입금 현황 카드를 감춥니다.';

  @override
  String get dashStatPayments => '입금 현황';

  @override
  String get dashPayConfirmed => '확인';

  @override
  String get dashPayPending => '대기';

  @override
  String get dashPayNone => '미납';

  @override
  String get tblPayments => '입금 현황';

  @override
  String get setupExtraBed => '여유 자리';

  @override
  String get setupExtraBedHint => '한 명 더 들어갈 수 있습니다. 정원이 다 찼을 때에만 씁니다.';

  @override
  String asnRoomWithExtra(int used, int cap, int extra) {
    return '$used/$cap (+$extra)';
  }

  @override
  String setupExtraSeats(int count) {
    return '여유 $count석';
  }

  @override
  String get dashStatVolunteers => '봉사 자원자';

  @override
  String dashRoleFilled(int filled, int needed) {
    return '$filled/$needed';
  }

  @override
  String get dashOpenService => '봉사 배정 열기 →';

  @override
  String dashStatRooms(int count) {
    return '숙소 · 방 $count개';
  }

  @override
  String get dashOpenRooms => '숙소 배정 열기 →';

  @override
  String dashStatGroups(int count) {
    return '말씀조 · $count개 조';
  }

  @override
  String get dashOpenGroups => '말씀조 배정 열기 →';

  @override
  String svcOffered(int count) {
    return '등록할 때 자원한 사람 ($count명)';
  }

  @override
  String get svcOfferedNote => '할 수 있다고 적어 낸 것입니다. 누구에게 맡길지는 담당자가 정합니다.';

  @override
  String get svcCanDo => '가능';

  @override
  String get svcCallSend => '전체에 도움 청하기';

  @override
  String svcCallSent(int short) {
    return '요청함 · $short자리 남음';
  }

  @override
  String get svcCallClose => '요청 닫기';

  @override
  String get svcCallDone => '전체에 보냈습니다';

  @override
  String get svcCallTooSoon => '조금 전에 보냈습니다. 몇 시간 뒤에 다시 보내십시오.';

  @override
  String get svcCallFilled => '이 역할은 이미 다 찼습니다.';

  @override
  String get svcCallNoTarget => '필요 인원을 먼저 정해 주십시오.';

  @override
  String get svcOpenTitle => '봉사자를 찾고 있습니다';

  @override
  String svcOpenBody(String role, int short) {
    return '$role — $short자리 남았습니다';
  }

  @override
  String get svcIllDoIt => '제가 하겠습니다';

  @override
  String get svcAppliedThanks => '감사합니다. 담당자가 확정해 드립니다.';

  @override
  String get annTitle => '공지 보내기';

  @override
  String get annSubtitle => '단톡방이 아니라 앱으로 바로 갑니다';

  @override
  String get annBody => '무엇을 알릴까요?';

  @override
  String get annSend => '보내기';

  @override
  String get annTo => '받는 사람';

  @override
  String get annToAll => '전체';

  @override
  String get annToRoom => '한 숙소';

  @override
  String get annToGroup => '한 말씀조';

  @override
  String get annToUnsub => '등록을 안 끝낸 사람';

  @override
  String get annToUnpaid => '입금 전인 사람';

  @override
  String get annPickRoom => '어느 숙소입니까?';

  @override
  String get annPickGroup => '어느 조입니까?';

  @override
  String annSent(int count) {
    return '$count명에게 보냈습니다';
  }

  @override
  String get annPast => '지난 공지';

  @override
  String get annNoneYet => '아직 보낸 공지가 없습니다';

  @override
  String get dashAnnounce => '공지 보내기';

  @override
  String get dashAnnounceSub => '전체에게, 또는 한 숙소·말씀조에만';

  @override
  String get dspPlanTitle => '필요한 차량';

  @override
  String dspPlanNeed(int need, int add) {
    return '$need대 필요 · $add대 부족';
  }

  @override
  String dspPlanOk(int have) {
    return '$have대 · 채워짐';
  }

  @override
  String dspPlanPeople(int count) {
    return '$count명';
  }

  @override
  String dspMakeVans(int count) {
    return '밴 $count대 만들기';
  }

  @override
  String get dspPlanNone => '아직 도착 시각이 없습니다';

  @override
  String get dspUnassignedFlight => '배차 없음';

  @override
  String get schServiceLabel => '이 순서에 필요한 봉사 (선택)';

  @override
  String get schServiceNone => '없음';

  @override
  String get schServiceHint =>
      '시작 5분 전 알림에 \"아직 n명 부족\" 이 함께 갑니다. 다 찼으면 붙지 않습니다.';

  @override
  String svcAssignTo(String name) {
    return '$name 님에게 부탁할 일';
  }

  @override
  String get svcSuggested => '적어 낸 것과 맞음';

  @override
  String get dashNotAssigned => '아직 맡은 일 없음';

  @override
  String dashAssignedCount(int count) {
    return '$count곳 맡음';
  }

  @override
  String get asnNoRoomLeader => '방장 없음';

  @override
  String asnRoomLeaderIs(String name) {
    return '방장 $name';
  }

  @override
  String get asnNoGroupLeader => '조장 없음';

  @override
  String asnGroupLeaderIs(String name) {
    return '조장 $name';
  }

  @override
  String get asnGroupLeaderTapHint => '조장 없음 · 조원 이름을 누르면 조장이 됩니다';

  @override
  String get setupLeaderPickHint => '조장은 분반 편성 화면에서 조원 이름을 눌러 정합니다.';

  @override
  String get svcMineTitle => '내가 맡은 봉사';

  @override
  String get tgOffer => '텔레그램으로도 연락받기';

  @override
  String get tgOpen => '텔레그램 열기';

  @override
  String get tgCheck => '눌렀습니다';

  @override
  String get tgLinked => '텔레그램이 연결되었습니다';

  @override
  String get tgNotYet => '아직입니다 — 링크를 열어 시작을 누른 뒤 다시 해 주십시오';

  @override
  String get tgUnlink => '연결 끊기';

  @override
  String svcAskThem(int count) {
    return '부탁하기 ($count)';
  }

  @override
  String get epRoutes => '올 수 있는 다른 길';

  @override
  String get epRoutesDesc => '모두가 같은 공항으로 오지 않습니다. 다른 경로를 적어 주십시오.';

  @override
  String get epRouteAirport => '공항';

  @override
  String get epRouteNote => '거기서 오는 방법';

  @override
  String get epRouteNoteHint => '예: 부에노스아이레스 · 버스로 4시간';

  @override
  String get epAddRoute => '경로 추가';

  @override
  String get epRemoveRoute => '이 경로 지우기';

  @override
  String get flightNoteLabel => '덧붙일 말 (선택)';

  @override
  String get flightNoteHint => '예: EZE 로 도착해 거기서 버스로 이동합니다';

  @override
  String get immCardOtherRoute => 'OTHER ROUTE / 다른 경로';

  @override
  String get svcWillConfirm => '자원한 일 — 바로 확정됩니다';

  @override
  String get svcWillAsk => '자원하지 않은 일 — 본인에게 물어봅니다';

  @override
  String get setupGroupLanguage => '이 조가 모이는 언어';

  @override
  String get setupAnyLanguage => '정하지 않음';

  @override
  String get setupCoupleRooms => '부부·가족실';

  @override
  String get setupDormRooms => '단체실';

  @override
  String get setupRoomsMadeName => '방 이름';

  @override
  String get setupGroupCapacityHint => '비워 두면 자동 배정이 고르게 나눕니다';

  @override
  String get tblAmountDue => '내야 할 금액';

  @override
  String get tblSubmittedHint => '종이로 대신 받아 적었으면 켜 주십시오';

  @override
  String get annToService => '봉사팀';

  @override
  String get annPickService => '어느 팀에 보낼까요?';

  @override
  String get payUnpaid => '미납';

  @override
  String get payPartial => '부분납금';

  @override
  String get payPaid => '완납';

  @override
  String get payPending => '대기';

  @override
  String get tblAmountPaid => '받은 금액';

  @override
  String get sumWanting => '총 참가 희망자';

  @override
  String get sumCollected => '지금까지 수금';

  @override
  String get sumRemaining => '아직 받을 돈';

  @override
  String get ledgerTitle => '수양회 장부';

  @override
  String get ledgerAdd => '한 줄 적기';

  @override
  String get ledgerEmpty => '아직 적은 것이 없습니다';

  @override
  String get ledgerIncome => '들어온 돈';

  @override
  String get ledgerExpense => '나간 돈';

  @override
  String get ledgerWhat => '무엇에';

  @override
  String get ledgerAmount => '금액';

  @override
  String get ledgerNote => '메모 (선택)';

  @override
  String get ledgerCollected => '참가비 수금';

  @override
  String get ledgerSupport => '지원·후원';

  @override
  String get ledgerSpent => '지출';

  @override
  String get ledgerBalance => '지금 남은 돈';

  @override
  String get ledgerExpected => '다 걷히면';

  @override
  String ledgerOwedNote(String amount) {
    return '아직 받을 참가비 $amount';
  }

  @override
  String get dashLedgerSub => '지원과 지출, 그리고 남은 돈';

  @override
  String get ledgerAddExpense => '지출 적기';

  @override
  String get ledgerAddIncome => '후원금 적기';

  @override
  String ledgerCount(int count) {
    return '$count건';
  }

  @override
  String ledgerLocalAmount(String code) {
    return '$code 금액';
  }

  @override
  String ledgerRate(String code, String base) {
    return '1 $base 당 $code';
  }

  @override
  String get ledgerRateBlue => '오늘 블루 환율 — 실제로 바꾼 값이 다르면 고치십시오';

  @override
  String get ledgerRateMarket => '오늘 환율 — 실제로 바꾼 값이 다르면 고치십시오';

  @override
  String get ledgerRateUnavailable => '환율을 못 가져왔습니다. 쓰신 환율을 적어 주십시오.';

  @override
  String get rosterNoName => '이름 미기재';

  @override
  String rosterAccountName(String name) {
    return '$name (계정 이름)';
  }

  @override
  String get regNameFromAccount => '계정에서 가져왔습니다 — 다르면 고치십시오';

  @override
  String get statByCountry => '나라별';

  @override
  String get statByGender => '성별';

  @override
  String get statByAge => '나이대별';

  @override
  String get statByStudyLang => '공부 언어별';

  @override
  String get studyLangPick => '고르기';

  @override
  String get statUnknown => '미기재';

  @override
  String get statAgeUnder10 => '10세 미만';

  @override
  String statAgeDecade(int from, int to) {
    return '$from대';
  }

  @override
  String get tblFindName => '이름 찾기';

  @override
  String get statShowAll => '전체 보기';

  @override
  String get commonClear => '지우기';

  @override
  String get scopeTransport => '픽업 · 교통';

  @override
  String get scopeTransportHint => '배차, 공항 도착·출발, 픽업 요청';

  @override
  String get scopeRooms => '숙소';

  @override
  String get scopeRoomsHint => '방 만들기와 정원, 배정, 방장';

  @override
  String get scopeGroups => '말씀 공부';

  @override
  String get scopeGroupsHint => '조 만들기와 언어·정원, 조 배정';

  @override
  String get scopeLedger => '회계';

  @override
  String get scopeLedgerHint => '장부, 참가비 입금, 입금·할인 승인';

  @override
  String get scopeService => '봉사';

  @override
  String get scopeServiceHint => '봉사팀 편성, 부탁하기, 자원자 명단';

  @override
  String get scopeRegistration => '등록 · 명단';

  @override
  String get scopeRegistrationHint => '참가자 명단, 등록 완료 처리, 대신 받아 적기';

  @override
  String get scopeComms => '공지 · 자료실';

  @override
  String get scopeCommsHint => '공지 보내기, 교재 나눠 주기';

  @override
  String get scopeSchedule => '일정';

  @override
  String get scopeScheduleHint => '순서지, 시간표';

  @override
  String get scopeMedical => '의료 · 안전';

  @override
  String get scopeMedicalHint => 'SOS 알림과 질병 정보. 여기서 가장 민감한 것입니다.';

  @override
  String get scopeAll => '모든 결정 — 저와 똑같이 봅니다';

  @override
  String get scopeAllHint => '하나하나 고를 필요가 없습니다. 수양회 수정·삭제는 만든 사람만 합니다.';

  @override
  String get scopeTitle => '무엇을 맡깁니까?';

  @override
  String get scopeSaved => '저장했습니다. 그분에게 알려 드립니다.';

  @override
  String get scopeNone => '분야를 하나는 고르십시오';

  @override
  String get scopeEdit => '맡은 분야 바꾸기';

  @override
  String get scopeNotYours => '이 분야는 맡지 않으셨습니다';

  @override
  String get epTourLodging => '투어 값에 숙박이 들어 있음';

  @override
  String get epTourLodgingOn => '투어 기간의 잠자리는 이미 값에 들어 있습니다';

  @override
  String get epTourLodgingOff => '그 기간은 호텔비로 따로 매깁니다';

  @override
  String get colHotel => '숙박비';

  @override
  String rosterHotelNights(int n) {
    return '$n박';
  }

  @override
  String get epTourNotIncluded => '투어 값에 안 들어 있는 것';

  @override
  String get epTourNotIncludedHelp =>
      '참가자가 따로 내야 하는 것을 고르고, 얼마쯤 드는지 적어 주십시오. 아직 모르면 금액을 비워 두십시오 — 빈 칸은 \"미정\" 이고 \"없음\" 이 아닙니다.';

  @override
  String get epTourNoMeals => '식사 미포함';

  @override
  String get epTourNoLodging => '호텔 숙박비 미포함';

  @override
  String get epTourNoAirfare => '비행기표 미포함';

  @override
  String get epTourEstimate => '예상 금액';

  @override
  String get epTourEstimateUnknown => '미정';

  @override
  String get regExtrasTitle => '투어 값에 안 들어 있는 것';

  @override
  String get regExtrasMeals => '식사';

  @override
  String get regExtrasLodging => '호텔 숙박비';

  @override
  String get regExtrasAirfare => '비행기표';

  @override
  String get regExtrasTbd => '미정';

  @override
  String summaryPlusEstimated(String amount) {
    return '이 밖에 따로 내실 돈이 약 $amount 더 있습니다';
  }

  @override
  String summaryPlusEstimatedSome(String amount) {
    return '이 밖에 따로 내실 돈이 약 $amount 있고, 아직 미정인 것도 있습니다';
  }

  @override
  String get summaryPlusUnknownOnly => '이 밖에 따로 내실 돈이 있습니다 — 금액은 아직 미정입니다';

  @override
  String get summaryExtrasHelp =>
      '예상 금액이며 저희에게 내시는 참가비가 아닙니다. 그만큼 따로 준비해 오십시오.';

  @override
  String get epTourYesMeals => '식사 포함';

  @override
  String get epTourYesLodging => '호텔 숙박비 포함';

  @override
  String get epTourYesAirfare => '비행기표 포함';

  @override
  String get regExtrasCoverage => '투어 값에 든 것';

  @override
  String get epTourAddItem => '항목 추가';

  @override
  String get epTourItemName => '무엇인지';

  @override
  String get epTourItemHint => '예: 국립공원 입장료';

  @override
  String get epTourItemRemove => '이 항목 지우기';

  @override
  String epTourItemsFull(int max) {
    return '항목은 $max개까지';
  }

  @override
  String get optionsWhoSignedUp => '신청한 사람';

  @override
  String get optionsNobodyYet => '아직 없습니다 — 첫 번째가 되십니다';

  @override
  String get optionsSignupsFailed => '명단을 불러오지 못했습니다';

  @override
  String get epTourMinSignups => '최소 인원';

  @override
  String get epTourMinSignupsHelp => '이 인원이 모여야 투어가 열립니다. 1 이면 언제나 열립니다.';

  @override
  String optionsNeedsMore(int min, int now) {
    return '$min명이 모여야 열립니다 — 지금 $now명';
  }

  @override
  String optionsWillRun(int now) {
    return '열립니다 ($now명 신청)';
  }

  @override
  String get flightStaleTitle => '비행기로 오지 않으시는데 예전에 적어 두신 항공편이 남아 있습니다.';

  @override
  String get flightStaleClear => '지우기';

  @override
  String get flightStaleDone => '항공편을 지웠습니다';

  @override
  String hotelMustPick(int nights) {
    return '수양회 기간 밖에서 $nights박 묵으시므로 방을 반드시 고르셔야 합니다.';
  }

  @override
  String get hotelDefaultNote => '가장 싼 방으로 골라 두었습니다. 다른 방을 원하시면 바꾸십시오.';

  @override
  String get regStepOverview => '이 수양회';

  @override
  String get ovTitle => '이 수양회에 참석합니다';

  @override
  String get ovSubtitle => '먼저 기간과 참가비를 확인해 주십시오.';

  @override
  String ovNights(int count) {
    return '$count박';
  }

  @override
  String get feeUpgradePremium => '프리미엄으로 올리기';

  @override
  String feeUpgradeExtra(String amount) {
    return '+$amount';
  }

  @override
  String feeUpgradeTotal(String amount) {
    return '$amount';
  }

  @override
  String get costBarDue => '지금까지 내실 돈';

  @override
  String get costBarLodgingPending => '전후 숙박 등급을 고르면 숙박비가 더해집니다';

  @override
  String get cpVenueUrlLabel => '장소 홈페이지';

  @override
  String get cpVenueUrlHelp =>
      '참가자가 장소를 누르면 여기로 갑니다. 호텔 홈페이지, 지도, 안내 문서 무엇이든 됩니다.';

  @override
  String costBarPlus(String amount) {
    return '＋ 약 $amount';
  }

  @override
  String get costBarExtraKindMeals => '식사';

  @override
  String get costBarExtraKindLodging => '숙박';

  @override
  String get costBarExtraKindAirfare => '항공권';

  @override
  String get costBarExtraKindOther => '기타';

  @override
  String costBarExtraNote(String kinds) {
    return '투어 값에 안 든 것: $kinds. 저희에게 내지 않습니다.';
  }

  @override
  String get summaryExtrasTitle => '투어 값에 안 들어 있는 것';

  @override
  String summaryExtrasItem(String tour, String what) {
    return '$tour · $what';
  }

  @override
  String get hotelPriceMinLabel => '1박 최저';

  @override
  String get hotelPriceMaxLabel => '1박 최고 (선택)';

  @override
  String get hotelPriceRangeHelp => '값이 하나로 정해져 있으면 오른쪽 칸은 비워 두십시오.';

  @override
  String hotelPerNightRange(String low, String high) {
    return '1박 $low ~ $high';
  }

  @override
  String costBarRange(String low, String high) {
    return '$low ~ $high';
  }

  @override
  String get hotelNeedAsk => '수양회 기간 외에 호텔이 필요하십니까?';

  @override
  String get hotelNeedNo => '아니요, 집으로 갑니다';

  @override
  String get hotelNeedYes => '예, 방이 필요합니다';

  @override
  String get hotelNightsSelfNote => '비행기를 타지 않으시므로 박수를 직접 적어 주십시오.';

  @override
  String get costBarLodgingNeedsFlight => '돌아가는 비행기를 적으시면 그 뒤 숙박비가 더해집니다';

  @override
  String get cpThemeTitleLabel => '말씀 제목';

  @override
  String get cpThemeTitleHint => '너희는 세상의 빛이라';

  @override
  String get cpThemeVerseLabel => '성경 본문';

  @override
  String get cpThemeVerseHint => '마태복음 5:14-16';

  @override
  String get regPhone => '전화번호 (선택)';

  @override
  String get regPhoneHint => '+54 9 11 1234 5678';

  @override
  String get regPhoneFromBefore => '전에 적으신 것을 가져왔습니다 — 바뀌었으면 고치십시오';

  @override
  String get companionRegistersQ => '어떻게 등록하십니까?';

  @override
  String get companionRegistersYes => '본인이 따로 등록';

  @override
  String get companionRegistersNo => '여기서 함께 등록';

  @override
  String get companionRegistersHint =>
      '함께 등록하면 이 칸이 그분의 등록이 됩니다 — 방·식사·분반에 들어가고, 비용은 제 등록에 합쳐집니다. \"따로 등록\"을 고르시면 그분이 본인 계정으로 다시 등록하셔야 합니다.';

  @override
  String get companionBedQ => '침대를 쓰십니까?';

  @override
  String get companionBedYes => '예';

  @override
  String get companionBedNo => '아니오 — 같이 잡니다';

  @override
  String get companionBedHint => '방 정원을 한 자리 쓰는지입니다. 나이로 미리 골라 두었고, 고치셔도 됩니다.';

  @override
  String rosterWithCompanion(String names) {
    return '＋ $names';
  }

  @override
  String get expCompanionsCol => '동반';

  @override
  String mealsPlusCompanions(int count) {
    return '그 밖에 동반 $count명 (따로 등록하지 않는 아이들)';
  }

  @override
  String annTranslated(String langs) {
    return '자동 번역 · $langs';
  }

  @override
  String get annNotTranslated => '적으신 그대로 나감';

  @override
  String get cpThemeVerseWhy =>
      '이 칸만은 언어별로 직접 적어 주십시오 — \"1Pedro 5:2a\" 는 기계가 옮기면 엉뚱해집니다.';

  @override
  String companionFeeBand(int min, int max, int pct) {
    return '만 $min~$max세는 참가비의 $pct%를 냅니다.';
  }

  @override
  String get companionFeeNone => '이 나이는 참가비를 받지 않습니다.';

  @override
  String companionFeeShare(int pct, String amount) {
    return '참가비의 $pct% — $amount';
  }

  @override
  String companionFeeSharePending(int pct) {
    return '참가비의 $pct% 입니다. 등급을 고르면 금액이 나옵니다.';
  }

  @override
  String companionFeeFull(String amount) {
    return '어른과 같은 참가비 — $amount';
  }

  @override
  String get companionFeeFullPending => '어른과 같은 참가비입니다. 등급을 고르면 금액이 나옵니다.';

  @override
  String get cpChildFeeTitle => '어린이 참가비';

  @override
  String get cpChildFeeHint =>
      '이 나이의 어린이는 보호자가 고른 등급의 일부만 냅니다. 더 어리면 받지 않고, 더 많으면 어른과 같습니다.';

  @override
  String get cpChildFeeFrom => '시작 나이';

  @override
  String get cpChildFeeTo => '끝 나이';

  @override
  String get cpChildFeePct => '내는 몫';

  @override
  String get cpChildFeeBandInvalid => '시작 나이보다 커야 합니다';

  @override
  String get cpChildFeePctInvalid => '100 이하';

  @override
  String cpChildFeeBand(int min, int max, int pct) {
    return '만 $min~$max세는 참가비의 $pct%를 냅니다.';
  }

  @override
  String cpChildFeeNone(int min, int max) {
    return '만 $min~$max세는 참가비를 받지 않습니다.';
  }

  @override
  String cpChildFeePreview(int min, int max, int pct, String amount) {
    return '만 $min~$max세는 $pct% — 기본 등급 기준 $amount 입니다.';
  }

  @override
  String cpChildFeeFullFrom(int age) {
    return '만 $age세부터는 어른과 같은 전액입니다.';
  }

  @override
  String summaryChildFee(int count) {
    return '동반 어린이 참가비 ($count명)';
  }

  @override
  String costBarChildFee(int count, String amount) {
    return '동반 어린이 $count명 참가비 $amount 포함';
  }

  @override
  String withForeign(String base, int foreign) {
    return '$base (외국 $foreign명)';
  }

  @override
  String get cancelAttend => '참석 취소';

  @override
  String get cancelAttendKeep => '그대로 두기';

  @override
  String get cancelAttendConfirm =>
      '잡아 둔 방·말씀조·차량 자리가 다른 분께 돌아갑니다. 적어 두신 내용은 남아 있어, 다시 오실 수 있게 되면 제출만 다시 하시면 됩니다. 이미 내신 돈은 자동으로 돌려드리지 않으며 담당자가 연락드립니다.';

  @override
  String get cancelAttendReason => '이유 (선택)';

  @override
  String get cancelAttendDone => '참석을 취소했습니다.';

  @override
  String get cancelledBanner => '참석을 취소하셨습니다. 다시 오실 수 있게 되면 아래에서 다시 제출해 주세요.';

  @override
  String cancelAdminConfirm(String name) {
    return '$name 님의 참석을 취소할까요? 방·말씀조·차량 자리가 비워집니다. 등록 내용과 입금 기록은 남고, 나중에 되살릴 수 있습니다.';
  }

  @override
  String get cancelledListTitle => '취소한 사람';

  @override
  String get cancelledListEmpty => '취소한 사람이 없습니다.';

  @override
  String get cancelRestore => '되살리기';

  @override
  String get cancelRestoreHint => '되살리면 명단에 돌아오지만 방·말씀조·차량은 다시 배정해야 합니다.';

  @override
  String get cancelledBySelf => '본인이 취소';

  @override
  String cancelledBy(String name) {
    return '$name 님이 취소';
  }

  @override
  String cancelledPaid(String amount) {
    return '$amount 냄 — 환불 확인';
  }

  @override
  String get travelEdit => '비행·숙박 수정';

  @override
  String get travelEstimated => '아직 예매 전 (예상 날짜)';

  @override
  String get travelRemoveFlight => '이 항공편 지우기';

  @override
  String get travelNoFlight => '항공편 없음';

  @override
  String get travelAddFlight => '항공편 넣기';

  @override
  String get travelSelfBefore => '수양회 전 숙소는 본인이 직접 구함';

  @override
  String get travelSelfAfter => '수양회 후 숙소는 본인이 직접 구함';

  @override
  String get travelNightsFromFlights => '박수와 낼 돈은 저장할 때 비행 일정으로 다시 계산됩니다.';

  @override
  String travelSaved(int before, int after, String total) {
    return '저장했습니다 · 전 $before박 · 후 $after박 · 낼 돈 $total';
  }

  @override
  String get travelHotelDropped => '고른 숙박 수준을 쓸 수 없어 비웠습니다. 거주 국가나 수준을 확인하십시오.';

  @override
  String get travelTimeNone => '시각 없음';

  @override
  String get companionRoomQ => '대표자와 같은 방을 쓰십니까?';

  @override
  String get companionRoomSame => '예, 같은 방';

  @override
  String get companionRoomOther => '아니오, 다른 방';

  @override
  String get companionRoomHint =>
      '다른 방을 써도 비용은 같습니다 — 숙박비는 한 사람 한 밤 값입니다. 방은 담당자가 따로 잡아 드립니다.';

  @override
  String get companionRoomSameTag => '같은 방';

  @override
  String get companionRoomOtherTag => '다른 방';

  @override
  String familyCostTitle(int count) {
    return '함께 내실 금액 ($count명)';
  }

  @override
  String familyFeeRow(String self, String others) {
    return '본인 $self + 동반자 $others';
  }

  @override
  String familyHotelTitle(int heads) {
    return '수양회 전후 숙박 ($heads명)';
  }

  @override
  String familyHotelPerNight(String each, int heads, String all) {
    return '1박 $each × $heads명 = $all';
  }

  @override
  String familyHotelNights(int nights, String total) {
    return '$nights박이면 $total';
  }

  @override
  String get familyHotelNoNights => '몇 박인지는 비행 일정을 적으면 계산됩니다.';

  @override
  String get familyNow => '지금 고르신 대로 합계';

  @override
  String familySeparateNote(int count) {
    return '따로 등록하는 분($count명)의 비용은 그분 등록에서 냅니다.';
  }

  @override
  String hotelEstimateHeads(int count) {
    return '예상 숙박비 ($count명)';
  }

  @override
  String get companionStudyQ => '대표자와 같은 분반에서 공부하십니까?';

  @override
  String get companionStudySame => '같은 분반';

  @override
  String get companionStudyOther => '다른 분반';

  @override
  String get companionStudyNone => '안 함';

  @override
  String get companionStudyHint =>
      '만 5세 이하는 \"안 함\"으로 미리 골라 두었습니다. 다른 분반이면 담당자가 따로 배정합니다.';

  @override
  String get companionMore => '그 밖의 정보 (성경 이름·언어·지부·픽업)';

  @override
  String get companionColName => '이름';

  @override
  String get companionColAge => '나이';

  @override
  String get companionColRoom => '같은 방';

  @override
  String get companionColBed => '침대';

  @override
  String get companionColStudy => '분반 공부';

  @override
  String get companionColFlight => '같은 비행기';

  @override
  String get companionColFlightNo => '도착 편명';

  @override
  String get companionColFee => '참가비';

  @override
  String get companionSelfRow => '나 (대표자)';

  @override
  String companionSelfRowNamed(String name) {
    return '$name (대표자)';
  }

  @override
  String get companionReference => '기준';

  @override
  String get companionOwnRegistration => '본인 등록';

  @override
  String get companionRegisteredSeparately => '따로 등록함';

  @override
  String get companionNotRegisteredYet => '아직 등록 안 함';

  @override
  String get companionMakeJoint => '함께 등록으로';

  @override
  String companionMakeJointTitle(String name) {
    return '$name 님을 이 등록에 함께 넣을까요?';
  }

  @override
  String get companionMakeJointBody =>
      '이분이 따로 등록하지 않았을 때만 바꾸십시오. 따로 등록한 분을 바꾸면 참가비가 두 번 붙습니다. 바꾸면 이 줄에서 나이·성별·방·분반·비행기를 고칠 수 있고, 참가비는 이 등록에 더해집니다.';

  @override
  String get companionMakeJointConfirm => '바꾸기';

  @override
  String get companionRemoveRow => '줄 지우기';

  @override
  String get companionMaleShort => '남';

  @override
  String get companionFemaleShort => '여';

  @override
  String get companionRoomSameShort => '같은 방';

  @override
  String get companionRoomOtherShort => '다른 방';

  @override
  String get companionBedOwnRoom => '씀 (다른 방)';

  @override
  String get companionBedUses => '씀';

  @override
  String get companionBedShares => '같이 잠';

  @override
  String get companionFlightSame => '같음';

  @override
  String get companionFlightOther => '다름';

  @override
  String get companionFeeNeedAge => '나이 필요';

  @override
  String get companionFeeFree => '무료';

  @override
  String get companionAddRow => '줄 추가';

  @override
  String get companionTableHint =>
      '마지막 줄에서 Enter 를 누르면 새 줄이 생깁니다. 나이를 적으면 침대·분반·참가비가 알맞게 미리 골라집니다. 적는 대로 저장됩니다.';

  @override
  String get tourCompanionsQ => '함께 오시는 분도 이 투어에 가십니까?';

  @override
  String get tourCompanionsHint => '가실 분만 체크해 주세요. 투어 값은 가는 사람 수만큼 계산됩니다.';

  @override
  String tourCompanionsGoing(String names) {
    return '함께 가는 분: $names';
  }

  @override
  String get tourCompanionsNone => '동반자는 이 투어에 안 갑니다';

  @override
  String get tourCompanionsChange => '바꾸기';

  @override
  String tourCompanionsAge(int age) {
    return '만 $age세';
  }

  @override
  String tourCostTimes(String price, int count, String total) {
    return '$price × $count명 = $total';
  }

  @override
  String get peTabBasic => '기본 정보';

  @override
  String get peTabCompanions => '동반자';

  @override
  String get peTabTours => '투어';

  @override
  String get peTabTravel => '항공·숙박';

  @override
  String get pePayment => '입금·등록 완료';

  @override
  String get peNothingChanged => '바뀐 것이 없습니다';

  @override
  String peSavedTotal(String amount) {
    return '저장했습니다 — 낼 돈 $amount';
  }

  @override
  String get peTourCompanions => '함께 가는 동반자';

  @override
  String get peArrival => '도착';

  @override
  String get peDeparture => '출발';

  @override
  String get peLodging => '전후 숙박';

  @override
  String get peNights => '박수';

  @override
  String peNightsValue(int before, int after) {
    return '수양회 전 $before박 · 후 $after박';
  }

  @override
  String get peTotal => '낼 돈';

  @override
  String get peOpen => '열어서 고치기';

  @override
  String get regStepTourFlights => '투어 이동';

  @override
  String tfIntro(String tours) {
    return '신청하신 투어: $tours. 투어에 가고 오는 비행기도 적어 주세요. 표를 아직 사지 않았으면 날짜만 적어도 됩니다. 버스로 가는 투어라면 비워 두고 넘어가셔도 됩니다.';
  }

  @override
  String get tfKindOut => '투어 가는 편';

  @override
  String get tfKindReturn => '투어에서 돌아오는 편';

  @override
  String get tfKindOther => '기타 구간';

  @override
  String get tfArrivalLeg => '수양회에 오는 편';

  @override
  String get tfHomeLeg => '집에 가는 편';

  @override
  String get tfHomeNextStep => '다음 단계에서 적습니다';

  @override
  String get tfHomeFromTourHint => '다음 단계에서 투어지 공항에서 출발하는 편을 적어 주세요';

  @override
  String get tfNotEntered => '아직 적지 않으셨습니다';

  @override
  String get tfDirectHome => '투어지에서 바로 집에 갑니다';

  @override
  String get tfDirectHomeSub => '수양회 장소 쪽으로 돌아오지 않습니다';

  @override
  String get tfAddOut => '투어 가는 편 적기';

  @override
  String get tfAddReturn => '돌아오는 편 적기';

  @override
  String get tfAddOther => '다른 구간 더하기 (경유·국내선 등)';

  @override
  String get tfConfirmed => '확정';

  @override
  String get tfNoTicket => '표 아직 없음';

  @override
  String get tfTapToEdit => '눌러서 고치기';

  @override
  String get tfSheetTitle => '항공편 구간';

  @override
  String get tfWhichKind => '어떤 구간인가요?';

  @override
  String get tfTour => '투어';

  @override
  String get tfDate => '날짜';

  @override
  String get tfTime => '시각 (예: 08:10)';

  @override
  String get tfFrom => '출발 공항';

  @override
  String get tfTo => '도착 공항';

  @override
  String get tfNotBooked => '아직 표를 사지 않았습니다 — 날짜만 적어 둡니다';

  @override
  String get tfNote => '메모 (공항에서 어떻게 오시는지 등)';

  @override
  String get tfWithCompanions => '함께 오시는 분도 같은 편입니다';

  @override
  String get tfDeleteLeg => '구간 지우기';

  @override
  String get tfNeedSomething => '날짜나 항공편 번호를 적어 주세요';

  @override
  String get tfSaved => '투어 이동을 저장했습니다';

  @override
  String get tfNoLegs => '적힌 구간이 없습니다';

  @override
  String get tfmTitle => '투어 이동 일정';

  @override
  String get tfmAll => '전체';

  @override
  String get tfmDirect => '바로 귀국';

  @override
  String tfmMissing(int total, int ret, int home) {
    return '투어 신청 $total명 중 $ret명이 돌아오는 편을, $home명이 집에 가는 편을 아직 적지 않았습니다.';
  }

  @override
  String get tfmShowNames => '명단 보기';

  @override
  String tfmDirectFrom(String airport) {
    return '$airport 에서 출발 · 픽업 없음';
  }

  @override
  String get tfmDateOnly => '날짜만 적음 · 시각 모름';

  @override
  String get tfmNoDate => '날짜 모름';

  @override
  String get tfmEmpty => '투어 때 비행기를 탄다고 적은 사람이 아직 없습니다.';

  @override
  String get tfmMissingReturn => '돌아오는 편을 안 적은 사람';

  @override
  String get tfmMissingHome => '집에 가는 편을 안 적은 사람';

  @override
  String get dashRosterMenu => '참가자 명단 · 정보 고치기';

  @override
  String get dashRosterMenuSub => '한 사람씩 열어 이름·동반자·투어·항공을 고칩니다';

  @override
  String get peOpenHint => '이름을 누르면 정보를 고칠 수 있습니다';

  @override
  String get cxTitle => '참석을 취소할까요?';

  @override
  String cxTitleAdmin(String name) {
    return '$name 님의 참석을 취소할까요?';
  }

  @override
  String get cxWho => '누가 못 오시나요?';

  @override
  String cxWhoAll(int count) {
    return '함께 오는 분까지 모두 ($count명)';
  }

  @override
  String get cxWhoSome => '동반자 가운데 몇 명만';

  @override
  String get cxWhoSomeHint =>
      '몇 명만 못 오면 취소하지 말고 등록을 고쳐 그 사람을 빼 주세요. 금액도 그만큼 줄어듭니다.';

  @override
  String get cxWhoSomeHintAdmin => '몇 명만 못 오면 취소하지 말고 동반자 탭에서 그 사람을 빼 주세요.';

  @override
  String get cxGoEdit => '등록 고치러 가기';

  @override
  String get cxWhatHappens => '취소하면';

  @override
  String get cxEffectSeats => '잡아 둔 방·말씀조·차량 자리가 다른 분께 돌아갑니다.';

  @override
  String get cxEffectKeep =>
      '적어 두신 내용은 남습니다. 다시 오실 수 있으면 \"다시 참석하기\"만 누르시면 됩니다.';

  @override
  String get cxEffectKeepAdmin => '등록 내용과 입금 기록은 남고, 나중에 되살릴 수 있습니다.';

  @override
  String cxEffectMoney(String amount) {
    return '이미 내신 $amount은 자동으로 돌려드리지 않습니다. 담당자가 연락드립니다.';
  }

  @override
  String cxEffectMoneyAdmin(String amount) {
    return '$amount를 냈습니다. 돌려준 뒤 \"취소한 사람\"에서 환불함을 눌러 주세요.';
  }

  @override
  String get cxReasonTitle => '이유 (선택)';

  @override
  String get cxReasonHealth => '건강';

  @override
  String get cxReasonSchedule => '일정이 겹침';

  @override
  String get cxReasonCost => '비용';

  @override
  String get cxReasonVisa => '비자·여권';

  @override
  String get cxReasonFamily => '가족 사정';

  @override
  String get cxReasonOther => '기타';

  @override
  String get cxNoteLabel => '담당자에게 남길 말';

  @override
  String get cxNoteLabelAdmin => '메모';

  @override
  String cxConfirm(int count) {
    return '$count명 참석 취소';
  }

  @override
  String cxDoneAdmin(String name) {
    return '$name 님의 참석을 취소했습니다.';
  }

  @override
  String get myRegTitle => '내 수양회';

  @override
  String get myRegSubmitted => '등록 제출함';

  @override
  String get myRegDraft => '아직 제출 전';

  @override
  String get myRegPayConfirmed => '입금 확인됨';

  @override
  String get myRegPayPending => '입금 확인 중';

  @override
  String myRegHeads(int count) {
    return '$count명';
  }

  @override
  String get myRegOpen => '등록 보기 · 고치기';

  @override
  String get myRegCantGo => '못 가게 되셨나요?';

  @override
  String myRegCancelled(String date) {
    return '취소함 · $date';
  }

  @override
  String myRegReason(String reason) {
    return '이유: $reason';
  }

  @override
  String myRegRefundWaiting(String amount) {
    return '내신 $amount — 환불 기다리는 중';
  }

  @override
  String myRegRefunded(String amount, String date) {
    return '$amount 환불 받음 · $date';
  }

  @override
  String get myRegRejoin => '다시 참석하기';

  @override
  String get myRegRejoinHint =>
      '적어 두신 내용 그대로 다시 제출됩니다. 방·말씀조·차량은 담당자가 다시 잡아 드립니다.';

  @override
  String get myRegRejoinDone => '다시 참석으로 바꿨습니다.';

  @override
  String get cxlToRefund => '돌려줄 돈';

  @override
  String cxlToRefundSub(int count) {
    return '$count명 남음';
  }

  @override
  String get cxlFreed => '비워진 자리';

  @override
  String cxlPaidWaiting(String amount) {
    return '$amount 냄 · 환불 전';
  }

  @override
  String cxlRefunded(String amount, String date) {
    return '$amount 환불함 · $date';
  }

  @override
  String get cxlMarkRefund => '환불함';

  @override
  String get cxlMarkRefundTitle => '환불함으로 표시';

  @override
  String get cxlRefundAmount => '돌려준 금액';

  @override
  String get cxlUndoRefund => '환불 표시 거두기';

  @override
  String get cxlLog => '기록';

  @override
  String get cxlLogEmpty => '기록이 없습니다.';

  @override
  String get cxlActCancel => '참석 취소';

  @override
  String get cxlActRestore => '되살림';

  @override
  String get cxlActResubmit => '다시 제출';

  @override
  String cxlActRefund(String amount) {
    return '환불함 $amount';
  }

  @override
  String get cxlActRefundUndo => '환불 표시 거둠';

  @override
  String get cxlRoleSelf => '본인';

  @override
  String get cxlRoleOwner => '만든 사람';

  @override
  String get cxlRoleCoAdmin => '공동 관리자';

  @override
  String get cxlRoleDirector => '총괄';

  @override
  String get dashCancelledMenu => '취소한 사람 · 기록';

  @override
  String get dashCancelledMenuSub => '환불 표시, 되살리기, 누가 취소했는지';

  @override
  String get arrSumTitle => '도착 인원';

  @override
  String get arrSumHeadsNote => '같은 편으로 오는 동반자까지 센 사람 수입니다.';

  @override
  String get arrSumConfirmed => '항공권 확정';

  @override
  String get arrSumEstimated => '예상 (미예매)';

  @override
  String arrSumEstShort(int count) {
    return '예상 $count';
  }

  @override
  String arrSumOtherFlight(int count) {
    return '동반자 $count명은 다른 편으로 와서 셈에 넣지 않았습니다.';
  }

  @override
  String get arrSumByAirport => '공항별';

  @override
  String get arrSumByDay => '날짜별';

  @override
  String get arrSumNoAirport => '공항 미기재';

  @override
  String get arrSumNoDay => '날짜 미기재';

  @override
  String sumWantingBreakdown(int regs, int companions) {
    return '등록 $regs건 · 함께 오는 동반자 $companions명';
  }

  @override
  String dashStatTotalInclCompanions(int regs, int companions) {
    return '등록 $regs건 + 동반자 $companions명';
  }

  @override
  String get xlsMenuAll => '모든 표를 엑셀 한 파일로';

  @override
  String get xlsMenuAllSub => '표마다 시트 하나';

  @override
  String get xlsMenuOne => '하나씩 엑셀로';

  @override
  String get xlsMaking => '엑셀 파일을 만드는 중…';

  @override
  String get xlsSheetSummary => '요약';

  @override
  String get xlsSheetCompanions => '동반자';

  @override
  String get xlsSheetServiceRoles => '봉사 역할';

  @override
  String get xlsSheetDeparture => '출발 비행';

  @override
  String get xlsColPrimary => '대표자';

  @override
  String get xlsColSeparate => '따로 등록';

  @override
  String get xlsColSameFlight => '같은 비행기';

  @override
  String get xlsColPaid => '낸 돈';

  @override
  String get xlsColTour => '투어';

  @override
  String get xlsColKind => '구분';

  @override
  String get xlsKindSelf => '본인';

  @override
  String get xlsKindCompanion => '동반자';

  @override
  String get xlsColResources => '할 수 있는 일';

  @override
  String get xlsColNote => '메모';

  @override
  String get xlsColRole => '역할';

  @override
  String get xlsColStatus => '상태';

  @override
  String get xlsColLead => '팀장';

  @override
  String get xlsColHeads => '인원';

  @override
  String get xlsColFlight => '편명';

  @override
  String get xlsColAirport => '공항';

  @override
  String get xlsColAirportAsTyped => '공항 (적은 그대로)';

  @override
  String get xlsColTime => '시각';

  @override
  String get xlsColTicket => '항공권';

  @override
  String get xlsColCancelledAt => '취소한 날';

  @override
  String get xlsColCancelledBy => '취소한 사람';

  @override
  String get xlsColReason => '이유';

  @override
  String get xlsColRefunded => '환불';

  @override
  String get xlsColItem => '항목';

  @override
  String get xlsColValue => '값';

  @override
  String get xlsSumPeople => '총 인원 (동반자 포함)';

  @override
  String get xlsSumRegs => '등록';

  @override
  String get xlsSumCompanions => '함께 오는 동반자';

  @override
  String get xlsSumForeign => '외국에서 오는 사람 (동반자 포함)';

  @override
  String get xlsYes => '예';

  @override
  String xlsSumTour(String name) {
    return '투어 · $name';
  }

  @override
  String xlsSumArrAirport(String name) {
    return '도착 공항 · $name';
  }

  @override
  String xlsSumArrDay(String name) {
    return '도착 날 · $name';
  }

  @override
  String get rosterTitle => '참가자';

  @override
  String get rosterAddTitle => '등록 대신 만들기';

  @override
  String get rosterAddBody =>
      '앱을 쓰지 못하는 분의 등록을 만듭니다. 만든 뒤 바로 열리는 창에서 나라·지부·비행·동반자·입금을 채우십시오.';

  @override
  String get rosterAddEmail => '이메일 (선택)';

  @override
  String get rosterAddEmailHint => '적어 두면 이분이 이 이메일로 로그인할 때 이 등록이 그 계정에 붙습니다.';

  @override
  String get rosterAddCreate => '만들기';

  @override
  String rosterAddDupTitle(String name) {
    return '$name 님의 등록이 이미 있습니다';
  }

  @override
  String get rosterAddDupBody =>
      '같은 사람을 또 만들면 인원과 참가비가 두 번 셉니다. 이름만 같은 다른 분일 때만 새로 만드십시오.';

  @override
  String get rosterAddDupOpen => '그 등록 열기';

  @override
  String get rosterAddDupCreate => '다른 분이니 새로 만들기';

  @override
  String get rosterAddAccountExists => '이 이메일의 계정은 이미 등록했습니다. 그 등록을 엽니다.';

  @override
  String get rosterViewAll => '전체';

  @override
  String get rosterViewArrival => '도착';

  @override
  String get rosterViewDeparture => '출발';

  @override
  String get rosterViewPayments => '입금';

  @override
  String get rosterViewMeals => '식사';

  @override
  String get depSumTitle => '출발 인원';

  @override
  String rosterHostExcluded(String country, int count) {
    return '주최국($country) $count건은 이 표에서 빠집니다.';
  }

  @override
  String get flxTotal => '합계';

  @override
  String get flxColDate => '날짜';

  @override
  String get flxColAirports => '공항별 인원';

  @override
  String get flxSheetBySlot => '날짜·시각별';

  @override
  String get flxColPeople => '사람';

  @override
  String get flxNoTime => '시각 미기재';

  @override
  String get flxSheetList => '명단';

  @override
  String get annToCountry => '국가별';

  @override
  String get annPickCountry => '어느 나라입니까?';

  @override
  String get annWhere => '받는 사람은 앱 홈의 \"공지\"에서 읽습니다. 알림을 허용한 휴대폰에는 푸시도 갑니다.';

  @override
  String annReadOf(int read, int total) {
    return '$total명 중 $read명 읽음';
  }

  @override
  String annPushed(int count) {
    return '푸시 $count대';
  }

  @override
  String get inboxTitle => '공지';

  @override
  String inboxNew(int count) {
    return '새 공지 $count';
  }

  @override
  String get inboxMarkAll => '모두 읽음';

  @override
  String inboxShowAll(int count) {
    return '모두 보기 ($count)';
  }

  @override
  String get svcByTask => '일별';

  @override
  String get svcByPerson => '사람별';

  @override
  String svcTaskCount(int count) {
    return '$count명';
  }

  @override
  String get annStepWho => '누구에게';

  @override
  String get annStepWhat => '무엇을';

  @override
  String get annGroupEveryone => '모두';

  @override
  String get annGroupPick => '골라서';

  @override
  String get annGroupTodo => '할 일이 남은 사람';

  @override
  String annWillReach(String who, int count) {
    return '$who · $count명에게 갑니다';
  }

  @override
  String annPushNote(int count) {
    return '앱 알림 $count명 · 나머지는 앱의 공지함에서 봅니다';
  }

  @override
  String get annNobody => '받을 사람이 없습니다';

  @override
  String get annPickFirst => '받을 곳을 골라 주세요';

  @override
  String get annAutoTranslate => '받는 사람의 언어로 자동 번역됩니다';

  @override
  String get annPreviewTitle => '받는 사람 화면에서는 이렇게 보입니다';

  @override
  String get annPreviewEmpty => '공지 내용이 여기에 보입니다';

  @override
  String get annPreviewFrom => 'Mana · 공지 · 지금';

  @override
  String annSendTo(int count) {
    return '$count명에게 보내기';
  }

  @override
  String rtDday(int days) {
    return 'D-$days';
  }

  @override
  String rtStartsOn(String date) {
    return '$date 시작';
  }

  @override
  String get rtSeeYou => '곧 만나요';

  @override
  String rtDayOf(int day) {
    return '$day일째';
  }

  @override
  String get rtRoom => '내 방';

  @override
  String get rtGroup => '내 조';

  @override
  String get rtService => '내 봉사';

  @override
  String get rtNotYet => '아직 전';

  @override
  String get rtRoommates => '같은 방을 쓰는 분';

  @override
  String rtFloor(String floor) {
    return '$floor층';
  }

  @override
  String rtGroupMeetsAt(String place) {
    return '분반 장소: $place';
  }

  @override
  String get myHomeButton => '나의 첫 화면 보기';

  @override
  String get myHomeButtonSub => '내 수양회 프로그램 · 분반 · 숙소';

  @override
  String get myHomeTitle => '나의 첫 화면';

  @override
  String get myHomeEmpty => '아직 등록한 수양회가 없습니다.';

  @override
  String get rtRoomAlone => '아직 같은 방에 배정된 분이 없습니다';

  @override
  String rtRoomFloor(String floor) {
    return '$floor층';
  }

  @override
  String get rtGroupMembers => '조원';

  @override
  String get rtGroupAlone => '아직 같은 조에 배정된 분이 없습니다';

  @override
  String get rtGroupLeader => '리더';

  @override
  String get rtGroupPlace => '장소';

  @override
  String get rtTapTwiceHint => '단추를 두 번 누르면 같이 쓰는 사람·조원이 보입니다';

  @override
  String get rtProgram => '수양회 프로그램';

  @override
  String get rtFullSchedule => '전체 일정';

  @override
  String get rtNoSchedule => '아직 올라온 일정이 없습니다';

  @override
  String get rtAssignPending => '숙소와 분반은 담당자가 공개하면 여기에 나옵니다';

  @override
  String get crqButton => '변경을 요구합니다';

  @override
  String get crqTitle => '무엇을 바꾸고 싶으세요?';

  @override
  String get crqPrivacyNote => '담당자에게만 갑니다. 이름을 적은 분에게는 알리지 않습니다.';

  @override
  String get crqSectionGroup => '말씀 공부';

  @override
  String get crqSectionRoom => '숙소';

  @override
  String get crqLanguage => '언어를 바꾸고 싶습니다';

  @override
  String get crqWith => '누구와 같이 있고 싶습니다';

  @override
  String get crqLanguagePick => '공부하고 싶은 언어를 고르세요';

  @override
  String get crqWithName => '같이 있고 싶은 분의 이름';

  @override
  String get crqNote => '남기실 말 (선택)';

  @override
  String get crqSend => '보내기';

  @override
  String get crqSent => '담당자에게 보냈습니다';

  @override
  String get crqMine => '보낸 요구';

  @override
  String get crqStatusOpen => '담당자 확인 전';

  @override
  String get crqStatusDone => '반영됨';

  @override
  String get crqStatusDismissed => '반영하지 않음';

  @override
  String get crqWithdraw => '거두기';

  @override
  String crqSummaryLanguage(String languages) {
    return '말씀 공부 언어 → $languages';
  }

  @override
  String crqSummaryWithGroup(String name) {
    return '말씀 공부 조: $name 님과 같이';
  }

  @override
  String crqSummaryWithRoom(String name) {
    return '숙소: $name 님과 같이';
  }

  @override
  String get crqNeedLanguage => '언어를 하나 이상 고르세요';

  @override
  String get crqNeedName => '이름을 적어 주세요';

  @override
  String get asnPublish => '공개';

  @override
  String get asnPublished => '공개됨';

  @override
  String get asnUnpublish => '공개 거두기';

  @override
  String get asnPublishTitle => '조와 숙소를 참석자에게 공개할까요?';

  @override
  String get asnPublishBody =>
      '누르면 참석자 홈에 자기 조·조원과 방·같은 방 사람이 바로 보입니다. 수양회 이틀 전이 아니어도 보입니다.';

  @override
  String get asnUnpublishTitle => '공개를 거둘까요?';

  @override
  String get asnUnpublishBody => '참석자 홈에서 조와 숙소가 다시 보이지 않게 됩니다.';

  @override
  String get asnRequestsTitle => '변경 요구';

  @override
  String get asnRequestsHint =>
      '참석자가 남긴 부탁입니다. 이름이 적힌 분에게는 알리지 않습니다. 맡으신 쪽(조·숙소)의 요구만 보입니다.';

  @override
  String get asnRequestsEmpty => '아직 요구가 없습니다';

  @override
  String get asnMultiLangPick => '여러 언어 — 직접 정해 주세요';

  @override
  String get rtArrivalMissingTitle => '도착 시각이 비어 있습니다';

  @override
  String rtArrivalMissingBody(String date) {
    return '$date 도착 시각을 넣어 주셔야 공항에서 기다릴 수 있습니다.';
  }

  @override
  String get rtArrivalFix => '도착 시각 넣기';

  @override
  String get rtSchedule => '일정';

  @override
  String get rtLibrary => '자료';

  @override
  String get rtGettingThere => '오는 길';

  @override
  String get rtToday => '오늘 일정';

  @override
  String get rtNext => '다음 순서';

  @override
  String get rtNow => '지금 진행 중';

  @override
  String rtInMinutes(int minutes) {
    return '$minutes분 뒤 시작';
  }

  @override
  String get rtDoneToday => '오늘 순서가 모두 끝났습니다';

  @override
  String get annSpecialToggle => '화면 전체로 띄우고 \"확인했습니다\" 받기';

  @override
  String get annSpecialHint =>
      '받는 사람이 확인을 누를 때까지 앱 화면을 덮습니다. 모두가 꼭 알아야 할 것에만 쓰세요.';

  @override
  String get annSpecialBadge => '특별 메시지';

  @override
  String annAckOf(int ack, int total) {
    return '$total명 중 $ack명 확인';
  }

  @override
  String annShowUnacked(int count) {
    return '아직 확인 안 한 $count명 보기';
  }

  @override
  String get annUnackedTitle => '아직 확인하지 않은 사람';

  @override
  String spHeader(String program) {
    return '특별 메시지 · $program';
  }

  @override
  String get spGotIt => '확인했습니다';

  @override
  String get spGotItNote => '누르면 본부가 확인한 것을 압니다.';

  @override
  String get rtArrivalDay => '도착하는 날';

  @override
  String get rtDepartureDay => '떠나는 날';

  @override
  String rtLands(String time) {
    return '$time 도착';
  }

  @override
  String rtTakesOff(String time) {
    return '$time 출발';
  }

  @override
  String get rtTimeUnknown => '시각 미정';

  @override
  String rtRideLeaves(String time) {
    return '차 출발 $time';
  }

  @override
  String get rtMeetPoint => '만나는 곳';

  @override
  String get rtVehicle => '차';

  @override
  String get rtDriver => '운전';

  @override
  String rtRidingWith(int count) {
    return '같은 차 $count명';
  }

  @override
  String get rtCallDriver => '운전하는 분께 전화';

  @override
  String get rtNoRideYet => '아직 차가 정해지지 않았습니다. 정해지면 알려 드립니다.';

  @override
  String get colArrDate => '도착 날짜';

  @override
  String get colArrTime => '도착 시각';

  @override
  String get colDepDate => '출발 날짜';

  @override
  String get colDepTime => '출발 시각';

  @override
  String get colFlightNo => '항공편';

  @override
  String get colArrivalCare => '마중 · 숙소';

  @override
  String get carePickupBy => '마중';

  @override
  String get careLodging => '숙소';

  @override
  String careEditTitle(String name) {
    return '마중·숙소: $name';
  }

  @override
  String get carePickupHint => '공항에 나갈 사람';

  @override
  String get careLodgingHint => '호텔 이름, 누구네 집, 수양회 숙소…';

  @override
  String get careSaveFailed => '저장하지 못했습니다. 다시 시도해 주세요.';

  @override
  String rosterCompanionOf(String name) {
    return '$name의 동반';
  }

  @override
  String asnDemandCouple(int people, int units) {
    return '부부실 요청 $people명 ($units가정)';
  }

  @override
  String asnDemandDorm(int people) {
    return '일반실 $people명';
  }

  @override
  String asnCoupleRoomCount(int count, int beds) {
    return '부부실 $count개 ($beds석)';
  }

  @override
  String asnFamilyRoomCount(int count, int beds) {
    return '가족실 $count개 ($beds석)';
  }

  @override
  String asnMixedShort(int beds) {
    return '부부·가족실 자리 $beds석 부족';
  }

  @override
  String get colGreeter => '맞이';

  @override
  String get colPickupBy => '픽업';

  @override
  String get colAfterLodging => '수양회 이후 숙소';

  @override
  String get careTapToWrite => '눌러서 적기';

  @override
  String get colDepartureDriver => '공항까지';

  @override
  String get colDepartureNote => '특이사항';

  @override
  String get colBeforeLodging => '수양회 이전 숙소';

  @override
  String asnRosterTitle(int count) {
    return '참석자 $count명';
  }

  @override
  String get asnRosterSearch => '이름·지부·나라·언어로 찾기';

  @override
  String get asnRoomSearch => '이름으로 방 찾기';

  @override
  String get asnSearchNoHit => '그 이름이 든 방·조가 없어 모두 보여 줍니다';

  @override
  String get asnFilterAll => '전체';

  @override
  String get asnFilterAssigned => '배정됨';

  @override
  String get asnRosterDragHint => '이름을 조 카드로 끌어다 놓거나, 눌러서 조를 고르세요';

  @override
  String get asnRosterNoMatch => '찾는 사람이 없습니다';

  @override
  String asnMovedTo(String name, String group) {
    return '$name → $group';
  }

  @override
  String get asnRemoveFromGroup => '조에서 빼기';

  @override
  String get colStudyLang => '공부 언어';

  @override
  String get colStudyGroup => '분반';

  @override
  String get colRoom => '숙소';

  @override
  String get bioSignIn => '지문·얼굴로 로그인';

  @override
  String get bioReasonSignIn => 'Mana에 로그인합니다';

  @override
  String get bioReasonEnable => '지문·얼굴 로그인을 켭니다';

  @override
  String get bioPromptTitle => '본인 확인';

  @override
  String get bioOfferTitle => '다음부터 지문·얼굴로 로그인할까요?';

  @override
  String get bioOfferBody =>
      '이 기기에서는 구글이나 Apple 계정을 다시 넣지 않고 지문이나 얼굴로 들어옵니다. 로그아웃하면 꺼집니다.';

  @override
  String get bioOfferLater => '나중에';

  @override
  String get bioOfferEnable => '켜기';

  @override
  String get bioMenuOn => '지문·얼굴 로그인 켜기';

  @override
  String get bioMenuOff => '지문·얼굴 로그인 끄기';

  @override
  String get bioEnabled => '지문·얼굴 로그인을 켰습니다';

  @override
  String get bioDisabled => '지문·얼굴 로그인을 껐습니다';

  @override
  String get bioFailed => '지문·얼굴로 들어오지 못했습니다. 구글이나 Apple로 로그인해 주세요.';
}
