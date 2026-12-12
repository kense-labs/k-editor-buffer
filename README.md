# k-editor-buffer

K1261 · 文档缓冲模型 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

8 KiB UTF-8 文档，按字节半开区间替换且要求标量边界。保存八次撤销快照，恢复选区并递增版本。行列从零开始，按 LF 和标量计数。支持原子文件替换，未验证断电持久性、并发编辑、字簇列宽或重做。

## 使用与验证

在消费项目运行 `k add kense-labs/k-editor-buffer` 和 `k lock`，然后在源码中使用 `import editor_buffer;`。

[实现](editor_buffer.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

初始文本 a中b，版本 0–2，起止字节各 0–6。显式列举合法边界，对照前后缀拼接结果、失败保留、成功撤销与新版本。文件落盘、逆向选区和历史淘汰见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
