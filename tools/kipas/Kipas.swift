// Kipas.app: status mode kipas Dell di menu bar. Membaca IORegistry + sysctl; mode kipas diganti lewat layanan kipas-otomatis.
// Mode CPU (IntelHybridCores) ditulis langsung ke sysctl, tanpa root; bertahan sampai colok/cabut charger atau restart.
// Kipas --cetak = tulis isi menu ke terminal.
import AppKit
import IOKit
import IOKit.ps
import notify

let awalan = "local.dell.kipas."
let fileLog = "/Library/Logs/kipas-otomatis.log"
let modes = [(1, "Optimized"), (2, "Cool"), (4, "Quiet"), (8, "Performance")]
// Ikut bahasa utama sistem: Indonesia, selain itu Inggris. Nama mode tetap istilah Dell.
let indonesia = Locale.preferredLanguages.first?.hasPrefix("id") ?? false
func T(_ id: String, _ en: String) -> String { indonesia ? id : en }
func nama(_ m: Int) -> String { modes.first { $0.0 == m }?.1 ?? T("tidak dikenal", "unknown") }

func properti(_ kelas: String, _ kunci: String) -> Any? {
    let s = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(kelas))
    guard s != 0 else { return nil }
    defer { IOObjectRelease(s) }
    return IORegistryEntryCreateCFProperty(s, kunci as CFString, nil, 0)?.takeRetainedValue()
}

// SMCDellDDV tidak memanggil registerService, jadi hanya ketemu lewat penelusuran registry; hasilnya disimpan.
let sensorKipas: io_registry_entry_t = {
    var it: io_iterator_t = 0
    guard IORegistryCreateIterator(kIOMainPortDefault, kIOServicePlane, IOOptionBits(kIORegistryIterateRecursively), &it) == 0 else { return 0 }
    defer { IOObjectRelease(it) }
    while case let e = IOIteratorNext(it), e != 0 {
        if IOObjectConformsTo(e, "SMCDellDDV") != 0 { return e }
        IOObjectRelease(e)
    }
    return 0
}()

let modesCPU: [(Int32, String)] = [(2, T("2: kerja latar lebih cepat", "2: faster background work")), (4, T("4: lebih dingin dan hemat", "4: cooler, saves power"))]
func aturCPU(_ m: Int32) {
    var v = m
    if sysctlbyname("debug.hc_mode", nil, nil, &v, MemoryLayout<Int32>.size) != 0 { NSLog("hc_mode %d gagal: errno %d", m, errno) }
}

var tokenLayanan: Int32 = 0
notify_register_check(awalan + "baca", &tokenLayanan)

struct Status {
    var driver = properti("DellThermalMode", "IOClass") != nil
    var mode = properti("DellThermalMode", "thermal-mode") as? Int ?? 0
    var rpm = (IORegistryEntryCreateCFProperty(sensorKipas, "ddv-fans" as CFString, nil, 0)?.takeRetainedValue() as? [[String: Any]])?.first?["rpm"] as? Int
    var charger: Bool = {
        guard let i = IOPSCopyPowerSourcesInfo()?.takeRetainedValue() else { return false }
        return IOPSGetProvidingPowerSourceType(i)?.takeUnretainedValue() as String? == kIOPSACPowerValue
    }()
    var hc: Int32? = {
        var v: Int32 = 0, n = MemoryLayout<Int32>.size
        return sysctlbyname("debug.hc_mode", &v, &n, nil, 0) == 0 ? v : nil
    }()
    var layanan: Bool = {
        var pid: UInt64 = 0
        notify_get_state(tokenLayanan, &pid)
        return pid > 0 && (kill(pid_t(pid), 0) == 0 || errno == EPERM)
    }()

    var judul: String { !driver ? T("Tidak ada", "None") : mode == 0 ? "?" : nama(mode) }
    var baris: [String] {
        guard driver else { return [T("Driver kipas tidak ter-load", "Fan driver not loaded"), T("Boot dari EFI yang memuat DellThermalMode", "Boot from an EFI that includes DellThermalMode")] }
        let sumber = charger ? "Charger" : T("Baterai", "Battery"), aturan = charger ? 2 : 1
        var b: [String] = []
        if !layanan { b.append(T("Layanan otomatis mati, mode tidak bisa diganti", "Automatic service is off, mode can't be changed")) }
        if mode == 0 { b.append(T("Mode belum dibaca dari firmware", "Mode not read from firmware yet")) }
        else if mode == aturan { b.append(T("\(sumber): \(nama(mode)), sesuai aturan", "\(sumber): \(nama(mode)), as set by rule")) }
        else { b.append(T("\(sumber): \(nama(mode)), aturannya \(nama(aturan))", "\(sumber): \(nama(mode)), rule says \(nama(aturan))")) }
        b.append(rpm.map { T("Kipas: \($0) rpm", "Fan: \($0) rpm") } ?? T("Kipas: rpm tidak terbaca", "Fan: rpm unavailable"))
        b.append(hc.map { T("Mode CPU (hc_mode): \($0)", "CPU mode (hc_mode): \($0)") } ?? T("Mode CPU tidak terbaca", "CPU mode unavailable"))
        b.append(tidurTerakhir())
        return b
    }
}

// Baris log: "2026-12-26 17:36:27 sesudah tidur: tetap Cool 2 -> 0x0"
func tidurTerakhir(_ isi: String? = try? String(contentsOfFile: fileLog, encoding: .utf8)) -> String {
    guard let l = isi?.split(separator: "\n").last(where: { $0.contains(" sesudah tidur: ") }) else { return T("Sesudah tidur: belum ada data", "After sleep: no data yet") }
    let p = l.components(separatedBy: " sesudah tidur: ")
    let hasil = p[1].replacingOccurrences(of: #" \d+ -> 0x[0-9a-f]+$"#, with: "", options: .regularExpression)
    let en = [("gagal membaca mode", "couldn't read mode"), ("tetap ", "still "), ("ter-reset ke ", "reset to "), ("GAGAL kembali ke ", "FAILED to restore "), ("dikembalikan ke ", "restored to ")]
        .reduce(hasil) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    return T("Sesudah tidur", "After sleep") + " (\(p[0].dropFirst(5).dropLast(3))): " + T(hasil, en)
}

final class Aplikasi: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let menu = NSMenu()
    var info: [NSMenuItem] = [], pilihan: [NSMenuItem] = [], pilihanCPU: [NSMenuItem] = []
    var timerMenu: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        item.button?.image = NSImage(systemSymbolName: "fanblades", accessibilityDescription: T("Mode kipas", "Fan mode"))
        item.button?.imagePosition = .imageLeading
        menu.autoenablesItems = false
        menu.delegate = self
        for _ in 0..<5 { let i = NSMenuItem(); info.append(i); menu.addItem(i) }
        menu.addItem(.separator())
        let o = tambah(T("Ikuti aturan charger/baterai", "Follow charger/battery rule"), #selector(ganti)); o.representedObject = "otomatis"; pilihan.append(o)
        menu.addItem(.sectionHeader(title: T("Mode Kipas", "Fan Mode")))
        for (k, n) in modes { let i = tambah(n, #selector(ganti)); i.tag = k; i.representedObject = "\(k)"; pilihan.append(i) }
        menu.addItem(.sectionHeader(title: T("Mode CPU", "CPU Mode")))
        for (k, n) in modesCPU { let i = tambah(n, #selector(gantiCPU)); i.tag = Int(k); pilihanCPU.append(i) }
        menu.addItem(.separator())
        _ = tambah(T("Buka Log", "Open Log"), #selector(bukaLog))
        _ = tambah(T("Keluar", "Quit"), #selector(NSApplication.terminate(_:)), NSApp)
        item.menu = menu
        segarkan()
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.segarkan() }.tolerance = 1
    }
    func tambah(_ t: String, _ a: Selector, _ target: AnyObject? = nil) -> NSMenuItem {
        let i = NSMenuItem(title: t, action: a, keyEquivalent: ""); i.target = target ?? self; menu.addItem(i); return i
    }
    func segarkan() {
        let s = Status(), b = s.baris
        item.button?.title = " " + s.judul
        for (n, i) in info.enumerated() {
            i.isHidden = n >= b.count
            // warna eksplisit: teks status nonaktif bawaan terlalu redup untuk dibaca
            if n < b.count { i.attributedTitle = NSAttributedString(string: b[n], attributes: [.foregroundColor: NSColor.labelColor, .font: NSFont.menuFont(ofSize: 0)]) }
            i.isEnabled = false
        }
        for i in pilihan { i.isEnabled = s.driver && s.layanan; i.state = i.tag != 0 && i.tag == s.mode ? .on : .off }
        for i in pilihanCPU { i.isEnabled = s.hc != nil; i.state = s.hc.map(Int.init) == i.tag ? .on : .off }
    }
    // Menu dibuka = minta layanan membaca firmware, lalu tampilkan hasilnya langsung.
    func menuWillOpen(_ m: NSMenu) {
        notify_post(awalan + "baca")
        segarkan()
        let t = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in self?.segarkan() }
        RunLoop.main.add(t, forMode: .common); timerMenu = t
    }
    func menuDidClose(_ m: NSMenu) { timerMenu?.invalidate() }
    @objc func ganti(_ i: NSMenuItem) {
        let perintah = i.representedObject as! String
        notify_post(awalan + perintah)
        if perintah == "otomatis" { aturCPU(4) } // aturan layanan: 4 di charger maupun baterai
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.segarkan() }
    }
    @objc func gantiCPU(_ i: NSMenuItem) { aturCPU(Int32(i.tag)); segarkan() }
    @objc func bukaLog() { NSWorkspace.shared.open(URL(fileURLWithPath: FileManager.default.fileExists(atPath: fileLog) ? fileLog : "/Library/Logs")) }
}

if CommandLine.arguments.contains("--cetak") {
    precondition(tidurTerakhir("2026-12-26 17:36:27 sesudah tidur: tetap Cool 2 -> 0x0\n") == T("Sesudah tidur (12-26 17:36): tetap Cool", "After sleep (12-26 17:36): still Cool"))
    let s = Status()
    print("[\(s.judul)]"); s.baris.forEach { print($0) }
} else {
    let app = NSApplication.shared, d = Aplikasi()
    app.delegate = d
    app.setActivationPolicy(.accessory)
    app.run()
}
