<!-- SPDX-License-Identifier: CC-BY-SA-4.0 -->
# XG2010G QWRT 固件

Gemtek XG2010G（Airoha AN7581）自用 QWRT 定制固件，基于 naoki66 上游 20261203 定制，当前版本 **20261226-ff201fh5**（v24）。

- 配套仓库：[xg2010g-extras](https://github.com/pwrt2010g/xg2010g-extras)（PPE 补丁全套、自建页面源码、主题、说明书、关键运行件、历史固件、扩展包）

- 下载 / 在线升级：见 [Releases](../../releases)
- 当前固件：`pwrt2010g-XG2010G-20261226-ff201fh5-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`（v24：内核 6.18.67 + PPE/稳定性补丁链 + 现网现状全量打包；发布附件 ASCII 别名 `…-sysupgrade-tuominban.itb`）
  - MD5：`d2039ee152486887f2e791c70c723b9b`
  - SHA256：`371b951fdcf2615681464f15428ad744dc083cfd8313016bed643353116b6308`
  - 大小：192,718,093 字节（内嵌 hsqs 偏移 5,951,488；rootfs 186,765,312 B MD5 `f5dcfdd964958e9334e88e683c3dd72c`）
- 上一版（保留回退）：v23 `20261223-ff201ff2`，49,538,316 字节 MD5 `db18e05380ff0acbc7a7f4b68bdb063d`
- 历史版本：v22 `20261221-ff201ff1`（重打版 49,538,316 B `33b7a39b…`）、v21 `20261221-ff201fe9`（`539d9cb4…`）、v20 `20261221-ff201fe8`（`2cb72a65…`）、v19 `20261220-ff201fe7`（`21854e7e…`）、v18 `20261220-ff201fe6`（`cd1168d7…`）、v17 `20261220-ff201fe5`（`f3782f32…`）、v16 `20261220-ff201fe4`（`ebc5a08d…`）；更早：v15 `20261218-ff201fe3`、v14 `20261218-ff201fe2`、首版 `20261218-ff201fe1`（均见 Releases）

## 20261226-ff201fh5 更新记录（v24）

> **一句话：** v24 = v23 的全部能力 + 内核 6.18.67 新补丁链（PPE/flowtable/VLAN/TRNG/RTL826x/LRO+WRED）+ 一大批“测速重启/自环/断线/重建掉 SSH”类修复 + 把当前机器的三代理全关/超频 1200/看门狗/自建页面/规则库现状整机烘进 rootfs，空白刷入开机即恢复现状。

### 一、比 v23 多了什么（新增）

- **新内核/模块/DTB**：Linux 6.18.67 `#14 SMP Sat Dec 26 08:30:00 UTC 2026`；Image `1b6a16c383e85a813359a018fdd47cb7`、gzip `28ea84d51cfcdcca186ea5d5ad756102`、DTB `3f9a5d6141e8010492a37fd98232a363`；`nf_flow_table.ko 7200600a…`、`nf_flow_table_inet.ko bffe4bc5…`、`nft_flow_offload.ko deccdb5b…`。
- **新内核/PPE 补丁链**：crysister 998/999 去重适配（998-01 flowtable L2 padding、964+999-z FDB 刷新、999-zzc RTL826x、999-zze TRNG 加固、999-zzf LRO 32K + WAN WRED、999-zzb 四网口 QoS 通道映射、999-zzm/zzp、GDM2 PAD_EN、410/413、cpufreq/OPP 等）；**963 双层 VLAN 压栈修复**（`vlan=816,100` / `ib1=6122xxxx`）；**路线 B `l2b_bind_ip`**（LAN→LAN 背靠背 10/10 3.46–3.49 Gbits/sec、TTL 128）；卸载诊断计数 `offload_diag` / `nf_flowtable_diag` 与 `l2_claim_enable` A/B 开关；ff5 的 10G LAN 默认 `mode=2`；ff8 的 GDM2 PSE Port2 IQ 自愈看门狗（默认 mode=3/128/5s/3 次）。
- **rootfs 稳健化（fh4）**：`etc/init.d/dropbear` 增加 `procd_append_param netdev "${ndev}"`；`rpcd` timeout 120→300；新增 `etc/sysctl.d/20-airoha-offload.conf`（`nf_conntrack_tcp_be_liberal=1`）与 `30-airoha-net.conf`（netdev_budget=600 / backlog=8192 / skb_defer_max=512 / rmem·wmem_max=8MB / tcp_notsent_lowat=16384 / tcp_pacing_ca_ratio=200）。
- **新增护航脚本/规则**：`/usr/bin/probe-curl`、`/usr/bin/lib-repull.sh`、`/usr/bin/multiwan-redial-watchdog.sh`（多线断线 120s 判定/600s 冷却/单轮最多重拨 1 条）、`/usr/bin/antiad-project.sh`、`/root/boot-selfheal.sh`、`/root/forensics.sh`、`/etc/nftables.d/97-probe-port-mark.nft`（`socket cgroupv2 probe` 打 `0x4000` 的 early `mangle-5`/late `mangle+2` 两条 output 链）、`dnsmasq_openclash_chnroute{6,}_pass.conf`。
- **新增/补齐自建页面与面板**：运行库观察 `lib-observe`、节点选择 `proxynode`、订阅总控 `subhub`、三代理总控 `swproxy`、关键词黑名单 `blk`、防护观察 `guard-observe`、广告观察 `adblock-observe`，加上原有 `ocboot / ledfx / ponled / wgstat / phyreset / airoha_npu` 全保留；`mwan3` 配置原样保留。
- **现网防护/规则库全量烘入**：三代理（OpenClash/PassWall/HomeProxy）十库与规则集（passwall rules、openclash rule_provider/GeoSite/Country/MMDB/ipset、homeproxy resources、proxy-libs、dnsmasq geo-ads/anti-ad、v2ray geosite）、`task-backup` 防篡改镜像与 `md5sums.txt`（公开版 **555 行**）、`archive-golden.tar.gz`、`hkfilter`、主题包、cron（82 行，新增 `multiwan-redial-wd`）、`rc.local` 启动 `forensics.sh` 与 `boot-selfheal.sh`。
- **启动状态（v24 现状固化）**：三代理默认全关（OC/HP/PW `enabled=0`，OC 保留 `rule/fake-ip-tun/cir1` 配置但不启动；dhcp 走标准 resolvfile）；CPU 超频默认 **1200MHz / performance**（`/etc/airoha-oc.conf`：`OC_MHZ=1200`、`GOVERNOR=performance`、`MAX_FREQ=1200000`），`ocboot` 页面可改。

### 二、比 v23 修了什么（修复）

- **测速/突发流量重启类**：`airoha_ppe_foe_flow_stats_update()` 禁流统计改道（不再把 PPE 卸载流灌到 PSE 端口 6 / CDM3 / NPU）；PSE 缓冲守卫保留 v2.3 健康感知（OQ 空 + WAN ping 双通才判健康，连续不健康才重启；高水位 1 小时低速率才判卡死）。
- **flowtable/卸载状态机**：960 有流改 MTU 清流、962 邻居变更重绑、965 FDB/neighbor 变更清理、966 隐藏工作队列上限修正为 `nf_ft_offload_{add,del,stats}` 1/1/3→默认 `1024/1024/1024`、961 flow 生命周期序列化、986-07 跨 ingress L2 冲突拒绝硬件编程、ff8①② 上游 flowtable unbind 前清硬件流 + FDB move teardown（AP/桥接漫游；路由到桥流实测 `dst_invalid/gc_dst_invalid` 0→2→4 并重卸载）。
- **LAN→LAN 5G 间歇掉速**：fh3 路线 B `l2b_bind_ip`（CPU 上交的 UNB 5T 桥接流用 bridge 模板直接绑 BND），背靠背 10/10 提到 3.46–3.49 Gbits/sec，TTL 保持 128。
- **br-lan 重建后 SSH/LuCI 掉线**：dropbear 加 `procd netdev` 跟踪——`/sbin/ifup lan` 重建 br-lan（ifindex 10→21）后 procd 自动重启 dropbear，SSH 约 16s 恢复。
- **rpcd 慢调用被强杀**：timeout 120→300。
- **offload 流回慢路径被误判 INVALID**：`nf_conntrack_tcp_be_liberal=1`。
- **三代理互杀/自环/竞态（v24 现状护航修复）**：mwan3 出站 OR 标记 `0x100/0x200/0x300` 致 HP `meta mark 16384` 精确匹配失效 → `firewall_post.ut` 改掩码匹配并补 `mark & 0xff == 0xff` 豁免；HP direct-out `routing_mark=255` 自环同法修复；PW LAN 侧 link-local/组播（`ff00::/8`、`fe80::/10`、`224.0.0.0/4`、`255.255.255.255`）漏豁免致 tproxy 自放大 → `nftables.sh` 补齐；HP/PW eBPF shared UDP 改 `socket_assign` + `dns_mode=off` 时 PW 补 DNS 53 redirect；PW `restart` 锁丢更新致 setProbe 不生效 → `luci.proxynode` v6 收敛 worker + `flock -w 300`；OC `start_fail()` 不再 `uci set enable=0` 丢配置，并在建链首行补 `probe-bypass` cgroup return；`mwan3 init` 漂移（`del/add_script_mwan3`）改空操作。
- **多线/光路**：`multiwan-redial-watchdog.sh` 单线断网自动重拨（实测 ifdown→121s 重拨→12s 恢复）；`pon-cycle.sh` v5–v7 删掉 `ip link set pon0 down/up`（修 PON 红灯/卡死），改为滚动逐线、只复位不通线（缺 v4/v6 或国际探针非 ok 才 cycle）。
- **火线探针双通道**：`egress-intl-probe.sh` v8 迁入 `cgroup2/probe`，去掉模式门禁（OC global/cir2/redir-host、HP/PW 反转档都能测）；`probe-curl` + `97-probe-port-mark.nft` 覆盖 OC `nat output`；`PROBE_NO_SETGID=1` 普通 curl 兜底，`fw4-aftercare.sh` 分钟级自愈 `probe-bypass` 与 `probe_port_heal`；`intl-watchdog.sh` v8 真全断连续 3 次依次重拨。
- **OC 订阅/配置**：订阅下载失败不再把配置清空；`china_ip_route=2` 反转 + `proxy_mode=direct` 时 `respect-rules=false`、nameserver 换 223.5.5.5/119.29.29.29、境外域名策略回落 223.5.5.5。

### 三、交付与校验

- **固件**：`pwrt2010g-XG2010G-20261226-ff201fh5-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`（发布附件 ASCII 别名 `…-sysupgrade-tuominban.itb`），192,718,093 B，MD5 `d2039ee152486887f2e791c70c723b9b`，SHA256 `371b951fdcf2615681464f15428ad744dc083cfd8313016bed643353116b6308`；rootfs 186,765,312 B MD5 `f5dcfdd964958e9334e88e683c3dd72c`；FIT `QWRT XG2010G 20261226-ff201fh5 FIT`；fwtool meta version/revision=`20261226-ff201fh5`；`sysupgrade -T` → **Signature check OK**；OTA `config-epoch=3` 不变。
- **开机即用**：空白刷入开机后三代理全关、超频 1200/perf、三拨/mwan3、看门狗/防护/规则库/自建页面就位；首次刷入请修改默认 root 口令并按需填写 PPPoE、代理节点订阅与 IPTV 列表。
- **回退**：v23 `20261223-ff201ff2`（49,538,316 B `db18e053…`）及更早版本见 Releases；`sysupgrade -T` 后 `sysupgrade -n` 刷回，异常走 U-Boot Web（勿点“重建 UBI”）。

## 20261223-ff201ff2 更新记录（v23）

- **基线 = v22 最终重打版（20261221-ff201ff1）**，v22 全部内容保留；唯一功能改动是 `/usr/bin/pse-buffer-guard.sh` 升级为 v2.3（健康感知），另 5 个版本文件改版本串（内核 / 模块 / 配置 / 主题 / 补丁 / 页面全部零改动）。
- **PSE 守卫 v2.3**：`/usr/bin/pse-buffer-guard.sh` 1322 B `6571667b…` → 3456 B `8bdd2208…`（0755）。旧版只看共享池水位（≥90% 连续 3 次≈15 秒即重启），2.5G+1G 双口高并发时 1G 口出口拥塞造成 93–99% 正常排队会被误重启。新版：≥90% 时先查 P6 CDM3 OQ（`0x1fb50168`）为空，且存在 IPv4 默认路由（`ip -4 route show default`，通用）时 WAN ping（223.5.5.5 / 119.29.29.29）通 → 判健康，只累计 `busy`；不健康（OQ 非空，或有默认路由但两个 ping 都失败）连续 3 次→重启。`busy` 连续 720 次（约 1 小时）高水位时测 `/proc/net/dev` 非 lo 接口 `rx` 单向流量：≥500 Mbps 判正常拥塞清零，<500 Mbps 才判卡死重启。无默认路由时不做 ping 判定。5 秒轮询 / 90% 阈值 / 75% 记日志 / 服务方式均不变。
- **版本串 → `20261223-ff201ff2`**（4 文件）：`etc/openwrt_version` `afd3da20…`、`etc/openwrt_release` `3e856f0d…`、`usr/lib/os-release`（含 `etc/os-release` 软链）`0721d400…`、`etc/banner` `acd104bb…`；FIT description 与 fwtool 元数据同步。
- **内核/模块/rootfs**：内核 6.18.60 `#10 SMP Sun Dec 20 20:12:00 UTC 2026`、Image `d6ee7325…`、gzip `0d23ea86…`、dtb `f8a5a3cd…`、`nf_flow_table.ko` `932256a6…` 等与 v22 逐字节相同；rootfs 43,823,104 B MD5 `1137c29275697769577ae039b6d1ba9d` sha256 `9513caab83846a1b21960907792ac8250445f48dde4571a452d4f705ce33ce6f`；与 v22 对比（4044 条清单/软链）仅上述 5 个文件内容不同，无增删、权限/属主一致。
- **ITB**：49,538,316 B MD5 `db18e05380ff0acbc7a7f4b68bdb063d` sha256 `c19c62eedaaa7271a241f96d30f41a97bf1ab0c4aecba996f6de6beb209bd609`；`mkimage -E -B 0x1000` + `fwtool -I`（回读一致），内嵌 rootfs 偏移 5,713,920；`sysupgrade -T` Signature check OK。
- **刷机（2026-12-23）**：`sysupgrade -n` 空白刷入，首次启动默认配置（network 自动生成 642 B、shadow 空密码、oc 1200），随后写入恢复的三拨网络 / PON / root 密码 / 1400 performance 配置并重启；三拨 UP、mwan3 6 online、PLL 1400 MHz；`uci -q delete luci.themes.Design` 清刷后旧键；自检 `check-20261223-ff201ff2-on-router.sh` → **PASS=164 FAIL=0**（v22 原 159 项全保留 + 5 项守卫断言）。
- **PPE 天花板（两条有线 5G 网卡路径）**：三拨 IPv4 5 路并发两路径均 206、BND 三线全覆盖（`ib1=2151xxxx`），IPv6 tuna 路径 A 200 / 41,122,631 B / 2.10 MB/s（`ib1=2b510718` / `2b000718`，IPv6 5T bound 10；路径 B 受二级路由 IPv6 TCP 环境限制）；2 层 VLAN 路由模拟 `ib1=612207b0/be`、2 层 VLAN+macvlan `ib1=612207ca/cb`（`vlan=816,100`、`[HW_OFFLOAD]`、drops 0）；4 流并发 CPU 空闲约 89–90%、HW_OFFLOAD 62–77；`flow_stats: hardware`、`bind_rate=00020002`、`PSE_FC_CFG=0x00A102EB`、`PSE_SHARE_BUF_STA=0x2F20`、WRED 符合、三项加速开关全开、6 个 bridge-nf sysctl=1；测后现场清理、配置 md5 不变、自检 PASS=164 FAIL=0。
- **四口有线 1 分钟暴力测试（40 流/口）**：lan1/en9 接口 rx 2.71 Gbps（curl 2.29 Gbps / 17.71 GB）、lan2/en7 2.80 Gbps（2.32 Gbps / 17.97 GB）、lan3/en6 1.95 Gbps（1.74 Gbps / 13.45 GB）、lan4/en5 0.98 Gbps（0.87 Gbps / 6.76 GB，1G 口跑满）；守卫全程未重启。
- **稳定性长测**（40 流/卡）：四口 1 分钟暴力测试 lan1 2.71 / lan2 2.80 / lan3 1.95 / lan4 0.98 Gbps；30 分钟第 1 组（lan1+lan2，1802 s）累计 1084.2 GB，1 秒合计均值 5.07 Gbps（P10 4.94 / P90 5.18 / CV 0.081），CPU 平均 90.4% idle，HW_OFFLOAD 平均 144，ping 179/179、178/179；30 分钟第 2 组（lan3+lan4，换源 20.04.6 + hf-mirror shard4，1802 s）累计 501.3 GB，合计均值 2.23 Gbps（P10 2.10 / P90 2.36 / CV 0.047），CPU 平均 96.6% idle，HW_OFFLOAD 平均 113，ping 180/180；两组全程 PSE 守卫 `unhealthy=0`、`rebooting=0`，设备 uptime 连续无重启，测后 `PSE_SHARE_BUF_STA=0x2F20`、`P6 OQ=0x00020000`、配置 md5 不变。
- **OTA**：资产名含 `-20261223-ff201ff2-airoha-an7581-gemtek_xg2010g-ubi-`，Release 正文仅一处 `OTA: config-epoch=3`，附件含 `sha256sums-2010.config`；默认完全跟随 v22（qwrt 主题、超频默认 1200/performance、三项加速全开）。v22 设备 OTA 可检测到 v23；v23 设备 == latest 不循环提示。

## 20261221-ff201ff1 更新记录（v22）

- **基线 = v21（20261221-ff201fe9）**，v21 全部内容保留；首版只做 2 处 rpcd ubus 连接泄漏热修 + 5 个版本文件改版本串（内核 / 模块 / 配置 / 补丁 / 主题零改动，与 v21 仅 6 个文件内容差异）；随后同版本串重打，把主题菜单微调 4 个前端文件并入 rootfs（最终 rootfs 与 v21 差异 10 个文件 = 首版 6 + 主题 4，内核 / 模块逐字节相同；4046 条 / 381 软链与 v21 一致）。
- **热修 ① `/usr/share/rpcd/ucode/luci.vantage`**（34,043 B `828bb0cb…` → 34,345 B `2c2a080d…`）：`wireless.call` 每次调用 `connect()` 新建 ubus 连接且从不释放；naoki66 仪表盘前端约 1 次/分钟轮询，14.7 小时漏 993 条把 ubusd 的 1024 fd 打满 → 所有 LuCI 页 `Reference error`、`ubus list` 失败、`/etc/init.d/rpcd stop` 失效（只能 kill 让 procd 拉起）。改为模块级缓存连接（`let vantage_ubus = null;` 首次 `connect()` 后复用）。
- **热修 ② `/usr/share/rpcd/ucode/luci`**（18,307 B `cfae52e1…` → 18,330 B `8ac8e342…`）：`getBuiltinEthernetPorts` 只 `connect()` 没有 `disconnect()`（状态总览端口组件轮询每次 +1 fd），在 `return { result: ports };` 前补 `ubus.disconnect()`。
- **主题菜单微调（重打版进 rootfs）**：仅 `pwrt2010g` / `maofan` 前端菜单——`www/luci-static/resources/menu-naoki66.js` 18,572 B `3e4bce7f…`（隐藏「控制面板」，保留 overview）、`www/luci-static/naoki66/carbon.js` 228,298 B `fcf6754b…`（去「常用/系统/全部设置」分节小字）、`www/luci-static/resources/menu-maofan.js` 3,031 B `9c3639c9…`（隐藏「控制面板」，保留「Maofan 概览」）、`www/luci-static/naoki66/js-version` 16 B `20261221menufix` `c1222dd4…`（缓存刷新）；`qwrt`(design) 未动（`style.js` 仍 `2753590e…`），全局 `menu.d` / `rpcd` / uci 配置不动。
- **版本串 → `20261221-ff201ff1`**（5 文件）：`etc/openwrt_version` 18 B `f33625a0…`、`etc/openwrt_release` 241 B `386294ba…`、`etc/os-release` / `usr/lib/os-release` 766 B `21db052a…`、`etc/banner` 447 B `8ed49c00…`；FIT desc + fwtool meta 同步。
- **内核/模块（与 v21 同一份，未重编）**：Linux 6.18.60 `#10 SMP Sun Dec 20 20:12:00 UTC 2026`，Image 14,088,200 B MD5 `d6ee7325f087baea8c2c87eaa7177517`；`nf_flow_table.ko` 58,952 B `932256a6…`、`nf_flow_table_inet.ko` `c1ce5ba8…`、`nft_flow_offload.ko` `a271ba8f…`；rootfs 43,823,104 B MD5 `ddd7d491ed08c90781ec671931736a41` sha256 `212301def9bb096e700bb3058c62b588defe732a12d002c46198d247ed6d55aa`（重打版：对比首版仅上述 4 个主题文件大小/内容差异）；ITB 49,538,316 B MD5 `33b7a39b03a151d5a00c034d3a1e8d4d` sha256 `523d8126f7bf60c59ae1004244ad4751d415e12f79f322f88f3ec8e06d3b57e0`。
- **实测（2026-12-21 首版 20:33–20:48）**：保留设置 `sysupgrade -v` 上线，刷后 `oc.conf` 恢复 1400、`/etc/config/luci` 带回的 `Design` 旧键已 `uci -q delete luci.themes.Design`；自检 `check-20261221-ff201ff1-on-router.sh` → **PASS=159 FAIL=0**（v21 原 152 项全保留 + 7 项热修/泄漏回归）；rpcd fd 回归 23 → 20× `luci.vantage.wireless` + 10× `luci.getBuiltinEthernetPorts` 后 25（首调 +2 后恒定，不随调用次数增长），ubusd 34；三拨 UP、mwan3 6 online、PON operational；登录页正常无 `Reference error`；dmesg 无 oops/panic/BUG。
- **PPE 天花板复测（有线 + WiFi 双路径）**：三拨真实 IPv4 并发（aliyun×2 huaweicloud×2 tencent×1，限速 3m）5 路全 200、ustc 403 不计 —— 有线新建 5 流 BND sid `1ec0`=3 / `fd43`=1 / `a8b4`=1（该刻有线 WAN BND 11 条 4/3/4，HW_OFFLOAD 27，IPv4 5T bound 42），WiFi 源 .128 的 WAN BND 13 条 7/3/3（HW_OFFLOAD 22，bound 36），drops 12 类全 0；真实 IPv6（tuna 40.9MB）有线 WAN `ib1=2b510398` smac=2 / LAN `2b000398` smac=8（bound 11），WiFi `2b5103b0` / `2b0003b0`（bound 11），无 `smac=0xf`；2 层 VLAN 路由模拟 有线 `ib1=61220370` / WiFi `61220378`（`vlan=816,100`），2 层 VLAN+macvlan 有线 `61220381` / WiFi `61220383`（macvlan 源 MAC → 静态邻居 MAC），均 `[HW_OFFLOAD]`、drops 0；4 流并发（huaweicloud 4×40.94MB）有线 CPU 0% usr / 4% sys / 95% idle（HW 31，bound 48），WiFi 0% / 2% / 97% idle（HW 27，bound 44）；997-A 仍为 v21 同内核/模块（桥接 TTL 64→64 结论不变，本轮路由 VLAN `ib1` 仍 `0x6122xxxx` bit24=1）；测后临时 nft/设备/路由/邻居/conntrack 全清，配置 md5 与测前一致，复跑自检 **PASS=159 FAIL=0**。
- **重打版刷入与复测（23:03–23:15）**：保留设置 `sysupgrade -v` 刷入重打版，4 个主题文件 live+rom 均为新 md5、两处 rpcd 热修保留、配置 md5 不变，自检 **PASS=159 FAIL=0**；PPE 天花板（有线 + WiFi）：三拨 IPv4 并发 5 路全 200、三线 BND 覆盖（有线 HW_OFFLOAD 37 / IPv4 5T 145 bound 59，WiFi HW 37 / 173 bound 70），drops 0；真实 IPv6（tuna 40.9MB）有线 200 / 2,100,961 B/s / 19.48s（WAN `ib1=2b51016d`、LAN `2b00016d`，HW 62，IPv6 5T 41 bound 32）；2 层 VLAN 路由模拟 有线 `ib1=61220180` / WiFi `6122018e`，2 层 VLAN+macvlan 有线 `61220182` / WiFi `61220190`（`[HW_OFFLOAD]`，drops 0）；4 流并发有线 CPU 100% idle（HW 43，bound 71）/ WiFi 97% idle（HW 54，bound 64）；`PSE_FC_CFG=0x00A102EB`、`PSE_SHARE_BUF_STA=0x2F20`、WRED 寄存器符合；WiFi 侧 IPv6 因环境（无全局 IPv6 源）本轮未测。
- **OTA**：资产名含 `-20261221-ff201ff1-airoha-an7581-gemtek_xg2010g-ubi-`，Release 正文仅一处 `OTA: config-epoch=3`，附件含 `sha256sums-2010.config` → v21 设备 OTA 可检测到 v22；v22 设备 == latest 不循环提示。默认完全跟随 v21（主题 qwrt、超频默认 1200/performance）。

## 20261221-ff201fe9 更新记录（v21）

- **基线 = v20（20261221-ff201fe8）**，v20 全部内容保留；新增 997-A、986-03 两组内核补丁（`nf_flow_table.ko` + `Image` 重编）与 qwrt 主题微调；rootfs 与 v20 仅 7 文件差异（4 版本文件、`etc/config/luci`、`www/luci-static/design/js/style.js`、`nf_flow_table.ko`），4046 条 / 381 软链一致。
- **997-A（桥接 TTL 修复）**：`nf_flow_table_ip.c`（IPv4/IPv6）守卫加 `!tuplehash->tuple.bridge_path`；`airoha_ppe.c` 新增 `airoha_ppe_flow_is_bridged()`（meta ingress 与 redirect egress 同 bridge port），桥接流清 `AIROHA_FOE_IB1_BIND_TTL`（bit24）。实测：有线 .100→.249 100 包 ICMP 引用内层 ttl 全 64、PPE `ib1=6000008f`（bit24=0）+ `[HW_OFFLOAD]`；IPv6 hlim 64 `ib1=6a0000e4`；WiFi（经 Archer NAT）.128→lan1→lan4 入 63→出 63（v20 为 62）、`ib1=6000011a`；路由流仍 64→63。
- **986-03（QDMA0 LAN SRAM WRED）**：`airoha_eth.c`/`airoha_regs.h` 写 WRED 配置与概率并置 `TXQ_CNGST_WRED_EN`（bit28）；实测 `0x1fb550a0=0xF00700FA`、`0x1fb55090/94=0x00C398A4`、`0x1fb54080/84=0x260D0502`，WAN `0x1fb570a0` 保持 `0xE00700FA`。
- **主题 qwrt（仅 design，其它主题未动）**：`style.js` 去掉侧栏「常用/管理」分组小字、隐藏「控制面板」（Dashboard 别名菜单项）；`/etc/config/luci` `option Design` → `option qwrt '/luci-static/design'`（保留设置刷入若带回 Design 键：`uci -q delete luci.themes.Design; uci -q commit luci`）。
- **内核/模块**：Linux 6.18.60 `#10 SMP Sun Dec 20 20:12:00 UTC 2026`，Image 14,088,200 B MD5 `d6ee7325f087baea8c2c87eaa7177517`；`nf_flow_table.ko` 58,952 B `932256a6ce815d78b14941f461cbd18a`、`nf_flow_table_inet.ko` 6,744 B `c1ce5ba8419d653889e13f6040c43ab3`、`nft_flow_offload.ko` 8,728 B `a271ba8f65c4f1ad0508ac20d0f38387`；rootfs 43,823,104 B MD5 `9972c4b156ef6d51b88c1571bacc50ad` sha256 `467ccd8e521db7d7b57f185bcaabb609a0abf54df5da4618aa42324fff618be4`；ITB 49,538,316 B MD5 `539d9cb4eae745ccee124b25203219e3` sha256 `63041846cc67cfdbc006ac9df75bae55e7847bfbcf9c8ef4170ee92e242b3b08`。
- **实测（2026-12-21）**：保留设置 `sysupgrade -v` 两次（04:19 首启、04:38 主题更新后二次），`oc.conf` 恢复 1400；自检 `check-20261221-ff201fe9-on-router.sh` → **PASS=152 FAIL=0**（v20 138 项全保留 + 14 新增）；三拨 UP、mwan3 6 online；三拨并发 BND 三线（有线 sid 65fd/88e5/8f07 = 3/5/20，WiFi 4/5/17，HW_OFFLOAD 28/29，drops 全 0）；2 层 VLAN `ib1=612200cc/ce`、2 层 VLAN+macvlan `612200d0/d2`（有线/WiFi，`[HW_OFFLOAD]`）；4 流并发 CPU 97%/93% idle；`flow_stats: hardware`、`PSE_FC_CFG=0x00A102EB`、`PSE_SHARE_BUF_STA=0x00002F20`、`bind_rate=00020002`、`ppe_bind_rate=2`、RNG `1faa1000.rng`、entropy 256。

## 20261221-ff201fe8 更新记录（v20）

- **基线 = v19（20261220-ff201fe7）**，纯内核增量 + 2 个 netfilter 模块重编，用户态/主题/97 个升级包/配置零删减（rootfs 4046 条仅 6 个文件变化）。
- **7 组内核补丁**：997（bridge flowtable 不减 TTL/hop_limit，`nf_flow_table_ip.c`；**实测更正：现固件仅 inet flowtable，该判断恒真、对 inet ft 桥接卸载流无效，桥接 TTL 仍 64→63，修复待 v21**）、9999-33（NAT 流 route iif 改 `LOOPBACK_IFINDEX`，`nf_flow_table_path.c`）、984（散列 RX 多 frag 复用首 frag `skb->dev`）、920-hwrng（TRNG 初始化改 DRBG；现机 `rng_current=1faa1000.rng`，v18/v19 偶发 AP test fail 不再出现）、985-MTU（出口 MTU 写全 `num_ppe` 个 PPE）、980 合并（WAN_MTU1 同步、IPv6 subflow 保留 PPPOE_ID、非 BRIDGE 不建 L2 流、IPv6 route≥3T 不读 stats）、9999-23 裁剪（`br_device.c` 拒 `BR_FDB_LOCAL` + subflow 拒 `egress==skb->dev`，不取 VLAN early-return 以保留 2 层 VLAN 加速）。
- **内核/模块**：Linux 6.18.60 `#9 SMP Sun Dec 20 17:53:00 UTC 2026`，Image 14,088,200 B MD5 `71bb26b8ab3d5e39dbf4289af890f65a`；`nf_flow_table.ko` 58,888 B `253d11645fb98fc47e0c98638cd7ec53`、`nf_flow_table_inet.ko` 6,744 B `c1ce5ba8419d653889e13f6040c43ab3`（`nft_flow_offload.ko` 仍 `a271ba8f…`）；rootfs 43,823,104 B MD5 `1fd6ea56ca891c6baab77b9b1d2146d0` sha256 `ad1d9575…`；ITB 49,538,316 B MD5 `2cb72a6570bc67e0eb4602317ebc52fc` sha256 `4d5e02e3ef9ba84ba06b2c8ee2e7e01ea19e47529c3b737aff958a9f48061c83`。
- **实测（2026-12-21）**：保留设置 `sysupgrade -v` 上线 fe8 / 内核 #9，`oc.conf` 恢复 1400；自检 `check-20261221-ff201fe8-on-router.sh` → **PASS=138 FAIL=0**；三拨 UP、mwan3 6 online；PPE 实测三拨 IPv4 5T BND 三线（sid c667/7037/4b21 覆盖三 IP）、2 层 VLAN `ib1=612206cf`、2 层 VLAN+macvlan `ib1=612206d1`（均 `[HW_OFFLOAD]`）、drops 全 0、`flow_stats: hardware`、`PSE_FC_CFG=0x00A102EB`、`bind_rate=00020002`；真实 4 流转发 CPU 占用约 3%。IPv6 5T 真机补测通过（02:39，tuna 200，40,930,494 B；双向 BND WAN ib1=0x2b510881 smac=7 vlan=816,0 / LAN ib1=0x2b000881 smac=8，conntrack [HW_OFFLOAD]，drops 0）。

## 20261220-ff201fe7 更新记录（v19）

- **基线 = v18（20261220-ff201fe6）**，内核 8 补丁（982-01 LAN QDMA 动态拥塞 / 982-02 WAN QDMA / 983 RXCSUM 开关 / 977 mt7530 MD5 PHY reset / 992 TX NAPI 完成重试 / 993 L2B 重排序修复 / 9999-28 debugfs seq_file / 979 补缺）+ 97 个 apk 升级（395→399，kernel/kmod/mwan3 钉住；两 Airoha 固件包二进制不变）+ maofan 主题 v1.3.1（默认主题仍 design；maofan 改为独立菜单「Maofan 概览」，默认落地页恢复 `admin/status/overview`）。
- **内核/模块**：Linux 6.18.60 `#8 SMP Sun Dec 20 15:49:07 UTC 2026`，Image 14,088,200 B MD5 `5ff9b8a2e3989cb8ba8d33b8c05890d1`；`nf_flow_table.ko` `43a1ec6d…`、`nf_flow_table_inet.ko` `f5c24e15…`、`nft_flow_offload.ko` `a271ba8f…`；rootfs 43,823,104 B MD5 `2ee1177b060c9ded1cce5d113fb458f9`；ITB 49,538,316 B MD5 `21854e7e5ba8af7b1b5f80bc1d514d1c` sha256 `6419f3cd4ec203e0e2d7169cd1c9f5c25ea1dabee3a4561403ead65f51dab699`。
- **修复**：busybox 1.38.0-r7 缺 devmem → `/sbin/devmem` 用 r5 副本；tar/ip alternatives 恢复 GNU tar / ip-full；maofan 菜单不再占用 `admin/dashboard`，绿主题 design 与 v18 逐字节一致。
- **实测**：保留设置刷入，自检 `check-20261220-ff201fe7-on-router.sh` → **PASS=138 FAIL=0**；三拨/mwan3 6 online；PPE 三拨 IPv4 BND 三线、2 层 VLAN `612200fe`、VLAN+macvlan `61220105`、drops 0。

## 20261220-ff201fe6 更新记录（v18）

- **基线 = v17（20261220-ff201fe5）**，内核 5 补丁：971（flowtable 只记本方向 DSCP）、9999-27（非 ESTABLISHED 拒 offload）、330（GDM netdev `device_set_node`）、986-02（重绑流提交前重置 `BIND_STATE=BIND`）、9999-31（remove_flow 陈旧 L4 槽 guard）；`nft_flow_offload.ko` 重编 8,728 B `a271ba8f65c4f1ad0508ac20d0f38387`。
- **内核/rootfs/ITB**：Linux 6.18.60 `#7 SMP Sun Dec 20 13:47:28 UTC 2026`，Image 14,088,200 B MD5 `d1818e9e1cad6b136829b579025e59e8`；rootfs 43,208,704 B MD5 `b65d2cd9901fca28a85129d19dc9350b`；ITB 48,923,916 B MD5 `cd1168d7a3cdd1ef1109b57ed57ae822` sha256 `f736df5199fabed0811ffc55b9e8be4e67f04d5736dffda0bd02beb93aef6c11`。
- **实测**：保留设置刷入，自检 `check-20261220-ff201fe6-on-router.sh` → **PASS=94 FAIL=0**；三拨/mwan3 6 online；PPE IPv4/IPv6 5T bound 增长、drops 0。

## 20261220-ff201fe5 更新记录（v17）

- **基线 = v16（20261220-ff201fe4）**，严格做增量，v16 全部内容（内核/驱动/模块/补丁/页面/默认值/rootfs 3882 条）一项不少、0 删除；v17 只加三件事：
- **rootfs 预装 iStore 0.2.1-r1 整套（19 个 apk 包，376 → 395；`/etc/apk/world` 376 → 382 行）**：显式 6 包（`luci-app-store`、`luci-lib-taskd`、`luci-lib-xterm`、`mount-utils`、`script-utils`、`coreutils-stty`）+ 自动依赖 13 包（`taskd`、`tar`、`xz`、`xz-utils`、`bzip2`、`libzstd`、`liblzma`、`libbz2-1.0`、`libacl`、`libattr`、`libblkid1`、`libmount1`、`libsmartcols1`）。入口与文件：`/bin/is-opkg`（17,232B `9e991fbb`）、`luci/controller/store.lua`（`ff058968`，一级菜单 iStore）、`tasks-lib.lua`/`model/tasks.lua`/`view/{store,tasks,xterm}/*`/`i18n`、`/usr/libexec/istore/*`、`/www/luci-static/{istore,resources/tasks,resources/xterm}/*`、`/etc/init.d/{istore,tasks}` + `S45istore`/`S49tasks`、`/etc/config/istore`（`super_arch=aarch64` / `hide_docker=1`）、`istore.pem`、`compat.list`、`/lib/apk/db/installed` 395 包（394,908B `5ce5c5b7`）、`scripts.tar.gz` 38,117B `f71ba85d`。GNU 工具替换 BusyBox 入口：`/bin/tar -> /usr/libexec/tar-gnu`（`69ab393c`）、`/bin/bzip2 -> ../usr/bin/bzip2`、`/bin/stty -> /usr/libexec/stty-coreutils`、`/usr/bin/{xz,lzma,unxz,lzcat,xzcat,unlzma} -> /usr/libexec/xz-lzmautils`（`c28e1ad9`）、`mount/umount/findmnt/mountpoint/script/scriptreplay` 及 lib{acl,attr,blkid,bz2,lzma,mount,smartcols,zstd}（`liblzma.so.5.8.5` `138cf1df`）。空白刷入后开机即有 iStore，无需联网再装；`/etc/.app_store.id` 运行期自动生成。
- **design 主题 3 件更新**：`www/luci-static/design/css/style.css` 82,077B `3cd6932d60c9d08553558421e61614f9`、`compat-openwrt23.css` 9,413B `cda2d511a2250b08feaebb623c1330bb`、`js/style.js` 4,176B `899968c10513898518499bc48283c880`（面包屑＋侧栏分组、主题绿按钮、iStore 卡片文字居中等）。
- **版本标识 → `20261220-ff201fe5`**：4 文件（`openwrt_version` 18B `f31bf695`、`openwrt_release` 241B `918221a8`、`usr/lib/os-release` 766B `f14868a1`、`banner` 447B `33c5ee4a`）+ FIT desc + fwtool meta；OTA `config-epoch=3` 不变。内核与 v15/v16 逐字节相同（Linux 6.18.60 `#6 SMP Fri Dec 18 11:30:48 UTC 2026`，`Image-v15.bin` `a271971c…`、`kernel-v15.gz` `661817d3…`、DTB `f8a5a3cd…`）。
- **rootfs**：43,208,704B md5 `f8b1d4db5f316235f9e71dddd375c027` sha256 `2a767a7a5c5ce38892b3b0785fb04e3fabb3ddb7510a5c8f128420ae18887fbb`；`unsquashfs4 -ll` 3882 → 3991 条（+109：+10 目录、+78 文件、+21 符号链接；替换既有 12 条：design 3、`/bin/tar` 链接、`arch`、`world`、`installed`、`scripts.tar.gz`、4 个版本文件；0 删除）。
- **itb**：48,923,916B（755）md5 `f3782f32e4cb1a8beb10a8151cf15fb0` sha256 `18376fdeb6c899b2bc45f95d0e260deb4126904d37607741e0e2ad98968d3b58`；FIT crc32 kernel `9658cb55` / dtb `5aa7b94a` / rootfs `38fce32b`（rootfs sha1 `c97f2824…`）。
- **验证与实测（2026-12-20）**：内嵌 kernel/dtb/rootfs 逐字节一致；`fwtool -i` 元数据一致；现机 fe4 上 `sysupgrade -T` → **Signature check OK**。**已保留设置刷入现机**（17:38 `sysupgrade -v`，17:44 上线运行 `20261220-ff201fe5`）：`/rom` design 3 件/iStore 文件/版本标识与构建一致；`/etc/config/{pon,network}` 保留，三拨 UP（三拨公网 IPv4 已脱敏，含 IPv6）、mwan3 6 online、PON operational `epon-10g-10g`；`/etc/airoha-oc.conf` 刷后被重置 1200/performance，已从刷前快照恢复 1400/performance/1200000（`5d2de23f`，PLL 1400MHz）。自检 `check-20261220-ff201fe5-on-router.sh`（95 个判定点）→ **RESULT: PASS=94 FAIL=0**（1 项 INFO 不计失败）。
- 1215 备份同步增量：iStore 非个人设置 54 文件入基线（363 → 417 条）、54 份副本（492 → 546）、design 3 文件同步、说明书 v13、14 个 tar 成员级增量（未改成员逐字节保留；按确认替换旧 `liblzma.so.5.8.4`/旧 xz 为 5.8.5/新 xz-lzmautils）。

## 20261220-ff201fe4 更新记录（v16）

- **基线 = v15（20261218-ff201fe3）**，严格在其上只改 8 个文件；内核/驱动/模块/补丁/默认值/页面全部沿用 v15，一项不删。
- **NPU 状态页 `www/luci-static/resources/view/airoha_npu/status.js` 更新为 `de4ae9964c43c144bb2735443988dcca`（29,418B，644）**：新增「硬件加速连接占比」行（`wb-npu-hwconn`，`(ct_tcp_hw+ct_udp_hw)/(ct_tcp+ct_udp)×100%`，悬停显示 TCP/UDP 分项，1s 轮询）；原「硬件加速包数占比」行（`wb-npu-pkts`）保留不动（v15 rootfs 内旧版为 28,668B `4fa3d644…`）。
- **完整时区名显示**：状态页与系统设置页本地时间改用 `wbClockFmt()`（`status/include/10_system.js` `c11418a3…`、`system.js` `ed99ce2d…`），勾选「完整时区名」显示 `2026年12月20日 02:14:55 中国标准时间 (Asia/Shanghai, GMT+8)`，取消则 `... GMT+8`；`etc/uci-defaults/99-default-settings-chinese` 空白启动默认写 `CST-8 / Asia/Shanghai / clock_timestyle=1`。
- **版本标识 → 20261220-ff201fe4**：`etc/openwrt_version` 18B `f858fbc7…`、`etc/openwrt_release` 241B `77595d11…`、`usr/lib/os-release` 766B `6dd85834…`（`etc/os-release` 符号链接）、`etc/banner` 447B `b12c3948…`；FIT desc / fwtool meta 同步 fe4；OTA `config-epoch=3` 不变。
- **内核与 v15 逐字节相同（未重编）**：Linux 6.18.60 `#6 SMP Fri Dec 18 11:30:48 UTC 2026`；`Image-v15.bin` 14,088,200B `a271971c7dcf64e0ee33dcafe50d476d`；`kernel-v15.gz` 5,674,821B `661817d3368d365d47f23cb77258afff`；DTB 32,482B `f8a5a3cd…`；v15 的 `airoha_ppe_foe_flow_stats_update()` 禁流统计改道修复、清 bit22、`pse-buffer-guard.sh`（S99/K10）、NPU 八核心页四件套（`a15f140a`/`4b07ae61`/`9f15de8e`/`5f06776d`）、2 层 VLAN+macvlan+PPPoE、3 模块、LED、ponled 默认 traffic、超频自启默认 1200/performance、三项加速默认全开、bind_rate=2 全部保留。
- **rootfs**：42,086,400B md5 `c034ccaf54f9fc92e361e83b7c9f8391` sha256 `db3f539664566e228c3cf80193c1b54068f39ef04ce6463b0dcfff6b7684cd03`（3884 条；与 v15 差异 8 文件：status.js + 4 版本文件 + 2 时区显示 JS + uci-defaults）；itb 47,801,484B md5 `ebc5a08d73b7e9418aa5c7946d666f10` sha256 `4e81ef10c63e7cf4e7457f52efe7a2fb4d11939a29d090d91773a572b580c038`；FIT crc32 kernel `9658cb55` / dtb `5aa7b94a` / rootfs `39579589`（rootfs sha1 `cca63fedce11f5982a7c406b4ed23799b27a02d6`）。
- **验证与实测（2026-12-20）**：内嵌 kernel/rootfs 逐字节一致；`fwtool -i` 元数据 cmp 一致；`sysupgrade -T` → **Signature check OK**。**已 `sysupgrade -n` 空白刷入现机**（02:30 起约 16 分钟上线，运行 `20261220-ff201fe4`）：`/rom` 关键文件 md5 与构建一致，`uci show system` → `timezone=CST-8 / zonename=Asia/Shanghai / clock_timestyle=1`，自检 `check-20261220-ff201fe4-on-router.sh`（67 项）→ **RESULT: PASS=65 FAIL=0**（2 项 INFO 提示不计失败）；导入原 `pon`/`network` 后三拨全 UP（三拨公网 IPv4 已脱敏，含 IPv6）、mwan3 6 online、PON `epon-10g-10g` registered（LLID 23，ponledd 绿灯）、PSE guard 在跑、PLL 已恢复 1400MHz / 64°C。

## 20261218-ff201fe3 修复记录（v15）

- **修复「测速/突发流量一分钟内重启」**：内核 `airoha_ppe_foe_flow_stats_update()` 在 `if (!npu->stats) return;` 后直接 return——不再把已 PPE 硬件卸载的流转发到 PSE 端口 6（CDM3 → NPU core5）做每流统计。根因：NPU fw 1456.62 core5 在突发流量下卡在 `0x8400b0fa–0x8400b114` 不回收队列，P6 OQ 灌满 PSE 共享池（12,032–12,040 / 12,064 页）→ 所有加速流堵死 → `pse-buffer-guard.sh` 重启。**PPE 硬件转发始终保留**（`flow_offloading=1/1`、conntrack 仍 `[HW_OFFLOAD]`），未关 hw offload、未退软件加速、未改 NBQ 换核。
- **新增「NPU 八核心」融合页**（`状态 → NPU 八核心`，order 16，只读监控）：`usr/libexec/rpcd/luci.airoha_npu`（56,886B `a15f140a…`，+`getNpuCores`）、`acl.d/luci-app-airoha-npu.json`（500B `4b07ae61…`）、`menu.d/luci-app-npu-cores.json`（209B `9f15de8e…`）、`view/airoha_npu/cores.js`（18,871B `5f06776d…`）；本机 fw1456.62 仅只读，控制按钮保留并提示不支持。
- **内核与镜像**：Linux 6.18.60 `#6 SMP Fri Dec 18 11:30:48 UTC 2026`（Image 14,088,200B md5 `a271971c7dcf64e0ee33dcafe50d476d`；zopfli `kernel-v15.gz` 5,674,821B `661817d3368d365d47f23cb77258afff`）；rootfs 42,086,400B `4f278b0d62424c60dde4ca1f74fd0d21`（3884 条）；itb 47,801,484B（hsqs@5,713,920）；其余模块/默认值/LED/ponled/超频与 v14 逐字节相同（`nf_flow_table.ko` `43a1ec6d…`、`nf_flow_table_inet.ko` `f5c24e15…`、`nft_flow_offload.ko` `50d10c9c…`、`macvlan.ko` `164fa58e…`、`air_en8811h.ko` `3f8f47de…`、`en7581_npu_rv32.bin` `3570aec2…`）。
- **实测**：保留配置 `sysupgrade -v` 于 20:00 上线；自检 `check-20261218-ff201fe3-on-router.sh`（`17e1b3b0…`，10,888B，59 项）**PASS=59 FAIL=0**；lan2 180 秒 22 并发暴力压测 30.40GiB 下载 + 2.53GiB 上传（2,667 次传输）无重启：PSE 峰值 1.2%（144/12064）、P6 队列 113/113 采样全空（`0x00020000`）、guard 事件 0、PPE drops 全 0、PLL 1400 稳 65–66.4°C。lan1 10000M UP 且有对端真实 `[HW_OFFLOAD]` 流，受 Mac en7 无网络服务/无管理员权限限制未从 Mac 打流。
- ⚠️ **保留项（v15 起保留，勿拆）**：`pse-buffer-guard.sh` 保留不拆（兜底，非修复主体；换回旧内核或重开流统计改道可能复发）；驱动清 bit22（`PSE_FC_CFG=0x00A102EB`）保留（仅安全约束，非修复主体）。结论仅覆盖「流统计改道 PSE 端口 6 / CDM3 / NPU」这条已知重启根因。

## 20261218-ff201fe2 修复记录（v14，历史留档）

- **修复项（保留不改）**：`ppe_bind_rate=2`（非厂商默认 30；内核模块参数=2、debugfs `ppe0/ppe1 bind_rate=00020002`、summary `bind_rate=00020002` 三处一致）；`flow_stats` 修复（9999-14/15/40 等，现机 `flow_stats: hardware`）；开机清 `PSE_FC_CFG(0x0098) bit22 PSE_PORT6_SHARE_DIS`（9999-49，`airoha_ppe_hw_init()`，防 CDM3/PSE 共享池占满；首条 offload 懒执行，有流后即 `0x00A102EB`）；三项加速默认全开（firewall `flow_offloading=1/hw=1`、`onu-internet offload='1'`、sysctl 6 键=1）；自建页面权限 `luci.naoki66_overview` 755 / `status.js` 644。
- **本版 v14 内核变更（保留不改）**：flowtable encap 槽 2→3（每流最多 2 层 VLAN + PPPoE）+ `airoha_ppe.c` PON 桥子流 2 层 VLAN/macvlan 支持；重编内核 `#5` + 3 个 netfilter 模块（`nf_flow_table.ko` `43a1ec6d…`、`nf_flow_table_inet.ko` `f5c24e15…`、`nft_flow_offload.ko` `50d10c9c…`）；DTB、macvlan.ko、fw4.uc、NPU 固件沿用。
- **默认值变更（15:27 第 3 版固化，16:24 第 4 版 / 16:36 第 5 版补 LED；08:05 首版、08:35 第 2 版、15:27 第 3 版、16:24 第 4 版均已取代）**：
  - **CPU 超频自启默认开启 1200MHz / performance**：移除 `/etc/airoha-oc.user-off`，新增 `/etc/rc.d/S99airoha-overclock` 与 `K10airoha-overclock` 自启链接；`/etc/airoha-oc.conf` 仍为 `OC_MHZ=1200`/`GOVERNOR=performance`/`MAX_FREQ=1200000`（0600，md5 `e5978825692f9e709ecdbc0e44fde185`）。
  - **ponled 默认模式二 `traffic`**：`/etc/config/ponled` `enabled=1`、`mode=traffic`、`netdev=pon0.816`（344B md5 `f18a48686047913e2b6f462c48e93d49`，644）。
  - **lan4 板级 LED 默认（第 4 版加入）**：`/etc/board.d/01_leds` 的 `lan4-yellow` 改为 `link_10 link_100 link_1000 tx rx`（有链路常亮+收发闪），`lan4-green` 保持 `link_10 link_100 link_1000`；2,544B md5 `d2e44f7583c3da5d70d08c332532a5f2`（644）。
  - **lan3 EN8811H LED 规则重排（第 5 版加入）**：重编 `air_en8811h.ko`（`AIR_DEFAULT_TRIGGER_LED0/1/2`）：LED0 绿=`LINK`（有链路常亮）、LED1 黄=`LINK|RX|TX`（有链路常亮+收发闪）、LED2 同 LED1；新模块 21,576B md5 `3f8f47de6b66d94f5ed4d36fe51c6345`（原 21,928B `83c7fd12…`），路径 `/lib/modules/6.18.60/air_en8811h.ko`；源码差异见配套 `03-PPE补丁/07-v14新增-2vlan-macvlan/en8811h-led-default.diff`。
  - 其余（内核 #5、3 模块、9999-49、flow_stats、bind_rate=2、三项加速默认全开、页面权限 755/644、OTA `config-epoch=3`）不改。rootfs md5 `81815dd731bac57e7535dd866374e363`（sha256 `9af1fda8222c12e0489347d4023d3e0b7e2d52726f869b85872bfc6fd17cb5d0`）；`unsquashfs4 -ll` 3882 条，与 15:27 第 3 版仅 `/dev/console` 时间戳 + `01_leds` + `air_en8811h.ko` 三项差异。
- **实测（16:36 最终版，2026-12-18 16:37 以 `sysupgrade -n` 空白刷入，路由器 192.168.0.1）**：空白启动上线；恢复 root 密码（shadow `9104d9af…`）/LOID（`/etc/config/pon` `5b347ec4…`）/三拨（`/etc/config/network` `8af7e00e…`）/防火墙（`df593921…`）后三拨 UP（三拨公网 IPv4 已脱敏，含 IPv6，sid `2d5f`/`520f`/`29f3`）、mwan3 6 online；默认值 `/rom` 层实测 ponled `mode='traffic'`（模式二）、OC conf 1200/performance/1200000、S99/K10 链接存在、无 user-off、`01_leds` `d2e44f75…`、`air_en8811h.ko` `3f8f47de…`，`airoha-oc-guard.sh daemon` 在跑（PLL=1200MHz、governor=performance、max_freq=1200000）；更新后的自检 `check-20261218-ff201fe2-on-router.sh`（md5 `7a86de0a…`，10,164B，755，53 项）→ **PASS=53 FAIL=0**；保留修复项复核全部通过（`flow_stats: hardware`、`PSE_FC_CFG=0x00A102EB`、`ppe_bind_rate=2` 三处一致、PSE 空闲 `0x00002F20`、三项加速默认全开）。满血实测：IPv4 三拨并发限速 7 路（5 路成功各约 4.20MB/s）与不限速 6 路（合计 **245,697,024B**，约 1–3 秒内完成，单流峰值 64MB/s）全 `[HW_OFFLOAD]`/BND（`vlan=816,0`，`ib1` 例 `0x215101f1`/`0x21510209`，`VLAN_LAYER=1`/`VPM=1`/`PPPOE=1`，三 sid 均出现）；IPv6 5T 限速下载 40,956,912B（curl 200，4,199,669 B/s）：WAN `ib1=2b51024f`（packets=10025 bytes=1000737，sid `2d5f`）/ LAN 回程 `ib1=2b00024f`（packets=21752 bytes=32576115）；2 层 VLAN route 模拟 BND `vlan=816,100 ib1=6122026a`（`VLAN_LAYER=2`/`VPM=2`，packets=117 bytes=13338）；2 层 VLAN+macvlan route 模拟 BND `eth=<LAN MAC>→<macvlan MAC> vlan=816,100 ib1=61220272`（`VLAN_LAYER=2`/`VPM=2`，packets=117 bytes=13338）；conntrack 全 `[HW_OFFLOAD]`、offload drops 全 0；2 层 VLAN+PPPoE 同时因本 ISP OLT 不响应双标签 PADI 未能在现网建立（PON 桥接子流未帧级实测）；测试临时对象全清理、配置 md5 不变、复跑自检 PASS=53 FAIL=0。历史：08:05 首版 PASS=39；08:35 第 2 版 15:10 PASS=40（ib1 2b5158d0/2b0058d0、612258dd/612258e4）；15:27 第 3 版 15:28 PASS=47（ib1 2b5100ab/2b0000ab、61220128）；16:24 第 4 版 PASS=51（仅 lan4 LED）。

## 刷机

```sh
sysupgrade -T /tmp/pwrt2010g-XG2010G-20261221-ff201ff1-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
sysupgrade -v /tmp/pwrt2010g-XG2010G-20261221-ff201ff1-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb
```

- 版本标识格式 `YYYYMMDD-<6~40位小写hex>`，资产名须匹配 `-YYYYMMDD-hex-airoha-an7581-gemtek_xg2010g-ubi-squashfs-sysupgrade.itb`
- Release 说明中需保留唯一一行 OTA 版本声明（值 3），并附 `sha256sums-2010.config`
- 刷前请确认 `/rom` 与配置已备份，刷机期间勿断电

## 来源

- 上游：[naoki66/ImmortalWrt-for-Gemtek-brightspeed](https://github.com/naoki66/ImmortalWrt-for-Gemtek-brightspeed)
- 补丁与组件说明详见各 Release 说明及配套 PPE 全套文档

## 增量修复（2027-01-01 19:08）
- EasyTier LuCI 4 模板（`easytier_cli/status/upload/web.htm`）AJAX 前缀由旧 `admin/vpn/easytier/...` 修正为控制器实际路由 `admin/services/easytier/...`，修复 EasyTier 页面全 Tab「加载超时，请点击刷新重试」（EasyTier core/web 本身正常；原路径 404 返回 HTML 致 JSON 解析失败）。仅此 4 文件变更，其余功能/基线/配置不变；自用版 fh5 与公开版脱敏版同步重打并更新哈希；`sysupgrade -T` Signature check OK。

## 增量修复（2027-01-01 19:45）
- EasyTier 完整修复已入自用版与公开版固件：①4 个 LuCI 模板 `easytier_{cli,status,upload,web}.htm` AJAX 前缀 `admin/vpn/easytier`→`admin/services/easytier`（修「加载超时/一直收集数据」）；②`/usr/bin/easytier-web` 由 non-embed 换官方 embed 版（`8b181257…`，9,637,424 B，版本同为 2.7.2-2d5d1c9e-20261223；`easytier-core`/`easytier-cli` 二进制未动），修 `:11211` 网页控制台空白，并 `md5add update` 更新 556/555 行基线；③状态页 CPU 改 `/proc/<pid>/stat` 差分（原 `top -b -n1` 恒 0%）。
- 自用版/公开版同步重打：内核/模块/DTB 不变，rootfs 为 squashfs 4.0 xz 1MiB/no-xattrs/all-root；`sysupgrade -T` 均 Signature check OK；数据面/单线自适应双栈探针/DDNS 已复验未受影响。维修记录见 `02-说明书/维修记录-20270101.md`。
