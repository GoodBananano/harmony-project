# 旅行攻略管理应用

## 项目名称

旅行攻略管理应用

## 作者信息

- 姓名：肖佳潼 
- 学号：202406110130
- 班级：计科2401
- 课程：鸿蒙北向应用开发基础
- 项目路径：`C:\Users\banana\Desktop\work\hormone\DevEcoStudioProjects`

## 项目简介

本项目是一款基于 HarmonyOS、ArkTS 和 ArkUI 开发的旅行攻略管理应用。应用围绕“创建攻略、管理地点、浏览推荐、保存个人资料”这些用户常见旅行需求展开，支持本地数据库持久化保存数据。

项目整体采用黑白高级主题，配合少量蓝色强调色和 SVG 图标，界面包含首页推荐、搜索、攻略编辑、个人中心、资料编辑、登录注册、关注粉丝和 AI 智能解析等页面。

## 实现功能

1. 首页展示
   - 纯色文字轮播图。
   - 最近浏览记录，可显示多条历史攻略。
   - 新建攻略入口。
   - AI 智能解析入口。
   - 推荐攻略瀑布流列表。

2. 登录注册
   - 前端模拟登录和注册。
   - 内置测试账号：`banana` / `123456`。
   - 使用 `AppStorage` 保存登录状态和账号信息。
   - 未登录时个人页显示登录按钮，登录后显示账号与退出登录入口。

3. 攻略搜索
   - 支持输入关键词搜索攻略、地点和首页推荐内容。
   - 支持热门搜索和最近搜索。
   - 搜索结果连接真实本地数据。

4. 攻略编辑
   - 修改攻略名称。
   - 设置和清除攻略封面。
   - 点赞和收藏攻略。
   - 新增、编辑、删除地点。
   - 地点支持景点、美食、住宿、娱乐、其他分类。
   - 地点支持游玩时长、费用、推荐指数、开放时间、联系电话、备注、图片等详情字段。
   - 长按地点卡片可拖动排序。
   - 支持保存到未发布、发布到已发布、删除到回收站。
   - 回收站中的攻略再次删除会彻底删除。
   - 发布前支持确认弹窗。

5. 个人中心
   - 展示用户头像、昵称、简介和账号状态。
   - 支持未发布、已发布、赞过、收藏、回收站分类查看。
   - 点击攻略卡片可进入攻略编辑页。
   - 赞过和收藏列表能同时显示自己创建的攻略和首页推荐攻略。

6. 个人资料
   - 支持修改昵称和简介。
   - 支持选择并保存本地头像。
   - 修改后返回个人页可立即刷新显示。

7. 交互反馈
   - 使用 Toast 提示操作结果。
   - 使用弹出动画、展开动画、缩放动画提升交互感。
   - 使用确认弹窗避免误发布或误删除。
   - 使用 SVG 图标增强按钮和分类的辨识度。

8. 本地数据库持久化
   - 使用 `relationalStore` 保存攻略、分组、地点、用户资料、点赞收藏和浏览历史。
   - 应用重启或页面切换后，主要数据不会丢失。

## 页面结构

| 页面文件 | 页面名称 | 主要功能 |
| --- | --- | --- |
| `login_register_page.ets` | 登录注册页 | 前端模拟登录、注册、返回、保存登录状态 |
| `home_page.ets` | 首页 | 轮播图、最近浏览、新建攻略、AI 入口、推荐攻略 |
| `search_page.ets` | 搜索页 | 搜索攻略、地点和推荐内容 |
| `guide_edit_page.ets` | 攻略编辑页 | 攻略信息、封面、地点管理、分类、排序、发布、删除、点赞收藏 |
| `person_page.ets` | 个人中心页 | 用户信息、未发布、已发布、赞过、收藏、回收站 |
| `person_edit_page.ets` | 资料编辑页 | 编辑昵称、简介、头像 |
| `ai_analysis_page.ets` | AI 智能解析页 | 输入旅行链接，展示模拟 AI 解析入口 |
| `social_follow_page.ets` | 关注粉丝页 | 展示关注和粉丝空状态 |
| `TravelDataStore.ets` | 数据层 | 数据库初始化、建表、默认数据、增删改查方法 |

## 目录结构

```text
DevEcoStudioProjects
|-- AppScope
|   `-- app.json5
|-- entry
|   |-- src
|   |   |-- main
|   |   |   |-- ets
|   |   |   |   |-- entryability
|   |   |   |   |-- entrybackupability
|   |   |   |   `-- pages
|   |   |   |-- resources
|   |   |   |   `-- base
|   |   |   |       |-- media
|   |   |   |       `-- profile
|   |   |   `-- module.json5
|   |   |-- test
|   |   `-- ohosTest
|   |-- build-profile.json5
|   |-- hvigorfile.ts
|   `-- oh-package.json5
|-- build-profile.json5
|-- hvigorfile.ts
|-- oh-package.json5
`-- README.md
```

## 用到的鸿蒙知识点

1. ArkTS 基础语法
   - 接口 `interface`
   - 数组 `Array`
   - `Map`
   - 条件判断
   - 异步函数 `async/await`
   - 类型标注和可选属性

2. ArkUI 声明式开发
   - `@Entry`
   - `@Component`
   - `@State`
   - `@Builder`
   - 组件化拆分页面 UI

3. 常用布局控件
   - `Column`
   - `Row`
   - `Stack`
   - `Scroll`
   - `List`
   - `ListItem`
   - `Flex`
   - `Blank`

4. 常用显示与输入控件
   - `Text`
   - `Image`
   - `Button`
   - `TextInput`
   - `Circle`

5. 页面跳转
   - `router.pushUrl`
   - `router.replaceUrl`
   - `router.back`
   - `router.getParams`

6. 本地数据存储
   - `@kit.ArkData`
   - `relationalStore`
   - `RdbStore`
   - `RdbPredicates`
   - SQL 建表、插入、查询、更新、删除

7. 应用状态保存
   - `AppStorage.Get`
   - `AppStorage.SetOrCreate`
   - 保存登录状态和当前账号

8. 图片选择和资源引用
   - `photoAccessHelper.PhotoViewPicker`
   - `$r('app.media.xxx')`
   - SVG 图标资源

9. 交互反馈与动画
   - `promptAction.showToast`
   - `animateTo`
   - `animation`
   - `transition`
   - `scale`
   - `translate`

10. 手势操作
    - `LongPressGesture`
    - `PanGesture`
    - 长按拖动地点排序

## 数据库设计

| 表名 | 作用 |
| --- | --- |
| `guides` | 保存攻略名称、地区、状态、封面、地点数量、创建时间和更新时间 |
| `place_groups` | 保存攻略中的地点分组 |
| `places` | 保存地点名称、地址、分类、详情字段、图片和排序 |
| `tips` | 保存首页推荐攻略数据 |
| `user_profile` | 保存用户昵称、简介和头像 |
| `guide_likes` | 保存攻略点赞记录 |
| `guide_favorites` | 保存攻略收藏记录 |
| `view_history` | 保存最近浏览记录 |

## 运行步骤

1. 打开 DevEco Studio。
2. 选择 `Open`，打开项目目录：

   ```text
   C:\Users\banana\Desktop\work\hormone\DevEcoStudioProjects
   ```

3. 等待 DevEco Studio 自动同步项目依赖和 Hvigor 配置。
4. 确认运行模块选择为 `entry`。
5. 启动 HarmonyOS 模拟器，或连接真实 HarmonyOS 设备。
6. 点击 DevEco Studio 顶部的运行按钮。
7. 应用启动后先进入首页；未登录时可在个人页点击登录按钮进入登录注册页。
8. 登录页可使用测试账号登录：

   ```text
   账号：banana
   密码：123456
   ```

9. 登录后可以新建攻略、编辑地点、发布攻略、查看个人中心和搜索内容。

## 项目特点

- 功能围绕真实用户旅行攻略管理流程设计。
- 页面使用黑白高级主题，视觉风格统一。
- 多处使用 SVG 图标，提升页面完成度。
- 数据层集中在 `TravelDataStore.ets`，便于理解本地数据库操作。
- 首页、个人页、编辑页之间的数据联动较完整，能体现页面跳转和状态刷新的学习成果。
- 地点卡片支持详情展开、图片展示和长按拖动排序，交互形式比普通列表更丰富。
