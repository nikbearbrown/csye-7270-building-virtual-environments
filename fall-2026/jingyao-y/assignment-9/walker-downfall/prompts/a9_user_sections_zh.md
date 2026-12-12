# A9 — the user's own sections of CHANGE-BRIEF.md, original Chinese

Written by the user and pasted into the Claude Code session on 2026-12-12,
together with the decision on the guard-post question ("不叫醒", translated:
"do not wake them"). Kept verbatim; the English in CHANGE-BRIEF.md
("The learner", "Learning objectives", "Exercise plan") is the agent's
translation of this text.

---

1. 学习者（Learner）
学习者是谁
面向已经掌握 Godot 4 基础开发能力，希望为自己的动作游戏或 RPG 游戏实现敌人 AI 的初级游戏开发者。
已经会什么
- 使用 Godot 创建场景和节点。
- 使用 GDScript 编写基础游戏逻辑。
- 理解变量、函数、条件判断和枚举。
- 使用 CharacterBody3D 实现角色移动。
- 理解 Vector3、距离计算以及 _physics_process(delta) 的基本用途。
- 能够运行游戏并阅读控制台中的错误信息。
还不会什么
- 如何使用有限状态机管理敌人的不同行为。
- 如何结合距离、视野和障碍物判断敌人是否发现玩家。
- 如何让敌人绕过障碍物，而不是直接向玩家移动。
- 如何通过仇恨值和活动范围控制敌人的脱战行为。
- 如何通过确定性测试和可视化调试验证 AI 的行为是否符合设计预期。
学习者最终要解决的问题
学习者可能已经能够实现一个始终朝玩家移动的敌人，但这个敌人会隔墙发现玩家、撞墙、无限追击，或者在感知范围边缘反复切换状态。

本教程帮助学习者逐步解决这些问题，建立一套具有明确行为规则、能够独立测试的敌人 AI 系统。
2. 学习目标（Learning Objectives）
建议设置四个学习目标，分别对应四个递进式练习。
编号	学习目标	对应练习	自动化检查
LO1	学完后，学习者能使用有限状态机，根据距离和视线判断敌人何时从待机进入追击状态。	Exercise 1：敌人感知与激活	验证感知距离、视线遮挡和状态切换时机。
LO2	学完后，学习者能在简单网格中实现 A* 寻路算法，并让敌人沿路径绕过障碍物接近玩家。	Exercise 2：障碍物与路径搜索	验证路径合法性、最短路径长度以及实际移动结果。
LO3	学完后，学习者能使用基于时间衰减的仇恨值和活动范围控制敌人的追击持续时间。	Exercise 3：仇恨值与脱战判断	验证仇恨值保持、衰减速度、越界衰减和脱战时间。
LO4	学完后，学习者能实现完整的返回状态，并防止敌人在返回过程中被重复激活。	Exercise 4：返回与状态重置	验证返回行为、重新激活限制、生命恢复和状态重置。


四个目标形成一个完整的教学过程：

发现玩家 → 追击玩家 → 放弃追击 → 返回原位
3. 练习计划（Exercise Plan）
Exercise 1：敌人感知与激活
对应学习目标：LO1

对应项目规则：R1
Starter 提供什么
- 一个简单的 Godot 3D 灰盒场景。
- 一个可以移动的玩家和一个普通敌人。
- 一面能够阻挡视线的墙。
- 已定义的 IDLE、CHASING、RETURNING 三种状态。
- 距离计算和视线检测辅助函数。
- 尚未完成的感知判断函数。
- 自动化测试脚本。
学习者要写什么
实现敌人的感知判断以及从 IDLE 到 CHASING 的状态切换。

需要满足以下条件：
- 玩家距离敌人不超过 10 米。
- 玩家距离敌人出生点不超过 22 米。
- 敌人与玩家之间没有视线遮挡。
- 只有处于 IDLE 状态的敌人可以通过这个感知逻辑进入追击。
练习中暂时关闭视野锥和其他敌人的警报机制，避免干扰基础感知测试。
检查断言什么
测试场景	预期结果
玩家距离敌人 10.5 米	保持 IDLE
玩家距离敌人恰好 10 米，无遮挡	在一个物理帧内进入 CHASING
玩家距离敌人 5 米，但中间存在墙壁	保持 IDLE
玩家距离敌人 5 米，但距离敌人出生点超过 22 米	保持 IDLE


典型错误及提示
典型错误	建议检查提示
只判断距离，没有检测视线	FAIL: Enemy detected the player through a wall. Check line of sight before entering CHASING.
使用 < 而非 <=	FAIL: The player at exactly 10 m should be detectable. Check the boundary condition.
忽略出生点的活动范围	FAIL: Enemy activated outside its leash. Measure the player's distance from the home position.


教学重点： 理解状态切换条件，以及感知距离和实际可见性之间的区别。
Exercise 2：障碍物与 A* 寻路
对应学习目标：LO2

对应项目规则：R4

这是本次作业中非常重要的一项练习，因为课程要求使用 Godot 内置 AI 功能时，必须至少展示一次底层算法的实现。

Downfall 正式游戏使用 NavigationAgent3D，教学工程则使用简化的网格 A* 帮助学习者理解路径搜索。
Starter 提供什么
- 一个固定的 7×7 网格地图。
- 起点、终点和不可通行的障碍物。
- 获取上下左右相邻格子的函数。
- 网格坐标与世界坐标之间的转换函数。
- 已经进入 CHASING 状态的敌人。
- 一个会直接朝目标移动的初始实现。
- 路径可视化和自动化测试脚本。
学习者要写什么
实现一个简单的 A* 寻路算法：
- 记录已经探索和等待探索的节点。
- 计算从起点到当前节点的实际代价 g(n)。
- 使用曼哈顿距离计算启发式代价 h(n)。
- 根据 f(n) = g(n) + h(n) 选择下一节点。
- 回溯生成完整路径。
- 让敌人依次沿路径点移动。
检查断言什么
假设起点为 (1,3)，终点为 (5,3)，墙壁位于 (3,1) 至 (3,5)，采用四方向移动，每步代价为 1。
. . . . . . .
. . . # . . .
. . . # . . .
. E . # . P .
. . . # . . .
. . . # . . .
. . . . . . .

E = 敌人
P = 玩家
# = 障碍物
测试场景	预期结果
移除墙壁	最短路径为 4 步
存在上述墙壁	最短路径为 10 步
检查路径中的每一个节点	不包含任何障碍物
检查相邻路径节点	每次只能移动一个相邻格
终点被完全封闭	返回空路径
在真实物理循环中运行	敌人绕过墙壁并到达目标附近


典型错误及提示
典型错误	建议检查提示
直接朝玩家移动	FAIL: The enemy stopped at the wall. Follow the computed waypoints instead of steering directly toward the player.
未排除障碍物	FAIL: The calculated path contains a blocked cell. Check neighbour filtering.
只考虑启发式距离	FAIL: Expected a shortest path of 10 steps. Check whether your search includes the accumulated movement cost.
路径回溯顺序错误	FAIL: The path starts at the goal. Reverse the reconstructed path before following it.


教学重点： 理解路径搜索与角色移动之间的关系，以及导航系统如何解决障碍物问题。
Exercise 3：仇恨值与脱战判断
对应学习目标：LO3

对应项目规则：R5、R6、R7
Starter 提供什么
- 已完成感知和追击功能的敌人。
- 初始值为 100 的仇恨值 aggro。
- 一个可以遮挡视线的场景。
- 敌人活动范围的可视化圆环。
- 当前仇恨值显示。
- 尚未完成的仇恨值更新函数。
学习者要写什么
根据 Downfall 中现有的仇恨机制，实现以下规则：
条件	仇恨值变化
玩家在活动范围内且持续可见	保持 100
玩家在活动范围内但不可见	每秒减少 15
玩家或敌人超出活动范围	每秒减少 30 + 5 × 超出距离
仇恨值下降至 0	切换到 RETURNING


所有衰减计算必须使用 delta，保证衰减速度由实际经过的游戏时间决定。
检查断言什么
测试场景	预期结果
玩家持续可见 3 秒	仇恨值为 100
玩家失去视线 2 秒	仇恨值为 70
玩家失去视线 4 秒	仇恨值为 40
玩家失去视线约 6.67 秒	仇恨值耗尽，进入 RETURNING
玩家超出活动范围 2 米，持续 1 秒	仇恨值从 100 降至 60
玩家在范围内重新进入视线	仇恨值恢复至 100
使用不同物理更新频率运行相同时间	仇恨值在浮点误差允许范围内一致


典型错误及提示
典型错误	建议检查提示
每帧直接减少 15	FAIL: Aggro depleted too quickly. Multiply the decay rate by delta.
玩家离开视线后立即脱战	FAIL: The enemy should continue chasing while aggro remains above zero.
未实现越界惩罚	FAIL: Expected 60 aggro after one second at 2 m outside the leash. Check the additional distance penalty.
重新发现玩家后没有恢复仇恨	FAIL: Aggro should return to 100 when the player becomes visible inside the leash.


教学重点： 理解基于时间的决策机制，以及迟滞（Hysteresis）如何避免敌人在感知边界反复切换状态。
Exercise 4：返回与状态重置
对应学习目标：LO4

对应项目规则：R7
Starter 提供什么
- 已经完成前三个练习功能的敌人。
- 已记录的出生位置 home_position。
- 基础移动速度和最大生命值。
- 导航移动辅助函数。
- 能够触发脱战的测试场景。
- 尚未完成的 RETURNING 状态逻辑。
学习者要写什么
当敌人仇恨值耗尽时，实现完整的返回行为：
- 切换到 RETURNING。
- 以正常移动速度的 2.5 倍返回出生点。
- 每秒恢复最大生命值的 12%。
- 返回过程中忽略玩家的重新激活。
- 距离出生点小于 0.3 米时完成返回。
- 恢复全部生命值并切换到 IDLE。
- 返回后 0.6 秒内禁止再次激活。
检查断言什么
测试场景	预期结果
仇恨值耗尽	进入 RETURNING
返回过程中玩家靠近	继续保持 RETURNING
正常速度为 4 m/s	返回目标速度为 10 m/s
最大生命值为 100，当前生命值为 50，持续返回 1 秒	生命值恢复至 62
距离出生点 0.2 米	返回出生点并切换至 IDLE
完成返回	生命值恢复至最大值
返回后 0.3 秒玩家靠近	保持 IDLE
返回后超过 0.6 秒，玩家满足感知条件	可以重新进入 CHASING


典型错误及提示
典型错误	建议检查提示
返回过程中仍然允许追击	FAIL: A returning enemy restarted the chase. Block activation until it reaches home.
必须精确到达出生点才结束返回	FAIL: The enemy is oscillating near home. Use an arrival tolerance of 0.3 m.
忘记恢复生命值	FAIL: Enemy reached home without restoring maximum health.
返回后立即重新激活	FAIL: Enemy reactivated during the 0.6-second recovery period. Check the activation cooldown.


教学重点： 理解状态互斥、进入与退出条件，以及如何避免 AI 陷入不合理的行为循环。
