import SwiftUI
import Foundation
import Combine
import AVFoundation

// 《废弃医院：二零三的轮声》
// 原创 2D 恐怖冒险游戏。全部画面由 SwiftUI Canvas 程序化绘制，
// 全部声音由代码合成 WAV 后用 AVAudioPlayer 播放，不引用任何图片或音频素材。
// 主角：林晚，28 岁，自由撰稿人。为查清姐姐林晓七年前在一家已停业的
// 私人疗养院里“转院后失联”的真相，她在雨夜独自潜入了这栋空楼。

// MARK: - 房间

enum RoomID: String, Codable, CaseIterable, Identifiable {
    case ward203
    case corridorWest
    case nurseStation
    case pharmacy
    case lobby
    case corridorEast
    case surgery
    case powerRoom
    case archive
    case office

    var id: String { rawValue }

    var name: String {
        switch self {
        case .ward203: return "病房 203"
        case .corridorWest: return "走廊 · 西"
        case .nurseStation: return "护士站"
        case .pharmacy: return "药房"
        case .lobby: return "大厅"
        case .corridorEast: return "走廊 · 东"
        case .surgery: return "手术室"
        case .powerRoom: return "配电间"
        case .archive: return "档案室"
        case .office: return "院长办公室"
        }
    }

    var detail: String {
        switch self {
        case .ward203:
            return "203。姐姐林晓最后住过的病房。床单还保持着有人躺过的凹陷，墙皮一片片卷起，像干透的伤口。雨点敲在窗玻璃上，一下，又一下。"
        case .corridorWest:
            return "西侧走廊。应急灯早就死了，只有你的手电能切开一小块黑暗。地砖上有一道很新的、弯弯曲曲的轮印。"
        case .nurseStation:
            return "护士站。台面上的交班本摊开着，最后一页只写了一半。电话听筒垂在半空，轻轻晃，好像刚刚还有人放下它。"
        case .pharmacy:
            return "药房。整墙的药瓶蒙着灰，标签上的字大多被潮气洇化了。空气里有股甜腻的、过期的糖浆味。"
        case .lobby:
            return "大厅。挂钟停在三点十七分。正门被一条粗链条和大锁封着，门外就是雨，和能把人送回人间的公路。"
        case .corridorEast:
            return "东侧走廊。越往东越冷。墙上的指示牌被人用指甲反复刮过：手术室、档案室、院长办公室、配电间。"
        case .surgery:
            return "手术室。无影灯低低地悬着，像一只闭着的眼睛。手术台的束缚带有一条是断的，断口很不整齐。"
        case .powerRoom:
            return "配电间。潮气和机油味扑面而来。配电箱敞着口，保险丝的位置空着，像被谁故意拔走了。"
        case .archive:
            return "档案室。一排排病历柜沉默地站着。七年前的纸一碰就脆，可有些名字，到现在还被人刻意藏着。"
        case .office:
            return "院长办公室。真皮椅子还朝着门口，仿佛主人只是出去倒了杯水。墙上的锦旗褪了色：仁心仁术。"
        }
    }
}

// MARK: - 物品

enum ItemID: String, Codable, CaseIterable, Identifiable {
    case flashlight
    case rustyKey
    case battery
    case screwdriver
    case sedative
    case fuse
    case medicalRecord
    case officeKey
    case gateKey
    case truthFile
    case musicBox

    var id: String { rawValue }

    var name: String {
        switch self {
        case .flashlight: return "手电筒"
        case .rustyKey: return "生锈钥匙"
        case .battery: return "手电电池"
        case .screwdriver: return "螺丝刀"
        case .sedative: return "镇静剂"
        case .fuse: return "保险丝"
        case .medicalRecord: return "林晓的病历"
        case .officeKey: return "院长办公室钥匙"
        case .gateKey: return "大门钥匙"
        case .truthFile: return "真相文件"
        case .musicBox: return "旧八音盒"
        }
    }

    var detail: String {
        switch self {
        case .flashlight: return "你自己带进来的手电。光已经很弱了，像随时会熄的烛火。"
        case .rustyKey: return "在 203 的枕头下找到的。钥匙柄上刻着一个小小的“药”字。"
        case .battery: return "护士站抽屉里的备用电池，居然还有电。手电的光一下子稳了。"
        case .screwdriver: return "药房工具箱里的十字螺丝刀，柄上缠着绝缘胶布。"
        case .sedative: return "口服镇静剂。恐慌压不住的时候吃一片，能让你重新喘上气。"
        case .fuse: return "手术室备用设备箱里拆下来的保险丝，规格正好对得上配电箱。"
        case .medicalRecord: return "姐姐的完整病历。最后一页的日期被红笔圈了出来：03 月 17 日。她根本没有被转走。"
        case .officeKey: return "档案室主任抽屉里的备用钥匙，挂着“院长办公室”的塑料牌。"
        case .gateKey: return "沉甸甸的黄铜钥匙，能打开大厅正门那把大锁。"
        case .truthFile: return "保险柜里的原始记录：违规镇静、伪造转院、封口费名单。每一页都有院长的亲笔签名。"
        case .musicBox: return "姐姐住院时唯一带在身边的八音盒，被院长收在办公室里。发条还能转，旋律是她小时候哼的那首。"
        }
    }
}

// MARK: - 基础类型

enum GamePhase: String {
    case title
    case playing
    case ending
}

enum EndingKind: String {
    case caught
    case panic
    case escapeWithoutTruth
    case escapeWithTruth
    case trueEnding
}

struct Hotspot: Identifiable {
    let id: String
    let title: String
    let action: String
    let x: Double
    let y: Double

    init(_ id: String, _ title: String, _ action: String, _ x: Double, _ y: Double) {
        self.id = id
        self.title = title
        self.action = action
        self.x = x
        self.y = y
    }
}

struct NoteDef: Identifiable {
    let id: String
    let title: String
    let body: String

    init(_ id: String, _ title: String, _ body: String) {
        self.id = id
        self.title = title
        self.body = body
    }
}

let allNotes: [NoteDef] = [
    NoteDef("ward", "203 墙上的字迹",
            "床头墙纸下面，有人用指甲和圆珠笔反复写同一句话：\n\n“轮子响的时候不要出声。他数得清呼吸。躲进柜子，或者床底下。等轮子远了再出来。”\n\n最下面一行字迹很轻，是姐姐的笔迹：“晚晚，对不起，姐姐没能回家。”"),
    NoteDef("bulletin", "走廊公告栏",
            "褪色的通知还钉在软木板上：\n\n“即日起夜间查房改由护工老周一人负责。老周腿脚不便，坐轮椅巡楼，各病区请予配合，不得锁门。”\n\n通知的日期，是医院停业前三个月。老周这个名字，被人用红笔狠狠划掉了。"),
    NoteDef("nurse", "护士交班日志",
            "“3 月 15 日，203 的林晓又说夜里有人坐在她床边。查了监控，走廊里只有老周的轮椅，停在 203 门口，停了整整两个小时。”\n\n“3 月 16 日，我跟护士长提了。她让我别多管闲事，说老周是院长的远房亲戚。”\n\n“3 月 17 日，203 空了。他们说转院了。可她的鞋还在床底下。我不干了。”"),
    NoteDef("pharmacy", "药房冰箱上的便签",
            "“镇静剂出库数对不上。夜班总少两支。问老周，他笑，说病人们夜里闹，得让他们安静。\n\n我把备用保险丝和工具分开放了，工具在药房，保险丝在手术室设备箱。停电那晚的事，我不想再经历第二次。”"),
    NoteDef("surgery", "手术室记录板",
            "手术排班表最后一行被撕掉了一半，只剩：\n\n“3 月 17 日 02:40，203 床，紧急处置，主刀——”\n\n后面不是医生的名字。是一个轮印，沾着干透的、发黑的东西，端端正正地按在纸上。"),
    NoteDef("power", "配电间墙上的警告",
            "油漆刷的大字：非电工勿动。\n\n下面有人用粉笔补了一行小字：“电一来，档案室的电子锁就开。电一来，他也看得更清楚。想好了再合闸。”"),
    NoteDef("archive", "旧报纸剪报",
            "七年前的本地小报，社会版角落：\n\n“仁和疗养院因经营不善停业，患者已全部妥善转院安置。”\n\n照片上院长站在大厅里微笑。照片边缘，护士站的方向，有一辆没人推的轮椅，朝着镜头。"),
    NoteDef("office", "院长抽屉里的信",
            "没有寄出去的信：\n\n“老周下葬那天我没去。他在配电间没的，轮椅卡在电缆沟里，喊了一夜，没人听见——或者说，听见的人都装作没听见，就像当年 203 喊的时候一样。\n\n这楼我卖不掉，也不敢拆。夜里总有轮子声。他还在查房。他在找那个没查完的房间。”")
]

// MARK: - 存档

struct SaveData: Codable {
    var room: String
    var inventory: [String]
    var sedativeCount: Int
    var panic: Double
    var health: Double
    var stamina: Double
    var elapsed: Int
    var notes: [String]
    var visited: [String]
    var pharmacyUnlocked: Bool
    var powerOn: Bool
    var officeUnlocked: Bool
    var safeOpened: Bool
    var spiritHelped: Bool
    var pharmacySedativeTaken: Bool
    var surgerySedativeTaken: Bool
    var caughtCount: Int
    var runMode: Bool
}

// MARK: - 合成声音（代码生成 WAV，无素材）

final class SoundPlayer {
    private var players: [String: AVAudioPlayer] = [:]
    var muted: Bool = false

    init() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // 声音不可用时静默运行游戏，不崩溃。
        }
    }

    func play(_ kind: String) {
        if muted { return }
        var freq: Double = 440
        var endFreq: Double = 440
        var duration: Double = 0.2
        var volume: Double = 0.4
        var noise: Double = 0
        switch kind {
        case "pickup":
            freq = 660; endFreq = 990; duration = 0.18; volume = 0.35
        case "unlock":
            freq = 320; endFreq = 520; duration = 0.22; volume = 0.4; noise = 0.15
        case "creak":
            freq = 130; endFreq = 85; duration = 0.4; volume = 0.35; noise = 0.25
        case "squeak":
            freq = 1450; endFreq = 980; duration = 0.5; volume = 0.22; noise = 0.08
        case "heartbeat":
            freq = 62; endFreq = 50; duration = 0.28; volume = 0.9
        case "sting":
            freq = 98; endFreq = 65; duration = 0.8; volume = 0.7; noise = 0.3
        case "paper":
            freq = 300; endFreq = 300; duration = 0.15; volume = 0.15; noise = 0.8
        case "music":
            freq = 784; endFreq = 587; duration = 0.9; volume = 0.3
        default:
            freq = 440; endFreq = 440; duration = 0.15; volume = 0.3
        }
        let data = makeWav(freq: freq, endFreq: endFreq, duration: duration, volume: volume, noise: noise)
        do {
            let player = try AVAudioPlayer(data: data)
            players[kind] = player
            player.prepareToPlay()
            player.play()
        } catch {
            // 忽略音频错误，游戏继续。
        }
    }

    private func addUInt32(_ data: inout Data, _ value: UInt32) {
        data.append(UInt8(value & 0xFF))
        data.append(UInt8((value >> 8) & 0xFF))
        data.append(UInt8((value >> 16) & 0xFF))
        data.append(UInt8((value >> 24) & 0xFF))
    }

    private func addUInt16(_ data: inout Data, _ value: UInt16) {
        data.append(UInt8(value & 0xFF))
        data.append(UInt8((value >> 8) & 0xFF))
    }

    private func makeWav(freq: Double, endFreq: Double, duration: Double, volume: Double, noise: Double) -> Data {
        let sampleRate: Int = 22050
        let count: Int = max(1, Int(Double(sampleRate) * duration))
        var data = Data()
        let dataSize: UInt32 = UInt32(count * 2)
        data.append(contentsOf: Array("RIFF".utf8))
        addUInt32(&data, 36 + dataSize)
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        addUInt32(&data, 16)
        addUInt16(&data, 1)                       // PCM
        addUInt16(&data, 1)                       // 单声道
        addUInt32(&data, UInt32(sampleRate))
        addUInt32(&data, UInt32(sampleRate * 2))  // 字节率
        addUInt16(&data, 2)                       // 块对齐
        addUInt16(&data, 16)                      // 位深
        data.append(contentsOf: Array("data".utf8))
        addUInt32(&data, dataSize)
        var phase: Double = 0
        for i in 0..<count {
            let t: Double = Double(i) / Double(sampleRate)
            let progress: Double = Double(i) / Double(count)
            let currentFreq: Double = freq + (endFreq - freq) * progress
            phase += 2.0 * Double.pi * currentFreq / Double(sampleRate)
            // 包络：快速起音，缓慢衰减，避免爆音
            let envelope: Double = min(1.0, t * 40.0) * (1.0 - progress) * (1.0 - progress)
            var sample: Double = sin(phase) * (1.0 - noise)
            if noise > 0 {
                sample += Double.random(in: -1.0...1.0) * noise
            }
            sample = sample * envelope * volume
            let clamped: Double = max(-1.0, min(1.0, sample))
            let intSample: Int16 = Int16(clamped * 32767.0)
            addUInt16(&data, UInt16(bitPattern: intSample))
        }
        return data
    }
}

// MARK: - 游戏引擎

final class GameEngine: ObservableObject {
@Published var phase: GamePhase =.title
@Published var room: RoomID =.ward203
@Published var inventory: [ItemID] = []
@Published var sedativeCount: Int = 0
@Published var panic: Double = 12
@Published var health: Double = 100
@Published var stamina: Double = 100
@Published var elapsed: Int = 0
@Published var notes: [String] = []
@Published var visited: [String] = []
@Published var message: String = ""
@Published var hidden: Bool = false
@Published var runMode: Bool = false
@Published var powerOn: Bool = false
@Published var spiritHelped: Bool = false
@Published var flicker: Bool = false
@Published var ending: EndingKind? = nil
@Published var showExitConfirm: Bool = false
@Published var hasSave: Bool = false
@Published var muted: Bool = false
// 追逐者状态：0 不在附近，1 轮声逼近，2 就在房间里
@Published var pursuerState: Int = 0
@Published var pursuerCountdown: Int = 75

var pharmacyUnlocked: Bool = false
var officeUnlocked: Bool = false
var safeOpened: Bool = false
var pharmacySedativeTaken: Bool = false
var surgerySedativeTaken: Bool = false
var caughtCount: Int = 0
var exposure: Int = 0
var warnedThisApproach: Bool = false

let sound = SoundPlayer()
let saveKey: String = "FeiQiYiYuanSaveV1"

init() {
hasSave = UserDefaults.standard.data(forKey: saveKey)!= nil
}

func has(_ item: ItemID) -> Bool {
return inventory.contains(item)
}

func clamp(_ value: Double) -> Double {
return min(100, max(0, value))
}

func timeText() -> String {
let m: Int = elapsed / 60
let s: Int = elapsed % 60
if s < 10 { return "\(m):0\(s)"}
return "\(m):\(s)"
}

func collectedNotes() -> [NoteDef] {
return allNotes.filter { notes.contains($0.id)}
}

func toggleMute() {
muted.toggle()
sound.muted = muted
}

func newGame() {
room =.ward203
inventory = []
sedativeCount = 0
panic = 12
health = 100
stamina = 100
elapsed = 0
notes = []
visited = [RoomID.ward203.rawValue]
hidden = false
runMode = false
powerOn = false
spiritHelped = false
flicker = false
ending = nil
showExitConfirm = false
pursuerState = 0
pursuerCountdown = 80
pharmacyUnlocked = false
officeUnlocked = false
safeOpened = false
pharmacySedativeTaken = false
surgerySedativeTaken = false
caughtCount = 0
exposure = 0
warnedThisApproach = false
phase =.playing
message = "雨夜十一点，你从 203 破掉的窗户翻了进来。林晚，28 岁，你在心里对自己说：找到姐姐的病历，证明她没被转走，然后活着出去。\n\n点画面上的标签调查和移动。听见轮椅声逼近时，立刻躲进柜子或床底，或者逃去别的房间。先在 203 里找找——你的手电刚才好像掉在床头柜边了。"
sound.play("creak")
}

func backToTitle() {
phase =.title
hasSave = UserDefaults.standard.data(forKey: saveKey)!= nil
}

// 当前目标提示（新手引导）
func objective() -> String {
if!has(.flashlight) { return "目标：在 203 找回手电筒（看看床头柜）"}
if!has(.rustyKey) { return "目标：仔细搜 203——枕头底下也许藏着什么"}
if!has(.battery) { return "目标：去护士站找备用电池，手电快没电了"}
if!has(.screwdriver) { return "目标：用生锈钥匙开药房，找工具和镇静剂"}
if!powerOn &&!has(.fuse) { return "目标：手术室的备用设备箱里应该有保险丝"}
if!powerOn { return "目标：去配电间装上保险丝，合闸送电"}
if!has(.medicalRecord) { return "目标：电来了，档案室的电子锁开了——去找姐姐的病历"}
if!has(.officeKey) { return "目标：在档案室找院长办公室的备用钥匙"}
if!has(.gateKey) { return "目标：进院长办公室，找大门钥匙"}
if!has(.truthFile) { return "目标：保险柜里可能有真相（密码也许和病历上的日期有关），或者现在就去大厅离开"}
if!spiritHelped { return "目标：把姐姐的八音盒带回 203 的病床边，或者直接去大厅离开"}
return "目标：去大厅，用大门钥匙离开这里"
}

// MARK: 热点

func hotspots() -> [Hotspot] {
if hidden {
return [
Hotspot("leave", "屏住呼吸……（出来）", "leaveHide", 0.50, 0.82),
Hotspot("listen", "侧耳倾听", "listen", 0.50, 0.62)
]
}
switch room {
case.ward203:
return [
Hotspot("wall", "墙上字迹", "ward_wall", 0.44, 0.26),
Hotspot("pillow", "枕头", "ward_pillow", 0.20, 0.58),
Hotspot("bed", "姐姐的病床", "ward_bed", 0.36, 0.74),
Hotspot("underbed", "钻床底·躲藏", "hide", 0.26, 0.86),
Hotspot("drawer", "床头柜", "ward_drawer", 0.55, 0.66),
Hotspot("cabinet", "衣柜·躲藏", "hide", 0.75, 0.48),
Hotspot("door", "门 → 走廊西", "go_corridorWest", 0.93, 0.52)
]
case.corridorWest:
return [
Hotspot("d203", "病房203", "go_ward", 0.09, 0.52),
Hotspot("nurse", "护士站", "go_nurse", 0.35, 0.52),
Hotspot("board", "公告栏", "bulletin", 0.50, 0.28),
Hotspot("pharm", "药房", "go_pharmacy", 0.64, 0.52),
Hotspot("wheel", "空轮椅", "corridor_wheelchair", 0.79, 0.76),
Hotspot("lobby", "大厅 →", "go_lobby", 0.94, 0.52)
]
case.nurseStation:
return [
Hotspot("door", "← 走廊西", "go_corridorWest", 0.08, 0.52),
Hotspot("phone", "垂着的电话", "nurse_phone", 0.27, 0.40),
Hotspot("log", "交班日志", "nurse_log", 0.42, 0.62),
Hotspot("drawer", "抽屉", "nurse_drawer", 0.58, 0.72),
Hotspot("cabinet", "储物柜·躲藏", "hide", 0.83, 0.48)
]
case.pharmacy:
return [
Hotspot("door", "← 走廊西", "go_corridorWest", 0.08, 0.52),
Hotspot("shelf", "药架", "pharmacy_sedative", 0.32, 0.46),
Hotspot("fridge", "冰箱便签", "pharmacy_fridge", 0.52, 0.52),
Hotspot("tools", "工具箱", "pharmacy_tools", 0.66, 0.76),
Hotspot("cabinet", "高柜·躲藏", "hide", 0.86, 0.48)
]
case.lobby:
return [
Hotspot("west", "← 走廊西", "go_corridorWest", 0.07, 0.52),
Hotspot("desk", "前台", "lobby_reception", 0.24, 0.66),
Hotspot("behind", "前台后·躲藏", "hide", 0.24, 0.86),
Hotspot("clock", "停摆的挂钟", "lobby_clock", 0.50, 0.20),
Hotspot("gate", "正门大锁", "lobby_gate", 0.50, 0.58),
Hotspot("east", "走廊东 →", "go_corridorEast", 0.94, 0.52)
]
case.corridorEast:
return [
Hotspot("lobby", "← 大厅", "go_lobby", 0.07, 0.52),
Hotspot("surgery", "手术室", "go_surgery", 0.28, 0.52),
Hotspot("archive", "档案室", "go_archive", 0.48, 0.52),
Hotspot("stretcher", "翻倒的推床", "east_stretcher", 0.62, 0.82),
Hotspot("office", "院长办公室", "go_office", 0.71, 0.52),
Hotspot("sign", "刮花的指示牌", "east_sign", 0.83, 0.26),
Hotspot("power", "配电间", "go_power", 0.93, 0.52)
]
case.surgery:
return [
Hotspot("door", "← 走廊东", "go_corridorEast", 0.08, 0.52),
Hotspot("board", "记录板", "surgery_board", 0.26, 0.30),
Hotspot("table", "手术台", "surgery_table", 0.46, 0.68),
Hotspot("box", "备用设备箱", "surgery_box", 0.68, 0.74),
Hotspot("med", "麻醉柜", "surgery_sedative", 0.79, 0.42),
Hotspot("cabinet", "器械柜·躲藏", "hide", 0.92, 0.50)
]
case.powerRoom:
return [
Hotspot("door", "← 走廊东", "go_corridorEast", 0.08, 0.52),
Hotspot("warn", "墙上警告", "power_note", 0.30, 0.28),
Hotspot("box", "配电箱", "power_box", 0.50, 0.52),
Hotspot("gen", "旧发电机", "power_generator", 0.73, 0.72),
Hotspot("cabinet", "工具柜·躲藏", "hide", 0.90, 0.50)
]
case.archive:
return [
Hotspot("door", "← 走廊东", "go_corridorEast", 0.08, 0.52),
Hotspot("files", "病历柜 · 203", "archive_record", 0.34, 0.48),
Hotspot("paper", "旧报纸", "archive_paper", 0.55, 0.72),
Hotspot("drawer", "主任的抽屉", "archive_drawer", 0.68, 0.66),
Hotspot("gap", "柜间暗处·躲藏", "hide", 0.88, 0.52)
]
case.office:
return [
Hotspot("door", "← 走廊东", "go_corridorEast", 0.08, 0.52),
Hotspot("wardrobe", "衣帽柜·躲藏", "hide", 0.22, 0.48),
Hotspot("desk", "办公桌", "office_desk", 0.44, 0.68),
Hotspot("flag", "褪色的锦旗", "office_painting", 0.56, 0.26),
Hotspot("safe", "保险柜", "office_safe", 0.72, 0.66),
Hotspot("shelf", "书架顶层", "office_music", 0.88, 0.38)
]
}
}

// MARK: 小工具

func gain(_ item: ItemID) {
if!inventory.contains(item) {
inventory.append(item)
}
sound.play("pickup")
}

func addNote(_ id: String) {
if!notes.contains(id) {
notes.append(id)
}
sound.play("paper")
}

func addSedative(_ count: Int) {
sedativeCount += count
if!inventory.contains(.sedative) {
inventory.append(.sedative)
}
sound.play("pickup")
}

func useSedative() {
if sedativeCount <= 0 {
message = "你摸了摸口袋——镇静剂已经用完了。药房和手术室的麻醉柜里也许还有。"
return
}
sedativeCount -= 1
panic = clamp(panic - 45)
health = clamp(health + 8)
if sedativeCount <= 0 {
inventory.removeAll { $0 ==.sedative}
}
message = "你就着雨水味咽下一片镇静剂。几分钟后，心跳慢慢从嗓子眼落回胸口。（恐慌大幅下降，剩余镇静剂 \(sedativeCount) 片）"
sound.play("pickup")
}

func move(to target: RoomID, intro: String? = nil) {
if hidden {
message = "你还躲着。先确认外面安全，再出来。"
return
}
let wasInRoom: Bool = pursuerState == 2
var ran: Bool = false
if runMode && stamina >= 12 {
stamina = clamp(stamina - 12)
ran = true
}
room = target
exposure = 0
if!visited.contains(target.rawValue) {
visited.append(target.rawValue)
}
sound.play("creak")
if wasInRoom {
// 他会追过来：跑着逃能多争取几秒
pursuerState = 1
pursuerCountdown = ran? 10: 6
warnedThisApproach = true
panic = clamp(panic + 6)
message = "你撞开门冲进\(target.name)，身后轮椅的吱呀声猛地拐了个弯——他追过来了！\(ran? "你跑得够快，大概有十秒。": "你跑得不够快，最多六秒。")快躲起来，或者继续逃！"
sound.play("squeak")
} else if let introText = intro {
message = introText
} else {
message = target.detail
}
saveGame(showMessage: false)
}

// MARK: 动作

func handle(_ action: String) {
if phase!=.playing { return}
switch action {

// 躲藏
case "hide":
hidden = true
exposure = 0
sound.play("creak")
if pursuerState == 2 {
message = "你几乎是摔进暗处的，膝盖磕得生疼，却一口大气都不敢出。轮子就在几步外，慢慢地，慢慢地碾过地砖……"
} else {
message = "你蜷进暗处，把手电按灭。黑暗贴上来，只剩自己的心跳，和远处不知真假的轮声。等安全了再点“出来”。"
}
case "leaveHide":
if pursuerState == 2 {
message = "不行——轮子还没走远，你甚至能听见他喉咙里的痰音。现在出去就是送死。再等等。"
panic = clamp(panic + 4)
} else {
hidden = false
message = "你扶着发麻的腿慢慢站起来。房间还是那个房间，可你总觉得，有什么东西刚才站过的地方，灰尘不一样了。"
}
case "listen":
if pursuerState == 2 {
message = "吱——呀——吱——呀。轮椅在房间里一圈一圈地转，停在离你最近的地方，停了很久。他在数呼吸。你把脸埋进袖子里。"
} else if pursuerState == 1 {
message = "轮声正沿着走廊过来，一声比一声清楚。别出声，别出声，别出声。"
sound.play("squeak")
} else {
message = "只有雨声，和楼体热胀冷缩的轻响。暂时安全。"
}

// 移动（含上锁判定）
case "go_ward":
move(to:.ward203)
case "go_corridorWest":
move(to:.corridorWest)
case "go_corridorEast":
move(to:.corridorEast)
case "go_lobby":
move(to:.lobby)
case "go_nurse":
move(to:.nurseStation)
case "go_surgery":
move(to:.surgery)
case "go_power":
move(to:.powerRoom)
case "go_pharmacy":
if pharmacyUnlocked {
move(to:.pharmacy)
} else if has(.rustyKey) {
pharmacyUnlocked = true
sound.play("unlock")
move(to:.pharmacy, intro: "生锈钥匙插进药房的锁孔，涩得几乎转不动。你用肩膀抵着门一寸寸加力——咔哒。七年没开过的门，带着一股甜腻的过期糖浆味，缓缓让开了。姐姐把钥匙藏在枕头下，是想逃出去，还是想进来拿什么？")
} else {
message = "药房锁着。锁孔锈得很厉害，门牌下面有人用指甲刻了个小小的“药”字。你需要一把钥匙——也许病人自己藏过一把。"
sound.play("creak")
}
case "go_archive":
if powerOn {
move(to:.archive)
} else {
message = "档案室是电子锁，读卡器的灯死气沉沉地灭着。整栋楼都没电——配电间在走廊尽头，先想办法让这栋楼“活”过来。"
sound.play("creak")
}
case "go_office":
if officeUnlocked {
move(to:.office)
} else if has(.officeKey) {
officeUnlocked = true
sound.play("unlock")
move(to:.office, intro: "备用钥匙转得很顺——这把锁，七年来好像一直有人在用。院长办公室里没有灰尘味，只有淡淡的烟味。真皮椅子朝着门口，仿佛主人只是出去倒了杯水。")
} else {
message = "院长办公室锁得严严实实，是全楼唯一换过的新锁。越是这样，越说明里面有他不敢让人看的东西。备用钥匙一般会放在档案室之类的地方。"
sound.play("creak")
}

// 病房 203
case "ward_drawer":
if!has(.flashlight) {
gain(.flashlight)
message = "掉在床头柜和墙的夹缝里。光弱得像烛火，电池快不行了——护士站一般会有备用电池。抽屉里还有姐姐的发圈，你把它套在手腕上。"
} else {
message = "床头柜里只剩一张褪色的探视卡。探视人一栏，七年前你的字迹：妹妹，林晚。那是你最后一次见到她。"
}
case "ward_pillow":
if!has(.rustyKey) {
gain(.rustyKey)
message = "枕头芯的破口里缝着一把钥匙，柄上刻着“药”字。姐姐病得那么重，还在一针一线地藏东西。她当时到底在怕什么？"
} else {
message = "枕头上有一小片干透的深色痕迹。你不想去想那是什么。"
}
case "ward_wall":
addNote("ward")
panic = clamp(panic + 5)
message = "墙纸卷起的下面，密密麻麻全是字：“轮子响的时候不要出声。他数得清呼吸。躲进柜子，或者床底下。”\n\n最下面一行很轻，是姐姐的笔迹：“晚晚，对不起，姐姐没能回家。”\n\n（已记入。记住：轮声逼近时，躲藏或逃跑。）"
case "ward_bed":
if spiritHelped {
message = "八音盒安安静静地躺在枕边。203 的空气第一次不那么冷了。姐姐，晚晚来接你了。"
} else if has(.musicBox) {
spiritHelped = true
inventory.removeAll { $0 ==.musicBox}
panic = clamp(panic - 30)
health = clamp(health + 15)
pursuerState = 0
pursuerCountdown = 90
hidden = false
sound.play("music")
message = "你把八音盒放在枕边，拧满发条。\n\n叮叮咚咚的旋律在空楼里散开，是姐姐小时候哄你睡觉哼的那首。床单上那个躺了七年的凹陷，一点一点，慢慢平了。窗玻璃的雾气上，不知何时多了一行手指写的小字：\n\n“晚晚，回家。别回头。”\n\n走廊深处，轮声停了很久很久。他查了七年的房，今晚终于查完了。（恐慌下降，他暂时不会来了——去大厅，带姐姐回家。）"
saveGame(showMessage: false)
} else {
message = "床单保持着有人躺过的凹陷，七年没人碰过。床头卡还插着：林晓，24 岁，203 床。护理等级一栏被人涂黑了。你把手轻轻放在凹陷上，凉得像井水。"
}

// 走廊西
case "bulletin":
addNote("bulletin")
message = "公告栏上钉着停业前的通知：“夜间查房改由护工老周一人负责。老周腿脚不便，坐轮椅巡楼，各病区请予配合，不得锁门。”\n\n“不得锁门”四个字，被人用红笔圈了一圈又一圈。（已记入）"
case "corridor_wheelchair":
panic = clamp(panic + 6)
sound.play("squeak")
message = "一辆空轮椅面墙停着，坐垫上有一圈深色的潮痕。你伸手想把它转过来——它自己先动了半寸，轮轴发出一声又细又长的吱呀。你决定再也不碰它。"
case "east_stretcher":
message = "推床翻在地上，束缚带散开着，地上有拖拽的痕迹，一直拖到手术室门口。痕迹旁边，是两道并行的轮印。"
panic = clamp(panic + 4)
case "east_sign":
message = "指示牌：手术室、档案室、院长办公室、配电间。每个字都被指甲反复刮过，像有人夜里一遍遍摸着它们认路。坐着的人的高度，正好够得着。"

// 护士站
case "nurse_log":
addNote("nurse")
message = "交班日志最后一页：“3 月 17 日，203 空了。他们说转院了。可她的鞋还在床底下。我不干了。”\n\n前两页写着：老周的轮椅在 203 门口停了整整两个小时；护士长让她别多管闲事。（已记入）"
case "nurse_drawer":
if!has(.battery) {
gain(.battery)
message = "你当场换上。咔哒一声，手电的光稳稳地亮起来，把护士站的灰尘照得根根分明。黑暗退后了一步——只一步。"
} else {
message = "抽屉里剩些干掉的圆珠笔和一板过期的润喉糖。夜班护士的全部家当。"
}
case "nurse_phone":
panic = clamp(panic + 7)
sound.play("sting")
message = "你把垂着的听筒凑到耳边。没有电的电话里，有极轻的呼吸声，和一下一下、很有耐心的轮轴吱呀。你轻轻把听筒放回去，手抖得对了三次才对准。"

// 药房
case "pharmacy_sedative":
if!pharmacySedativeTaken {
pharmacySedativeTaken = true
addSedative(2)
message = "整排药瓶里，只有镇静剂的格子是空的——除了最里面滚落的两片。你把它们收好。恐慌压不住的时候，这就是命。"
} else {
message = "药架上只剩洇化了标签的空瓶。一排一排，像没牙的嘴。"
}
case "pharmacy_tools":
if!has(.screwdriver) {
gain(.screwdriver)
message = "工具箱底层，十字螺丝刀，柄上缠着绝缘胶布。便签上说工具和保险丝是分开放的——保险丝在手术室。"
} else {
message = "工具箱里只剩几颗螺丝和一卷发脆的胶布。"
}
case "pharmacy_fridge":
addNote("pharmacy")
message = "冰箱门上的便签：“镇静剂出库数对不上。夜班总少两支。问老周，他笑，说病人们夜里闹，得让他们安静。我把备用保险丝和工具分开放了，工具在药房，保险丝在手术室设备箱。”（已记入）"

// 大厅
case "lobby_clock":
message = "挂钟停在 3:17。秒针还在极轻地抖，像被什么东西按着，不许它走完最后一格。3 月 17 日，3 点 17 分——这栋楼的时间，死在那个夜里。"
panic = clamp(panic + 4)
case "lobby_reception":
message = "前台登记簿摊在最后一页。入院登记里有姐姐的名字，出院登记里没有。转院记录那一栏，是空白的。七年来没人敢把这个谎写完整。"
case "lobby_gate":
if has(.gateKey) {
showExitConfirm = true
sound.play("unlock")
} else {
message = "正门被粗链条和大锁封死，锁是黄铜的，分量十足。翻进来的 203 窗户在二楼，雨这么大，跳下去不死也残——而且，你还没找到姐姐。钥匙多半在院长手里。"
sound.play("creak")
}

// 手术室
case "surgery_board":
addNote("surgery")
panic = clamp(panic + 6)
message = "排班表最后一行：“3 月 17 日 02:40，203 床，紧急处置，主刀——”后面不是名字，是一道沾着发黑东西的轮印，端端正正按在纸上。（已记入）"
case "surgery_table":
panic = clamp(panic + 6)
message = "手术台的束缚带有一条是断的。姐姐挣断过一条带子。你的指甲掐进掌心：她到最后都在反抗，那你就更不能空手回去。"
case "surgery_box":
if has(.fuse) || powerOn {
message = "设备箱空了，只剩一圈圈线缆，像被掏空的内脏。"
} else if!has(.battery) {
message = "手术室太黑了，手电那点烛火一样的光根本照不清设备箱里的线。先去护士站找备用电池。"
} else if!has(.screwdriver) {
message = "备用设备箱的盖子用四颗十字螺丝封着，徒手拧不动。药房的工具箱里应该有螺丝刀。"
} else {
gain(.fuse)
message = "四颗螺丝一颗颗退出来，你从备用设备上拆下保险丝，规格和配电箱空着的位置正好对上。走廊那头，好像有什么东西停下了轮子，在听。"
}
case "surgery_sedative":
if!surgerySedativeTaken {
surgerySedativeTaken = true
addSedative(1)
message = "麻醉柜的夹层里还藏着一片。你尽量不去想，这些药当年都是给谁准备的。"
} else {
message = "麻醉柜空了。玻璃上有一枚从里面按出来的手印，位置很低。"
}

// 配电间
case "power_note":
addNote("power")
message = "油漆大字：非电工勿动。下面粉笔小字：“电一来，档案室的电子锁就开。电一来，他也看得更清楚。想好了再合闸。”（已记入）"
case "power_box":
if powerOn {
message = "配电箱嗡嗡地响着，指示灯一排排亮着。这栋楼活过来了——包括它不该活的那部分。"
} else if has(.fuse) {
powerOn = true
inventory.removeAll { $0 ==.fuse}
panic = clamp(panic + 8)
pursuerState = 0
pursuerCountdown = 45
sound.play("sting")
message = "保险丝卡进槽里，你深吸一口气，合上总闸。\n\n整栋楼在你头顶“嗡”地一声醒了。走廊灯一盏接一盏亮起，又开始不稳地闪。远处档案室的电子锁“滴”了一声。\n\n然后，在灯火通明的走廊尽头，你听见轮子声不紧不慢地调了个头。电一来，他也看得更清楚了。（他来得会更勤——抓紧时间，记住躲藏点。）"
saveGame(showMessage: false)
} else {
message = "配电箱敞着，保险丝的位置空着，切口很新——是被人故意拔走的。没有保险丝，合闸也只是摆设。手术室的备用设备箱里也许有。"
}
case "power_generator":
panic = clamp(panic + 5)
message = "发电机旁的电缆沟黑洞洞的，沟沿有轮椅轮子卡过的刮痕，一道叠一道。有人在这里挣扎了很久。你忽然明白老周是怎么没的，也明白他为什么不肯走。"

// 档案室
case "archive_record":
if!has(.medicalRecord) {
gain(.medicalRecord)
message = "203 的格子被塞在最里面，封皮上没有名字。你一页页翻，手越来越抖：违规加量的镇静剂、被划掉的家属探视、最后一页红笔圈住的日期——03 月 17 日。\n\n没有转院。姐姐从头到尾，都在这栋楼里。\n\n（0317……这个数字，也许能打开什么。）"
} else {
message = "其他病历大多是空封皮。真正的记录，恐怕都被收进院长的保险柜了。"
}
case "archive_paper":
addNote("archive")
message = "七年前的剪报：“仁和疗养院因经营不善停业，患者已全部妥善转院安置。”照片上院长在微笑，照片边缘，一辆没人推的轮椅朝着镜头。（已记入）"
case "archive_drawer":
if!has(.officeKey) {
gain(.officeKey)
message = "主任抽屉的最里面，塑料牌上写着“院长办公室”。你握紧它——七年了，终于要轮到他睡不着了。"
} else {
message = "抽屉里只剩印章和干掉的印泥。公章上的医院名字，被人用刀刮花了。"
}

// 院长办公室
case "office_desk":
if!has(.gateKey) {
gain(.gateKey)
addNote("office")
message = "沉甸甸的黄铜钥匙压在一封没寄出去的信上。信里说：老周死在配电间的电缆沟里，喊了一夜没人听见，就像当年 203 喊的时候一样。“夜里总有轮子声。他还在查房。他在找那个没查完的房间。”\n\n现在你随时可以从大厅离开了。但保险柜和书架，你还没看。（信已记入）"
} else {
message = "桌面上只剩烟灰缸和一张全家福。照片里院长笑得慈眉善目，你把相框扣了过去。"
}
case "office_safe":
if safeOpened {
message = "保险柜空了。七年的罪证，现在在你怀里，烫得像炭。"
} else if has(.medicalRecord) {
safeOpened = true
gain(.truthFile)
sound.play("unlock")
message = "四位密码。你几乎没犹豫：0、3、1、7——姐姐病历上被红笔圈住的日期。他用她的死期当密码，七年。\n\n违规镇静的原始记录、伪造的转院单、封口费名单，每一页都有院长的亲笔签名。足够了。足够把他和这栋楼一起送上法庭。"
saveGame(showMessage: false)
} else {
message = "保险柜是四位密码锁，数字键上 0、1、3、7 四个键的漆磨得最亮。某个日期……你需要先找到那份被圈了日期的病历。"
}
case "office_music":
if spiritHelped {
message = "书架顶层空着。八音盒已经回到它该在的地方了。"
} else if!has(.musicBox) {
gain(.musicBox)
sound.play("music")
message = "书架顶层，落满灰的奖杯后面。姐姐住院时唯一带在身边的东西，被他收在这里当战利品。你拧了半圈发条，叮叮咚咚的旋律漏出来，你慌忙按住——走廊里，轮声停了一瞬。\n\n把她带回 203 吧。让她听完这首曲子。"
} else {
message = "奖杯和合影排成一排。每一张合影里，院长都站在正中间笑。"
}
case "office_painting":
message = "锦旗褪成了粉白色：仁心仁术。落款的家属名字你认得——是护士日志里提过的、另一个“转院后失联”的病人。姐姐不是唯一的一个。真相文件里，恐怕全都有。"

default:
message = room.detail
}
}

// 离开医院：根据带走了什么决定结局
func leaveHospital() {
showExitConfirm = false
sound.play("unlock")
if spiritHelped && has(.truthFile) {
ending =.trueEnding
} else if has(.truthFile) {
ending =.escapeWithTruth
} else {
ending =.escapeWithoutTruth
}
phase =.ending
UserDefaults.standard.removeObject(forKey: saveKey)
hasSave = false
}

    // MARK: 每秒推进（追逐者 AI / 恐慌 / 体力）

    func tick() {
        if phase != .playing { return }
        elapsed += 1
        if powerOn {
            flicker = Int.random(in: 0...5) == 0
        } else {
            flicker = false
        }
        // 体力恢复
        if pursuerState != 2 {
            stamina = clamp(stamina + 2.5)
        }
        // 恐慌自然变化
        if hidden {
            panic = clamp(panic - 0.4)
        } else if pursuerState == 0 {
            panic = clamp(panic - 0.25)
        }

        pursuerCountdown -= 1

        if pursuerState == 0 {
            // 不在附近：倒数到 8 秒时给出警告
            if pursuerCountdown == 8 {
                pursuerState = 1
                warnedThisApproach = true
                sound.play("squeak")
                message = "吱——呀——\n\n走廊深处，轮椅的轮轴声不紧不慢地响起来，一声比一声近。他来查房了。八秒。躲进柜子或床底，或者现在就跑！"
                panic = clamp(panic + 5)
            } else if pursuerCountdown <= 0 {
                pursuerState = 1
                pursuerCountdown = 8
            }
        } else if pursuerState == 1 {
            // 逼近中
            sound.play("heartbeat")
            if pursuerCountdown == 3 {
                sound.play("squeak")
            }
            if !hidden {
                panic = clamp(panic + 0.8)
            }
            if pursuerCountdown <= 0 {
                pursuerState = 2
                pursuerCountdown = 12
                exposure = 0
                sound.play("sting")
                if hidden {
                    message = "门无声地开了。轮子碾进来，在房间中央停住。你在暗处把呼吸压到最轻——他在数呼吸，一、二、三……别出声。"
                } else {
                    message = "门被撞开了。\n\n轮椅上的男人佝偻着背，护工服烂成了絮，头以不可能的角度歪着，眼睛却直直地盯着你。老周来查房了。\n\n躲起来，或者跑！站在原地撑不过几秒！"
                    panic = clamp(panic + 10)
                }
            }
        } else {
            // 就在房间里
            sound.play("heartbeat")
            if hidden {
                exposure = 0
            } else {
                exposure += 1
                panic = clamp(panic + 5)
                if exposure == 3 {
                    message = "轮椅猛地加速，枯瘦的手朝你抓过来——快躲！或者撞开门跑！"
                    sound.play("squeak")
                }
                if exposure >= 6 {
                    caughtByPursuer()
                    return
                }
            }
            if pursuerCountdown <= 0 {
                pursuerState = 0
                exposure = 0
                // 送电之后他来得更勤；姐姐安息之后，他来得慢得多
                if spiritHelped {
                    pursuerCountdown = Int.random(in: 80...110)
                } else if powerOn {
                    pursuerCountdown = Int.random(in: 42...60)
                } else {
                    pursuerCountdown = Int.random(in: 55...80)
                }
                if hidden {
                    message = "轮声在门口停了停，终于不甘心地远了。你在暗处又等了十次心跳，才敢把憋着的那口气吐出来。可以出来了。"
                } else {
                    message = "他忽然停住，歪着头听了听别处的什么动静，轮子一拐，消失在走廊的黑暗里。你还活着。暂时。"
                }
                sound.play("creak")
            }
        }

        // 恐慌爆表：昏厥受伤，反复昏厥会死
        if panic >= 100 {
            panic = 68
            health = clamp(health - 25)
            hidden = false
            pursuerState = 0
            pursuerCountdown = 55
            sound.play("sting")
            if health <= 0 {
                ending = .panic
                phase = .ending
                UserDefaults.standard.removeObject(forKey: saveKey)
                hasSave = false
                return
            }
            message = "眼前一黑，你软软地滑到地上。不知过了多久，你在冷汗里醒过来，额头磕破了，嘴里全是铁锈味。轮声暂时远了。吃片镇静剂，或者找个地方躲一会儿，把气喘匀。（生命下降）"
        }

        if elapsed % 30 == 0 {
            saveGame(showMessage: false)
        }
    }

    func caughtByPursuer() {
        caughtCount += 1
        health = clamp(health - 34)
        panic = clamp(min(92, panic + 18))
        exposure = 0
        hidden = false
        sound.play("sting")
        if health <= 0 {
            ending = .caught
            phase = .ending
            UserDefaults.standard.removeObject(forKey: saveKey)
            hasSave = false
            return
        }
        pursuerState = 0
        pursuerCountdown = 60
        message = "枯瘦的手掐住了你的手腕，凉得像铁钳。你拼命挣开，撞翻了什么东西，连滚带爬地退到墙角——等你再抬头，轮椅已经不见了，只有地砖上两道新鲜的湿轮印，和你手腕上五道发青的指痕。\n\n他放过了你这次。或者说，他在享受查房。（生命大幅下降，已被抓住 \(caughtCount) 次）"
        saveGame(showMessage: false)
    }

    // MARK: 存档 / 读档

    func saveGame(showMessage: Bool) {
        let data = SaveData(
            room: room.rawValue,
            inventory: inventory.map { $0.rawValue },
            sedativeCount: sedativeCount,
            panic: panic,
            health: health,
            stamina: stamina,
            elapsed: elapsed,
            notes: notes,
            visited: visited,
            pharmacyUnlocked: pharmacyUnlocked,
            powerOn: powerOn,
            officeUnlocked: officeUnlocked,
            safeOpened: safeOpened,
            spiritHelped: spiritHelped,
            pharmacySedativeTaken: pharmacySedativeTaken,
            surgerySedativeTaken: surgerySedativeTaken,
            caughtCount: caughtCount,
            runMode: runMode
        )
        do {
            let encoded = try JSONEncoder().encode(data)
            UserDefaults.standard.set(encoded, forKey: saveKey)
            hasSave = true
            if showMessage {
                message = "已存档。（\(room.name)，用时 \(timeText())。关掉游戏也没关系，轮声会等你回来。）"
                sound.play("paper")
            }
        } catch {
            if showMessage {
                message = "存档失败了。手机存储空间也许不足。"
            }
        }
    }

    func loadGame() {
        guard let raw = UserDefaults.standard.data(forKey: saveKey) else { return }
        do {
            let data = try JSONDecoder().decode(SaveData.self, from: raw)
            room = RoomID(rawValue: data.room) ?? .ward203
            inventory = data.inventory.compactMap { ItemID(rawValue: $0) }
            sedativeCount = data.sedativeCount
            panic = data.panic
            health = data.health
            stamina = data.stamina
            elapsed = data.elapsed
            notes = data.notes
            visited = data.visited
            pharmacyUnlocked = data.pharmacyUnlocked
            powerOn = data.powerOn
            officeUnlocked = data.officeUnlocked
            safeOpened = data.safeOpened
            spiritHelped = data.spiritHelped
            pharmacySedativeTaken = data.pharmacySedativeTaken
            surgerySedativeTaken = data.surgerySedativeTaken
            caughtCount = data.caughtCount
            runMode = data.runMode
            hidden = false
            ending = nil
            exposure = 0
            pursuerState = 0
            pursuerCountdown = 60
            phase = .playing
            message = "你重新睁开眼，还在\(room.name)。雨还在下，楼还在等。继续吧——姐姐还在等你。"
            sound.play("creak")
        } catch {
            hasSave = false
        }
    }

    // MARK: 结局文本

    func endingTitle(_ kind: EndingKind) -> String {
        switch kind {
        case .caught: return "结局 · 查房"
        case .panic: return "结局 · 三点十七分"
        case .escapeWithoutTruth: return "结局 · 空手而归"
        case .escapeWithTruth: return "结局 · 把真相带出去"
        case .trueEnding: return "真结局 · 带姐姐回家"
        }
    }

    func endingBody(_ kind: EndingKind) -> String {
        switch kind {
        case .caught:
            return "这一次，枯瘦的手没有松开。\n\n轮椅载着你，慢慢穿过灯火闪烁的走廊，停在 203 门口。床单上那个凹陷旁边，今晚多了一个新的。\n\n查房表上，老周用沾着灰的手指，一笔一画地补上了最后一格：203 床，在位。\n\n——坏结局。轮声逼近时躲藏或逃跑，站在原地是最危险的。"
        case .panic:
            return "心跳快到连成一片，然后，忽然就安静了。\n\n大厅的挂钟轻轻“咔”了一声，秒针终于走完了那一格，又停住。三点十七分，永远三点十七分。\n\n几天后，探险的年轻人会在走廊里发现一只手电，和腕上套着旧发圈的……不，他们什么都不会发现。这栋楼很会藏东西。\n\n——坏结局。恐慌太高时吃镇静剂，或躲起来喘口气。"
        case .escapeWithoutTruth:
            return "大锁落地的声音惊起一树雨。你头也不回地冲进雨里，跑到公路上才敢回头——二楼 203 的窗户黑着，可你总觉得窗帘动了一下。\n\n你活下来了。但你什么都没带出来：没有病历，没有罪证，院长还在别墅里含饴弄孙，姐姐还躺在那个凹陷里。\n\n有些夜里你会醒来，听见自家走廊里有轮子的声音。你知道，你还会再回去的。\n\n——普通结局。保险柜里的真相文件，值得你多冒一次险。"
        case .escapeWithTruth:
            return "你抱着文件冲出正门时，身后的轮声追到了大厅，停在门槛内侧，停了很久。\n\n三个月后，报道刊出来了。七个家庭站了出来，院长在机场被拦下时，手里还攥着那串钥匙。法庭上你一页页念姐姐的病历，念到 03 月 17 日，停了很久。\n\n只是每次路过那栋被封的楼，你都会想起 203 床单上的凹陷，和书架顶层那只没人再拧发条的八音盒。真相回来了，姐姐还没有。\n\n——好结局。把八音盒带回 203 的病床边，也许能走得更圆满。"
        case .trueEnding:
            return "你走出正门时，雨刚好停了。\n\n身后没有轮声。只有整栋楼的灯，一盏接一盏，安安静静地熄下去，像一个查完最后一班房的人，终于可以下班了。你回头看 203 的窗户，晨光里，窗帘被风轻轻掀起，又落下。\n\n三个月后报道刊出，七个家庭站了出来，院长在机场被拦下。姐姐的骨灰在楼后的槐树下被找到，法医说，位置朝着 203 的窗户。\n\n下葬那天，你把八音盒放在墓碑前，拧满发条。叮叮咚咚的旋律里，你轻声说：\n\n“姐，晚晚来接你了。我们回家。”\n\n——真结局。谢谢你陪林晚走完这一夜。"
        }
    }
}

// MARK: - 程序化画面（无图片素材，全部 Canvas 手绘）

struct RoomArtView: View {
    let room: RoomID
    let powerOn: Bool
    let flicker: Bool
    let pursuerHere: Bool
    let hidden: Bool
    let hasFlashlight: Bool

    var body: some View {
        ZStack {
            Canvas { context, size in
                let sx: CGFloat = size.width / 1000.0
                let sy: CGFloat = size.height / 600.0

                // 基础画笔（设计坐标 1000 x 600）
                func R(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
                    context.fill(Path(CGRect(x: x * sx, y: y * sy, width: w * sx, height: h * sy)), with: .color(color))
                }
                func RR(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ radius: CGFloat, _ color: Color) {
                    context.fill(Path(roundedRect: CGRect(x: x * sx, y: y * sy, width: w * sx, height: h * sy), cornerRadius: radius * sx), with: .color(color))
                }
                func E(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
                    context.fill(Path(ellipseIn: CGRect(x: x * sx, y: y * sy, width: w * sx, height: h * sy)), with: .color(color))
                }
                func SE(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color, _ width: CGFloat) {
                    context.stroke(Path(ellipseIn: CGRect(x: x * sx, y: y * sy, width: w * sx, height: h * sy)), with: .color(color), lineWidth: width)
                }
                func SR(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color, _ width: CGFloat) {
                    context.stroke(Path(CGRect(x: x * sx, y: y * sy, width: w * sx, height: h * sy)), with: .color(color), lineWidth: width)
                }
                func Line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ color: Color, _ width: CGFloat) {
                    var p = Path()
                    p.move(to: CGPoint(x: x1 * sx, y: y1 * sy))
                    p.addLine(to: CGPoint(x: x2 * sx, y: y2 * sy))
                    context.stroke(p, with: .color(color), lineWidth: width)
                }
                func Poly(_ points: [CGPoint], _ color: Color) {
                    if points.count < 3 { return }
                    var p = Path()
                    p.move(to: CGPoint(x: points[0].x * sx, y: points[0].y * sy))
                    for i in 1..<points.count {
                        p.addLine(to: CGPoint(x: points[i].x * sx, y: points[i].y * sy))
                    }
                    p.closeSubpath()
                    context.fill(p, with: .color(color))
                }

                // 调色板：潮绿墙、霉灰、旧木、铁锈、月光
                let wall = Color(red: 0.15, green: 0.18, blue: 0.16)
                let wallLow = Color(red: 0.10, green: 0.13, blue: 0.12)
                let plaster = Color(red: 0.32, green: 0.31, blue: 0.26)
                let stain = Color(red: 0.08, green: 0.09, blue: 0.07)
                let floorA = Color(red: 0.13, green: 0.13, blue: 0.14)
                let floorB = Color(red: 0.09, green: 0.09, blue: 0.10)
                let wood = Color(red: 0.23, green: 0.16, blue: 0.10)
                let woodDark = Color(red: 0.14, green: 0.09, blue: 0.06)
                let metal = Color(red: 0.28, green: 0.30, blue: 0.31)
                let metalDark = Color(red: 0.15, green: 0.16, blue: 0.17)
                let cloth = Color(red: 0.42, green: 0.43, blue: 0.40)
                let moon = Color(red: 0.55, green: 0.65, blue: 0.72)
                let rust = Color(red: 0.35, green: 0.18, blue: 0.10)

                // 家具部件
                func doorDraw(_ x: CGFloat, _ w: CGFloat, _ tint: Color) {
                    R(x - 8, 142, w + 16, 312, woodDark)
                    R(x, 150, w, 304, tint)
                    R(x + 12, 170, w - 24, 110, tint.opacity(0.75))
                    SR(x + 12, 170, w - 24, 110, Color.black.opacity(0.45), 2)
                    R(x + 12, 305, w - 24, 125, tint.opacity(0.8))
                    SR(x + 12, 305, w - 24, 125, Color.black.opacity(0.45), 2)
                    R(x + w / 2 - 20, 182, 40, 58, Color(red: 0.07, green: 0.10, blue: 0.11))
                    Line(x + w / 2, 182, x + w / 2, 240, Color.black.opacity(0.6), 3)
                    E(x + w - 20, 300, 13, 13, Color(red: 0.55, green: 0.45, blue: 0.22))
                    R(x + 6, 430, w - 12, 10, stain.opacity(0.7))
                    Line(x + 16, 150, x + 30, 260, Color.black.opacity(0.25), 2)
                }
                func windowDraw(_ x: CGFloat, _ w: CGFloat) {
                    R(x - 8, 72, w + 16, 238, woodDark)
                    R(x, 80, w, 222, Color(red: 0.10, green: 0.16, blue: 0.22))
                    E(x + w - 62, 96, 42, 42, moon.opacity(0.9))
                    E(x + w - 74, 90, 40, 40, Color(red: 0.10, green: 0.16, blue: 0.22))
                    for i in 0..<26 {
                        let rx: CGFloat = x + CGFloat((i * 37 + 11) % 90) / 100.0 * w
                        let ry: CGFloat = 90 + CGFloat((i * 53 + 7) % 190)
                        Line(rx, ry, rx - 5, ry + 22, moon.opacity(0.35), 1.5)
                    }
                    Line(x + w / 2, 80, x + w / 2, 302, woodDark, 6)
                    Line(x, 190, x + w, 190, woodDark, 6)
                    // 破窗帘
                    Poly([CGPoint(x: x, y: 80), CGPoint(x: x + w * 0.34, y: 80),
                          CGPoint(x: x + w * 0.22, y: 240), CGPoint(x: x + 8, y: 285)],
                         Color(red: 0.20, green: 0.22, blue: 0.20).opacity(0.92))
                    Poly([CGPoint(x: x + w, y: 80), CGPoint(x: x + w * 0.76, y: 80),
                          CGPoint(x: x + w * 0.86, y: 205), CGPoint(x: x + w - 6, y: 250)],
                         Color(red: 0.18, green: 0.20, blue: 0.18).opacity(0.92))
                    // 月光斜洒进房间
                    Poly([CGPoint(x: x + 10, y: 302), CGPoint(x: x + w, y: 302),
                          CGPoint(x: x + w + 150, y: 600), CGPoint(x: x + 40, y: 600)],
                         moon.opacity(0.07))
                }
                func bedDraw(_ x: CGFloat, _ w: CGFloat) {
                    R(x, 330, 10, 140, metalDark)
                    R(x + w - 10, 352, 10, 118, metalDark)
                    for i in 0..<5 {
                        Line(x - 2, 345 + CGFloat(i) * 20, x + 12, 345 + CGFloat(i) * 20, metal, 3)
                    }
                    RR(x + 4, 398, w - 8, 34, 8, cloth)
                    RR(x + 14, 378, 78, 30, 12, Color(red: 0.55, green: 0.55, blue: 0.50))
                    Poly([CGPoint(x: x + 95, y: 396), CGPoint(x: x + w - 6, y: 400),
                          CGPoint(x: x + w - 14, y: 468), CGPoint(x: x + 120, y: 458)],
                         Color(red: 0.18, green: 0.24, blue: 0.24))
                    E(x + 130, 398, 150, 18, Color.black.opacity(0.35))
                    R(x + 8, 432, w - 16, 10, metalDark)
                    Line(x + 24, 442, x + 24, 492, metalDark, 6)
                    Line(x + w - 24, 442, x + w - 24, 492, metalDark, 6)
                    E(x + 14, 488, 20, 20, metalDark)
                    E(x + w - 34, 488, 20, 20, metalDark)
                }
                func cabinetDraw(_ x: CGFloat, _ w: CGFloat, _ tint: Color) {
                    R(x, 158, w, 318, tint)
                    R(x - 6, 148, w + 12, 16, woodDark)
                    Line(x + w / 2, 164, x + w / 2, 470, Color.black.opacity(0.55), 3)
                    SR(x + 12, 180, w / 2 - 22, 130, Color.black.opacity(0.35), 2)
                    SR(x + w / 2 + 10, 180, w / 2 - 22, 130, Color.black.opacity(0.35), 2)
                    SR(x + 12, 330, w / 2 - 22, 125, Color.black.opacity(0.35), 2)
                    SR(x + w / 2 + 10, 330, w / 2 - 22, 125, Color.black.opacity(0.35), 2)
                    R(x + w / 2 - 14, 300, 6, 34, metal)
                    R(x + w / 2 + 8, 300, 6, 34, metal)
                    R(x, 462, w, 14, stain.opacity(0.8))
                    // 一扇门没关严
                    Poly([CGPoint(x: x + w / 2, y: 164), CGPoint(x: x + w / 2 + 16, y: 176),
                          CGPoint(x: x + w / 2 + 16, y: 462), CGPoint(x: x + w / 2, y: 470)],
                         Color.black.opacity(0.75))
                }
                func shelfDraw(_ x: CGFloat, _ w: CGFloat, _ bottles: Bool) {
                    R(x, 140, 10, 340, woodDark)
                    R(x + w - 10, 140, 10, 340, woodDark)
                    let bottleColors: [Color] = [
                        Color(red: 0.16, green: 0.28, blue: 0.22),
                        Color(red: 0.32, green: 0.20, blue: 0.10),
                        Color(red: 0.20, green: 0.24, blue: 0.32),
                        Color(red: 0.38, green: 0.36, blue: 0.30),
                        Color(red: 0.28, green: 0.12, blue: 0.12)
                    ]
                    for row in 0..<4 {
                        let shelfY: CGFloat = 205 + CGFloat(row) * 78
                        R(x, shelfY + 38, w, 9, wood)
                        for col in 0..<8 {
                            if (row * 8 + col) % 6 == 4 { continue }
                            let bx: CGFloat = x + 18 + CGFloat(col) * (w - 36) / 8.0
                            if bottles {
                                RR(bx, shelfY, 17, 38, 4, bottleColors[(row * 3 + col) % 5])
                                R(bx + 5, shelfY - 9, 7, 10, bottleColors[(row * 3 + col) % 5])
                                R(bx + 2, shelfY + 13, 13, 12, plaster.opacity(0.8))
                            } else {
                                RR(bx, shelfY - 6, 20, 44, 2, bottleColors[(row + col * 2) % 5].opacity(0.85))
                                R(bx + 3, shelfY + 4, 14, 8, plaster.opacity(0.85))
                            }
                        }
                    }
                }
                func deskDraw(_ x: CGFloat, _ w: CGFloat) {
                    R(x - 8, 382, w + 16, 16, wood)
                    R(x, 398, w * 0.36, 86, woodDark)
                    R(x + w * 0.64, 398, w * 0.36, 86, woodDark)
                    for i in 0..<3 {
                        let dy: CGFloat = 406 + CGFloat(i) * 27
                        SR(x + 10, dy, w * 0.36 - 20, 20, Color.black.opacity(0.5), 2)
                        SR(x + w * 0.64 + 10, dy, w * 0.36 - 20, 20, Color.black.opacity(0.5), 2)
                        R(x + w * 0.18 - 12, dy + 8, 24, 4, metal)
                        R(x + w * 0.82 - 12, dy + 8, 24, 4, metal)
                    }
                    // 散落纸张
                    Poly([CGPoint(x: x + 30, y: 382), CGPoint(x: x + 92, y: 376),
                          CGPoint(x: x + 100, y: 386), CGPoint(x: x + 38, y: 390)], plaster.opacity(0.9))
                    Poly([CGPoint(x: x + w - 110, y: 378), CGPoint(x: x + w - 44, y: 382),
                          CGPoint(x: x + w - 52, y: 390), CGPoint(x: x + w - 118, y: 386)], plaster.opacity(0.75))
                }
                func wheelchairDraw(_ x: CGFloat, _ occupied: Bool) {
                    let ink = Color(red: 0.05, green: 0.05, blue: 0.06)
                    SE(x, 400, 132, 132, ink, 7)
                    SE(x + 14, 414, 104, 104, metalDark, 2)
                    for i in 0..<6 {
                        let a: Double = Double(i) * Double.pi / 3.0
                        Line(x + 66, 466, x + 66 + CGFloat(cos(a)) * 62, 466 + CGFloat(sin(a)) * 62,
                             metalDark.opacity(0.9), 2.5)
                    }
                    SE(x + 168, 482, 46, 46, ink, 6)
                    Line(x + 66, 466, x + 150, 400, ink, 6)
                    Line(x + 150, 400, x + 190, 490, ink, 6)
                    R(x + 38, 386, 118, 16, ink)
                    R(x + 30, 282, 16, 118, ink)
                    Line(x + 38, 282, x + 4, 262, ink, 7)
                    Line(x + 60, 350, x + 150, 350, ink, 6)
                    if occupied {
                        // 佝偻的护工：烂制服、歪头、过长的手臂
                        Poly([CGPoint(x: x + 44, y: 398), CGPoint(x: x + 58, y: 288),
                              CGPoint(x: x + 112, y: 262), CGPoint(x: x + 138, y: 330),
                              CGPoint(x: x + 128, y: 400)],
                             Color(red: 0.13, green: 0.15, blue: 0.14))
                        E(x + 104, 216, 54, 66, Color(red: 0.62, green: 0.60, blue: 0.54))
                        Poly([CGPoint(x: x + 102, y: 238), CGPoint(x: x + 118, y: 206),
                              CGPoint(x: x + 160, y: 214), CGPoint(x: x + 158, y: 244),
                              CGPoint(x: x + 128, y: 228)], ink)
                        E(x + 128, 246, 9, 13, Color.black)
                        E(x + 146, 244, 9, 13, Color.black)
                        E(x + 132, 270, 16, 20, Color.black.opacity(0.9))
                        Line(x + 122, 310, x + 196, 408, Color(red: 0.13, green: 0.15, blue: 0.14), 17)
                        E(x + 188, 400, 20, 30, Color(red: 0.58, green: 0.56, blue: 0.50))
                        for i in 0..<4 {
                            Line(x + 192 + CGFloat(i) * 5, 426, x + 190 + CGFloat(i) * 7, 458,
                                 Color(red: 0.58, green: 0.56, blue: 0.50), 3.5)
                        }
                        Poly([CGPoint(x: x + 90, y: 396), CGPoint(x: x + 178, y: 404),
                              CGPoint(x: x + 186, y: 470), CGPoint(x: x + 160, y: 474),
                              CGPoint(x: x + 140, y: 424), CGPoint(x: x + 92, y: 420)], ink)
                    }
                }

                // ---- 共同环境：墙、剥落、霉斑、地砖、吊灯 ----
                R(0, 0, 1000, 452, wall)
                R(0, 318, 1000, 134, wallLow)
                R(0, 312, 1000, 8, Color.black.opacity(0.5))
                R(0, 0, 1000, 34, Color.black.opacity(0.55))
                // 墙皮剥落
                let patches: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                    (60, 70, 130, 70), (250, 40, 90, 55), (620, 60, 150, 80),
                    (830, 90, 110, 65), (150, 250, 80, 95), (700, 260, 95, 80),
                    (420, 90, 70, 50), (40, 350, 120, 70), (880, 340, 100, 75),
                    (520, 350, 80, 60), (330, 180, 55, 70)
                ]
                for p in patches {
                    E(p.0, p.1, p.2, p.3, plaster.opacity(0.5))
                    E(p.0 + 14, p.1 + 10, p.2 * 0.65, p.3 * 0.65, plaster.opacity(0.55))
                    E(p.0 + 30, p.1 + 18, p.2 * 0.35, p.3 * 0.4, stain.opacity(0.55))
                }
                // 渗水痕与裂缝
                for i in 0..<9 {
                    let wx: CGFloat = 70 + CGFloat(i) * 112
                    Poly([CGPoint(x: wx, y: 30), CGPoint(x: wx + 26, y: 30),
                          CGPoint(x: wx + 16, y: 150 + CGFloat((i * 47) % 130)),
                          CGPoint(x: wx + 6, y: 150 + CGFloat((i * 47) % 130))],
                         stain.opacity(0.45))
                }
                Line(180, 40, 205, 130, Color.black.opacity(0.6), 2)
                Line(205, 130, 185, 210, Color.black.opacity(0.6), 2)
                Line(205, 130, 255, 175, Color.black.opacity(0.5), 1.5)
                Line(790, 36, 765, 140, Color.black.opacity(0.6), 2)
                Line(765, 140, 800, 230, Color.black.opacity(0.55), 2)
                // 地板：棋盘地砖 + 轮印
                R(0, 452, 1000, 148, floorA)
                for i in 0..<10 {
                    if i % 2 == 0 {
                        Poly([CGPoint(x: CGFloat(i) * 100, y: 452), CGPoint(x: CGFloat(i) * 100 + 100, y: 452),
                              CGPoint(x: CGFloat(i) * 108 + 60, y: 600), CGPoint(x: CGFloat(i) * 108 - 40, y: 600)],
                             floorB)
                    }
                    Line(CGFloat(i) * 100, 452, CGFloat(i) * 108 - 40, 600, Color.black.opacity(0.5), 2)
                }
                Line(0, 492, 1000, 492, Color.black.opacity(0.45), 2)
                Line(0, 542, 1000, 542, Color.black.opacity(0.45), 2)
                R(0, 444, 1000, 10, Color.black.opacity(0.65))
                for i in 0..<22 {
                    let tx: CGFloat = CGFloat(i) * 47
                    let ty: CGFloat = 512 + CGFloat((i * 29) % 34) - 17
                    E(tx, ty, 40, 6, Color.black.opacity(0.5))
                    E(tx, ty + 26, 40, 6, Color.black.opacity(0.42))
                }
                // 吊灯
                Line(500, 0, 500, 58, Color.black, 4)
                Poly([CGPoint(x: 452, y: 92), CGPoint(x: 548, y: 92),
                      CGPoint(x: 522, y: 56), CGPoint(x: 478, y: 56)], metalDark)
                if powerOn && !flicker {
                    E(482, 86, 36, 22, Color(red: 1.0, green: 0.86, blue: 0.55))
                    E(330, 60, 340, 210, Color(red: 1.0, green: 0.82, blue: 0.45).opacity(0.13))
                    Poly([CGPoint(x: 462, y: 96), CGPoint(x: 538, y: 96),
                          CGPoint(x: 720, y: 600), CGPoint(x: 280, y: 600)],
                         Color(red: 1.0, green: 0.85, blue: 0.5).opacity(0.06))
                } else if powerOn {
                    E(486, 88, 28, 17, Color(red: 0.7, green: 0.58, blue: 0.35).opacity(0.6))
                } else {
                    E(488, 88, 24, 15, Color(red: 0.25, green: 0.27, blue: 0.28))
                }

                // ---- 各房间布置 ----
                switch room {
                case .ward203:
                    windowDraw(392, 190)
                    bedDraw(110, 300)
                    // 墙上字迹
                    for i in 0..<6 {
                        let ly: CGFloat = 128 + CGFloat(i) * 17
                        Line(120, ly, 120 + 150 - CGFloat((i * 31) % 60), ly + 3,
                             Color(red: 0.30, green: 0.10, blue: 0.10).opacity(0.8), 3)
                    }
                    // 床头柜
                    R(512, 378, 76, 104, woodDark)
                    R(506, 368, 88, 12, wood)
                    SR(522, 392, 56, 34, Color.black.opacity(0.55), 2)
                    SR(522, 434, 56, 38, Color.black.opacity(0.55), 2)
                    E(544, 404, 10, 10, metal)
                    // 输液架
                    Line(452, 210, 452, 492, metalDark, 5)
                    Line(418, 212, 486, 212, metalDark, 5)
                    RR(404, 212, 26, 52, 8, moon.opacity(0.35))
                    Line(417, 264, 400, 380, moon.opacity(0.4), 2)
                    cabinetDraw(682, 138, Color(red: 0.20, green: 0.17, blue: 0.13))
                    doorDraw(880, 104, Color(red: 0.17, green: 0.20, blue: 0.19))
                    // 床底的鞋
                    E(196, 498, 42, 13, Color(red: 0.30, green: 0.14, blue: 0.14))
                    E(244, 502, 42, 13, Color(red: 0.27, green: 0.13, blue: 0.13))

                case .corridorWest:
                    doorDraw(38, 104, Color(red: 0.17, green: 0.20, blue: 0.19))
                    doorDraw(298, 104, Color(red: 0.19, green: 0.18, blue: 0.14))
                    // 公告栏
                    R(448, 128, 116, 96, woodDark)
                    R(456, 136, 100, 80, Color(red: 0.30, green: 0.24, blue: 0.17))
                    for i in 0..<5 {
                        let px: CGFloat = 464 + CGFloat(i % 3) * 32
                        let py: CGFloat = 144 + CGFloat(i / 3) * 38
                        R(px, py, 26, 32, plaster.opacity(0.9))
                        Line(px + 4, py + 9, px + 22, py + 9, Color.black.opacity(0.5), 2)
                        Line(px + 4, py + 17, px + 19, py + 17, Color.black.opacity(0.4), 2)
                    }
                    doorDraw(588, 104, Color(red: 0.14, green: 0.20, blue: 0.18))
                    wheelchairDraw(716, false)
                    doorDraw(900, 92, Color(red: 0.20, green: 0.19, blue: 0.15))
                    // 墙上扶手
                    R(0, 356, 1000, 9, metalDark.opacity(0.8))

                case .nurseStation:
                    windowDraw(700, 150)
                    doorDraw(28, 100, Color(red: 0.19, green: 0.18, blue: 0.14))
                    // 护士台长柜
                    deskDraw(330, 340)
                    R(330, 330, 340, 14, wood)
                    for i in 0..<6 {
                        Line(360 + CGFloat(i) * 56, 330, 360 + CGFloat(i) * 56, 382, metalDark, 4)
                    }
                    // 垂着的电话
                    R(238, 200, 54, 74, metalDark)
                    E(250, 214, 30, 30, Color.black.opacity(0.6))
                    var cord = Path()
                    cord.move(to: CGPoint(x: 265 * sx, y: 274 * sy))
                    cord.addQuadCurve(to: CGPoint(x: 288 * sx, y: 368 * sy),
                                      control: CGPoint(x: 240 * sx, y: 330 * sy))
                    context.stroke(cord, with: .color(Color.black), lineWidth: 3)
                    RR(272, 366, 34, 14, 6, Color.black)
                    // 病历夹与台灯
                    for i in 0..<7 {
                        R(356 + CGFloat(i) * 17, 292, 13, 40,
                          i % 2 == 0 ? Color(red: 0.20, green: 0.28, blue: 0.32) : rust.opacity(0.8))
                    }
                    Line(618, 382, 596, 310, metalDark, 5)
                    Poly([CGPoint(x: 566, y: 318), CGPoint(x: 612, y: 292),
                          CGPoint(x: 630, y: 316), CGPoint(x: 586, y: 340)], metalDark)
                    cabinetDraw(770, 132, Color(red: 0.17, green: 0.20, blue: 0.20))

                case .pharmacy:
                    doorDraw(28, 100, Color(red: 0.14, green: 0.20, blue: 0.18))
                    shelfDraw(196, 250, true)
                    // 冰箱
                    RR(480, 196, 104, 282, 10, Color(red: 0.34, green: 0.37, blue: 0.37))
                    Line(480, 292, 584, 292, Color.black.opacity(0.5), 3)
                    R(568, 240, 7, 40, metalDark)
                    R(568, 306, 7, 52, metalDark)
                    R(500, 222, 44, 52, plaster)
                    Line(506, 236, 538, 236, Color.black.opacity(0.55), 2)
                    Line(506, 248, 534, 248, Color.black.opacity(0.45), 2)
                    Line(506, 260, 538, 260, Color.black.opacity(0.45), 2)
                    E(492, 430, 80, 26, rust.opacity(0.55))
                    // 工具箱
                    RR(612, 438, 104, 48, 6, Color(red: 0.38, green: 0.13, blue: 0.11))
                    R(612, 458, 104, 6, Color.black.opacity(0.5))
                    SR(640, 420, 48, 20, metalDark, 4)
                    E(657, 452, 14, 14, metal)
                    cabinetDraw(792, 140, Color(red: 0.16, green: 0.19, blue: 0.17))

                case .lobby:
                    doorDraw(16, 92, Color(red: 0.20, green: 0.19, blue: 0.15))
                    // 前台
                    deskDraw(150, 180)
                    R(142, 344, 196, 40, woodDark)
                    R(142, 336, 196, 10, wood)
                    // 停摆挂钟 3:17
                    E(452, 52, 96, 96, woodDark)
                    E(462, 62, 76, 76, plaster)
                    for i in 0..<12 {
                        let a: Double = Double(i) * Double.pi / 6.0
                        E(500 + CGFloat(sin(a)) * 31 - 3, 100 - CGFloat(cos(a)) * 31 - 3, 6, 6, Color.black)
                    }
                    Line(500, 100, 522, 92, Color.black, 5)
                    Line(500, 100, 486, 128, Color.black, 4)
                    Line(500, 100, 500, 70, Color(red: 0.55, green: 0.12, blue: 0.12), 2)
                    // 正门双开门 + 链条大锁
                    R(386, 158, 228, 322, woodDark)
                    R(398, 170, 98, 310, Color(red: 0.13, green: 0.17, blue: 0.17))
                    R(504, 170, 98, 310, Color(red: 0.12, green: 0.16, blue: 0.16))
                    for i in 0..<4 {
                        R(412 + CGFloat(i % 2) * 106, 190 + CGFloat(i / 2) * 92, 70, 76,
                          Color(red: 0.10, green: 0.15, blue: 0.19))
                    }
                    Line(398, 330, 602, 372, metal, 5)
                    Line(398, 372, 602, 330, metalDark, 5)
                    for i in 0..<12 {
                        SE(404 + CGFloat(i) * 17, 328 + CGFloat(i) * 3.4, 15, 10, metal, 2.5)
                    }
                    RR(476, 352, 48, 54, 7, Color(red: 0.48, green: 0.38, blue: 0.17))
                    SE(484, 326, 32, 36, metal, 6)
                    E(493, 370, 14, 14, Color.black)
                    R(497, 380, 6, 14, Color.black)
                    // 长椅与枯盆栽
                    R(668, 420, 170, 14, wood)
                    R(668, 362, 170, 12, woodDark)
                    for i in 0..<5 {
                        Line(682 + CGFloat(i) * 36, 374, 682 + CGFloat(i) * 36, 420, woodDark, 6)
                    }
                    Line(684, 434, 684, 486, metalDark, 7)
                    Line(822, 434, 822, 486, metalDark, 7)
                    Poly([CGPoint(x: 856, y: 438), CGPoint(x: 906, y: 438),
                          CGPoint(x: 896, y: 490), CGPoint(x: 866, y: 490)], rust.opacity(0.8))
                    for i in 0..<7 {
                        Line(881, 440, 838 + CGFloat(i) * 15, 360 + CGFloat((i * 23) % 40),
                             Color(red: 0.16, green: 0.14, blue: 0.09), 3)
                    }
                    doorDraw(918, 80, Color(red: 0.19, green: 0.17, blue: 0.14))

                case .corridorEast:
                    doorDraw(20, 92, Color(red: 0.20, green: 0.19, blue: 0.15))
                    doorDraw(232, 96, Color(red: 0.15, green: 0.20, blue: 0.20))
                    doorDraw(432, 96, Color(red: 0.18, green: 0.17, blue: 0.13))
                    if powerOn {
                        E(536, 252, 12, 12, Color(red: 0.2, green: 0.9, blue: 0.35))
                    } else {
                        E(536, 252, 12, 12, Color(red: 0.35, green: 0.10, blue: 0.10))
                    }
                    doorDraw(662, 96, Color(red: 0.22, green: 0.15, blue: 0.10))
                    doorDraw(882, 92, Color(red: 0.16, green: 0.16, blue: 0.15))
                    // 指示牌
                    R(786, 104, 96, 58, metalDark)
                    for i in 0..<3 {
                        Line(798, 122 + CGFloat(i) * 15, 798 + 66 - CGFloat(i * 9), 122 + CGFloat(i) * 15,
                             plaster.opacity(0.8), 4)
                    }
                    // 翻倒的推床
                    Poly([CGPoint(x: 540, y: 500), CGPoint(x: 712, y: 478),
                          CGPoint(x: 720, y: 500), CGPoint(x: 548, y: 524)], metalDark)
                    Poly([CGPoint(x: 552, y: 492), CGPoint(x: 700, y: 472),
                          CGPoint(x: 706, y: 484), CGPoint(x: 560, y: 504)], cloth.opacity(0.8))
                    Line(580, 512, 566, 458, metalDark, 6)
                    Line(688, 496, 700, 444, metalDark, 6)
                    E(554, 442, 24, 24, Color.black)
                    E(688, 428, 24, 24, Color.black)
                    R(0, 356, 1000, 9, metalDark.opacity(0.8))

                case .surgery:
                    doorDraw(28, 100, Color(red: 0.15, green: 0.20, blue: 0.20))
                    // 记录板
                    R(196, 120, 128, 96, Color(red: 0.36, green: 0.38, blue: 0.36))
                    for i in 0..<5 {
                        Line(210, 142 + CGFloat(i) * 14, 210 + 96 - CGFloat((i * 19) % 40),
                             142 + CGFloat(i) * 14, Color.black.opacity(0.55), 3)
                    }
                    E(268, 186, 44, 12, Color(red: 0.20, green: 0.07, blue: 0.07).opacity(0.85))
                    // 无影灯
                    Line(470, 34, 470, 120, metalDark, 7)
                    Line(470, 120, 430, 168, metalDark, 7)
                    E(352, 160, 190, 52, metalDark)
                    E(366, 176, 162, 34, powerOn && !flicker ? Color(red: 0.85, green: 0.92, blue: 0.95) : Color(red: 0.30, green: 0.34, blue: 0.35))
                    for i in 0..<5 {
                        E(384 + CGFloat(i) * 30, 184, 20, 14, Color.black.opacity(0.35))
                    }
                    // 手术台
                    RR(330, 398, 290, 26, 8, Color(red: 0.20, green: 0.28, blue: 0.28))
                    R(330, 424, 290, 10, metalDark)
                    Poly([CGPoint(x: 438, y: 434), CGPoint(x: 512, y: 434),
                          CGPoint(x: 532, y: 492), CGPoint(x: 418, y: 492)], metalDark)
                    R(392, 490, 166, 12, metalDark)
                    for i in 0..<3 {
                        let bx: CGFloat = 380 + CGFloat(i) * 86
                        Poly([CGPoint(x: bx, y: 396), CGPoint(x: bx + 20, y: 396),
                              CGPoint(x: bx + 30, y: 452), CGPoint(x: bx + 8, y: 452)],
                             Color(red: 0.32, green: 0.26, blue: 0.18))
                    }
                    E(430, 404, 130, 15, Color(red: 0.22, green: 0.08, blue: 0.08).opacity(0.7))
                    // 设备箱与麻醉柜
                    RR(636, 412, 92, 76, 6, metalDark)
                    SR(648, 424, 68, 52, Color.black.opacity(0.6), 3)
                    for i in 0..<4 {
                        E(646 + CGFloat(i % 2) * 62, 420 + CGFloat(i / 2) * 56, 9, 9, metal)
                    }
                    shelfDraw(748, 104, true)
                    cabinetDraw(876, 112, Color(red: 0.16, green: 0.20, blue: 0.20))

                case .powerRoom:
                    doorDraw(28, 100, Color(red: 0.16, green: 0.16, blue: 0.15))
                    // 警告牌
                    R(210, 116, 150, 84, Color(red: 0.42, green: 0.34, blue: 0.12))
                    for i in 0..<3 {
                        Line(228, 140 + CGFloat(i) * 18, 228 + 112 - CGFloat(i * 16),
                             140 + CGFloat(i) * 18, Color.black.opacity(0.75), 6)
                    }
                    // 配电箱
                    R(424, 176, 168, 262, metalDark)
                    R(436, 188, 144, 238, Color(red: 0.10, green: 0.11, blue: 0.12))
                    for row in 0..<3 {
                        for col in 0..<4 {
                            let bx: CGFloat = 450 + CGFloat(col) * 34
                            let by: CGFloat = 206 + CGFloat(row) * 46
                            R(bx, by, 24, 34, Color(red: 0.22, green: 0.23, blue: 0.24))
                            R(bx + 9, by + 6, 6, 14, powerOn ? Color(red: 0.2, green: 0.8, blue: 0.3) : Color(red: 0.4, green: 0.12, blue: 0.12))
                        }
                    }
                    if powerOn {
                        RR(478, 356, 60, 20, 9, Color(red: 0.75, green: 0.62, blue: 0.25))
                    } else {
                        SR(478, 356, 60, 20, rust, 3)
                    }
                    Line(592, 200, 650, 170, metalDark, 6)
                    R(640, 150, 16, 46, Color(red: 0.45, green: 0.12, blue: 0.12))
                    // 线缆
                    for i in 0..<6 {
                        var cable = Path()
                        let startX: CGFloat = 450 + CGFloat(i) * 24
                        cable.move(to: CGPoint(x: startX * sx, y: 176 * sy))
                        cable.addQuadCurve(to: CGPoint(x: (360 + CGFloat(i) * 70) * sx, y: 30 * sy),
                                           control: CGPoint(x: (startX - 30) * sx, y: 90 * sy))
                        context.stroke(cable, with: .color(Color.black.opacity(0.85)), lineWidth: 4)
                    }
                    // 发电机与电缆沟
                    RR(664, 372, 150, 108, 10, Color(red: 0.17, green: 0.20, blue: 0.18))
                    E(700, 398, 62, 62, metalDark)
                    E(718, 416, 26, 26, Color.black)
                    for i in 0..<4 {
                        R(776, 392 + CGFloat(i) * 20, 28, 8, Color.black.opacity(0.6))
                    }
                    R(620, 508, 240, 26, Color.black)
                    R(620, 502, 240, 7, rust.opacity(0.8))
                    cabinetDraw(848, 124, Color(red: 0.17, green: 0.17, blue: 0.15))

                case .archive:
                    doorDraw(28, 100, Color(red: 0.18, green: 0.17, blue: 0.13))
                    shelfDraw(176, 230, false)
                    shelfDraw(430, 200, false)
                    // 散落档案与报纸
                    for i in 0..<8 {
                        let px: CGFloat = 470 + CGFloat((i * 43) % 180)
                        let py: CGFloat = 492 + CGFloat((i * 29) % 60)
                        Poly([CGPoint(x: px, y: py), CGPoint(x: px + 52, y: py - 6),
                              CGPoint(x: px + 58, y: py + 8), CGPoint(x: px + 6, y: py + 14)],
                             plaster.opacity(0.75))
                    }
                    deskDraw(612, 150)
                    shelfDraw(800, 180, false)
                    R(782, 140, 20, 340, Color.black.opacity(0.65))

                case .office:
                    windowDraw(612, 150)
                    doorDraw(28, 100, Color(red: 0.22, green: 0.15, blue: 0.10))
                    cabinetDraw(158, 118, Color(red: 0.20, green: 0.13, blue: 0.09))
                    // 锦旗
                    Poly([CGPoint(x: 500, y: 84), CGPoint(x: 574, y: 84), CGPoint(x: 574, y: 226),
                          CGPoint(x: 537, y: 196), CGPoint(x: 500, y: 226)],
                         Color(red: 0.38, green: 0.16, blue: 0.15))
                    for i in 0..<4 {
                        E(526, 104 + CGFloat(i) * 26, 22, 18, Color(red: 0.62, green: 0.52, blue: 0.28).opacity(0.8))
                    }
                    deskDraw(330, 240)
                    // 高背椅
                    RR(416, 268, 82, 128, 18, Color(red: 0.16, green: 0.10, blue: 0.08))
                    R(404, 380, 106, 20, Color(red: 0.13, green: 0.08, blue: 0.06))
                    // 保险柜
                    RR(656, 360, 116, 128, 8, Color(red: 0.13, green: 0.15, blue: 0.16))
                    SR(668, 372, 92, 104, metalDark, 4)
                    E(692, 396, 44, 44, metalDark)
                    SE(698, 402, 32, 32, metal, 4)
                    Line(714, 418, 714, 402, metal, 4)
                    Line(714, 418, 728, 426, metal, 4)
                    R(740, 404, 10, 42, metal)
                    shelfDraw(806, 176, false)
                    // 八音盒微光
                    RR(862, 158, 38, 24, 4, Color(red: 0.45, green: 0.32, blue: 0.16))
                    E(872, 146, 18, 14, Color(red: 0.75, green: 0.62, blue: 0.30).opacity(0.9))
                    // 地毯
                    Poly([CGPoint(x: 300, y: 486), CGPoint(x: 700, y: 486),
                          CGPoint(x: 760, y: 580), CGPoint(x: 240, y: 580)],
                         Color(red: 0.24, green: 0.10, blue: 0.11).opacity(0.85))
                }

                // ---- 追逐者（在房间里时） ----
                if pursuerHere {
                    E(700, 520, 260, 34, Color.black.opacity(0.6))
                    wheelchairDraw(718, true)
                }

                // ---- 主角林晚（28 岁，风衣、长发、手电） ----
                if !hidden {
                    let ink = Color(red: 0.07, green: 0.08, blue: 0.10)
                    let coat = Color(red: 0.13, green: 0.20, blue: 0.22)
                    let skin = Color(red: 0.78, green: 0.66, blue: 0.57)
                    E(442, 538, 150, 24, Color.black.opacity(0.55))
                    if hasFlashlight {
                        Poly([CGPoint(x: 566, y: 362), CGPoint(x: 980, y: 262),
                              CGPoint(x: 980, y: 486)],
                             Color(red: 1.0, green: 0.90, blue: 0.62).opacity(powerOn ? 0.07 : 0.13))
                        E(920, 318, 90, 120, Color(red: 1.0, green: 0.90, blue: 0.62).opacity(0.10))
                    }
                    // 腿与鞋
                    Poly([CGPoint(x: 478, y: 440), CGPoint(x: 502, y: 440),
                          CGPoint(x: 498, y: 548), CGPoint(x: 476, y: 548)], ink)
                    Poly([CGPoint(x: 508, y: 440), CGPoint(x: 532, y: 440),
                          CGPoint(x: 544, y: 548), CGPoint(x: 522, y: 548)], ink.opacity(0.9))
                    E(466, 544, 40, 12, Color.black)
                    E(520, 544, 42, 12, Color.black)
                    // 风衣
                    Poly([CGPoint(x: 470, y: 292), CGPoint(x: 528, y: 288),
                          CGPoint(x: 548, y: 470), CGPoint(x: 512, y: 484),
                          CGPoint(x: 500, y: 400), CGPoint(x: 486, y: 486),
                          CGPoint(x: 452, y: 468)], coat)
                    Poly([CGPoint(x: 486, y: 290), CGPoint(x: 514, y: 290),
                          CGPoint(x: 506, y: 380), CGPoint(x: 494, y: 380)],
                         Color(red: 0.45, green: 0.42, blue: 0.38))
                    R(466, 372, 76, 10, Color.black.opacity(0.55))
                    // 左臂垂着，右臂举手电
                    Line(478, 306, 452, 404, coat, 20)
                    E(444, 400, 16, 24, skin)
                    Line(524, 306, 566, 362, coat, 20)
                    E(558, 354, 17, 17, skin)
                    if hasFlashlight {
                        R(566, 356, 30, 11, metalDark)
                        E(590, 352, 13, 19, Color(red: 1.0, green: 0.92, blue: 0.66))
                    }
                    // 头、长发、围巾
                    E(480, 228, 44, 56, skin)
                    Poly([CGPoint(x: 474, y: 300), CGPoint(x: 470, y: 238),
                          CGPoint(x: 486, y: 214), CGPoint(x: 518, y: 214),
                          CGPoint(x: 532, y: 240), CGPoint(x: 526, y: 312),
                          CGPoint(x: 510, y: 296), CGPoint(x: 514, y: 248),
                          CGPoint(x: 500, y: 232), CGPoint(x: 484, y: 250),
                          CGPoint(x: 488, y: 300)], ink)
                    E(506, 252, 6, 8, Color.black)
                    Line(508, 272, 518, 272, Color(red: 0.45, green: 0.22, blue: 0.20), 3)
                    RR(478, 282, 52, 17, 8, Color(red: 0.42, green: 0.16, blue: 0.15))
                    Poly([CGPoint(x: 484, y: 296), CGPoint(x: 502, y: 296),
                          CGPoint(x: 496, y: 348), CGPoint(x: 480, y: 340)],
                         Color(red: 0.36, green: 0.14, blue: 0.13))
                    // 手腕上的旧发圈
                    SE(446, 392, 15, 15, Color(red: 0.55, green: 0.20, blue: 0.20), 3)
                }

                // ---- 光影：没电更暗、闪烁、躲藏时的黑暗 ----
                if !powerOn {
                    R(0, 0, 1000, 600, Color(red: 0.03, green: 0.05, blue: 0.09).opacity(0.30))
                } else if flicker {
                    R(0, 0, 1000, 600, Color.black.opacity(0.38))
                }
                if hidden {
                    R(0, 0, 1000, 600, Color.black.opacity(0.82))
                    // 柜门缝里透进的一线光
                    Poly([CGPoint(x: 492, y: 40), CGPoint(x: 508, y: 40),
                          CGPoint(x: 540, y: 600), CGPoint(x: 460, y: 600)],
                         Color(red: 0.75, green: 0.78, blue: 0.72).opacity(0.16))
                    if pursuerHere {
                        // 缝外停住的轮子
                        SE(438, 400, 150, 150, Color.black, 10)
                        for i in 0..<6 {
                            let a: Double = Double(i) * Double.pi / 3.0 + 0.4
                            Line(513, 475, 513 + CGFloat(cos(a)) * 70, 475 + CGFloat(sin(a)) * 70,
                                 Color.black, 4)
                        }
                    }
                }

                // ---- 胶片颗粒 ----
                for i in 0..<240 {
                    let gx: CGFloat = CGFloat((i * 137 + 41) % 1000)
                    let gy: CGFloat = CGFloat((i * 89 + 17) % 600)
                    if i % 3 == 0 {
                        R(gx, gy, 2.2, 2.2, Color.white.opacity(0.10))
                    } else {
                        R(gx, gy, 2.2, 2.2, Color.black.opacity(0.16))
                    }
                }
            }
            // 暗角
            RadialGradient(colors: [Color.clear, Color.black.opacity(0.55), Color.black.opacity(0.88)],
                           center: .center, startRadius: 150, endRadius: 560)
                .allowsHitTesting(false)
        }
        .background(Color.black)
    }
}

// MARK: - 界面小部件

enum SheetKind: String, Identifiable {
case inventory
case notes
case map
case help
var id: String { rawValue}
}

struct StatBar: View {
let label: String
let value: Double
let color: Color

var body: some View {
HStack(spacing: 8) {
Text(label)
.font(.system(size: 13, weight:.semibold))
.foregroundColor(Color.white.opacity(0.85))
.frame(width: 36, alignment:.leading)
GeometryReader { geo in
ZStack(alignment:.leading) {
Capsule().fill(Color.white.opacity(0.14))
Capsule().fill(color)
.frame(width: geo.size.width * CGFloat(min(100, max(0, value)) / 100.0))
}
}
.frame(height: 11)
Text("\(Int(value))")
.font(.system(size: 12, weight:.medium, design:.monospaced))
.foregroundColor(Color.white.opacity(0.7))
.frame(width: 30, alignment:.trailing)
}
}
}

struct MenuButton: View {
let title: String
let action: () -> Void

var body: some View {
Button(action: action) {
Text(title)
.font(.system(size: 18, weight:.semibold, design:.serif))
.foregroundColor(Color(red: 0.88, green: 0.85, blue: 0.78))
.frame(maxWidth:.infinity)
.padding(.vertical, 14)
.background(Color.white.opacity(0.08))
.overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.28), lineWidth: 1))
.cornerRadius(10)
}
}
}

struct SmallButton: View {
let title: String
let highlighted: Bool
let action: () -> Void

var body: some View {
Button(action: action) {
Text(title)
.font(.system(size: 14, weight:.semibold))
.foregroundColor(highlighted? Color.black: Color.white.opacity(0.92))
.padding(.horizontal, 14)
.padding(.vertical, 9)
.background(highlighted? Color(red: 0.85, green: 0.72, blue: 0.42): Color.white.opacity(0.12))
.cornerRadius(18)
}
}
}

struct SheetHeader: View {
let title: String
@Environment(\.dismiss) var dismiss

var body: some View {
HStack {
Text(title)
.font(.system(size: 22, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.88, green: 0.85, blue: 0.78))
Spacer()
Button("关闭") { dismiss()}
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
}
}
}

// MARK: - 背包 / 记录 / 地图 / 帮助

struct InventoryView: View {
@ObservedObject var engine: GameEngine

var body: some View {
ScrollView {
VStack(alignment:.leading, spacing: 16) {
SheetHeader(title: "背包")
if engine.inventory.isEmpty {
Text("背包是空的。雨衣口袋里只有一张七年前的探视卡，和一把家门钥匙。")
.foregroundColor(Color.white.opacity(0.7))
}
ForEach(engine.inventory) { item in
VStack(alignment:.leading, spacing: 5) {
Text(item ==.sedative? "\(item.name) × \(engine.sedativeCount)": item.name)
.font(.system(size: 17, weight:.semibold, design:.serif))
.foregroundColor(Color(red: 0.88, green: 0.85, blue: 0.78))
Text(item.detail)
.font(.system(size: 14))
.foregroundColor(Color.white.opacity(0.68))
.fixedSize(horizontal: false, vertical: true)
}
.frame(maxWidth:.infinity, alignment:.leading)
.padding(12)
.background(Color.white.opacity(0.06))
.cornerRadius(10)
}
if engine.sedativeCount > 0 {
MenuButton(title: "吃一片镇静剂（恐慌 -45）") {
engine.useSedative()
}
}
Text("钥匙、保险丝等物品会在合适的地点自动使用，不用手动组合。")
.font(.system(size: 13))
.foregroundColor(Color.white.opacity(0.5))
}
.padding(20)
}
.background(Color(red: 0.05, green: 0.06, blue: 0.07))
}
}

struct NotesView: View {
@ObservedObject var engine: GameEngine

var body: some View {
ScrollView {
VStack(alignment:.leading, spacing: 16) {
SheetHeader(title: "记录 \(engine.notes.count) / \(allNotes.count)")
if engine.notes.isEmpty {
Text("你还没记下任何东西。墙上的字、日志、便签——这栋楼把真相碎成了很多片，散在每个房间里。")
.foregroundColor(Color.white.opacity(0.7))
}
ForEach(engine.collectedNotes()) { note in
VStack(alignment:.leading, spacing: 7) {
Text(note.title)
.font(.system(size: 17, weight:.semibold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text(note.body)
.font(.system(size: 15, design:.serif))
.foregroundColor(Color.white.opacity(0.82))
.fixedSize(horizontal: false, vertical: true)
}
.frame(maxWidth:.infinity, alignment:.leading)
.padding(14)
.background(Color.white.opacity(0.06))
.cornerRadius(10)
}
}
.padding(20)
}
.background(Color(red: 0.05, green: 0.06, blue: 0.07))
}
}

struct RoomBox: View {
let room: RoomID
let isCurrent: Bool
let isVisited: Bool

var body: some View {
Text(isVisited || isCurrent? room.name: "？？？")
.font(.system(size: 12, weight: isCurrent?.bold:.regular))
.foregroundColor(isCurrent? Color.black: Color.white.opacity(isVisited? 0.9: 0.4))
.multilineTextAlignment(.center)
.frame(maxWidth:.infinity)
.padding(.vertical, 12)
.padding(.horizontal, 2)
.background(isCurrent? Color(red: 0.85, green: 0.72, blue: 0.42): Color.white.opacity(0.08))
.overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.white.opacity(0.22), lineWidth: 1))
.cornerRadius(8)
}
}

struct MapView: View {
@ObservedObject var engine: GameEngine

func box(_ room: RoomID) -> some View {
RoomBox(room: room,
isCurrent: engine.room == room,
isVisited: engine.visited.contains(room.rawValue))
}

var body: some View {
ScrollView {
VStack(alignment:.leading, spacing: 14) {
SheetHeader(title: "平面图 · 一层")
Text("金色是你现在的位置。走廊没有躲藏点——听见轮声时，先想好往哪个房间跑。")
.font(.system(size: 13))
.foregroundColor(Color.white.opacity(0.65))
HStack(spacing: 8) {
box(.ward203)
box(.nurseStation)
box(.pharmacy)
}
HStack(spacing: 8) {
box(.corridorWest)
box(.lobby)
box(.corridorEast)
}
HStack(spacing: 8) {
box(.surgery)
box(.archive)
box(.office)
box(.powerRoom)
}
Divider().background(Color.white.opacity(0.2))
ForEach(RoomID.allCases) { room in
HStack {
Text(engine.room == room? "●": "○")
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text(engine.visited.contains(room.rawValue) || engine.room == room? room.name: "尚未到过的地方")
.foregroundColor(Color.white.opacity(0.85))
Spacer()
if engine.room == room {
Text("你在这里")
.font(.system(size: 12))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
}
}
.font(.system(size: 15))
}
Text("躲藏点：203 衣柜/床底、护士站储物柜、药房高柜、大厅前台后、手术室器械柜、配电间工具柜、档案室柜间、办公室衣帽柜。")
.font(.system(size: 13))
.foregroundColor(Color.white.opacity(0.6))
.fixedSize(horizontal: false, vertical: true)
}
.padding(20)
}
.background(Color(red: 0.05, green: 0.06, blue: 0.07))
}
}

struct HelpView: View {
var body: some View {
ScrollView {
VStack(alignment:.leading, spacing: 15) {
SheetHeader(title: "玩法")
Group {
Text("你是谁")
.font(.system(size: 17, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text("林晚，28 岁，自由撰稿人。七年前，姐姐林晓在这家私人疗养院“转院后失联”。今夜你翻窗进来，要找到她的病历和罪证，然后活着出去。一局大约 15 分钟。")
Text("怎么玩")
.font(.system(size: 17, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text("· 点画面上的标签：调查、拿东西、进门、躲藏。\n· 顶部金色小字是当前目标，卡关时看它。\n· 钥匙等物品在对的地方自动使用。\n· 随时点，游戏也会自动存档，标题画面可继续。")
Text("轮声")
.font(.system(size: 17, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text("护工老周还在这栋楼里查房。听见轮椅吱呀声、看到红色警告，说明他八秒后进门。你可以：\n\n· 躲藏——柜子、床底、前台后。躲好别出声，等轮声远了再出来。\n· 逃跑——换房间他会追过来；开着逃能多争取几秒，但消耗体力。走廊没有躲藏点。\n\n和他同处一室又没躲好，几秒就会被抓住，生命大跌。生命归零，就是坏结局。")
Text("恐慌与镇静剂")
.font(.system(size: 17, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text("吓人的东西、逼近的轮声都会推高恐慌。恐慌爆表你会昏厥受伤。躲起来能慢慢平复，镇静剂能立刻压下去——药房和手术室里有，别省着不用。")
Text("结局")
.font(.system(size: 17, weight:.bold, design:.serif))
.foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42))
Text("一共五种结局：被抓住、恐慌崩溃、空手逃出、带真相逃出，以及——把姐姐的八音盒带回 203 之后，再带她回家的真结局。拿到大门钥匙后随时能走，走之前想清楚，你带够了没有。")
Text("建议戴耳机，在暗处玩。声音全部由代码合成，轮声和心跳就是你的预警系统。")
.foregroundColor(Color.white.opacity(0.6))
}
.font(.system(size: 15))
.foregroundColor(Color.white.opacity(0.85))
.fixedSize(horizontal: false, vertical: true)
}
.padding(20)
}
.background(Color(red: 0.05, green: 0.06, blue: 0.07))
}
}

// MARK: - 主界面

struct ContentView: View {
    @StateObject private var engine = GameEngine()
    @State private var sheet: SheetKind? = nil
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.05, blue: 0.06).ignoresSafeArea()
            if engine.phase == .title {
                titleView
            } else if engine.phase == .playing {
                playingView
            } else {
                endingView
            }
        }
        .preferredColorScheme(.dark)
        .onReceive(timer) { _ in
            // 看背包/地图/确认离开时暂停，免得轮声在菜单里把人抓住
            if sheet == nil && !engine.showExitConfirm {
                engine.tick()
            }
        }
        .sheet(item: $sheet) { kind in
            sheetView(kind)
        }
        .alert("打开正门？", isPresented: $engine.showExitConfirm) {
            Button("再看看", role: .cancel) { }
            Button("离开医院") { engine.leaveHospital() }
        } message: {
            Text(exitHint())
        }
    }

    func exitHint() -> String {
        if engine.spiritHelped && engine.has(.truthFile) {
            return "真相在怀里，姐姐也听完了那首曲子。雨好像小了。带她回家吧。"
        }
        if engine.has(.truthFile) {
            return "真相文件在你怀里。可 203 的床单上，那个凹陷还在等。真的就这样走吗？"
        }
        if engine.has(.medicalRecord) {
            return "你找到了姐姐的病历，但保险柜里的罪证还没拿到。现在走，院长大概还能继续睡安稳觉。"
        }
        return "你什么都没找到。现在推开这扇门，姐姐就还要在黑暗里再等很多年。确定要走吗？"
    }

    @ViewBuilder
    func sheetView(_ kind: SheetKind) -> some View {
        if kind == .inventory {
            InventoryView(engine: engine)
        } else if kind == .notes {
            NotesView(engine: engine)
        } else if kind == .map {
            MapView(engine: engine)
        } else {
            HelpView()
        }
    }

    // MARK: 标题画面

    var titleView: some View {
        ScrollView {
            VStack(spacing: 18) {
                ZStack(alignment: .bottom) {
                    RoomArtView(room: .lobby, powerOn: false, flicker: false,
                                pursuerHere: true, hidden: false, hasFlashlight: true)
                        .frame(height: 320)
                    LinearGradient(colors: [Color.clear, Color(red: 0.04, green: 0.05, blue: 0.06)],
                                   startPoint: .center, endPoint: .bottom)
                        .frame(height: 140)
                        .allowsHitTesting(false)
                }
                VStack(spacing: 8) {
                    Text("废 弃 医 院")
                        .font(.system(size: 44, weight: .bold, design: .serif))
                        .foregroundColor(Color(red: 0.88, green: 0.85, blue: 0.78))
                    Text("— 二零三的轮声 —")
                        .font(.system(size: 17, design: .serif))
                        .foregroundColor(Color(red: 0.72, green: 0.30, blue: 0.28))
                    Text("七年前，姐姐在这家疗养院“转院后失联”。\n今夜下雨。林晚翻进了 203 的窗户。\n楼里还有人在查房——坐着轮椅，一圈，一圈。")
                        .font(.system(size: 15, design: .serif))
                        .foregroundColor(Color.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                }
                VStack(spacing: 12) {
                    MenuButton(title: "走 进 雨 夜（新游戏）") {
                        engine.newGame()
                    }
                    if engine.hasSave {
                        MenuButton(title: "继 续 那 一 夜（读档）") {
                            engine.loadGame()
                        }
                    }
                    MenuButton(title: "玩 法") {
                        sheet = .help
                    }
                    MenuButton(title: engine.muted ? "声 音：关" : "声 音：开（建议戴耳机）") {
                        engine.toggleMute()
                    }
                }
                .frame(maxWidth: 420)
                Text("原创 2D 恐怖冒险 · 一层楼 · 约 15 分钟 · 五种结局\n画面与声音全部由代码绘制合成，无任何素材文件")
                    .font(.system(size: 12))
                    .foregroundColor(Color.white.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 18)
        }
    }

    // MARK: 游戏画面

    var playingView: some View {
        ScrollView {
            VStack(spacing: 11) {
                HStack(alignment: .firstTextBaseline) {
                    Text(engine.room.name)
                        .font(.system(size: 24, weight: .bold, design: .serif))
                        .foregroundColor(Color(red: 0.88, green: 0.85, blue: 0.78))
                    if engine.hidden {
                        Text("· 躲藏中")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.55, green: 0.70, blue: 0.75))
                    }
                    Spacer()
                    Text(engine.powerOn ? "有电" : "无电")
                        .font(.system(size: 12))
                        .foregroundColor(engine.powerOn ? Color(red: 0.85, green: 0.72, blue: 0.42) : Color.white.opacity(0.4))
                    Text(engine.timeText())
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.65))
                }
                Text(engine.objective())
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(red: 0.85, green: 0.72, blue: 0.42).opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                if engine.pursuerState == 1 {
                    Text("吱——呀—— 轮声正在逼近，\(max(0, engine.pursuerCountdown)) 秒后他进门！躲起来，或跑！")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color(red: 0.45, green: 0.10, blue: 0.10))
                        .cornerRadius(9)
                } else if engine.pursuerState == 2 {
                    Text(engine.hidden ? "他在房间里。别出声，他在数呼吸……" : "他就在这里！立刻躲藏或逃出这个房间！")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(Color(red: 0.60, green: 0.08, blue: 0.08))
                        .cornerRadius(9)
                }

                // 画面 + 可点热点
                ZStack {
                    RoomArtView(room: engine.room,
                                powerOn: engine.powerOn,
                                flicker: engine.flicker,
                                pursuerHere: engine.pursuerState == 2,
                                hidden: engine.hidden,
                                hasFlashlight: engine.has(.flashlight))
                    GeometryReader { geo in
                        ForEach(engine.hotspots()) { spot in
                            Button {
                                engine.handle(spot.action)
                            } label: {
                                Text(spot.title)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color.white.opacity(0.95))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(Color.black.opacity(0.74)))
                                    .overlay(
                                        Capsule().stroke(
                                            spot.action == "hide" || spot.action == "leaveHide"
                                                ? Color(red: 0.55, green: 0.75, blue: 0.80)
                                                : Color(red: 0.85, green: 0.72, blue: 0.42).opacity(0.85),
                                            lineWidth: 1.2)
                                    )
                            }
                            .position(x: geo.size.width * CGFloat(spot.x),
                                      y: geo.size.height * CGFloat(spot.y))
                        }
                    }
                }
                .frame(height: 372)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.14), lineWidth: 1))

                // 状态条
                VStack(spacing: 6) {
                    StatBar(label: "生命", value: engine.health,
                            color: engine.health > 35 ? Color(red: 0.45, green: 0.65, blue: 0.45) : Color(red: 0.75, green: 0.18, blue: 0.16))
                    StatBar(label: "恐慌", value: engine.panic,
                            color: engine.panic > 65 ? Color(red: 0.80, green: 0.16, blue: 0.14) : Color(red: 0.72, green: 0.45, blue: 0.55))
                    StatBar(label: "体力", value: engine.stamina,
                            color: Color(red: 0.45, green: 0.62, blue: 0.72))
                }
                .padding(12)
                .background(Color.white.opacity(0.05))
                .cornerRadius(10)

                // 叙事文本
                Text(engine.message)
                    .font(.system(size: 16, design: .serif))
                    .foregroundColor(Color(red: 0.87, green: 0.85, blue: 0.80))
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(14)
                    .background(Color.white.opacity(0.07))
                    .cornerRadius(10)

                // 操作按钮
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 9) {
                        SmallButton(title: engine.runMode ? "疾跑：开" : "疾跑：关",
                                    highlighted: engine.runMode) {
                            engine.runMode.toggle()
                            engine.message = engine.runMode
                                ? "你把鞋带系紧。接下来换房间会跑着走，消耗体力，但被追时能多争取几秒。"
                                : "你放慢脚步。慢慢走，体力恢复得快些，脚步也轻些。"
                        }
                        SmallButton(title: "镇静剂 ×\(engine.sedativeCount)",
                                    highlighted: engine.panic > 65 && engine.sedativeCount > 0) {
                            engine.useSedative()
                        }
                        SmallButton(title: "背包", highlighted: false) { sheet = .inventory }
                        SmallButton(title: "记录", highlighted: false) { sheet = .notes }
                        SmallButton(title: "地图", highlighted: false) { sheet = .map }
                        SmallButton(title: "存档", highlighted: false) { engine.saveGame(showMessage: true) }
                        SmallButton(title: "玩法", highlighted: false) { sheet = .help }
                        SmallButton(title: engine.muted ? "声音：关" : "声音：开", highlighted: false) {
                            engine.toggleMute()
                        }
                        SmallButton(title: "回标题", highlighted: false) {
                            engine.saveGame(showMessage: false)
                            engine.backToTitle()
                        }
                    }
                    .padding(.vertical, 2)
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: 结局画面

    var endingView: some View {
        ScrollView {
            VStack(spacing: 18) {
                RoomArtView(room: engine.ending == .trueEnding ? .ward203 : .lobby,
                            powerOn: engine.powerOn,
                            flicker: false,
                            pursuerHere: engine.ending == .caught,
                            hidden: false,
                            hasFlashlight: true)
                    .frame(height: 290)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                if let kind = engine.ending {
                    Text(engine.endingTitle(kind))
                        .font(.system(size: 30, weight: .bold, design: .serif))
                        .foregroundColor(kind == .trueEnding
                                         ? Color(red: 0.88, green: 0.78, blue: 0.50)
                                         : Color(red: 0.88, green: 0.85, blue: 0.78))
                        .multilineTextAlignment(.center)
                    Text(engine.endingBody(kind))
                        .font(.system(size: 16, design: .serif))
                        .foregroundColor(Color.white.opacity(0.86))
                        .lineSpacing(7)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(16)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(12)
                }
                Text("用时 \(engine.timeText()) · 记录 \(engine.notes.count)/\(allNotes.count) · 到过 \(engine.visited.count)/\(RoomID.allCases.count) 个房间 · 被抓住 \(engine.caughtCount) 次")
                    .font(.system(size: 13))
                    .foregroundColor(Color.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                VStack(spacing: 12) {
                    MenuButton(title: "再 走 一 夜") {
                        engine.newGame()
                    }
                    MenuButton(title: "回 标 题") {
                        engine.backToTitle()
                    }
                }
                .frame(maxWidth: 420)
                .padding(.bottom, 26)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }
}
