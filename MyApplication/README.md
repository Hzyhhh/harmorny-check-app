# 打卡送礼 HarmonyOS 应用框架

该项目基于《打卡送礼功能 需求文档（v1.0）》搭建 HarmonyOS Next (ArkTS + ArkUI) 客户端初始框架，并预留 Supabase 云服务接口。当前实现包含：

- Stage Ability 结构与资源配置（`AppScope/app.json5`, `entry/src/main/module.json5`）。
- ArkUI 页面骨架：打卡任务首页、礼品选择页、加速任务页。
- 视图组件：进度卡片、加速横幅、任务列表。
- ViewModel 与 Supabase 服务封装，默认使用 Mock 数据，可根据环境变量切换为真实接口。
- 本地缓存示例（Preferences）和 Supabase 初始化入口。

## 目录概览

```
AppScope/
  app.json5           # 应用基础信息
entry/
  oh-package.json5
  src/main/
    module.json5      # 模块配置，声明 MainAbility
    ets/
      MainAbility/MainAbility.ts
      pages/          # ArkUI 页面
      ui/             # 复用 UI 组件
      viewmodel/      # 业务 ViewModel
      services/       # Supabase 网络封装
      config/AppConfig.ts
    resources/base/
      element/        # 字符串、颜色等资源
      media/          # 图标
      profile/        # 主题、页面声明
build-profile.json5
README.md
```

## 环境准备

1. 安装 DevEco Studio 4.x 或以上版本，启用 HarmonyOS Next Stage 模式开发套件。
2. 确保本地 OpenHarmony/HarmonyOS SDK API 10+ 已安装。
3. 在项目根目录执行 `hvigorw clean` / `hvigorw assemble`（或使用 IDE 构建）。

## Supabase 接入

1. 在 Supabase 控制台创建项目，并按需求文档创建数据表、RLS 策略与 Edge Function。
2. 将以下环境变量注入编译环境（可通过 DevEco Studio Run Configuration > Environment Variables 或在命令行设置）：

   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `SUPABASE_PROJECT_ID`

3. 应用启动时，`AppConfig.initialize()` 会根据环境变量初始化 `SupabaseService`；缺失时将退化为本地 Mock 数据。

4. `SupabaseService.ts` 中的请求路径示例：

   - `/rest/v1/rpc/get_progress_snapshot`
   - `/rest/v1/rpc/check_in_today`
   - `/rest/v1/user_gift_selection_view`
   - `/rest/v1/rpc/get_today_tasks`
   - `/rest/v1/rpc/trigger_task`

   根据后端实现可自行调整。

## 功能扩展建议

- **页面完善**：依据需求文档在 `pages/GiftPage.ets`, `pages/AcceleratePage.ets` 等处补齐 ArkUI 页面与交互。
- **任务实时心跳**：在 `SupabaseService.startTask` 中实现时长类任务心跳上报逻辑，与 Edge Function 协调。
- **通知与推送**：集成 HMS Push SDK，完成签到提醒、订单通知等能力。
- **支付流程**：在 `SupabaseService` 中新增支付下单、状态查询接口，并结合 HarmonyOS 支付 SDK 实现端侧拉起。
- **UI 还原**：根据原型图进一步完善主题、渐变、图标素材，必要时在 `resources/base/media` 中补充矢量图。

## 开发提示

- ArkUI 组件均采用轻量状态管理，后续可引入 Store 模式统一管理。
- `TaskModel` / `ProgressModel` 提供 `toObject`/`fromObject`，方便 Preferences 缓存；如需更复杂的离线策略，可使用 RDB 存储。
- 当接入真实接口后，请替换 Mock 数据并处理异常返回、鉴权刷新等细节。

## 后续步骤

1. 根据设计稿完善页面布局及动效（`ui/` 组件可拆分成更小颗粒）。
2. 接入 Supabase 身份认证、任务 API、礼品与兑换流程。
3. 编写单元与 UI 测试，覆盖核心能力，如签到幂等、任务奖励、礼品折算等。
4. 配置 CI/CD（GitHub Actions + Supabase CLI）实现自动构建与数据库迁移。

欢迎继续在此基础上扩展，实现完整的打卡送礼体验。
