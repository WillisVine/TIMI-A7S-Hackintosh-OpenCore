# TIMI A7S (TM2037) macOS 黑苹果 EFI — 安装与验收

目标机型：TIMI A7S / 主板 TM2037 · Ryzen 7 5800H (Cezanne, 8C/16T) · RTX 3060 Laptop · AX200 · Realtek ALC256 · Synaptics I2C-HID 触控板

## 0. 本 EFI 的设计前提（基于本机反编译的 DSDT）
- **原生 EC**：`\_SB.PCI0.LPC0.H_EC`（PNP0C09）已存在 → **不使用** FakeEC（SSDT-EC），否则会冲突。
- **原生电池**：`\_SB.PCI0.LPC0.H_EC.BAT0` 自带 `_BST`/`_BIX` → 由 SMCBatteryManager 直读，**禁用** `_BST/_BIX` 改名。
- **触控板**：`\_SB.I2CD.TPD0` = MSFT0001，挂在 AMD I2C（AMDI0010），走 VoodooI2C + VoodooI2CHID。
- **声卡**：AC256，挂在 GP17（`PciRoot(0x1)/Pci(0x8,0x1)/Pci(0x0,0x6)`），layout=11 起手。
- **独显**：RTX 3060 = `\ _SB.PCI0.GPP0.PEGP`，DSDT 已有 `_PS3`/`_DSM` 断电路径 → SSDT-NoHybGfx 在 Darwin 下断独显，用核显。

## 1. 制作安装 U 盘（在 Windows 上）
1. 下载 macOS 镜像（Sonoma 15.x，推荐先跑稳定版，不要直接上 Tahoe 26）。
2. 用镜像工具写入 U 盘并还原 EFI 分区，把本 `EFI/` **整个**覆盖进 U 盘 EFI 分区根目录。
3. **本 EFI 已自带的二进制**（经 `cdn.gh-proxy.org` 下载并解包，OpenCore 已对官方 SHA256 校验）：
   - `EFI/BOOT/BOOTx64.efi`、`EFI/OC/Drivers/{OpenRuntime,OpenHfsPlus,ResetNvramEntry,ToggleSipEntry,OpenCanopy}.efi`、`EFI/OC/Tools/OpenShell.efi`（OpenCore 1.0.8）
   - `EFI/OC/Kexts/` 共 **23 个 kext**（含二进制）：Lilu 1.7.2, VirtualSMC 1.3.8(+SMCBatteryManager/SMCLightSensor), AppleMCEReporterDisabler, AMDRyzenCPUPowerManagement 0.7.2, SMCAMDProcessor 1.0.1, AmdTscSync 2.0.0, NootedRed 0.8.10, NVMeFix 1.1.3, RestrictEvents 1.1.6, DebugEnhancer 1.1.1, VoodooI2C 2.9.1(+GPIO/Services/Input)+VoodooI2CHID, VoodooPS2Controller 2.3.7(+Keyboard), BrightnessKeys, ECEnabler 1.0.6, itlwm 2.3.0, IntelBluetoothFirmware 2.4.0(+IntelBTPatcher), BlueToolFixup 2.7.2, AppleALC 1.9.8, USBMap(占位,已禁用)
   - **注意 NootedRed 0.8.10 为官方 release**；若首启动花屏，需换参考项目的自编译 master 构建替换 `EFI/OC/Kexts/NootedRed.kext`。
4. 可选：若要用 OpenCanopy 图形菜单，需自行放入 `EFI/OC/Resources/` 主题，把 `Misc>Boot>PickerMode` 改 `External`，并在 config 启用 `OpenCanopy.efi`。当前为 Builtin 文本选择器，无 Resources 也能启动。

## 2. BIOS 设置（开机 F2）
- Secure Boot：**Disabled**
- SATA：AHCI
- 显存 / UMA：默认（NootedRed 读 iGPU）
- 若可关 dGPU：可关；否则由 SSDT-NoHybGfx 在 macOS 内断

## 3. 首次启动
- F12 选 UEFI U 盘进 OpenCore → 选 Install macOS。
- 卡住时看 verbose（已带 `-v`）输出，记录最后几行对照 `docs/ACCEPTANCE.md` 排查。

## 4. 关键待验证项（无法在 Windows 侧静态确定）
- **USBMap 端口**：本 kext 按 DSDT 的 RHUB/PRT 推断，connector 类型可能不精确。装好系统后应跑 **USBToolBox**（或 Hackintool）在真机重新定制，替换 `USBMap.kext`；在此之前建议临时把 config `Kernel>Quirks>XhciPortLimit` 设 true 以便定制，定稿后再关。
- **NootedRed 版本**：RTX3060+Vega 平台强烈建议用参考项目同款自编译 master 构建；官方 release 在部分渲染路径有花屏。
- **触控板中断**：确认 TPD0 的 GpioInt 由 VoodooGPIO 接管；若不动，需为 AMDI0010 选择正确的 VoodooI2C 后端。
- **SMBIOS 唯一性**：已随机生成一套唯一三码；启用 iCloud/iMessage 前建议用 GenSMBIOS 重新生成并按机型校验。
