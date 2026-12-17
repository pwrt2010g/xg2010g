# XG2010G QWRT 固件

Gemtek XG2010G（Airoha AN7581）自用 QWRT 定制固件，基于 naoki66 上游 20261203 定制，当前版本 **20261218-ff201fe1**。

- 下载 / 在线升级：见 [Releases](../../releases)
- 当前固件：`pwrt2010g-XG2010G-20261218-ff201fe1-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`
  - MD5：`888cbe9e471a4850ba178514709e8a41`
  - SHA256：`ac612505c65ede1649a18185e8071e9e48f5060a0bc2f4714e014a64236ba8c8`

## 特性

- **PPE 硬件加速**：三项加速默认全开（flow offloading / hw offload），PPE `bind_rate=2` pps，含 `flow_stats` 修复（9999-49）与开机清 `PSE_FC_CFG bit22` 防 PSE 缓冲区占满
- **多拨与 VLAN**：三路 PPPoE（pppoe-wan / wan1 / wan2）+ macvlan，支持单层 802.1q / 802.1ad VLAN 上层，唯一选线源 `probe-line.sh`
- **超频**：自启页 `ocboot`，共 9 档（原厂 1200 + 超频 1250–1600 MHz，步进 50 MHz，默认 1200 且默认关闭），BL31 直接重编程 PLL，带温度回落
- **自建 LuCI 页面**：
  - Airoha SoC Status（帧转发引擎 / PPE 状态）
  - 超频自启（ocboot）
  - PON 指示灯（ponled）
  - 四路 LED 灯效（ledfx）
  - 网口 PHY 复位（phyreset）
  - 在线升级（自建 OTA 页，`config-epoch=3`，升级源为本仓库 `pwrt2010g/xg2010g` 的 GitHub Releases）

## 刷机

```sh
sysupgrade -T /tmp/pwrt2010g-XG2010G-20261218-ff201fe1-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
sysupgrade -v /tmp/pwrt2010g-XG2010G-20261218-ff201fe1-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
```

- 版本标识格式 `YYYYMMDD-<6~40位小写hex>`，资产名须匹配 `-YYYYMMDD-hex-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`
- Release 说明中需保留唯一一行 `OTA: config-epoch=3`，并附 `sha256sums-2010.config`
- 刷前请确认 `/rom` 与配置已备份，刷机期间勿断电

## 来源

- 上游：[naoki66/ImmortalWrt-for-Gemtek-brightspeed](https://github.com/naoki66/ImmortalWrt-for-Gemtek-brightspeed)
- 补丁与组件说明详见各 Release 说明及配套 PPE 全套文档
