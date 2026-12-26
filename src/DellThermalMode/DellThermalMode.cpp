// Mode termal Dell (USTT) lewat \_SB.AMW0.WMBA, sama dengan dell-pc di Linux: class 17, select 19.
// Pasif: firmware (SMI) hanya dipanggil saat root mengirim properti "thermal-cmd".
//   0 = baca   1 = Optimized   2 = Cool   4 = Quiet   8 = Performance
#include <IOKit/IOLib.h>
#include <IOKit/IOService.h>
#include <IOKit/IOUserClient.h>
#include <IOKit/acpi/IOACPIPlatformDevice.h>

struct SmbiosCall {
	uint16_t cls, sel;
	uint32_t in[4], out[4];
	uint32_t argAttrib, extLen;
};
static_assert(sizeof(SmbiosCall) == 0x2C, "WMBA menyalin 0x2C byte + extLen");

class DellThermalMode : public IOService {
	OSDeclareDefaultStructors(DellThermalMode)
	IOACPIPlatformDevice *dev {nullptr};
	IOLock *lock {nullptr};

	IOReturn call(uint32_t arg1, uint32_t arg2, uint32_t (&out)[4]) {
		SmbiosCall c {};
		c.cls = 17; c.sel = 19; c.in[0] = arg1; c.in[1] = arg2;
		c.out[0] = 0xFFFFFFFE; // firmware yang tidak menjawab tidak boleh terbaca sebagai sukses (0)
		OSObject *p[3] { OSNumber::withNumber(0ULL, 32), OSNumber::withNumber(1ULL, 32), OSData::withBytes(&c, sizeof c) };
		OSObject *res = nullptr;
		IOReturn r = p[0] && p[1] && p[2] ? dev->evaluateObject("WMBA", &res, p, 3) : kIOReturnNoMemory;
		for (auto o : p) if (o) o->release();
		OSData *d = OSDynamicCast(OSData, res);
		if (r == kIOReturnSuccess && (!d || d->getLength() < sizeof c)) r = kIOReturnUnderrun;
		if (r == kIOReturnSuccess) {
			bcopy(d->getBytesNoCopy(), &c, sizeof c);
			bcopy(c.out, out, sizeof c.out);
			if (c.out[0] != 0) r = kIOReturnUnsupported;
		}
		if (res) res->release();
		return r;
	}
	IOReturn read(uint32_t (&o)[4]) {
		IOReturn r = call(0, 0, o);
		if (r != kIOReturnSuccess) return r;
		setProperty("thermal-supported", o[1] & 0xF, 32);
		setProperty("thermal-mode", o[2] & 0xF, 32);
		setProperty("thermal-raw1", o[1], 32);
		setProperty("thermal-raw2", o[2], 32);
		setProperty("thermal-raw3", o[3], 32);
		return r;
	}
public:
	IOService *probe(IOService *provider, SInt32 *score) override {
		auto d = OSDynamicCast(IOACPIPlatformDevice, provider);
		if (!d || d->validateObject("WMBA") != kIOReturnSuccess) return nullptr;
		return IOService::probe(provider, score);
	}
	bool start(IOService *provider) override {
		if (!IOService::start(provider)) return false;
		dev = OSDynamicCast(IOACPIPlatformDevice, provider);
		lock = IOLockAlloc();
		if (!dev || !lock) { stop(provider); return false; }
		registerService();
		return true;
	}
	void free() override {
		if (lock) IOLockFree(lock);
		IOService::free();
	}
	IOReturn setProperties(OSObject *props) override {
		IOReturn r = IOUserClient::clientHasPrivilege(current_task(), kIOClientPrivilegeAdministrator);
		if (r != kIOReturnSuccess) return r;
		auto dict = OSDynamicCast(OSDictionary, props);
		auto n = dict ? OSDynamicCast(OSNumber, dict->getObject("thermal-cmd")) : nullptr;
		if (!n) return kIOReturnBadArgument;
		const uint32_t mode = n->unsigned32BitValue();
		if (mode != 0 && mode != 1 && mode != 2 && mode != 4 && mode != 8) return kIOReturnBadArgument;
		uint32_t o[4] {};
		IOLockLock(lock);
		r = read(o);
		if (r == kIOReturnSuccess && mode) {
			if (!(o[1] & mode)) r = kIOReturnUnsupported;
			else {
				// byte 1 = mode AAC, dipertahankan (dell-pc: GET bit 19:16 -> SET bit 11:8)
				uint32_t s[4] {};
				r = call(1, mode | (((o[3] >> 16) & 0xF) << 8), s);
				if (r == kIOReturnSuccess) r = read(o);
				if (r == kIOReturnSuccess && (o[2] & 0xF) != mode) r = kIOReturnNotPermitted;
			}
		}
		IOLockUnlock(lock);
		IOLog("DellThermalMode: cmd %u -> 0x%x status %x cap %x mode %x aac %x\n", mode, r, o[0], o[1], o[2], o[3]);
		return r;
	}
};
OSDefineMetaClassAndStructors(DellThermalMode, IOService)
