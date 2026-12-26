import AppKit
import AVFoundation
import ScreenCaptureKit
import ServiceManagement
import UniformTypeIdentifiers

/* ============================================================
   Capture Pro v1.0 —— 极简屏幕录制（macOS 13+）
   视频：HEVC (H.265) 硬件编码，1080P 约 7Mbps ≈ 55MB/分钟（含声音）
   音频：AAC 256kbps（系统声音）
   分辨率：1080P（1920 宽，按屏幕比例）或 显示器原生像素分辨率
   帧率：最高 60fps，顶部实时显示实际帧率/时长/已录大小
   多语言：简体中文 / 繁體中文 / 한국어 / 日本語 / English
   ============================================================ */

// ---------- 本地化 ----------
enum L10n {
    static let key = "screenrec.lang"
    static let options: [(code: String, name: String)] = [
        ("auto", "跟随系统"),
        ("zh-Hans", "简体中文"),
        ("zh-Hant", "繁體中文"),
        ("ko", "한국어"),
        ("ja", "日本語"),
        ("en", "English"),
    ]
    static var current: String {
        get { UserDefaults.standard.string(forKey: key) ?? "auto" }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
    static var resolved: String {
        let pref = current
        if pref != "auto" { return pref }
        let lang = Locale.preferredLanguages.first ?? "en"
        if lang.hasPrefix("zh") {
            if lang.contains("Hant") || lang.contains("TW") || lang.contains("HK") || lang.contains("MO") {
                return "zh-Hant"
            }
            return "zh-Hans"
        }
        if lang.hasPrefix("ja") { return "ja" }
        if lang.hasPrefix("ko") { return "ko" }
        return "en"
    }
    static func optionLabel(_ code: String) -> String {
        if code == "auto" { return t("settings.lang_auto") }
        return options.first(where: { $0.code == code })?.name ?? code
    }
    static func t(_ k: String) -> String {
        table[resolved]?[k] ?? table["en"]?[k] ?? k
    }

    static let table: [String: [String: String]] = [
        "zh-Hans": zhHans,
        "zh-Hant": zhHant,
        "ko": koLang,
        "ja": jaLang,
        "en": enLang,
    ]

    static let zhHans: [String: String] = [
        "app.name": "Capture Pro",
        "menu.about": "关于 Capture Pro",
        "menu.settings": "设置…",
        "menu.quit": "退出 Capture Pro",
        "menu.open_window": "打开 Capture Pro 窗口",
        "menu.start": "开始录制",
        "menu.stop": "结束录制",
        "stat.fps": "帧率 %.1f fps",
        "stat.time": "时间 %@",
        "stat.size": "大小 %.1f MB",
        "res.1080p": "1080P",
        "res.native": "原生分辨率",
        "audio.check": "录制系统声音",
        "info.ready": "就绪 · 1080P（约 55MB/分钟）或 原生分辨率 · HEVC · 系统声音",
        "info.mode": "目标 %@ · HEVC · 约 %d MB/分钟 · 声音%@",
        "mode.native": "原生 %@",
        "mode.1080p": "1080P %@",
        "sound.on": "开",
        "sound.off": "关",
        "btn.start": "开始录制",
        "btn.pause": "暂停录制",
        "btn.resume": "继续录制",
        "btn.cancel": "取消录制",
        "btn.stop": "结束录制",
        "btn.settings": "设置…",
        "msg.launching": "正在启动录制…（首次使用会请求屏幕录制权限）",
        "msg.recording": "正在录制…",
        "msg.paused": "已暂停",
        "msg.resumed": "继续录制中",
        "msg.cancelling": "正在取消…",
        "msg.cancelled": "已取消，录制的文件已删除",
        "msg.saving": "正在保存…",
        "msg.start_failed": "启动失败——请到 系统设置 → 隐私与安全性 → 屏幕录制 允许本 App，再点开始",
        "msg.no_frames": "未录制到任何画面（请检查屏幕录制权限）",
        "msg.saved": "已保存: %@",
        "msg.saving_quit": "正在保存并退出…",
        "rec.no_display": "找不到可录制的屏幕",
        "rec.start_write_failed": "无法开始写入: %@",
        "rec.start_failed": "启动失败: %@（请在 系统设置 → 隐私与安全性 → 屏幕录制 中允许本 App）",
        "rec.write_failed": "写入失败: %@",
        "rec.stream_error": "录制流出错: %@",
        "rec.save_failed": "保存失败: %@",
        "rec.save_incomplete": "保存失败: 录制未完整结束",
        "rec.unknown_error": "未知错误",
        "rec.writer_error": "写入器出错",
        "savepanel.title": "选择录制文件保存位置",
        "settings.title": "设置",
        "settings.launch_check": "开机时自动启动",
        "settings.launch_sub": "登录 macOS 后自动在顶部菜单栏显示「%@」",
        "settings.status_enabled": "状态：已开启，登录后会在顶部菜单栏自动显示「%@」。",
        "settings.status_approval": "状态：已注册，但还需要在 系统设置 → 通用 → 登录项 中允许「%@」。",
        "settings.status_off": "状态：未开启。",
        "settings.status_notfound": "状态：未找到登录项服务。",
        "settings.failed": "设置失败：%@",
        "settings.open_login": "打开登录项设置",
        "settings.language": "语言",
        "settings.lang_auto": "跟随系统",
    ]

    static let zhHant: [String: String] = [
        "app.name": "Capture Pro",
        "menu.about": "關於 Capture Pro",
        "menu.settings": "設定…",
        "menu.quit": "結束 Capture Pro",
        "menu.open_window": "開啟 Capture Pro 視窗",
        "menu.start": "開始錄製",
        "menu.stop": "結束錄製",
        "stat.fps": "幀率 %.1f fps",
        "stat.time": "時間 %@",
        "stat.size": "大小 %.1f MB",
        "res.1080p": "1080P",
        "res.native": "原生解析度",
        "audio.check": "錄製系統聲音",
        "info.ready": "就緒 · 1080P（約 55MB/分鐘）或 原生解析度 · HEVC · 系統聲音",
        "info.mode": "目標 %@ · HEVC · 約 %d MB/分鐘 · 聲音%@",
        "mode.native": "原生 %@",
        "mode.1080p": "1080P %@",
        "sound.on": "開",
        "sound.off": "關",
        "btn.start": "開始錄製",
        "btn.pause": "暫停錄製",
        "btn.resume": "繼續錄製",
        "btn.cancel": "取消錄製",
        "btn.stop": "結束錄製",
        "btn.settings": "設定…",
        "msg.launching": "正在啟動錄製…（首次使用會請求螢幕錄製權限）",
        "msg.recording": "正在錄製…",
        "msg.paused": "已暫停",
        "msg.resumed": "繼續錄製中",
        "msg.cancelling": "正在取消…",
        "msg.cancelled": "已取消，錄製的檔案已刪除",
        "msg.saving": "正在儲存…",
        "msg.start_failed": "啟動失敗——請到 系統設定 → 隱私權與安全性 → 螢幕錄製 允許本 App，再點開始",
        "msg.no_frames": "未錄製到任何畫面（請檢查螢幕錄製權限）",
        "msg.saved": "已儲存: %@",
        "msg.saving_quit": "正在儲存並結束…",
        "rec.no_display": "找不到可錄製的螢幕",
        "rec.start_write_failed": "無法開始寫入: %@",
        "rec.start_failed": "啟動失敗: %@（請在 系統設定 → 隱私權與安全性 → 螢幕錄製 中允許本 App）",
        "rec.write_failed": "寫入失敗: %@",
        "rec.stream_error": "錄製流出錯: %@",
        "rec.save_failed": "儲存失敗: %@",
        "rec.save_incomplete": "儲存失敗: 錄製未完整結束",
        "rec.unknown_error": "未知錯誤",
        "rec.writer_error": "寫入器出錯",
        "savepanel.title": "選擇錄製檔案儲存位置",
        "settings.title": "設定",
        "settings.launch_check": "開機時自動啟動",
        "settings.launch_sub": "登入 macOS 後自動在頂部選單列顯示「%@」",
        "settings.status_enabled": "狀態：已開啟，登入後會在頂部選單列自動顯示「%@」。",
        "settings.status_approval": "狀態：已註冊，但還需要在 系統設定 → 通用 → 登入項目 中允許「%@」。",
        "settings.status_off": "狀態：未開啟。",
        "settings.status_notfound": "狀態：未找到登入項目服務。",
        "settings.failed": "設定失敗：%@",
        "settings.open_login": "開啟登入項目設定",
        "settings.language": "語言",
        "settings.lang_auto": "跟隨系統",
    ]

    static let koLang: [String: String] = [
        "app.name": "Capture Pro",
        "menu.about": "Capture Pro 정보",
        "menu.settings": "설정…",
        "menu.quit": "Capture Pro 종료",
        "menu.open_window": "Capture Pro 창 열기",
        "menu.start": "녹화 시작",
        "menu.stop": "녹화 종료",
        "stat.fps": "%.1f fps",
        "stat.time": "시간 %@",
        "stat.size": "크기 %.1f MB",
        "res.1080p": "1080P",
        "res.native": "원본 해상도",
        "audio.check": "시스템 사운드 녹음",
        "info.ready": "준비됨 · 1080P(약 55MB/분) 또는 원본 해상도 · HEVC · 시스템 사운드",
        "info.mode": "대상 %@ · HEVC · 약 %d MB/분 · 소리 %@",
        "mode.native": "원본 %@",
        "mode.1080p": "1080P %@",
        "sound.on": "켬",
        "sound.off": "끔",
        "btn.start": "녹화 시작",
        "btn.pause": "녹화 일시정지",
        "btn.resume": "녹화 재개",
        "btn.cancel": "녹화 취소",
        "btn.stop": "녹화 종료",
        "btn.settings": "설정…",
        "msg.launching": "녹화를 시작하는 중… (처음 사용하면 화면 기록 권한을 요청합니다)",
        "msg.recording": "녹화 중…",
        "msg.paused": "일시정지됨",
        "msg.resumed": "녹화 재개됨",
        "msg.cancelling": "취소 중…",
        "msg.cancelled": "취소됨, 녹화 파일이 삭제되었습니다",
        "msg.saving": "저장 중…",
        "msg.start_failed": "시작 실패 — 시스템 설정 → 개인정보 보호 및 보안 → 화면 기록에서 이 앱을 허용한 후 다시 시도하세요",
        "msg.no_frames": "녹화된 화면이 없습니다 (화면 기록 권한을 확인하세요)",
        "msg.saved": "저장됨: %@",
        "msg.saving_quit": "저장하고 종료하는 중…",
        "rec.no_display": "녹화할 화면을 찾을 수 없습니다",
        "rec.start_write_failed": "쓰기를 시작할 수 없음: %@",
        "rec.start_failed": "시작 실패: %@ (시스템 설정 → 개인정보 보호 및 보안 → 화면 기록에서 이 앱을 허용하세요)",
        "rec.write_failed": "쓰기 실패: %@",
        "rec.stream_error": "스트림 오류: %@",
        "rec.save_failed": "저장 실패: %@",
        "rec.save_incomplete": "저장 실패: 녹화가 완전히 끝나지 않음",
        "rec.unknown_error": "알 수 없는 오류",
        "rec.writer_error": "기록기 오류",
        "savepanel.title": "녹화 파일 저장 위치 선택",
        "settings.title": "설정",
        "settings.launch_check": "로그인 시 자동 시작",
        "settings.launch_sub": "macOS에 로그인하면 상단 메뉴 막대에 \"%@\"이(가) 자동으로 표시됩니다",
        "settings.status_enabled": "상태: 켜짐, 로그인하면 상단 메뉴 막대에 \"%@\"이(가) 자동으로 표시됩니다.",
        "settings.status_approval": "상태: 등록됨, 하지만 시스템 설정 → 일반 → 로그인 항목에서 \"%@\"을(를) 허용해야 합니다.",
        "settings.status_off": "상태: 꺼짐",
        "settings.status_notfound": "상태: 로그인 항목 서비스를 찾을 수 없습니다",
        "settings.failed": "설정 실패: %@",
        "settings.open_login": "로그인 항목 설정 열기",
        "settings.language": "언어",
        "settings.lang_auto": "시스템 설정 따르기",
    ]

    static let jaLang: [String: String] = [
        "app.name": "Capture Pro",
        "menu.about": "Capture Pro について",
        "menu.settings": "設定…",
        "menu.quit": "Capture Pro を終了",
        "menu.open_window": "Capture Pro ウィンドウを開く",
        "menu.start": "録画開始",
        "menu.stop": "録画終了",
        "stat.fps": "%.1f fps",
        "stat.time": "時間 %@",
        "stat.size": "サイズ %.1f MB",
        "res.1080p": "1080P",
        "res.native": "元の解像度",
        "audio.check": "システム音声を録音",
        "info.ready": "準備完了 · 1080P(約55MB/分) または 元の解像度 · HEVC · システム音声",
        "info.mode": "目標 %@ · HEVC · 約 %d MB/分 · 音声%@",
        "mode.native": "元の %@",
        "mode.1080p": "1080P %@",
        "sound.on": "オン",
        "sound.off": "オフ",
        "btn.start": "録画開始",
        "btn.pause": "録画を一時停止",
        "btn.resume": "録画を再開",
        "btn.cancel": "録画をキャンセル",
        "btn.stop": "録画終了",
        "btn.settings": "設定…",
        "msg.launching": "録画を開始しています…（初回は画面収録の権限を要求します）",
        "msg.recording": "録画中…",
        "msg.paused": "一時停止",
        "msg.resumed": "録画を再開",
        "msg.cancelling": "キャンセル中…",
        "msg.cancelled": "キャンセルしました。録画ファイルは削除されました",
        "msg.saving": "保存中…",
        "msg.start_failed": "起動に失敗しました — システム設定 → プライバシーとセキュリティ → 画面収録 でこのアプリを許可してから、もう一度開始してください",
        "msg.no_frames": "画面を録画できませんでした（画面収録の権限を確認してください）",
        "msg.saved": "保存しました: %@",
        "msg.saving_quit": "保存して終了しています…",
        "rec.no_display": "録画可能な画面が見つかりません",
        "rec.start_write_failed": "書き込みを開始できません: %@",
        "rec.start_failed": "起動に失敗しました: %@（システム設定 → プライバシーとセキュリティ → 画面収録 でこのアプリを許可してください）",
        "rec.write_failed": "書き込みに失敗しました: %@",
        "rec.stream_error": "ストリームエラー: %@",
        "rec.save_failed": "保存に失敗しました: %@",
        "rec.save_incomplete": "保存に失敗しました: 録画が完了していません",
        "rec.unknown_error": "不明なエラー",
        "rec.writer_error": "ライターエラー",
        "savepanel.title": "録画ファイルの保存先を選択",
        "settings.title": "設定",
        "settings.launch_check": "ログイン時に自動起動",
        "settings.launch_sub": "macOS にログインすると自動でメニューバーに「%@」を表示します",
        "settings.status_enabled": "状態: オン、ログインするとメニューバーに「%@」が自動で表示されます。",
        "settings.status_approval": "状態: 登録済み、ただし システム設定 → 一般 → ログイン項目 で「%@」を許可する必要があります。",
        "settings.status_off": "状態: オフ",
        "settings.status_notfound": "状態: ログイン項目サービスが見つかりません",
        "settings.failed": "設定に失敗しました: %@",
        "settings.open_login": "ログイン項目の設定を開く",
        "settings.language": "言語",
        "settings.lang_auto": "システムに従う",
    ]

    static let enLang: [String: String] = [
        "app.name": "Capture Pro",
        "menu.about": "About Capture Pro",
        "menu.settings": "Settings…",
        "menu.quit": "Quit Capture Pro",
        "menu.open_window": "Open Capture Pro Window",
        "menu.start": "Start Recording",
        "menu.stop": "Stop Recording",
        "stat.fps": "%.1f fps",
        "stat.time": "Time %@",
        "stat.size": "Size %.1f MB",
        "res.1080p": "1080P",
        "res.native": "Native Resolution",
        "audio.check": "Record System Audio",
        "info.ready": "Ready · 1080P (about 55 MB/min) or Native Resolution · HEVC · System Audio",
        "info.mode": "Target %@ · HEVC · about %d MB/min · Audio %@",
        "mode.native": "Native %@",
        "mode.1080p": "1080P %@",
        "sound.on": "On",
        "sound.off": "Off",
        "btn.start": "Start Recording",
        "btn.pause": "Pause Recording",
        "btn.resume": "Resume Recording",
        "btn.cancel": "Cancel Recording",
        "btn.stop": "Stop Recording",
        "btn.settings": "Settings…",
        "msg.launching": "Starting recording… (screen recording permission will be requested on first use)",
        "msg.recording": "Recording…",
        "msg.paused": "Paused",
        "msg.resumed": "Recording resumed",
        "msg.cancelling": "Cancelling…",
        "msg.cancelled": "Cancelled. The recorded file has been deleted.",
        "msg.saving": "Saving…",
        "msg.start_failed": "Start failed — allow this app in System Settings → Privacy & Security → Screen Recording, then try again",
        "msg.no_frames": "No frames were recorded (check screen recording permission)",
        "msg.saved": "Saved: %@",
        "msg.saving_quit": "Saving and quitting…",
        "rec.no_display": "No recordable screen found",
        "rec.start_write_failed": "Cannot start writing: %@",
        "rec.start_failed": "Start failed: %@ (allow this app in System Settings → Privacy & Security → Screen Recording)",
        "rec.write_failed": "Write failed: %@",
        "rec.stream_error": "Stream error: %@",
        "rec.save_failed": "Save failed: %@",
        "rec.save_incomplete": "Save failed: recording did not finish cleanly",
        "rec.unknown_error": "Unknown error",
        "rec.writer_error": "Writer error",
        "savepanel.title": "Choose where to save the recording",
        "settings.title": "Settings",
        "settings.launch_check": "Launch at login",
        "settings.launch_sub": "Automatically show “%@” in the menu bar after logging in to macOS",
        "settings.status_enabled": "Status: On. “%@” will appear in the menu bar automatically at login.",
        "settings.status_approval": "Status: Registered, but “%@” still needs to be allowed in System Settings → General → Login Items.",
        "settings.status_off": "Status: Off",
        "settings.status_notfound": "Status: Login item service not found",
        "settings.failed": "Failed to change setting: %@",
        "settings.open_login": "Open Login Items Settings",
        "settings.language": "Language",
        "settings.lang_auto": "Follow System",
    ]
}

// ---------- 开机自启动（顶部菜单栏静默启动） ----------
enum LoginItem {
    static let plistName = "local.turacyn.screenrec.login.plist"
    static var service: SMAppService { SMAppService.agent(plistName: plistName) }
    static var isEnabled: Bool {
        let st = service.status
        return st == .enabled || st == .requiresApproval
    }
    static func enable() throws { try service.register() }
    static func disable() throws { try service.unregister() }
}

final class Recorder: NSObject, SCStreamOutput, SCStreamDelegate {
    private(set) var isRecording = false
    private(set) var isPaused = false
    private var stream: SCStream?
    private var writer: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var outputURL: URL?
    private var sessionStarted = false
    private var firstPTS: CMTime = .zero
    private var lastPTS: CMTime = .zero
    private var frameCount = 0
    private var bytesWritten = 0
    private let queue = DispatchQueue(label: "recorder.samples")
    private(set) var display: SCDisplay?
    var withAudio = true
    var nativeMode = false
    var outW = 0, outH = 0
    var onState: ((String) -> Void)?
    var onSaved: ((URL) -> Void)?

    private func report(_ msg: String) {
        DispatchQueue.main.async { self.onState?(msg) }
    }

    var fps: Double {
        guard sessionStarted else { return 0 }
        let dt = CMTimeGetSeconds(CMTimeSubtract(lastPTS, firstPTS))
        return dt > 0 ? Double(frameCount) / dt : 0
    }
    var elapsed: Double {
        guard sessionStarted else { return 0 }
        return CMTimeGetSeconds(CMTimeSubtract(lastPTS, firstPTS))
    }
    var sizeBytes: Int { bytesWritten }

    func targetSize() -> (w: Int, h: Int) {
        guard let d = display else { return (0, 0) }
        let nw = CGDisplayPixelsWide(d.displayID)
        let nh = CGDisplayPixelsHigh(d.displayID)
        let pixW = nw > 0 ? nw : Int(d.frame.width * 2)
        let pixH = nh > 0 ? nh : Int(d.frame.height * 2)
        if nativeMode || pixW < 1920 { return (pixW, pixH) }   // 屏幕小于1080P时也用原生
        let w = 1920
        let h = max(2, Int((Double(w) * Double(pixH) / Double(pixW) / 2).rounded()) * 2)
        return (w, h)
    }

    func start(to url: URL) async {
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            guard let d = content.displays.first(where: { $0.displayID == CGMainDisplayID() }) ?? content.displays.first else {
                report(L10n.t("rec.no_display"))
                return
            }
            display = d
            let sz = targetSize()
            outW = sz.w; outH = sz.h

            // ---- 写入器：HEVC 硬件编码 + AAC 声音 ----
            // 码率：1080P ≈ 7Mbps（约 55MB/分钟）；原生分辨率按像素面积换算同等画质
            let area = outW * outH
            let bitrate = nativeMode
                ? min(40_000_000, max(10_000_000, Int(Double(area) * 3.0)))
                : max(4_000_000, Int(Double(area) * 3.4))
            let w = try AVAssetWriter(outputURL: url, fileType: .mov)
            let vi = AVAssetWriterInput(mediaType: .video, outputSettings: [
                AVVideoCodecKey: AVVideoCodecType.hevc,
                AVVideoWidthKey: outW,
                AVVideoHeightKey: outH,
                AVVideoColorPropertiesKey: [
                    AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2,
                    AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
                    AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2,
                ],
                AVVideoCompressionPropertiesKey: [
                    AVVideoAverageBitRateKey: bitrate,
                ],
            ])
            vi.expectsMediaDataInRealTime = true
            w.add(vi)
            var ai: AVAssetWriterInput?
            if withAudio {
                let a = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                    AVFormatIDKey: kAudioFormatMPEG4AAC,
                    AVSampleRateKey: 48000,
                    AVNumberOfChannelsKey: 2,
                    AVEncoderBitRateKey: 256_000,
                ])
                a.expectsMediaDataInRealTime = true
                w.add(a)
                ai = a
            }
            guard w.startWriting() else {
                report(String(format: L10n.t("rec.start_write_failed"), w.error?.localizedDescription ?? L10n.t("rec.unknown_error")))
                return
            }
            writer = w; videoInput = vi; audioInput = ai; outputURL = url

            // ---- 采集流：主屏幕 + 系统声音 ----
            let filter = SCContentFilter(display: d, excludingApplications: [], exceptingWindows: [])
            let config = SCStreamConfiguration()
            config.width = outW
            config.height = outH
            config.sourceRect = d.frame
            config.pixelFormat = kCVPixelFormatType_32BGRA
            if let srgb = CGColorSpace(name: CGColorSpace.sRGB)?.name {
                config.colorSpaceName = srgb
            }
            config.minimumFrameInterval = CMTime(value: 1, timescale: 60)
            config.queueDepth = 8
            config.showsCursor = true
            config.capturesAudio = withAudio
            config.sampleRate = 48000
            config.channelCount = 2
            let st = SCStream(filter: filter, configuration: config, delegate: self)
            try st.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)
            if withAudio { try st.addStreamOutput(self, type: .audio, sampleHandlerQueue: queue) }
            try await st.startCapture()
            stream = st
            isRecording = true
            isPaused = false
            sessionStarted = false
            frameCount = 0; bytesWritten = 0
            firstPTS = .zero; lastPTS = .zero
        } catch {
            report(String(format: L10n.t("rec.start_failed"), error.localizedDescription))
        }
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of outputType: SCStreamOutputType) {
        guard isRecording, !isPaused, let writer else { return }
        let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        guard pts.isValid else { return }

        // 画面只接收完整帧：静止/空帧（idle）的缓冲区是空的，写进编码器会直接让整个文件损坏
        if outputType == .screen {
            if let arr = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
               let att = arr.first,
               let raw = att[SCStreamFrameInfo.status] as? Int,
               let st = SCFrameStatus(rawValue: raw),
               st != .complete {
                return
            }
            if CMSampleBufferGetImageBuffer(sampleBuffer) == nil { return }
        }

        if !sessionStarted {
            // 以第一帧画面作为会话起点；此前的音频样本丢弃，避免时间戳早于起点导致写入失败
            guard outputType == .screen else { return }
            writer.startSession(atSourceTime: pts)
            sessionStarted = true
            firstPTS = pts
            lastPTS = pts
        }
        if pts < firstPTS { return }

        guard writer.status == .writing else {
            if writer.status == .failed {
                report(String(format: L10n.t("rec.write_failed"), writer.error?.localizedDescription ?? L10n.t("rec.unknown_error")))
            }
            return
        }
        let input = outputType == .screen ? videoInput : audioInput
        guard let input, input.isReadyForMoreMediaData else { return }
        if input.append(sampleBuffer) {
            bytesWritten += CMSampleBufferGetTotalSampleSize(sampleBuffer)
            if outputType == .screen {
                frameCount += 1
                lastPTS = pts
            }
        } else if writer.status == .failed {
            report(String(format: L10n.t("rec.write_failed"), writer.error?.localizedDescription ?? L10n.t("rec.unknown_error")))
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        report(String(format: L10n.t("rec.stream_error"), error.localizedDescription))
    }

    func pause() { isPaused = true }
    func resume() { isPaused = false }

    func finish() async {
        guard isRecording else { return }
        isRecording = false
        try? await stream?.stopCapture()
        stream = nil
        videoInput?.markAsFinished()
        audioInput?.markAsFinished()
        let w = writer
        await w?.finishWriting()
        let failed = (w?.status == .failed)
        let errText = w?.error?.localizedDescription ?? ""
        let url = outputURL
        writer = nil; videoInput = nil; audioInput = nil; outputURL = nil
        if failed {
            report(String(format: L10n.t("rec.save_failed"), errText.isEmpty ? L10n.t("rec.writer_error") : errText))
            return
        }
        if let w, w.status != .completed {
            report(L10n.t("rec.save_incomplete"))
            return
        }
        if let url, FileManager.default.fileExists(atPath: url.path) {
            DispatchQueue.main.async { self.onSaved?(url) }
        }
    }

    func cancel() async {
        guard isRecording else { return }
        isRecording = false
        try? await stream?.stopCapture()
        stream = nil
        writer?.cancelWriting()
        let url = outputURL
        writer = nil; videoInput = nil; audioInput = nil
        if let url { try? FileManager.default.removeItem(at: url) }
        outputURL = nil
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    let recorder = Recorder()
    var window: NSWindow!
    var fpsLabel: NSTextField!, timeLabel: NSTextField!, sizeLabel: NSTextField!
    var infoLabel: NSTextField!, msgLabel: NSTextField!
    var startBtn: NSButton!, pauseBtn: NSButton!, cancelBtn: NSButton!
    var settingsBtn: NSButton!
    var resSeg: NSSegmentedControl!
    var audioCheck: NSButton!
    var timer: Timer?
    var mode = "idle"   // idle / rec / paused
    var settingsWindow: NSWindow?
    var langLabel: NSTextField!
    var langPopup: NSPopUpButton!
    var launchCheck: NSButton!
    var launchSubLabel: NSTextField!
    var launchStatus: NSTextField!
    var loginBtn: NSButton!
    var statusItem: NSStatusItem?
    var toggleItem: NSMenuItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildWindow()
        setupStatusItem()
        recorder.onState = { [weak self] msg in self?.setMsg(msg) }
        recorder.onSaved = { [weak self] url in
            self?.setMsg(String(format: L10n.t("msg.saved"), url.path))
            NSWorkspace.shared.activateFileViewerSelecting([url])
        }
        // 清理旧版（SMAppService.mainApp）注册，避免登录时被带窗口启动两次
        try? SMAppService.mainApp.unregister()
        if !CommandLine.arguments.contains("--menubar") {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }

        // 自动化冒烟测试（仅当设置 REC_TEST_OUT 环境变量时启用）
        if let out = ProcessInfo.processInfo.environment["REC_TEST_OUT"] {
            let secs = Double(ProcessInfo.processInfo.environment["REC_TEST_SECS"] ?? "4") ?? 4
            let url = URL(fileURLWithPath: out)
            try? FileManager.default.removeItem(at: url)
            Task { [self] in
                if let v = ProcessInfo.processInfo.environment["REC_TEST_NATIVE"] {
                    recorder.nativeMode = (v == "1")
                } else {
                    recorder.nativeMode = resSeg.selectedSegment == 1
                }
                recorder.withAudio = true
                await recorder.start(to: url)
                await MainActor.run {
                    if recorder.isRecording {
                        mode = "rec"
                        startBtn.title = L10n.t("btn.stop")
                        pauseBtn.isEnabled = true
                        cancelBtn.isEnabled = true
                        startTimer()
                    }
                }
                try? await Task.sleep(nanoseconds: UInt64(secs * 1_000_000_000))
                await recorder.finish()
                await MainActor.run { NSApp.terminate(nil) }
            }
        }


        // 登录项自测（仅当设置 REC_TEST_LOGIN 环境变量时启用：on/off）
        if let v = ProcessInfo.processInfo.environment["REC_TEST_LOGIN"] {
            Task { @MainActor in
                if v == "off" { try? LoginItem.disable() } else { try? LoginItem.enable() }
                let text = "LOGIN \(v) status=\(LoginItem.service.status.rawValue)"
                print(text)
                try? text.write(toFile: "/tmp/screenrec_login_test.txt", atomically: true, encoding: .utf8)
                NSApp.terminate(nil)
            }
        }

        // 设置自测（仅当设置 REC_TEST_SETTINGS 环境变量时启用）
        if ProcessInfo.processInfo.environment["REC_TEST_SETTINGS"] != nil {
            Task { @MainActor in
                var lines: [String] = []
                do {
                    try LoginItem.enable()
                    lines.append("ENABLE_OK status=\(LoginItem.service.status.rawValue)")
                } catch {
                    lines.append("ENABLE_ERR \(error.localizedDescription)")
                }
                do {
                    try LoginItem.disable()
                    lines.append("DISABLE_OK status=\(LoginItem.service.status.rawValue)")
                } catch {
                    lines.append("DISABLE_ERR \(error.localizedDescription)")
                }
                let text = lines.joined(separator: "\n")
                print(text)
                try? text.write(toFile: "/tmp/screenrec_settings_test.txt", atomically: true, encoding: .utf8)
                NSApp.terminate(nil)
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        if recorder.isRecording {
            stopTimer()
            setMsg(L10n.t("msg.saving"))
            Task { [self] in
                await recorder.finish()
                await MainActor.run {
                    resetUI()
                    window.orderOut(nil)
                }
            }
            return false
        }
        window.orderOut(nil)
        return false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showMainWindow(nil)
        return false
    }

    // ---------- UI ----------
    func buildWindow() {
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 250),
                           styleMask: [.titled, .closable, .miniaturizable],
                           backing: .buffered, defer: false)
        win.title = L10n.t("app.name")
        win.delegate = self
        win.center()
        let cv = NSView(frame: NSRect(x: 0, y: 0, width: 560, height: 250))
        win.contentView = cv
        window = win

        func mkLabel(_ f: NSRect, _ s: String, _ size: CGFloat, mono: Bool = true) -> NSTextField {
            let l = NSTextField(labelWithString: s)
            l.frame = f
            l.font = mono ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: .medium)
                          : NSFont.systemFont(ofSize: size)
            return l
        }

        fpsLabel = mkLabel(NSRect(x: 20, y: 196, width: 160, height: 24), String(format: L10n.t("stat.fps"), 0.0), 15)
        timeLabel = mkLabel(NSRect(x: 190, y: 196, width: 170, height: 24), String(format: L10n.t("stat.time"), "00:00:00"), 15)
        sizeLabel = mkLabel(NSRect(x: 370, y: 196, width: 150, height: 24), String(format: L10n.t("stat.size"), 0.0), 15)
        cv.addSubview(fpsLabel); cv.addSubview(timeLabel); cv.addSubview(sizeLabel)

        resSeg = NSSegmentedControl(labels: [L10n.t("res.1080p"), L10n.t("res.native")], trackingMode: .selectOne,
                                    target: self, action: #selector(onRes(_:)))
        resSeg.frame = NSRect(x: 20, y: 156, width: 240, height: 26)
        resSeg.selectedSegment = 1
        cv.addSubview(resSeg)

        audioCheck = NSButton(checkboxWithTitle: L10n.t("audio.check"), target: self, action: #selector(onAudio(_:)))
        audioCheck.frame = NSRect(x: 290, y: 154, width: 190, height: 26)
        audioCheck.state = .on
        cv.addSubview(audioCheck)

        infoLabel = mkLabel(NSRect(x: 20, y: 118, width: 520, height: 24), "", 12, mono: false)
        infoLabel.textColor = .secondaryLabelColor
        cv.addSubview(infoLabel)

        msgLabel = mkLabel(NSRect(x: 20, y: 92, width: 520, height: 18), "", 12, mono: false)
        msgLabel.textColor = .secondaryLabelColor
        cv.addSubview(msgLabel)

        startBtn = NSButton(title: L10n.t("btn.start"), target: self, action: #selector(onStart(_:)))
        startBtn.frame = NSRect(x: 20, y: 30, width: 124, height: 40)
        startBtn.bezelStyle = .rounded
        cv.addSubview(startBtn)

        pauseBtn = NSButton(title: L10n.t("btn.pause"), target: self, action: #selector(onPause(_:)))
        pauseBtn.frame = NSRect(x: 153, y: 30, width: 124, height: 40)
        pauseBtn.bezelStyle = .rounded
        pauseBtn.isEnabled = false
        cv.addSubview(pauseBtn)

        cancelBtn = NSButton(title: L10n.t("btn.cancel"), target: self, action: #selector(onCancel(_:)))
        cancelBtn.frame = NSRect(x: 286, y: 30, width: 124, height: 40)
        cancelBtn.bezelStyle = .rounded
        cancelBtn.isEnabled = false
        cv.addSubview(cancelBtn)

        settingsBtn = NSButton(title: L10n.t("btn.settings"), target: self, action: #selector(showSettings(_:)))
        settingsBtn.frame = NSRect(x: 419, y: 30, width: 124, height: 40)
        settingsBtn.bezelStyle = .rounded
        cv.addSubview(settingsBtn)

        for b in [startBtn, pauseBtn, cancelBtn, settingsBtn] {
            b?.font = NSFont.systemFont(ofSize: 12)
        }

        updateInfo()
    }

    func setMsg(_ s: String) { msgLabel.stringValue = s }

    func updateInfo() {
        guard let d = recorder.display else {
            infoLabel.stringValue = L10n.t("info.ready")
            return
        }
        let nw = CGDisplayPixelsWide(d.displayID)
        let nh = CGDisplayPixelsHigh(d.displayID)
        let nativeTxt = (nw > 0 && nh > 0) ? "\(nw)×\(nh)" : "\(Int(d.frame.width))×\(Int(d.frame.height))pt"
        let sz = recorder.targetSize()
        let area = sz.w * sz.h
        let estBitrate = resSeg.selectedSegment == 1
            ? min(40_000_000, max(10_000_000, Int(Double(area) * 3.0)))
            : max(4_000_000, Int(Double(area) * 3.4))
        let estMB = Int(Double(estBitrate) / 8 / 1048576 * 60) + 2
        let modeTxt = resSeg.selectedSegment == 1
            ? String(format: L10n.t("mode.native"), nativeTxt)
            : String(format: L10n.t("mode.1080p"), "\(sz.w)×\(sz.h)")
        let soundTxt = audioCheck.state == .on ? L10n.t("sound.on") : L10n.t("sound.off")
        infoLabel.stringValue = String(format: L10n.t("info.mode"), modeTxt, estMB, soundTxt)
    }

    // ---------- 动作 ----------
    @objc func onRes(_ sender: Any) { updateInfo() }
    @objc func onAudio(_ sender: Any) { updateInfo() }

    @objc func onStart(_ sender: Any) {
        if mode == "idle" {
            recorder.nativeMode = resSeg.selectedSegment == 1
            recorder.withAudio = audioCheck.state == .on
            let panel = NSSavePanel()
            panel.allowedContentTypes = [UTType.quickTimeMovie]
            panel.title = L10n.t("savepanel.title")
            let df = DateFormatter(); df.dateFormat = "yyyy-MM-dd HH.mm.ss"
            panel.nameFieldStringValue = "\(L10n.t("app.name")) \(df.string(from: Date())).mov"
            if panel.runModal() != .OK { return }
            guard let url = panel.url else { return }
            setMsg(L10n.t("msg.launching"))
            Task { [self] in
                await recorder.start(to: url)
                await MainActor.run {
                    if recorder.isRecording {
                        mode = "rec"
                        startBtn.title = L10n.t("btn.stop")
                        pauseBtn.isEnabled = true
                        cancelBtn.isEnabled = true
                        pauseBtn.title = L10n.t("btn.pause")
                        updateInfo()
                        startTimer()
                        setMsg(L10n.t("msg.recording"))
                    } else if recorder.sizeBytes == 0 {
                        setMsg(L10n.t("msg.start_failed"))
                    }
                }
            }
        } else {
            finishRecording()
        }
    }

    @objc func onPause(_ sender: Any) {
        if mode == "rec" {
            recorder.pause()
            mode = "paused"
            pauseBtn.title = L10n.t("btn.resume")
            setMsg(L10n.t("msg.paused"))
        } else if mode == "paused" {
            recorder.resume()
            mode = "rec"
            pauseBtn.title = L10n.t("btn.pause")
            setMsg(L10n.t("msg.resumed"))
        }
    }

    @objc func onCancel(_ sender: Any) {
        guard mode != "idle" else { return }
        stopTimer()
        setMsg(L10n.t("msg.cancelling"))
        Task { [self] in
            await recorder.cancel()
            await MainActor.run {
                resetUI()
                setMsg(L10n.t("msg.cancelled"))
            }
        }
    }

    func finishRecording() {
        stopTimer()
        setMsg(L10n.t("msg.saving"))
        Task { [self] in
            await recorder.finish()
            await MainActor.run {
                if recorder.sizeBytes == 0 {
                    setMsg(L10n.t("msg.no_frames"))
                }
                resetUI()
            }
        }
    }

    func resetUI() {
        mode = "idle"
        startBtn.title = L10n.t("btn.start")
        pauseBtn.title = L10n.t("btn.pause")
        pauseBtn.isEnabled = false
        cancelBtn.isEnabled = false
        fpsLabel.stringValue = String(format: L10n.t("stat.fps"), 0.0)
        timeLabel.stringValue = String(format: L10n.t("stat.time"), fmtTime(0))
        sizeLabel.stringValue = String(format: L10n.t("stat.size"), 0.0)
        updateInfo()
    }

    // ---------- 顶部菜单栏图标 ----------
    func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let btn = item.button {
            if let img = NSImage(systemSymbolName: "record.circle", accessibilityDescription: "record") {
                let cfg = NSImage.SymbolConfiguration(pointSize: 14, weight: .regular)
                btn.image = img.withSymbolConfiguration(cfg)
                btn.image?.isTemplate = true
            } else {
                btn.title = "REC"
            }
        }
        statusItem = item
        rebuildStatusMenu()
    }

    func rebuildStatusMenu() {
        guard let item = statusItem else { return }
        item.button?.toolTip = L10n.t("app.name")
        let menu = NSMenu()
        menu.delegate = self
        let openItem = menu.addItem(withTitle: L10n.t("menu.open_window"), action: #selector(showMainWindow(_:)), keyEquivalent: "")
        openItem.target = self
        let toggle = menu.addItem(withTitle: L10n.t("menu.start"), action: #selector(toggleRecordingFromMenu(_:)), keyEquivalent: "")
        toggle.target = self
        toggleItem = toggle
        menu.addItem(.separator())
        let settingsItem = menu.addItem(withTitle: L10n.t("menu.settings"), action: #selector(showSettings(_:)), keyEquivalent: "")
        settingsItem.target = self
        menu.addItem(.separator())
        let quitItem = menu.addItem(withTitle: L10n.t("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        quitItem.target = NSApp
        item.menu = menu
        menuNeedsUpdate(menu)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        toggleItem?.title = (mode == "idle") ? L10n.t("menu.start") : L10n.t("menu.stop")
    }

    @objc func showMainWindow(_ sender: Any?) {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func toggleRecordingFromMenu(_ sender: Any?) {
        NSApp.activate(ignoringOtherApps: true)
        onStart(sender as Any)
    }

    // ---------- 设置 / 开机自启 / 语言 ----------
    @objc func showSettings(_ sender: Any?) {
        if settingsWindow == nil { buildSettingsWindow() }
        refreshLaunchStatus()
        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func openLoginItems(_ sender: Any?) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    func buildSettingsWindow() {
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: 300),
                           styleMask: [.titled, .closable],
                           backing: .buffered, defer: false)
        win.title = L10n.t("settings.title")
        win.isReleasedWhenClosed = false
        win.center()
        let cv = NSView(frame: NSRect(x: 0, y: 0, width: 460, height: 300))
        win.contentView = cv
        settingsWindow = win

        langLabel = NSTextField(labelWithString: L10n.t("settings.language"))
        langLabel.frame = NSRect(x: 24, y: 254, width: 80, height: 20)
        langLabel.font = NSFont.systemFont(ofSize: 13)
        cv.addSubview(langLabel)

        langPopup = NSPopUpButton(frame: NSRect(x: 110, y: 250, width: 220, height: 28), pullsDown: false)
        for opt in L10n.options { langPopup.addItem(withTitle: L10n.optionLabel(opt.code)) }
        if let idx = L10n.options.firstIndex(where: { $0.code == L10n.current }) { langPopup.selectItem(at: idx) }
        langPopup.target = self
        langPopup.action = #selector(onLanguageChange(_:))
        cv.addSubview(langPopup)

        launchCheck = NSButton(checkboxWithTitle: L10n.t("settings.launch_check"), target: self, action: #selector(onLaunchToggle(_:)))
        launchCheck.frame = NSRect(x: 24, y: 206, width: 300, height: 24)
        cv.addSubview(launchCheck)

        launchSubLabel = NSTextField(labelWithString: String(format: L10n.t("settings.launch_sub"), L10n.t("app.name")))
        launchSubLabel.frame = NSRect(x: 24, y: 182, width: 412, height: 18)
        launchSubLabel.font = NSFont.systemFont(ofSize: 12)
        launchSubLabel.textColor = .secondaryLabelColor
        cv.addSubview(launchSubLabel)

        launchStatus = NSTextField(wrappingLabelWithString: "")
        launchStatus.frame = NSRect(x: 24, y: 126, width: 412, height: 44)
        launchStatus.font = NSFont.systemFont(ofSize: 12)
        launchStatus.textColor = .secondaryLabelColor
        cv.addSubview(launchStatus)

        loginBtn = NSButton(title: L10n.t("settings.open_login"), target: self, action: #selector(openLoginItems(_:)))
        loginBtn.frame = NSRect(x: 24, y: 74, width: 190, height: 32)
        loginBtn.bezelStyle = .rounded
        cv.addSubview(loginBtn)

        refreshLaunchStatus()
    }

    @objc func onLanguageChange(_ sender: NSPopUpButton) {
        let idx = sender.indexOfSelectedItem
        guard idx >= 0, idx < L10n.options.count else { return }
        L10n.current = L10n.options[idx].code
        applyLanguage()
    }

    func applyLanguage() {
        window.title = L10n.t("app.name")
        resSeg.setLabel(L10n.t("res.1080p"), forSegment: 0)
        resSeg.setLabel(L10n.t("res.native"), forSegment: 1)
        audioCheck.title = L10n.t("audio.check")
        startBtn.title = (mode == "idle") ? L10n.t("btn.start") : L10n.t("btn.stop")
        pauseBtn.title = (mode == "paused") ? L10n.t("btn.resume") : L10n.t("btn.pause")
        cancelBtn.title = L10n.t("btn.cancel")
        settingsBtn.title = L10n.t("btn.settings")
        if mode == "idle" {
            fpsLabel.stringValue = String(format: L10n.t("stat.fps"), 0.0)
            timeLabel.stringValue = String(format: L10n.t("stat.time"), fmtTime(0))
            sizeLabel.stringValue = String(format: L10n.t("stat.size"), 0.0)
        } else {
            updateStats()
        }
        updateInfo()
        msgLabel.stringValue = ""
        buildMainMenu()
        rebuildStatusMenu()
        if settingsWindow != nil {
            settingsWindow?.title = L10n.t("settings.title")
            langLabel.stringValue = L10n.t("settings.language")
            langPopup.removeAllItems()
            for opt in L10n.options { langPopup.addItem(withTitle: L10n.optionLabel(opt.code)) }
            if let idx = L10n.options.firstIndex(where: { $0.code == L10n.current }) { langPopup.selectItem(at: idx) }
            launchCheck.title = L10n.t("settings.launch_check")
            launchSubLabel.stringValue = String(format: L10n.t("settings.launch_sub"), L10n.t("app.name"))
            loginBtn.title = L10n.t("settings.open_login")
            refreshLaunchStatus()
        }
    }

    func refreshLaunchStatus() {
        let st = LoginItem.service.status
        launchStatus.textColor = .secondaryLabelColor
        let name = L10n.t("app.name")
        switch st {
        case .enabled:
            launchCheck.state = .on
            launchStatus.stringValue = String(format: L10n.t("settings.status_enabled"), name)
        case .requiresApproval:
            launchCheck.state = .on
            launchStatus.stringValue = String(format: L10n.t("settings.status_approval"), name)
        case .notRegistered:
            launchCheck.state = .off
            launchStatus.stringValue = L10n.t("settings.status_off")
        case .notFound:
            launchCheck.state = .off
            launchStatus.stringValue = L10n.t("settings.status_notfound")
        @unknown default:
            launchCheck.state = .off
            launchStatus.stringValue = ""
        }
    }

    @objc func onLaunchToggle(_ sender: NSButton) {
        let on = sender.state == .on
        do {
            if on {
                try LoginItem.enable()
            } else {
                try LoginItem.disable()
            }
        } catch {
            sender.state = on ? .off : .on
            launchStatus.textColor = .systemRed
            launchStatus.stringValue = String(format: L10n.t("settings.failed"), error.localizedDescription)
            return
        }
        refreshLaunchStatus()
    }

    // ---------- 菜单 ----------
    func buildMainMenu() {
        let mainMenu = NSMenu()
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L10n.t("menu.about"), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)), keyEquivalent: "")
        appMenu.addItem(.separator())
        let settingsItem = appMenu.addItem(withTitle: L10n.t("menu.settings"), action: #selector(showSettings(_:)), keyEquivalent: ",")
        settingsItem.target = self
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: L10n.t("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        NSApp.mainMenu = mainMenu
    }

    // ---------- 状态刷新 ----------
    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.updateStats()
        }
    }
    func stopTimer() { timer?.invalidate(); timer = nil }

    func updateStats() {
        fpsLabel.stringValue = String(format: L10n.t("stat.fps"), recorder.fps)
        timeLabel.stringValue = String(format: L10n.t("stat.time"), fmtTime(recorder.elapsed))
        sizeLabel.stringValue = String(format: L10n.t("stat.size"), Double(recorder.sizeBytes) / 1048576)
    }

    func fmtTime(_ t: Double) -> String {
        let s = max(0, Int(t))
        return String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
    }
}

/* ---------- 程序入口 ---------- */
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
delegate.buildMainMenu()

app.run()
