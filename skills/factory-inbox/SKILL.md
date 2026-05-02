---
name: factory-inbox
description: 将任意格式文件（DOCX/XLSX/PPTX/PDF/直接输入文本）转为 Markdown，按日期命名，存入冷轧三分厂 Obsidian 工厂资料库 `0-Daily/`。用户说"入库"、"存入工厂资料库"、"把这个文件存入 Obsidian"、"factory inbox"，或直接发送文件路径并表达归档意图时激活。
---

# factory-inbox

将原始文件（或直接输入的文本）归档到工厂 Obsidian 资料库 Raw 层，附 AI 点评。

## 配置

| 项目 | 路径 |
|------|------|
| 资料库根目录 | `/Volumes/ORICO2/Obsidian_ssd/1-Factory` |
| Raw 层 | `0-Daily/` |
| Assets | `0-Daily/assets/` |
| Log | `8-Wiki/log.md` |
| markitdown | `/opt/homebrew/bin/python3.13` |
| 可信度规则 | 见 `references/credibility.md` 或 CLAUDE.md §2 |

## 工作流

### 1. 解析输入

从用户输入提取：
- `source`：文件绝对路径 **或** 直接粘贴的文本内容
- `date`：用户指定日期（YYYY-MM-DD），未指定用今天
- `name`：用户指定名称，未指定则从文件名清洗规则：去扩展名、空格→连字符、去特殊字符、保留中文/字母/数字/连字符/下划线。
  - 示例：`2024年Q2质量报告 (最终版).docx` → `2024年Q2质量报告-最终版`
  - 示例：`meeting notes 04-25.pdf` → `meeting-notes-04-25`

### 2. 转换为 Markdown

**文件路径输入：**
```bash
/opt/homebrew/bin/python3.13 -c "
from markitdown import MarkItDown
md = MarkItDown()
result = md.convert('{source_path}')
print(result.text_content)
"
```
- `.md` 文件跳过转换，直接读取
- 转换失败则报错，不写入

**直接文本输入：** 以原文本为正文，无需转换。

### 3. 处理图片

makritdown 转换后，检查输出文本中是否包含本地图片引用（如 `![](xxx.png)`）：
- **有本地图片引用：**
  1. 若图片文件存在，移动到 `0-Daily/assets/{文件名}`
  2. 更新 Markdown 中的引用为 `assets/{文件名}`
  3. `assets/` 不存在时自动创建：`mkdir -p 0-Daily/assets`
- **无本地图片引用：** 跳过，不处理
- **图片文件找不到：** 保留原引用，在回报中注明「图片 {文件名} 未找到，引用保留原样」

### 4. 判定可信度

根据文件名/内容判定 A/B/C/?。规则见 `references/credibility.md`。
无法判定时写 `credibility: ?` 并提示用户。

### 5. 生成 AI 点评

```markdown
## AI 点评

- **核心事项：** {主要议题，1-2句}
- **主要责任人：** {括号内人名，去重，逗号分隔}
- **关注信号：** {含「故障/异常/脱焊/变形/漏雨/叫停/待确认」等的条目标 ⚠️；无则写「暂无异常信号」}
```

### 6. 检查点 & 写入文件

目标路径：`0-Daily/{date}-{name}.md`

**写入前检查（以下情况需暂停并告知用户，等待确认后再继续）：**
- 目标文件已存在 → 提示「0-Daily/{date}-{name}.md 已存在，是否覆盖？(y/N)」，用户未明确确认则跳过
- 批量入库超过 3 个文件 → 列出文件清单，等用户确认后批量处理

**可自动执行（无需确认）：**
- `0-Daily/assets/` 目录不存在时自动创建
- 单文件入库且目标不存在时直接写入

Frontmatter：
```yaml
---
domain: work
type: raw
status: active
date: {date}
source: {原始文件名（含扩展名）或 "直接输入"}
credibility: {A|B|C|?}
credibility_label: {最高可信度|中等可信度|参考可信度|待确认}
tags:
  - inbox
  - raw
---
```

正文 + AI 点评追加在末尾。

### 7. 更新 Log

追加到 `8-Wiki/log.md`：
```
| 📥 | ingest | {目标文件名}（credibility: {X}）| ⏳ 待 Ingest |
```

### 8. 回报

```
✅ 已入库

- 来源：{source}
- 目标：0-Daily/{date}-{name}.md
- 可信度：{X}（{label}）
- 字数：约 {N} 字
- Log：已追加到 8-Wiki/log.md

💬 AI 点评
{纯文字版点评}
```

## 批量入库

多个文件路径：先列出文件清单（数量、路径）告知用户，超过 3 个文件时等用户确认后再逐个处理，最后汇总报告。

## 错误处理

| 情况 | 处理 |
|------|------|
| 文件不存在 | 报错，不写入 |
| 转换失败 | 报错附原因，不写入 |
| assets 目录不存在 | 自动创建 |
| 可信度无法判定 | 写 `?`，提示用户 |

## 约束

- 不自动触发 Ingest（Raw 层归档与 Wiki Ingest 分离）
- 命名格式固定：`YYYY-MM-DD-{name}.md`
