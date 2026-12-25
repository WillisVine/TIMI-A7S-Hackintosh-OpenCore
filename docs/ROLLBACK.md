# 回退与 Windows 启动保护（TIMI A7S）

本 EFI 仅在**独立安装盘 / U 盘**上运行，全程未改动本机内置磁盘的 Windows EFI 系统分区。若已把 OpenCore 装进内置盘，或需要恢复，按下述步骤回退。

## A. 只做了 U 盘引导（当前默认情况，推荐）
- 无需任何回退。拔掉 U 盘，开机进 BIOS（F2）或启动菜单（F12）选 **Windows Boot Manager** 即可，Windows 完全不受影响。
- 本工作区（`a7s-oc/`）只是配置文件，不接触硬盘引导。

## B. 已把 OpenCore 写入内置盘 EFI 分区
1. 以管理员打开 PowerShell，挂载 ESP：
   ```powershell
   $esp = (Get-Partition -DiskNumber 0 -IsSystem -ErrorAction SilentlyContinue)
   # 或手动：diskpart -> select disk 0 -> select partition <ESP> -> assign letter=Z
   mountvol Z: /s        # 挂载 ESP 到 Z:
   ```
2. 删除自己放进 `/EFI/BOOT`、`/EFI/OC` 的目录，**只删你新增的**，保留 `EFI/Microsoft`、`EFI/Boot/bootmgfw.efi`：
   ```powershell
   Remove-Item -Recurse -Force Z:\EFI\OC -ErrorAction SilentlyContinue
   # 若曾把 BOOTx64 覆盖到 EFI\BOOT\BOOTX64.EFI，请还原为原微软引导名
   ```
3. 恢复 Windows 启动项（若被改）：
   ```powershell
   bcdboot C:\Windows /s Z: /f UEFI
   ```
4. 卸载：`mountvol Z: /d`

## C. 删除 macOS 分区
- 磁盘管理（`diskmgmt.msc`）里删除 macOS 的 APFS 分区；ESP 若被 macOS 重建，按 B 步骤还原微软引导。

## D. BIOS 回到默认
- F2 → 恢复 Secure Boot / 启动顺序默认（Load Optimized Defaults），Windows 会自动重新接管。

## E. NVRAM / boot-args 残留
- OpenCore 启用了 `WriteFlash`，可能在 NVRAM 写 `boot-args`/`csr-active-config`。开机进 OpenCore 工具菜单选 **Reset NVRAM**（`ResetNvramEntry.efi`）清空即可。

## 关键安全说明
- **本 EFI 刻意不含** NullMoth/AMFIPass 等放宽 SIP 的实验性 NVIDIA 驱动，`csr-active-config` 仅设最小值（0x07，调试用）。如需完全恢复 macOS 端 SIP，进 macOS 后 `csrutil enable`。
- 任何时候**不要**删除 `EFI/Microsoft/Boot/bootmgfw.efi`；删了会导致 Windows 无法引导，需 B.3 的 `bcdboot` 重建。
