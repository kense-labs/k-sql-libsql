# 远程嵌入式数据库接口草案

建议导入名为 `sql_libsql`。以下为讨论用伪签名，未承诺 K ABI。

```text
sync_replica(input, options) -> Result
libsql_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 连接与参数化语句，首个夹具使用「为远程嵌入式数据库构造最小有效连接与参数化语句，调用 sync_replica。对照组覆盖空表、NULL 和带引号的参数」 |
| 成功 | 返回类型行或受影响行数，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。事务出错后恢复或丢弃连接 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
