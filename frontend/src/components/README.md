# 组件系统文档

## 概述

本项目采用了现代化的组件化设计，提供了一套统一、可复用的UI组件库。所有组件都遵循统一的设计规范，确保整个应用的视觉一致性和用户体验。

## 设计系统

### 颜色系统
- **主色调**: `--color-primary` (蓝紫色渐变)
- **次要色**: `--color-secondary` (紫色)
- **功能色**: 成功(绿色)、警告(橙色)、错误(红色)、信息(蓝色)
- **中性色**: 灰色系列，用于文本、边框、背景

### 字体系统
- **字体族**: 'Helvetica Neue', Helvetica, 'PingFang SC'等
- **字体大小**: xs(12px) ~ 4xl(32px)
- **字体粗细**: light(300) ~ bold(700)

### 间距系统
- **基础间距**: xs(4px) ~ 6xl(64px)
- **统一的间距比例**: 确保视觉层次清晰

### 圆角系统
- **圆角大小**: xs(4px) ~ full(9999px)
- **统一的圆角风格**: 现代化的圆角设计

## 通用组件

### BaseButton
统一的按钮组件，支持多种类型、大小和状态。

**Props:**
- `type`: 按钮类型 (primary, secondary, success, warning, error, default, text, link)
- `size`: 按钮大小 (small, medium, large)
- `variant`: 按钮变体 (solid, outline, ghost, soft)
- `loading`: 加载状态
- `disabled`: 禁用状态
- `icon`: 图标
- `round`: 圆形按钮
- `block`: 块级按钮

**使用示例:**
```vue
<BaseButton type="primary" size="large" :loading="loading" @click="handleClick">
  提交
</BaseButton>
```

### BaseInput
统一的输入框组件，支持多种输入类型和状态。

**Props:**
- `type`: 输入类型 (text, password, email, number, textarea等)
- `size`: 输入框大小 (small, medium, large)
- `status`: 状态 (default, success, warning, error)
- `label`: 标签文本
- `placeholder`: 占位符
- `prefixIcon/suffixIcon`: 前缀/后缀图标
- `clearable`: 可清除
- `showPassword`: 密码显示切换
- `showWordLimit`: 字数限制显示

**使用示例:**
```vue
<BaseInput
  v-model="form.username"
  label="用户名"
  placeholder="请输入用户名"
  prefix-icon="User"
  clearable
/>
```

### BaseDialog
统一的对话框组件，提供一致的弹窗体验。

**Props:**
- `visible`: 显示状态
- `title`: 标题
- `icon`: 图标
- `width`: 宽度
- `showHeader/showFooter`: 显示头部/底部
- `showClose`: 显示关闭按钮
- `closeOnClickModal`: 点击遮罩关闭
- `center`: 居中显示
- `fullscreen`: 全屏显示

**使用示例:**
```vue
<BaseDialog
  v-model:visible="visible"
  title="确认操作"
  icon="Warning"
  width="400px"
>
  <p>确定要执行此操作吗？</p>
</BaseDialog>
```

## 认证组件

### LoginForm
登录表单组件，包含用户名密码登录和微信登录。

**Events:**
- `success`: 登录成功
- `switch-to-register`: 切换到注册
- `forgot-password`: 忘记密码

### RegisterForm
注册表单组件，包含完整的用户注册流程。

**Events:**
- `success`: 注册成功
- `switch-to-login`: 切换到登录
- `show-terms`: 显示用户协议
- `show-privacy`: 显示隐私政策

### ChangePasswordForm
修改密码表单组件，包含安全验证和提示。

**Events:**
- `success`: 修改成功

## 个人资料组件

### EditProfileForm
编辑个人信息表单组件，包含头像上传、信息编辑等功能。

**Events:**
- `success`: 编辑成功

## 模板组件

### SaveAsTemplateForm
保存为模板表单组件，用于将软件选择保存为模板。

**Events:**
- `success`: 保存成功

## 响应式设计

### 断点系统
- **sm**: 640px及以上
- **md**: 768px及以上  
- **lg**: 1024px及以上
- **xl**: 1280px及以上

### 工具类
提供了丰富的CSS工具类，包括：
- 网格系统: `grid`, `grid-cols-*`
- Flexbox: `flex`, `flex-col`, `items-center`, `justify-between`
- 间距: `gap-*`, `p-*`, `m-*`
- 文本: `text-*`, `font-*`
- 显示: `hidden`, `block`, `flex`

### 移动端优化
- 触摸友好的按钮尺寸 (最小44px)
- 防止iOS缩放的输入框字体大小
- 移动端专用的间距和布局
- 触摸设备的交互优化

## 使用指南

### 1. 导入组件
```javascript
import { BaseButton, BaseInput, LoginForm } from '@/components'
```

### 2. 使用设计系统变量
```css
.my-component {
  color: var(--color-primary);
  padding: var(--spacing-lg);
  border-radius: var(--radius-md);
  box-shadow: var(--shadow-sm);
}
```

### 3. 响应式设计
```vue
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-lg">
  <!-- 内容 -->
</div>
```

### 4. 主题定制
所有颜色、字体、间距等都通过CSS变量定义，可以轻松进行主题定制。

## 最佳实践

1. **一致性**: 始终使用设计系统中定义的颜色、字体、间距
2. **可访问性**: 确保足够的颜色对比度，支持键盘导航
3. **响应式**: 考虑不同屏幕尺寸的用户体验
4. **性能**: 合理使用组件，避免不必要的重渲染
5. **可维护性**: 遵循组件化原则，保持代码清晰

## 未来规划

- [ ] 添加更多通用组件 (Table, Pagination, DatePicker等)
- [ ] 支持暗色主题
- [ ] 添加动画系统
- [ ] 完善无障碍访问支持
- [ ] 组件文档和Storybook集成
