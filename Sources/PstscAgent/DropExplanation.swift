import Foundation

/// 把断开原因翻译成「用户接下来该做什么」。
///
/// 原来只显示「连接断开了」，用户不知道是网线拔了、密码错了，还是有人在另一台机器
/// 抢走了会话。四种原因对应的动作完全不同，说清楚比报错误码有用。
enum DropExplanation {
    /// 面向用户的一句话，包含下一步动作。
    static func text(for reason: RDPSession.DropReason) -> String {
        switch reason {
        case .network:
            return L("네트워크가 끊겼습니다. 자동으로 다시 연결합니다. 그 PC가 켜져 있고 같은 네트워크에 있는지 확인하세요.")
        case .credentials:
            return L("비밀번호 또는 계정이 맞지 않습니다. 다시 입력하세요. Windows 비밀번호를 바꿨다면 여기도 함께 바꿔야 합니다.")
        case .loggedOff:
            return L("그 PC의 세션이 로그아웃되었습니다. 연결을 다시 만드는 중입니다.")
        case .remoteEnded:
            return L("그 PC가 연결을 끊었습니다. 누군가 그 PC 앞에서 로그인했거나 다른 기기가 이 세션을 가져갔을 수 있습니다.")
        case .cancelled:
            return L("연결이 끊어졌습니다.")
        }
    }

    /// 重连提示的措辞：告诉用户还要等多久，而不是只说「重试中」。
    static func retryText(seconds: Int, attempt: Int) -> String {
        if attempt <= 1 {
            return L("다시 연결하는 중…")
        }
        return L("%d초 후 재시도 (%d번째)", Int32(seconds), Int32(attempt))
    }
}
