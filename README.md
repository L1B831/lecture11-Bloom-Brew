# Bloom & Brew · 心情奶茶店

基于 Flutter + Three.js 的心情奶茶店 APP。打开 APP 先看一段 12 秒的 3D 电影运镜长镜头——从高空俯瞰蓝花楹街角，绕房子一圈，推远看全景，再缓慢推到奶茶店门口；推开门，针织帽女孩（小张店员）迎接你，陪你聊天、安慰你，根据你的心情推荐一杯刚刚好甜的奶茶。

## 为什么叫 Bloom & Brew

- **Bloom**：蓝花楹花开花落，像情绪有起有落
- **Brew**：一杯奶茶冲煮出来，把心情慢慢调好

**a cup for every mood** —— 每种心情都有一杯对应的奶茶。

## 界面预览

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/3d_03_panorama_night.png" width="200" alt="推远全景 夜晚"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/3d_03_panorama_day.png" width="200" alt="推远全景 白天"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/3d_03_panorama_dusk.png" width="200" alt="推远全景 黄昏"/>

  <em>3D 推远全景</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/3d_04_door.png" width="200" alt="推到门口"/>

  <em>3D 推到门口</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_01_1diary.png" width="200" alt="心情日记 1"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_01_2diary.png" width="200" alt="心情日记 2"/>

  <em>心情日记</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_02_recommeng.png" width="200" alt="推荐奶茶"/>

  <em>推荐奶茶</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_03_1postcard.png" width="200" alt="奶茶书信 1"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_03_2postcard.png" width="200" alt="奶茶书信 2"/>

  <em>奶茶书信</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_04_record.png" width="200" alt="摄入记录"/>

  <em>摄入记录</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_05_favorites.png" width="200" alt="我的收藏"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_06_wooden_box.png" width="200" alt="小木盒"/>

  <em>我的收藏 · 小木盒</em>
</p>

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_07_1settings.png" width="200" alt="设置 1"/>
  &nbsp;
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/app_07_2settings.png" width="200" alt="设置 2"/>

  <em>设置</em>
</p>

## 下载安装

**Android**：从 [Releases](https://github.com/L1B831/lecture11-Bloom-Brew/releases/latest) 下载 APK 安装

<p align="center">
  <img src="https://github.com/L1B831/lecture11-Bloom-Brew/raw/main/screenshots/download_qr.png" width="180" alt="Android 版下载二维码" title="扫码下载 Android 版"/>
</p>

扫码后若微信拦截下载，请点右上角菜单 →「在浏览器打开」，浏览器下载后点击安装（需允许安装未知来源应用）。

## 功能

### 1. 3D 电影运镜开场
- 12 秒连续镜头：高空俯瞰 → 边转边降绕房 → 推远全景 → 缓慢推到门口
- Catmull-Rom 平滑路径，无卡顿顿挫
- 花瓣渐进飘落：开场 3 片 → 绕房 10 片 → 门口 50 片
- 运镜结束后 6 个按钮从墙壁淡入浮现（白天/黄昏/夜晚、复位、看店门、落花）
- 「推门进去 →」按钮浮现，点击进入 APP 主页面

### 2. 心情日记（推门进去后）
- 日记本卡片：标题「日记本」+ 日期 + 「初次见面，你好鸭？」+ 「那么现在，告诉我你的心情吧」+ 针织帽女孩图片 + 「好的这就开始」按钮
- 小张店员聊天：先安慰几句（「没关系的，我陪你」），再根据心情推荐奶茶
- 支持「换一杯」：过滤已推荐的，推荐别的奶茶

### 3. 推荐奶茶（12 杯真实品牌）
| 品牌 | 产品 | 热量 | 适合心情 |
|---|---|---|---|
| 瑞幸 | 生椰拿铁 | 179 kcal | sad |
| 瑞幸 | 橙C美式 | 120 kcal | happy |
| 瑞幸 | 小黄油拿铁 | 268 kcal | sad |
| 星巴克 | 焦糖玛奇朵 | 250 kcal | calm |
| 星巴克 | 抹茶拿铁 | 200 kcal | tired |
| 星巴克 | 太妃榛果拿铁 | 330 kcal | calm |
| 喜茶 | 多肉葡萄 | 280 kcal | tired |
| 喜茶 | 芝芝莓莓 | 220 kcal | anxious |
| 喜茶 | 烤黑糖波波牛乳 | 340 kcal | tired |
| 喜茶 | 椰椰芒芒 | 240 kcal | happy |
| 茶百道 | 豆乳玉麒麟 | 310 kcal | sad |
| 茶百道 | 杨枝甘露 | 260 kcal | excited |

- 奶茶卡片：emoji 图标 + 品牌 + 产品名 + 配料 + 热量 + 价格 + 「就选这杯」按钮
- 「更多推荐奶茶」按钮：点击跳转到推荐奶茶页
- 「就选这杯」：直接跳转到奶茶书信页（不显示「已加入摄入记录」）

### 4. 奶茶书信
- 顶部导航栏「奶茶书信」+「写一封只给今天看的信」小字
- 心情场景框框：根据奶茶心情显示对应场景（sad=🌧️雨天、tired=🌙深夜、anxious=🍃蓝花楹、happy=☀️阳光…）
- 初始显示封住的明信片：邮票 + 「这封信还没拆开」+「拆开信封」按钮
- 点击「拆开信封」后生成内容：寄语根据奶茶心情生成（sad=「放进生椰拿铁里化开」、tired=「一杯抹茶拿铁」…）
- 「收进木盒」按钮：保存明信片到小木盒

### 5. 小木盒
- 心情日记页右上角小木盒按钮（`inventory_2_outlined` 图标）
- 显示所有已保存的明信片：店名 + 日期 + 寄语 + 奶茶名 + 签名
- 空状态：「小木盒还空着」+ 提示文字

### 6. 摄入记录
- 圆环统计：本月杯数 / 总热量 / 总花费（可点击切换高亮）
- 日历 GridView：日一二三四五六，标记喝过的日期，可点击选中
- 最近喝过列表：奶茶名 + 日期 + 热量 + 删除按钮（带确认对话框）

### 7. 我的收藏
- 搜索栏 + 标签（收藏/最近/热门/历史）
- 收藏列表：奶茶名 + 价格 + 糖度 + 日期 + 热量
- 长按删除

### 8. 设置
- 浅色/深色主题切换
- 字体选择
- **AI 小助手**：开关，点击开启弹出「此功能待接入」
- 帮助与反馈 / 版本号
- 退出登录

## 技术栈

- **Flutter**：页面布局、状态管理、本地存储（SharedPreferences + SQLite）
- **Three.js**：3D 场景（建筑、蓝花楹树、街灯、长椅、自行车、花瓣粒子）
- **webview_flutter**：3D 场景嵌入 APP
- **Catmull-Rom 曲线**：相机运镜路径平滑

## 开发

```bash
flutter pub get
flutter build apk --debug
flutter run -d <device-id>
```

## 隐私

所有数据（聊天记录、收藏、明信片、摄入记录）仅存储在设备本地，无网络请求，无需联网。
