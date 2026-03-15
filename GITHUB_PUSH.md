# 推送到 GitHub

本地 Git 已初始化并完成首次提交。按以下步骤推送到 GitHub：

## 1. 在 GitHub 创建新仓库

1. 打开 https://github.com/new
2. **Repository name**：填写 `EchoMemory`（或你喜欢的名字）
3. **Description**：可选，如「拾光 - iOS 语音记忆 App」
4. 选择 **Public**
5. **不要**勾选 "Add a README"（本地已有）
6. 点击 **Create repository**

## 2. 添加远程并推送

在终端执行（将 `你的用户名` 替换为你的 GitHub 用户名）：

```bash
cd /Users/zhangxian/Desktop/cursor/拾光/EchoMemory

# 添加远程仓库
git remote add origin https://github.com/你的用户名/EchoMemory.git

# 推送到 GitHub（首次推送）
git push -u origin master
```

如果使用 SSH：

```bash
git remote add origin git@github.com:你的用户名/EchoMemory.git
git push -u origin master
```

## 3. 完成

推送成功后，在 GitHub 仓库页面即可看到项目代码。
