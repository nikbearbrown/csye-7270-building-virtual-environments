# GPU 粒子特效推广策划案 v0.1

2026-11-10。目标：把作业 6 验证过的做法用到游戏里其他还在用 CPU 粒子、或者适合用粒子表现的地方。本案只写方案，**待拍板之前不动代码**。

## §0 作业 6 的做法（课程仓库 `assignment-6/walker-downfall`，tag a6 = f92a3cf3）

A6 做了两个特效：

| | 命中火花 `effects/hit_spark.tscn` | 萨米火堆 `effects/fire_pit_flames.tscn` |
|---|---|---|
| 类型 | 一次性爆发（A 型） | 持续发射、跟状态走（B 型） |
| 结构 | 3 层 GPUParticles3D：Flash（加色）、Sparks（加色）、Puff（混合暗团，保证雪地上看得见） | 火焰 + 余烬 2 层 |
| 触发 | 每次命中新生成一份，挂在 GameManager 下，不挂在敌人身上；重叠不打断 | 跟着 `burn_left` 开关 |
| GPU 独有功能 | — | 湍流（turbulence）、`amount_ratio = 0.3 + 0.7 × clamp(burn_left/120)`、preprocess |
| 实测开销（RTX 4060，GPU profiler） | 约 8 份同时存在 0.14 ms | 3 个满火堆 0.09 ms |

可以照搬的三条规则：
1. **特效做成 `.tscn` 场景**，参数写在场景里，脚本只负责开关和回收。测试逐项读回参数。
2. **一次性特效每次新生成**，`local_coords = false`，挂在世界上；`visibility_aabb` 手算后填上，不靠自动生成。
3. **持续特效用 `amount_ratio` 跟玩法数值走**，`amount` 不变；暂停、隐藏、读档首帧的表现都要写成规则并测试。

注意：这两个特效只在课程仓库的副本里，GodotGame 里的 `entities/fire_pit.gd` 还是 CPUParticles3D。

## §1 游戏里现有的粒子（2026-11-10 核对）

全部是代码里 `CPUParticles3D.new()` 生成的，没有一个场景文件，也没有任何 GPUParticles3D。

| 位置 | 内容 | 粒子数 | 备注 |
|---|---|---|---|
| `game/boss_vfx.gd:636` `BossVfx.burst()` | 通用一次性爆发 | 每次 1–几十 | **全游戏 42 处调用**，包括 Boss 技能、`OperatorVfx.hit()` 的干员命中火花（`fx.sparks`）、`dust()`、`chips()`、脚步尘 |
| `world/terrace_dressing.gd:846` `_snowfall()` | 萨米降雪 | 420 | 跟相机走的大盒子 |
| `world/terrace_dressing.gd:880` `_rainfall()` | 叙拉古雨 | 520 | 雨丝会穿过台地和石桥 |
| `world/terrace_dressing.gd:528` | 烟囱/火盆的烟 | — | |
| `game/boss_show.gd:356` | Boss 演出沙尘；`:329` 直接拿 `terrace_dressing.weather` 改参数 | — | 换类型时这里要一起改 |
| `entities/fire_pit.gd:74` | 萨米火堆火焰 + 余烬 | — | A6 已有 GPU 版 |
| `entities/trace_point.gd:135` | 踪迹的幽光 | — | |
| `world/vault_seal.gd:165`、`:193` | 密室墙的碎屑、微光 | — | |
| `entities/shower_point.gd:31` | 淋浴喷水 | — | 基地 |

不是粒子、本案不碰的：`CombatVfx` 的贴图挥砍和网格火花、Sol 画的贴图特效、`BarrierFx` 的翻页图、预警圈 shader。

## §2 原则

- **只改表现，不改玩法。** 伤害、判定、计时、存档都不变。新特效不需要进 RunSave。
- 项目已有的特效硬性要求照旧：玩家特效不透明度不超过 70%；特效不盖住人物（贴地或离地 0.9 m 净空，`BossVfx` 的 `_nearest` 避让逻辑保留）；不做残影；不用敌人危险区的亮红、掉落的金色、拉普兰德的饱和紫。
- 地区之间靠风格区分：雪是慢飘加湍流，雨是快而斜，矿区是粉尘。
- 粒子贴图全部用场景里写的 `GradientTexture2D` 程序化生成，不找 Sol 出图（A6 就是这样）。
- 每做一项，都在四个地区用固定种子截图并记录帧数，和改之前对比。

## §3 项目（按建议顺序）

### P0 把 A6 的两个特效搬回游戏
- A6 是从 GodotGame 0fb55b32 复制出去的，之后游戏又改了不少。所以**只拷 `effects/` 下的两个场景和 `hit_spark.gd`**，调用点在当前代码上重新接，不整文件覆盖。
- 火堆：`fire_pit.gd` 的两个 CPU 发射器换成 `fire_pit_flames.tscn`，B1–B7 规则和测试 `test_fire_pit_flames_state.gd` 一起搬过来。
- 命中火花：A6 是叠加在 `CombatVfx` 网格火花旁边的。但现在游戏里 `OperatorVfx.hit()` 已经有一层按干员配色的 `fx.sparks`，直接搬会出现两份火花（见待拍板 2）。
- 导出：`tools/export_manifest.py` 的白名单要包含 `effects/*.tscn`。A6 的教训是，做一次新克隆检查。

### P1 `BossVfx.burst()` 改用 GPU（收益最大）
- 一个函数改了，42 处调用一起换，调用方不用动。
- 做法：`burst()` 还是接收原来的 opts 字典，改为生成 GPUParticles3D。`ParticleProcessMaterial` 和绘制网格**按 opts 的形状参数做缓存**（同样参数的 burst 共用材质），颜色走粒子颜色，不必每次新建材质。缓存要在 `release_static_caches` 里释放，否则导出版退出时会崩。
- 避让人物（`_nearest`/`CLEAR`）、`delay`、`flat`、`near_ok` 的行为一条不变，测试逐项对比改前改后。
- `boss_vfx.gd:722` 用 `instance_from_id(id) as CPUParticles3D` 取回粒子，要改成新类型。
- 风险：GPU 粒子第一帧可能晚一帧出现。A6 的命中火花在触发帧就出来了，火堆有一帧延迟。要录像确认 Boss 出手的时机没有错开。

### P2 天气：雪和雨
- `_snowfall()`、`_rainfall()` 换成 `effects/snowfall.tscn`、`effects/rainfall.tscn`。
- 雪加湍流，飘得更自然；雨保持快而斜。
- **碰撞**（GPU 独有）：加一个跟着相机走的 `GPUParticlesCollisionHeightField3D`，雨和雪落到台地、石桥、屋顶就消失，不再穿过去。雨落地时用子发射器（sub-emitter）溅出很小的水花。
- **强度跟状态走**：`amount_ratio` 按本层的天气强度变化（见待拍板 3）。`amount` 可以比现在多（例如雪 420→800），因为平时只用一部分。
- `boss_show.gd:329` 直接改 weather 参数，要改成调新场景的接口。

### P3 燃烧瓶和地面火
- `molotov.gd:_land()` 碎裂时：在现有的 `CombatVfx "burst"` 之外，加一次玻璃碎片爆发（A 型，碎片带重力和地面碰撞）。
- 随后生成的 `GroundHazard` 火面：加一个持续火焰场景（复用火堆的火焰层，换成燃烧瓶的火色），带湍流；`amount_ratio` 跟火面剩余时间走，最后 1 秒逐渐熄灭，不会一下消失。
- 高能源石虫爆炸等其他 `GroundHazard` 先不加，做完燃烧瓶看效果再说。

### P4 小件补齐
- `trace_point` 幽光：`amount_ratio` 按玩家距离变化，越近越浓。
- `vault_seal` 开墙：碎屑改成一次性爆发场景，微光保持持续发射。
- 烟囱的烟：加湍流。
- 淋浴喷水：直接换类型。

### P5 状态氛围（可选）
- 污染到 60 和 90 两档时，玩家脚边飘起雾粒；血债或威胁值越高，红色余烬越多；药剂增益期间有微光，`amount_ratio` 跟剩余时间一起下降。
- 风险：画面里的东西变多，可能跟 HUD 和计量条重复表达同一件事。

## §4 统一技术规范

- 场景放 `res://effects/`，一个特效一个 `.tscn`，参数写在场景里。脚本只负责开关、`amount_ratio` 和回收。
- 一次性特效：`one_shot = true`，`explosiveness = 1.0`，挂在 GameManager 下，全部子发射器结束后 `queue_free`。每种特效设同时存在的上限（命中火花 A6 估算峰值 6，按 8 计价），超出时不新生成，也不打断旧的。
- 持续特效：`emitting` 跟条件开关，`preprocess` 保证读档和进图的第一帧就是满的。
- `use_fixed_seed` 在游戏里关闭，只在测试和截图时打开。
- 暂停：树暂停时冻结；游戏菜单不暂停树（只停 `simulation_active()`），这时特效照常动、但数值不变。A6 的 B4 已经验证过。
- 平面粒子材质：`UNSHADED`、`BILLBOARD_PARTICLES`、`disable_fog`、`vertex_color_use_as_albedo`。叠在人物附近的用 `depth_draw_never`。

## §5 测试与验证

- 每个场景一个参数读回测试（像 A6 的 `test_hit_spark_config.gd`），持续特效再加一个状态测试，覆盖开关、`amount_ratio` 映射、暂停、隐藏、进图首帧。全部加进 `tests/run_all.ps1`。
- P1 加一个对比测试：同样的 opts，改前改后的发射位置、数量、寿命、避让结果都要一致。
- 看起来怎样，只能用真渲染器截图或录像判断：`tests/capture_gpu_fx.gd`，四个地区固定种子，存到 `evidence/gpu_fx/`。每张都由 Claude 亲眼看，再请用户看实际运行效果。
- 性能：用 A6 的方法（GPU profiler 加成对开关测量）。预算是所有 GPU 粒子加起来不超过 0.5 ms/帧（RTX 4060），矿区帧数不低于改之前。

## §6 待拍板

1. **范围：这次做哪几项？** 建议先做 P0–P3；P4 顺手做；P5 先不做。
2. **命中火花会出现两份：** A6 的 `hit_spark` 和现有 `OperatorVfx.hit()` 里按干员配色的 `fx.sparks`。建议：用 A6 的三层结构（闪光、火花、暗团），颜色换成各干员的配色，替换掉 `fx.sparks`；ring、glow、splat 和各干员的专属部分保留；`CombatVfx` 的网格火花去掉。
3. **天气强度跟什么走？** 建议：雪的 `amount_ratio` 跟本层寒冷累积速率走（寒冷越快雪越大），雨每层随机 0.5–1.0。另一个选项是保持固定强度，只换成 GPU。
4. **雨雪是否做地形碰撞？** 建议做：雨雪落到台地、石桥上消失；雨加落地小水花，雪不留积雪痕迹。
5. **燃烧瓶火面结束时逐渐熄灭（最后 1 秒）是否可以？** 建议可以。这只是表现，伤害仍按原计时到点就停。
6. **是否保留 CPU 版本作回退？** 建议不保留：项目只用 Forward+/D3D12，保留两套要多维护一份。
7. **粒子贴图全部程序化，不找 Sol 出图？** 建议是。如果以后某个特效需要特定形状（例如雪花六角形），再单独写需求给 Sol。

## §7 已拍板

（等用户裁决后填写原话）
