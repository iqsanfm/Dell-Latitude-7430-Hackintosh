// Daemon root: charger = Cool, baterai = Optimized; CPU hc_mode 4 di keduanya.
// Hanya berpindah saat sumber daya berganti, jadi pilihan manual bertahan sampai colok/cabut berikutnya.
// Sesudah bangun tidur mode dibaca ulang dari firmware; kalau ter-reset, dipasang lagi dan dicatat.
// Kipas.app mengirim notifikasi local.dell.kipas.{baca,otomatis,1,2,4,8}; proses user mana pun bisa, isinya hanya mode sah.
// kipas-otomatis uji = jalan tanpa mengubah apa pun (Ctrl-C untuk berhenti).
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOMessage.h>
#include <IOKit/ps/IOPowerSources.h>
#include <IOKit/ps/IOPSKeys.h>
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <dispatch/dispatch.h>
#include <notify.h>
#include <stdio.h>
#include <string.h>
#include <sys/sysctl.h>
#include <time.h>
#include <unistd.h>

static io_service_t svc;
static int terakhir, uji;
static io_connect_t daya;

static void catat(const char *apa, int nilai, int err) {
	char t[32]; time_t n = time(NULL);
	strftime(t, sizeof t, "%F %T", localtime(&n));
	printf("%s %s %d -> 0x%x\n", t, apa, nilai, err);
	fflush(stdout);
}

static const char *nama(int m) {
	return m == 1 ? "Optimized" : m == 2 ? "Cool" : m == 4 ? "Quiet" : m == 8 ? "Performance" : "tidak dikenal";
}

static kern_return_t kirim(int mode) { // 0 = baca saja
	if (uji) return 0;
	CFNumberRef n = CFNumberCreate(NULL, kCFNumberIntType, &mode);
	kern_return_t r = IORegistryEntrySetCFProperty(svc, CFSTR("thermal-cmd"), n);
	CFRelease(n);
	return r;
}

static int modeTerbaca(void) { // hasil baca/tulis terakhir yang disimpan kext
	int m = 0;
	CFTypeRef v = IORegistryEntryCreateCFProperty(svc, CFSTR("thermal-mode"), NULL, 0);
	if (v) { CFNumberGetValue(v, kCFNumberIntType, &m); CFRelease(v); }
	return m;
}

static void sesudahBangun(void) {
	char t[96];
	int lama = modeTerbaca();
	kern_return_t r = kirim(0);
	int baru = modeTerbaca();
	if (r) snprintf(t, sizeof t, "sesudah tidur: gagal membaca mode");
	else if (baru == lama) snprintf(t, sizeof t, "sesudah tidur: tetap %s", nama(baru));
	else {
		r = kirim(lama);
		snprintf(t, sizeof t, "sesudah tidur: ter-reset ke %s, %s %s", nama(baru), r ? "GAGAL kembali ke" : "dikembalikan ke", nama(lama));
	}
	catat(t, lama, r);
}

static void dayaSistem(void *ctx, io_service_t s, natural_t pesan, void *arg) {
	if (pesan == kIOMessageCanSystemSleep || pesan == kIOMessageSystemWillSleep) IOAllowPowerChange(daya, (long)arg);
	else if (pesan == kIOMessageSystemHasPoweredOn)
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ sesudahBangun(); });
}

static void terapkan(void *ctx) {
	CFTypeRef info = IOPSCopyPowerSourcesInfo();
	if (!info) return;
	CFStringRef s = IOPSGetProvidingPowerSourceType(info);
	int mode = !s ? 0 : CFEqual(s, CFSTR(kIOPSACPowerValue)) ? 2 : 1;
	CFRelease(info);
	if (!mode || mode == terakhir) return;
	kern_return_t r = kirim(mode);
	if (!r) terakhir = mode; // gagal = dicoba lagi di notifikasi berikutnya
	catat(mode == 2 ? "charger: Cool" : "baterai: Optimized", mode, r);
}

int main(int c, char **v) {
	uji = c > 1 && !strcmp(v[1], "uji");
	for (int i = 0; i < 10 && !svc; i++) {
		if (i) sleep(1);
		svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("DellThermalMode"));
	}
	if (!svc) { catat("DellThermalMode tidak ter-load, keluar", 0, 0); return 0; }
	int m = 4;
	if (!uji) {
		catat("hc_power 4,4", 4, sysctlbyname("debug.hc_power", NULL, NULL, "4,4", 4));
		catat("hc_mode", m, sysctlbyname("debug.hc_mode", NULL, NULL, &m, sizeof m));
	}
	terapkan(NULL);
	CFRunLoopSourceRef src = IOPSNotificationCreateRunLoopSource(terapkan, NULL);
	if (!src) return 1;
	CFRunLoopAddSource(CFRunLoopGetCurrent(), src, kCFRunLoopDefaultMode);
	IONotificationPortRef port; io_object_t pemberitahu;
	daya = IORegisterForSystemPower(NULL, &port, dayaSistem, &pemberitahu);
	if (daya) CFRunLoopAddSource(CFRunLoopGetCurrent(), IONotificationPortGetRunLoopSource(port), kCFRunLoopDefaultMode);
	else catat("pemantau tidur gagal didaftarkan", 0, 1);

	int tok;
	dispatch_queue_t q = dispatch_get_main_queue();
	notify_register_dispatch("local.dell.kipas.baca", &tok, q, ^(int t) { kirim(0); });
	notify_set_state(tok, getpid()); // Kipas.app memakai ini untuk tahu layanan hidup
	notify_register_dispatch("local.dell.kipas.otomatis", &tok, q, ^(int t) { terakhir = 0; terapkan(NULL); });
	for (int k = 1; k <= 8; k *= 2) {
		char n[32]; snprintf(n, sizeof n, "local.dell.kipas.%d", k);
		notify_register_dispatch(n, &tok, q, ^(int t) { catat(nama(k), k, kirim(k)); });
	}
	CFRunLoopRun();
	return 1;
}
