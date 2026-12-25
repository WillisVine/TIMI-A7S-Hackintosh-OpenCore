# 硬件验收清单（真机进系统后逐项打勾）

## 显示 / GPU
- [ ] 内屏点亮、分辨率正确，无花屏/黑屏（NootedRed，iGPU `PciRoot(0x1)/Pci(0x8,0x1)/Pci(0x0,0x0)`）
- [ ] 亮度快捷键 + 小太阳（SSDT-PNLF：本机 LCD 在 GP17.VGA_.LCD，_BCL/_BCM 已存在，通常无需 SSDT；如无调节再补 PNLF）
- [ ] 独显 RTX3060 已断（ioreg 里无 NVIDIA framebuffer / 系统报告只有 AMD）
- [ ] Chrome/VSCode 首启动如卡顿，按参考项目关硬件加速

## 音频
- [ ] 扬声器出声（ALC256 layout=11；不响换 3/5/15/16/21/31…）
- [ ] 耳机插拔切换
- [ ] 麦克风录音（AMD Cezanne 数字麦常见需 AuxKC，参考小米项目 enhancements_microphone）

## 输入
- [ ] 键盘全部键（VoodooPS2Keyboard，本机 KBC0=FUJ7401）
- [ ] 触控板多指手势（VoodooI2C+I2CHID，TPD0）
- [ ] 触摸板点按/拖拽；若失灵优先查 GPIO 中断

## 网络
- [ ] Wi-Fi（itlwm + HeliPort，AX200 `8086:2723`；注意 AirportItlwm 与 itlwm 不能同时）
- [ ] 蓝牙（IntelBluetoothFirmware+BlueToolFixup，AX200 BT `8087:0029`）
- [ ] 有线（Realtek 8168，装 Realtek8168 kext 或 USB 网卡）

## 电源 / 电池
- [ ] 菜单栏电量百分比、充放电状态（SMCBatteryManager 直读原生 BAT0）
- [ ] 睡眠唤醒（合盖睡、开盖醒；不睡则加 SSDT-PTSWAK + _PTS/_WAK 改名，参考小米项目）
- [ ] 续航与发热（参考项目反馈 Cezanne 黑苹果偏高功耗，可装 AMD Power Gadget / ryzenadj 调优）

## USB
- [ ] 所有物理口可用、按速度识别（装完用 USBToolBox 重定制替换 USBMap.kext，再关 XhciPortLimit）

## 其它
- [ ] 摄像头（USB，WCAM 在 XHC1.RHUB.PRT3）
- [ ] 读卡器（若有，RealtekCardReader）
- [ ] 序列号/型号正常（关于本机）；**不**用出厂默认三码上 iCloud
