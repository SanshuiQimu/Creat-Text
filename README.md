# 化学智能题库 — 高中化学题库与在线组卷平台（私人本地免登录版）

> 参考「学科网」「组卷网」的产品形态独立设计 UI、数据库与业务逻辑。支持试题检索与多维组合筛选、参考答案与详细解析独立展开、手动/智能组卷、A4 试卷 PDF/Word 三版本导出、在线答题与自动判分/人工评分、错题本与知识点正确率、合规数据导入审核、AI 解析补全、化学公式编辑器。**私人本地使用，无需任何登录账号环节**，固定使用本地主档案（`User.id=1`）。

---

## 一、快速启动（Windows 推荐）

项目已完成前端生产构建（`frontend/dist` 已生成），默认使用 **SQLite** 开箱即用，无需安装数据库服务。

1. 确认本机有 Python 3.10+（本机已装 Python 3.13）。仅当修改前端源码后才需要 Node.js 18+。
2. **双击项目根目录的 `start.bat`**。
   - 自动检查并安装缺失的 Python 依赖（默认走阿里云 PyPI 镜像，失败自动切回官方源）。
   - 自动执行 `python scripts/init_db.py` 建表并幂等导入 **112 道自主原创示例题 + 14 个核心知识点模块 + 3 张原创实验/流程示意图**（重复执行不会重复插入）。
   - 启动 FastAPI 并自动打开浏览器。
3. 浏览器访问：
   - 网站首页：`http://127.0.0.1:8000`
   - Swagger 接口文档：`http://127.0.0.1:8000/docs`

停止服务：关闭黑色命令行窗口或按 `Ctrl + C`。

**手机/平板局域网访问（同一 Wi-Fi）**：启动命令绑定 `0.0.0.0:8000`。在 Windows 防火墙允许 Python/8000 端口后，用手机浏览器访问 `http://<电脑局域网IP>:8000`。前端布局自适应手机与平板。

### 开发热更新模式

双击 `start_dev.bat`（需要 Node.js）：
- 后端窗口：`http://127.0.0.1:8000`（uvicorn `--reload`）
- 前端窗口：`http://127.0.0.1:5173`（Vite HMR，`/api` 与 `/uploads` 自动代理到 8000）

手动命令：
```bash
# 1. 安装依赖（首次）
python -m pip install -r backend/requirements.txt
cd frontend && npm install && npm run build && cd ..

# 2. 初始化数据库（幂等）
python scripts/init_db.py

# 3. 生产单端口启动（FastAPI 托管前端 dist + API + 上传图片）
cd backend
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

---

## 二、技术架构与目录结构

- **前端**：React 18 + TypeScript + Vite 5 + Tailwind CSS + KaTeX + Lucide Icons。
- **后端**：Python FastAPI + SQLAlchemy 2.0 + Pydantic 2。
- **数据库**：默认 SQLite（`backend/data/chem_bank.db`，外键约束开启）；通过 `DATABASE_URL` 无缝切换 **PostgreSQL**（已带 `psycopg[binary]` 驱动与专用建表 SQL）。
- **导出**：ReportLab 生成中文字体内嵌 A4 PDF；python-docx 生成 A4 Word（含页脚 `PAGE/NUMPAGES` 页码域、上下标 run、表格与图片）。
- **文件存储**：本地 `backend/data/uploads`（题目图片/头像），原始导入归档在 `backend/data/raw`，导出临时文件在 `backend/data/exports`。

```
new-chat-1/
├── start.bat                     # Windows 一键安装依赖、初始化数据库、构建检查并启动
├── start_dev.bat                 # 前后端热更新开发模式
├── .env.example                  # 数据库 / AI / OCR 环境变量模板（复制为 .env）
├── README.md
├── scripts/
│   ├── init_db.py                # 建表 + 幂等导入 112 道原创题种子
│   ├── generate_pg_sql.py        # 由 ORM 元数据生成 PostgreSQL DDL
│   └── postgresql_schema.sql     # 18 张表的 PostgreSQL 建表 SQL
├── docs/
│   └── DATABASE_DESIGN.md        # 数据库 ER 图、18 张表字段与业务约束详解
├── backend/
│   ├── requirements.txt
│   ├── app/
│   │   ├── main.py               # FastAPI 入口、CORS、静态资源、SPA 深链接回退
│   │   ├── config.py             # 环境变量、枚举、路径
│   │   ├── database.py / models.py / schemas.py
│   │   ├── routers/              # meta.py / questions.py / papers.py / admin_data.py
│   │   └── services/             # 种子、智能抽题、导入解析、AI 解析、导出、爬虫、工具
│   ├── data/                     # chem_bank.db + uploads / raw / exports
│   └── tests/                    # pytest 全业务流程测试（9 个测试类场景）
└── frontend/
    ├── dist/                     # 已构建好的生产前端（FastAPI 直接托管）
    └── src/                      # 组件、页面、全局状态、API 客户端
```

---

## 三、已实现功能对照

| 模块 | 功能实现情况 |
|---|---|
| 首页 | Logo/导航、全局搜索（查数据库）、高一/高二/高三入口、高考真题/各省模拟/月考期中期末/专题专区、最新上传、热门排行榜、最新知识点、公告弹窗；**题目总数、试卷数、知识点数、年级/题型分布全部实时来自数据库统计接口**。初始 112 题全部为原创，因此高考真题专区真实显示 0，绝不把原创标为真题。 |
| 试题中心 | 年级（3）、题型（8）、难度（4）、来源类别（8）、14 个知识点、专区、省份、关键词、仅收藏等多维任意组合筛选，URL 参数同步、选中标签移除、多种排序、分页、每页条数、移动端筛选弹窗。 |
| 试题卡片与详情 | 每题显示编号 `Q000xxx`、题干、题型、难度、知识点、来源、年级、分值；收藏按钮真实切换并持久化；加入组卷按钮联动全局试题篮抽屉。**独立详情页默认隐藏答案与解析**，提供两个按钮 + 两个独立 Toggle 分别展开参考答案与详细解析。解析含考查点、思路、公式、方程式、步骤计算、选项分析、易错提醒，并推荐同类题。 |
| 手动组卷 | 题库逐道选题、删除、上移/下移/拖拽调序、按题型整理、修改单题分值实时算总分、替换同类题（自动排除已选题）、新建/编辑整卷原子保存（`PUT /api/papers/{id}/full`）、载入已有试卷。 |
| 智能组卷 | 自定义名称、学校、年级、考试类型、总分、时长、各题型数量、4 档难度百分比、知识点范围；Hamilton 最大余数法分配难度配额、知识点多样性优先、不重复抽题、严格/宽松缺题模式、明确的题量不足与难度替代提示、自动配分精确等于设定总分；抽题预览支持单题替换、改分、删题、保存并预览导出。 |
| 试卷预览与导出 | 学校名称、考试名称、年级/班级/姓名/考号信息栏、考试时间、总分、大题标题、分值、答题区域、页码。支持 **学生版（无答案）/ 教师版（含参考答案）/ 教师解析版（含详细解析）× PDF / Word = 6 种组合真实文件下载**，另有 A4 网页分页预览与浏览器打印。 |
| 题干/答案/解析分离存储 | 数据库独立字段 `content`、`correct_answer`、`analysis`，导出器按版本选择读取字段；另有 AI 草稿隔离字段 `ai_analysis_draft` 与来源元数据 `analysis_meta`。 |
| 数据导入与审核 | 支持 `.docx / .pdf / .html / .txt / 图片` 上传、嵌入图片提取、扫描 PDF 转图片后 OCR；自动拆分题号、选项、答案、解析，题型推断、14 大知识点关键词分类、SequenceMatcher 相似查重、**9 项完整性/合规检查**；未审核不公开。 |
| AI 解析补全 | 导入项或正式题均可一键补全解析草稿；配置 `AI_API_KEY` 时调用 OpenAI 兼容模型，未配置时自动使用本地化学规则生成结构化草稿。**强制标注「AI 生成，待审核」**，写入 `analysis_ai_generated=True`，未勾选人工核对批准（`approve_ai=true`）后端拒绝入库，绝不冒充原网站解析。 |
| 化学公式编辑器 | 可视化编辑器支持输入 `H2SO4`、`Fe3+`、`SO4^2-`、`<->` 自动转为规范上下标与可逆符号 ⇌，提供常用离子/硫酸根/铵根一键插入、有机结构式片段与 LaTeX 片段、实时预览；题干、答案、解析及选项编辑器均可插入 HTML 上下标或上传图片。 |
| 合规网页采集 | 数据源登记（强制授权类型与权限状态）、robots.txt 校验、域名白名单、请求间隔强制 ≥3 秒、不跟随跨域重定向；任务支持启动、暂停（0.25s 轮询状态及时停止）、恢复、失败 URL 重试、取消、错误日志、原始 HTML 归档、去重并进入待审核区。 |
| 在线答题 | 由试卷、收藏、错题或任意题目列表发起练习；单选/多选点选、主观题填写；防抖自动保存 + 手动保存 + 离开页保存；单题专注/整卷浏览双模式、答题卡跳转、用时统计；交卷客观题自动判分，主观题人工评分面板，评分完成生成总分、各知识点正确率，错题自动进入错题本；交卷前接口屏蔽答案防止泄题。 |
| 我的题库与个人中心 | 我的收藏、我的组卷（改名/删除/导出/在线答题）、答题记录、错题本（备注/掌握标记/未掌握错题重练）、我的上传；个人资料与头像、修改本地档案密码（仅哈希存储，**不启用登录页**）、偏好设置、运行环境能力检测。 |
| 后台管理 | 数据统计看板、用户档案管理（id=1 主档案不可删）、全量试题（含待审/下架题）审核/上下架/编辑/删除/AI 解析审核、试卷管理、知识点 CRUD、数据源与授权记录 CRUD、公告 CRUD、系统设置。 |

---

## 四、切换 PostgreSQL 数据库

默认 `DATABASE_URL` 为 SQLite，不用配置任何环境变量。

使用 PostgreSQL 时：
1. 安装 PostgreSQL 15+ 并登录管理账号创建数据库和用户（例如库名 `chem_bank`、用户 `chemuser`）。
2. 编辑项目根目录 `.env`（若不存在先复制 `.env.example`）：
   ```ini
   DATABASE_URL=postgresql+psycopg://chemuser:chem_pass@127.0.0.1:5432/chem_bank
   ```
3. 建表方式二选一：
   - **自动方式（推荐）**：直接运行 `python scripts/init_db.py`，SQLAlchemy 会按 PostgreSQL 方言自动建表并导入 112 道原创种子题。
   - **手工 SQL 方式**：执行
     `psql -U chemuser -d chem_bank -f scripts/postgresql_schema.sql`
     然后运行 `python scripts/init_db.py` 写入种子数据（种子插入幂等，不会重复）。
4. 正常启动服务即可，个人中心「运行与扩展能力检测」会显示数据库引擎为 PostgreSQL。

> 也可以将 `.env` 中 `DATABASE_URL` 写成 `postgresql+psycopg://postgres:你的密码@localhost:5432/chem_bank`（管理员本机测试）。

---

## 五、AI 解析补全与 OCR 扩展配置

### 1. 外部大模型（可选）

在项目根目录 `.env` 中填写兼容 OpenAI `/chat/completions` 接口的参数并重启后端：

```ini
AI_BASE_URL=https://api.deepseek.com/v1
AI_API_KEY=sk-xxxxxxxx
AI_MODEL=deepseek-chat
```
不填时功能依然可用：后端自动使用内置高中化学规则模板生成包含考查点、思路、原理/方程式、计算/操作分析、易错点与格式的 8 段草稿，并明确标注来源为本地规则或外部模型，同样受「AI 生成，待审核」门禁保护。

### 2. 图片 OCR（可选）

本机当前未安装 Tesseract 命令行引擎，因此图片导入时**不会伪造识别结果**，而是将原图保留进待审核记录供人工录入/补充文字。
若需自动 OCR：
1. Windows 下载安装 Tesseract-OCR（安装时勾选中文简体语言包 `Chinese (Simplified)`）。
2. 若安装目录已加入系统 PATH，重启服务即可自动检测；否则在 `.env` 指定：
   ```ini
   TESSERACT_CMD=C:/Program Files/Tesseract-OCR/tesseract.exe
   ```
3. 到「个人中心 → 账号与系统设置」可看到本地 Tesseract 状态变为已安装可用。

---

## 六、版权与合规说明

- 初始数据库 112 道题全部由程序按参数化化学模型自主编写，标注 `license_type="自主原创（本平台编写）"`、`permission_status="original"`，配图也是本地 Pillow 绘制的原创示意图。原创模拟题来源名称明确写「非官方真题」。
- 平台公开题库的查询条件强制为：`review_status == approved` 且 `permission_status ∈ {original, open, public_domain, licensed}` 且 `is_public == true`。
- 采集器与导入器不绕过登录、付费、验证码或反爬措施；学科网、组卷网等商业平台的受版权保护题目未经作者/平台授权不得批量复制入库。若您已合法取得某批试题授权，可通过上传导入或合规采集模块导入并如实填写授权类型与来源 URL。

---

## 七、测试与数据备份

### 运行自动化测试

```bash
python -m pytest backend/tests -v
```

测试使用独立临时 SQLite 数据库与本地临时 HTTP 服务器（不会污染正式 `chem_bank.db`），覆盖：
- 数据库初始化与 112 题种子完整性、知识点计数一致性；
- 高三 + 知识点 + 题型 + 难度多维组合筛选、搜索、详情、收藏；
- 化学公式格式化；
- 手动组卷增删改排序替换、`PUT /full` 整卷保存、智能抽题不重复/总分精确/题量不足提示；
- 6 种 PDF/Word 导出真实文件并用 PyMuPDF / python-docx 读回校验页眉、版本答案隔离；
- 在线答题自动保存、交卷前防泄题、客观题判分、主观题人工评分、知识点正确率与错题本同步；
- 手工录入 + AI 解析门禁（未批准拒绝、批准后可查）+ Word 导入选项切分；
- 后台试题审核、正式题 AI 草稿审核、用户/公告/设置 CRUD；
- 真实本地 HTTP 采集器的授权拦截、暂停/恢复、失败 URL 重试成功、跨域白名单跳过、待审核隔离。

### 数据备份

停止 `start.bat` 服务窗口后，备份整个 `backend/data` 目录即可（包含 `chem_bank.db`、上传图片、原始导入归档与导出缓存）。
