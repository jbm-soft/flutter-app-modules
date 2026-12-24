import 'dart:math';

/// 채팅 사용자 타입
enum ChatUserType {
  manager, // 매니저 (파란 배지)
  topFan, // 열혈팬 (빨간 배지)
  user, // 일반 사용자 (배지 없음)
}

/// 가짜 채팅 데이터 클래스
class FakeChatData {
  static final Random _random = Random();

  // 밈 메시지 (100+)
  static final List<String> _memeMessages = [
    'ㄴㅇㄱ 상상도 못함',
    '어쩔티비',
    '알빠노',
    '중꺾마',
    '가즈아',
    '화성 갈끄니까',
    '돔황챠',
    '멈춰!',
    '나락 감지',
    'ㄹㅇㅋㅋ',
    '폼 미쳤다',
    '지린다',
    '오히려 좋아',
    '킹받네',
    '제발 그만해~',
    '이게 머선129',
    '무야호',
    '엄',
    '준',
    '식',
    'ㅋㅋㅋㅋ',
    '와 피지컬 미쳤다',
    '나락가즈아',
    '형이야',
    'ㄱㄱㄱ',
    '개웃기네',
    '엌ㅋㅋㅋㅋ',
    '상상도 못함',
    '갓겜 인정',
    'ㅠㅠㅠ 힘내세요',
    '화이팅!',
    '오늘도 나락',
    '개꿀잼',
    '진짜 웃김',
    'ㅋㅋㅋㅋㅋㅋ',
    '와 이거 진짜',
    'ㄹㅇ 개웃김',
    '형님 대박',
    '개꿀잼이네',
    '진짜 웃기다',
    '와 이거',
    'ㄹㅇ 대박',
    '형님 최고',
    '개웃김',
    '진짜 재밌다',
    '와 대박',
    'ㄹㅇ 웃김',
    '형님 대단',
    '개꿀',
    '진짜 좋다',
    '와 신기',
    'ㄹㅇ 멋있다',
    '형님 짱',
    '개좋다',
    '진짜 멋있다',
    '와 대단',
    'ㄹㅇ 최고',
    '형님 화이팅',
    '개멋있다',
    '진짜 대단',
    '와 짱',
    'ㄹㅇ 좋다',
    '형님 파이팅',
    '개최고',
    '진짜 짱',
    '와 멋있다',
    'ㄹㅇ 대단',
    '형님 최고',
    '개좋아',
    '진짜 좋아',
    '와 짱짱',
    'ㄹㅇ 멋져',
    '형님 대박',
    '개멋져',
    '진짜 멋져',
    '와 최고',
    'ㄹㅇ 짱',
    '형님 화이팅',
    '개짱',
    '진짜 최고',
    '와 멋져',
    'ㄹㅇ 좋아',
    '형님 파이팅',
    '개대단',
    '진짜 대단',
    '와 좋아',
    'ㄹㅇ 멋있다',
    '형님 짱짱',
    '개최고',
    '진짜 짱짱',
    '와 멋있다',
    'ㄹㅇ 대박',
    '형님 최고',
    '개좋다',
    '진짜 좋다',
  ];

  // 백시팅 메시지 (훈수)
  static final List<String> _backseatingMessages = [
    '거기서 강화를 안 한다고?',
    '배치 다시 하죠 형님',
    '딜 부족한데 가챠 좀 하자',
    '거기서 타워를 왜 뺌?',
    '강화 좀 해라 답답하네',
    '오른쪽 뚫린다 ㄷㄷ',
    '왼쪽 몬스터 처리해',
    '무기 업그레이드 해야지',
    '골드 모으고 있어?',
    '스킬 써야 할 때인데',
    '보스 나오면 큰일나',
    '체력 관리 좀',
    '공격 속도 올려야 해',
    '치명타 확률 올리면 좋을텐데',
    '장비 바꿔봐',
    '이거 안되면 망함',
    '전략 바꿔야 할듯',
  ];

  // 반응 메시지
  static final List<String> _reactionMessages = [
    'ㅋㅋㅋㅋㅋㅋ',
    '??? : 어서오고',
    '와 피지컬 보소',
    '수고링',
    'ㅋㅋㅋㅋ',
    '와 대박',
    'ㄹㅇㅋㅋ',
    '개웃김',
    '진짜 웃김',
    '와 이거',
    'ㄹㅇ 대박',
    '형님 최고',
    '개꿀잼',
    '진짜 재밌다',
    '와 신기',
    'ㄹㅇ 멋있다',
    '형님 짱',
    '개좋다',
    '진짜 멋있다',
    '와 대단',
  ];

  // 매니저 메시지
  static final List<String> _managerMessages = [
    '도배 시 강퇴입니다.',
    '매너 채팅 부탁드려요.',
    '좋아요 구독 부탁드립니다.',
    '욕설 금지입니다.',
    '도배 금지입니다.',
    '매너 채팅 부탁드립니다.',
    '좋아요 구독 부탁드려요.',
    '욕설 시 강퇴입니다.',
    '도배 시 경고입니다.',
    '매너 채팅 해주세요.',
  ];

  // 열혈팬 메시지
  static final List<String> _topFanMessages = [
    '형 힘내라고 1000원 쏜다',
    '오늘 미션 성공하면 10만원',
    '형 힘내라고 100원 쏜다',
    '오늘 미션 실패하면 삭발?',
    '별풍선 1000개 쐈습니다!',
    '화이팅! 500원 후원',
    '오늘도 고생하세요 1000원',
    '빚 갚는거 응원합니다 2000원',
    '용사님 화이팅! 500원',
    '오늘 목표 달성하면 10000원',
    '고생 많으세요 300원',
    '응원합니다! 100원',
    '힘내세요 200원',
    '오늘도 파이팅! 1000원',
    '빚 갚기 화이팅 500원',
    '용사님 최고! 2000원',
    '오늘도 나락 가시죠 100원',
  ];

  // 후원 메시지
  static final List<String> _donationMessages = [
    '형 힘내라고 100원 쏜다',
    '오늘 미션 실패하면 삭발?',
    '별풍선 1000개 쐈습니다!',
    '화이팅! 500원 후원',
    '오늘도 고생하세요 1000원',
    '빚 갚는거 응원합니다 2000원',
    '용사님 화이팅! 500원',
    '오늘 목표 달성하면 10000원',
    '고생 많으세요 300원',
    '응원합니다! 100원',
    '힘내세요 200원',
    '오늘도 파이팅! 1000원',
    '빚 갚기 화이팅 500원',
    '용사님 최고! 2000원',
    '오늘도 나락 가시죠 100원',
  ];

  // 일반 채팅 메시지
  static final List<String> _normalMessages = [
    '오늘 몇 스테이지까지 갈까?',
    '빚 얼마나 남았어?',
    '골드 모으는게 힘드네',
    '몬스터 너무 세',
    '보스 언제 나와?',
    '장비 좋은거 나왔네',
    '이거 진짜 재밌다',
    '오늘도 방송 고생',
    '시청자 몇명이야?',
    '구독자 되었어요',
    '알림 설정했어요',
    '오늘도 재밌네요',
    '용사님 최고',
    '빚 갚기 화이팅',
    '오늘 목표는?',
  ];

  // 뷰어 이름 생성기
  static final List<String> _viewerNames = [
    '게임돌이',
    '방송러버',
    '용사팬',
    '빚갚기응원단',
    '게임마스터',
    '방송시청자',
    '용사팬클럽',
    '게임러버',
    '방송러',
    '게임팬',
    '용사팬',
    '방송팬',
    '게임러',
    '방송러버',
    '용사팬클럽',
    '게임마스터',
    '방송시청자',
    '게임돌이',
    '방송러버',
    '용사팬',
  ];

  /// 랜덤 채팅 메시지 생성
  static ChatMessage generateRandomMessage() {
    final messageType = _random.nextInt(100);
    String message;
    bool isDonation = false;
    ChatUserType userType = ChatUserType.user;
    String username = _viewerNames[_random.nextInt(_viewerNames.length)] +
        _random.nextInt(9999).toString();

    if (messageType < 50) {
      // 밈 메시지 (50%)
      message = _memeMessages[_random.nextInt(_memeMessages.length)];
      userType = ChatUserType.user;
    } else if (messageType < 65) {
      // 백시팅 메시지 (15%)
      message = _backseatingMessages[_random.nextInt(_backseatingMessages.length)];
      userType = ChatUserType.user;
    } else if (messageType < 75) {
      // 반응 메시지 (10%)
      message = _reactionMessages[_random.nextInt(_reactionMessages.length)];
      userType = ChatUserType.user;
    } else if (messageType < 85) {
      // 매니저 메시지 (10%)
      message = _managerMessages[_random.nextInt(_managerMessages.length)];
      userType = ChatUserType.manager;
      username = '🔧매니저';
    } else if (messageType < 95) {
      // 열혈팬 메시지 (10%)
      message = _topFanMessages[_random.nextInt(_topFanMessages.length)];
      userType = ChatUserType.topFan;
      username = '💎열혈팬';
      isDonation = true;
    } else {
      // 일반 메시지 (5%)
      message = _normalMessages[_random.nextInt(_normalMessages.length)];
      userType = ChatUserType.user;
    }

    return ChatMessage(
      username: username,
      message: message,
      isDonation: isDonation,
      userType: userType,
      timestamp: DateTime.now(),
    );
  }

  /// 랜덤 후원 티커 메시지 생성
  static String generateDonationTicker() {
    final username = _viewerNames[_random.nextInt(_viewerNames.length)] +
        _random.nextInt(9999).toString();
    final amounts = [100, 200, 500, 1000, 2000, 5000];
    final amount = amounts[_random.nextInt(amounts.length)];
    return '$username님이 ${amount}골드 후원!';
  }
}

/// 채팅 메시지 모델
class ChatMessage {
  final String username;
  final String message;
  final bool isDonation;
  final ChatUserType userType;
  final DateTime timestamp;

  ChatMessage({
    required this.username,
    required this.message,
    required this.isDonation,
    required this.userType,
    required this.timestamp,
  });
}

