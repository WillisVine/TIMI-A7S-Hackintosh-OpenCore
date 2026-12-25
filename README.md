# TIMI A7S (TM2037) Hackintosh — OpenCore EFI

针对 **TIMI A7S / 主板 TM2037** 定制的 OpenCore 引导配置（黑苹果），以 [ThinkBook 16p-2021-5800H](https://github.com/ChgygLin/thinkbook16p-2021-5800H-EFI) 与 [Xiaomi Pro 15 2021 AMD](https://github.com/iicto/Xiaomi-Pro-15-2021-AMD-Hackintosh) 两个同 CPU 项目为参考，**基于本机反编译的 DSDT 重做**。

> ⚠️ 本项目仅供技术研究交流。macOS 的许可通常限定在 Apple 硬件上使用，在非 Apple 电脑上安装违反 Apple 最终用户许可协议（EULA），并可能影响保修/系统安全。请自行评估风险。

## 硬件

| 组件 | 型号 | macOS 适配 |
|---|---|---|
| CPU | AMD Ryzen 7 5800H (Cezanne, 8C/16T) | AMD_Vanilla 内核补丁 |
| 核显 | Radeon Vega 8 (`1002:1638`) | NootedRed |
| 独显 | NVIDIA RTX 3060 Laptop (`10de:2520`) | SSDT-NoHybGfx 断电，用核显 |
| 无线 | Intel Wi-Fi 6 AX200 (`8086:2723`) | itlwm + IntelBluetoothFirmware |
| 声卡 | Realtek ALC256 | AppleALC, layout 11 |
| 触控板 | Synaptics I2C-HID (MSFT0001) | VoodooI2C + VoodooI2CHID |

## 设计要点（基于本机 DSDT 实测）

- **原生 EC**（`\_SB.PCI0.LPC0.H_EC`, PNP0C09）已存在 → **不使用** FakeEC（SSDT-EC），避免冲突。
- **原生电池**（`BAT0` 自带 `_BST`/`_BIX`）→ 由 SMCBatteryManager 直读，禁用 `_BST/_BIX` 改名。
- **独显路径** `\ _SB.PCI0.GPP0.PEGP` 已有 `_PS3`/`_DSM`，SSDT-NoHybGfx 在 Darwin 下断独显。
- **刻意不含** NullMoth / AMFIPass 等放宽 SIP 的实验性 NVIDIA 驱动。
- **SMBIOS** 为随机生成的唯一值，未复用任何参考机型身份。

## 目录结构

```
a7s-oc/
├── EFI/
│   ├── BOOT/BOOTx64.efi          # OpenCore 1.0.8
│   └── OC/
│       ├── ACPI/                 # SSDT-USBX, SSDT-NoHybGfx, SSDT-XOSI
│       ├── config.plist
│       ├── Drivers/              # OpenRuntime, OpenHfsPlus, ResetNvram, ToggleSip, OpenCanopy
│       ├── Kexts/                # 23 个 kext（含二进制）
│       └── Tools/OpenShell.efi
└── docs/                         # INSTALL / ACCEPTANCE / ROLLBACK
```

## 使用

1. 阅读 `docs/INSTALL.md` 制作安装 U 盘、BIOS 设置。
2. 把 `EFI/` 整目录写入 U 盘 EFI 分区。
3. 开机 F12 选 UEFI U 盘 → 进 OpenCore → 安装 macOS（建议先跑 Sonoma 15.x）。
4. 按 `docs/ACCEPTANCE.md` 逐项验收硬件。
5. 需回退见 `docs/ROLLBACK.md`。

## 已知待真机确认项

- **USB 定制**：USBMap 端口表按 DSDT 推断，已在 config 中禁用并加 MinKernel 护栏。装好系统后用 [USBToolBox](https://github.com/USBToolBox/tool) 重新定制替换。
- **NootedRed 版本**：当前为官方 0.8.10 release；若渲染花屏，换参考项目的自编译 master 构建。
- **触控板中断 / 麦克风 / 睡眠唤醒**：可能需要追加补丁，见 ACCEPTANCE.md。

## 致谢

[acidanthera](https://github.com/acidanthera) · [ChefKissInc](https://github.com/ChefKissInc) · [OpenIntelWireless](https://github.com/OpenIntelWireless) · [VoodooI2C](https://github.com/VoodooI2C) · [trulyspinach](https://github.com/trulyspinach) · ChgygLin · iicto · [Dortania](https://dortania.github.io)
