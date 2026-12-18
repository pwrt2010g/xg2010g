# XG2010G QWRT 固件

Gemtek XG2010G（Airoha AN7581）自用 QWRT 定制固件，基于 naoki66 上游 20261203 定制，当前版本 **20261218-ff201fe2**（v14）。

- 下载 / 在线升级：见 [Releases](../../releases)
- 当前固件：`pwrt2010g-XG2010G-20261218-ff201fe2-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`
  - MD5：`90737513346c6d67ed53f5ef2351ca15`
  - SHA256：`08961577b2ef86038c52026505796ed482f7e0d73e3c57334e935eeb7f00381f`
  - 大小：47,985,804 字节（内嵌 hsqs 偏移 5,902,336）

## 特性

- **PPE 硬件加速**：三项加速默认全开（flow offloading / hw offload），PPE `bind_rate=2` pps，含 `flow_stats` 修复（9999-14/15/40 等）与开机清 `PSE_FC_CFG bit22`（9999-49）防 PSE 缓冲区占满
- **每流加速上限（v14）**：最多 **2 层 VLAN + PPPoE** 全 PPE 硬件加速（802.1q / 802.1ad 与 macvlan 叠层，per-flow 3 封装槽）；veth / 0x9100 / 本机发起 / 代理 / 隧道不加速
- **多拨与 VLAN**：三路 PPPoE（pppoe-wan / wan1 / wan2）+ macvlan，支持 1–2 层 802.1q / 802.1ad VLAN 上层
- **超频**：自启页 `ocboot`，共 9 档（原厂 1200 + 超频 1250–1600 MHz，步进 50 MHz），**默认不自启、CPU 默认 1200MHz / performance**（`/etc/airoha-oc.conf`：`OC_MHZ=1200`/`GOVERNOR=performance`/`MAX_FREQ=1200000` + `/etc/airoha-oc.user-off`），BL31 直接重编程 PLL，带温度回落
- **PON 指示灯**：`ponled` 默认模式二 `traffic`（孔A 光信号 / 孔B 跟随流量，`/etc/config/ponled` `mode=traffic`）
- **自建 LuCI 页面**：
  - Airoha SoC Status（帧转发引擎 / PPE 状态）
  - 超频自启（ocboot）
  - PON 指示灯（ponled）
  - 四路 LED 灯效（ledfx）
  - 网口 PHY 复位（phyreset）
  - 在线升级（自建 OTA 页，`config-epoch=3`，升级源为本仓库 `pwrt2010g/xg2010g` 的 GitHub Releases）

## 20261218-ff201fe2 修复记录（保留项与本次变更）

- **修复项（保留不改）**：`ppe_bind_rate=2`（非厂商默认 30；内核模块参数=2、debugfs `ppe0/ppe1 bind_rate=00020002`、summary `bind_rate=00020002` 三处一致）；`flow_stats` 修复（9999-14/15/40 等，现机 `flow_stats: hardware`）；开机清 `PSE_FC_CFG(0x0098) bit22 PSE_PORT6_SHARE_DIS`（9999-49，`airoha_ppe_hw_init()`，防 CDM3/PSE 共享池占满；开机即 `0x00A102EB`）；三项加速默认全开（firewall `flow_offloading=1/hw=1`、`onu-internet offload='1'`、sysctl 6 键=1）；自建页面权限 `luci.naoki66_overview` 755 / `status.js` 644。
- **本版 v14 变更**：flowtable encap 槽 2→3（每流最多 2 层 VLAN + PPPoE）+ `airoha_ppe.c` PON 桥子流 2 层 VLAN/macvlan 支持；重编内核 `#5` + 3 个 netfilter 模块（`nf_flow_table.ko` `43a1ec6d…`、`nf_flow_table_inet.ko` `f5c24e15…`、`nft_flow_offload.ko` `50d10c9c…`）。
- **08:35 重打变更**：仅 `/etc/config/ponled` 默认 `traffic_nosig`→`traffic`（模式二，344B md5 `f18a48686047913e2b6f462c48e93d49`，644）；OC 默认维持 1200/performance 自启关闭；内核/DTB/模块/页面/其余 rootfs 不变；rootfs md5 `a80bb43dd30cc8ee535cbc037b419d04`（sha256 `bfb06805…f281a9`）。
- **实测（08:35 重打版，2026-12-18 15:10 以 `sysupgrade -n` 空白刷入复测）**：空白启动正常；自检 `check-20261218-ff201fe2-on-router.sh` → **PASS=40 FAIL=0**；默认值 ponled `traffic`（模式二）、OC 1200/performance 自启关闭（governor=performance、max_freq=1200000、无 S99airoha-overclock）；保留修复项复核：`flow_stats: hardware`、`PSE_FC_CFG=0x00A102EB`（9999-49 清 bit22；`airoha_ppe_hw_init()` 懒执行于首条 offload，空白启动暂无流时 0x00E102EB、有流即清）、`ppe_bind_rate=2` 三处一致（module=2 / `l2b=2 l3=2` / summary `00020002`）、三项加速默认全开；三拨 `pon0.816` + macvlan 0/1 + PPPoE 三线全部 `[HW_OFFLOAD]`/BND（`VLAN_LAYER=1`/`VPM=1`/`PPPOE=1`，sid `b3ca`/`99bd`/`808a`），IPv4 5T 与 IPv6 5T 双向 BND（IPv6 限速下载 WAN `ib1=2b5158d0`、LAN 回程 `ib1=2b0058d0` packets=15644 bytes=23466014）；2 层 VLAN route 模拟 BND `vlan=816,100 ib1=612258dd`（`VLAN_LAYER=2`/`VPM=2`），2 层 VLAN+macvlan route 模拟 BND `eth=…22:85 vlan=816,100 ib1=612258e4`（`VLAN_LAYER=2`/`VPM=2`）；offload drops 全 0；2 层 VLAN+PPPoE 同时因本 ISP OLT 不响应双标签 PADI 未能在现网建立；测试临时对象全清理、配置 md5 不变。

## 刷机

```sh
sysupgrade -T /tmp/pwrt2010g-XG2010G-20261218-ff201fe2-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
sysupgrade -v /tmp/pwrt2010g-XG2010G-20261218-ff201fe2-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
```

- 版本标识格式 `YYYYMMDD-<6~40位小写hex>`，资产名须匹配 `-YYYYMMDD-hex-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`
- Release 说明中需保留唯一一行 `OTA: config-epoch=3`，并附 `sha256sums-2010.config`
- 刷前请确认 `/rom` 与配置已备份，刷机期间勿断电

## 来源

- 上游：[naoki66/ImmortalWrt-for-Gemtek-brightspeed](https://github.com/naoki66/ImmortalWrt-for-Gemtek-brightspeed)
- 补丁与组件说明详见各 Release 说明及配套 PPE 全套文档
