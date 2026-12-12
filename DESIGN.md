# 文档缓冲模型设计

## 责任范围

在文本编辑器场景中处理文档版本与编辑指令，仅负责文档缓冲模型，向调用方交付增量编辑结果。同领域的其他功能保持独立，见[职责分工](https://github.com/kense-labs/kense/tree/main/ecosystem/tracks/editor.md)。

## 技术路径

- 建议采用独立设计。先核对 ui,kstudio 已提供的能力，记录可以直接复用的接口和缺口。
- 依赖评审建议为「[k-text-utf8](https://github.com/kense-labs/k-text-utf8)」。这些引用只用于设计评审，不代表运行时依赖。
- 调用 `apply_edit` 时的约束为「失效版本的编辑须拒绝或重定位」。资源的归属、失败后的状态和释放时机须写入实现说明。

## 首版完成条件

提交最小调用示例，独立运行[验收用例](ACCEPTANCE.md)，记录 K 编译器版本、平台和失败输出。完成后在主仓库更新成熟度。
