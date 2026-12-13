# Luamris UI Example

运行组件画廊：

```sh
cd example
flutter pub get
flutter run
```

在“输入与反馈”分类中打开：

- **验证码 McCodeField**：六位数字、3 + 3 分组与移动焦点框。输入 `204861` 展示成功，其他六位数展示错误；可点选修改、长按粘贴、填入示例、清空重试或重新发送。验证过程使用本地 800 ms 计时，不会发送短信或访问服务器。重新发送、编辑或退出页面会取消旧验证。
- **表单 McField**：普通文本、密码与表单校验。

桌面端从左侧边栏直接选择对应页面。示例跟随系统深浅色和“减少动态效果”设置。

验证示例：

```sh
flutter analyze --no-pub
flutter test --no-pub test/code_field_demo_test.dart test/motion_demo_test.dart
```
