// sudo kipas-cmd 0|1|2|4|8 : kirim perintah ke DellThermalMode.kext
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <stdio.h>
#include <stdlib.h>
#include <mach/mach_error.h>
int main(int c, char **v) {
	if (c != 2) { fprintf(stderr, "pakai: kipas-cmd 0|1|2|4|8\n"); return 2; }
	int n = atoi(v[1]);
	io_service_t s = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("DellThermalMode"));
	if (!s) { fprintf(stderr, "DellThermalMode belum ter-load\n"); return 1; }
	CFNumberRef num = CFNumberCreate(NULL, kCFNumberIntType, &n);
	kern_return_t r = IORegistryEntrySetCFProperty(s, CFSTR("thermal-cmd"), num);
	printf("thermal-cmd %d -> 0x%x %s\n", n, r, r ? mach_error_string(r) : "ok");
	return r != 0;
}
