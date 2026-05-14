# 家庭口算

家庭口算是一款面向家庭场景的儿童口算练习应用，包含自由练习、闯关模式、错题记录、成就系统、成长统计、多孩子档案等模块。

项目代码主要由 AI 辅助生成，我负责需求拆解、产品判断、调试验收、鸿蒙上架适配和开源整理。

## 功能

- 自由练习：按题型、数量、年级和难度进行口算训练
- 闯关模式：6 章 30 关，含进度、星级评价和章节练习
- 无限模式：持续答题挑战
- 错题记录：记录薄弱题目并支持复练
- 成就系统：通过徽章和成长反馈鼓励持续练习
- 成长中心：展示练习数据、趋势和学习表现
- 多孩子档案：支持家庭中多个孩子的独立练习资料
- 家长工具：包含练习单生成、PDF 导出等能力

## 截图

更多截图见 [screenshots](./screenshots)。

| 自由练习 | 做题页面 | 错题记录 |
| --- | --- | --- |
| ![自由练习](./screenshots/自由练习.png) | ![做题页面](./screenshots/做题页面.png) | ![错题记录](./screenshots/错题记录.png) |

| 成长中心 | 成就系统 | 闯关模式 |
| --- | --- | --- |
| ![成长中心统计](./screenshots/成长中心统计.png) | ![成就系统](./screenshots/成就系统.png) | ![闯关模式](./screenshots/闯关模式.png) |

## 技术栈

- Flutter / Dart
- SQLite 本地存储（sqflite）
- 支持鸿蒙原生版本（需使用鸿蒙适配版 Flutter SDK）

## 快速开始

> 如需构建鸿蒙原生版本，请使用鸿蒙适配版 Flutter SDK（`git clone https://gitcode.com/openharmony-tpc/flutter_flutter.git`），加入 PATH 后再执行以下命令。

```bash
flutter pub get
flutter run
```

运行检查：

```bash
flutter analyze
```



## 目录结构

```text
lib/          Flutter 客户端代码
  core/       核心模型、服务、存储
  features/   各功能模块页面
  app/        应用入口、路由、Provider
ohos/         HarmonyOS 工程
assets/       字体、图标、头像等资源
screenshots/  应用截图
```

## License

[MIT](./LICENSE)
