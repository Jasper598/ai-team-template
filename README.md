# ai-team-template

AI 团队开发模板 · 任务分支、自动检查与负责人验收

主人是 CEO，确定产品优先级，决定重大取舍，验收并最终批准合并。AI 团队负责拆分、实现、测试和跟进评审。具体规则见 [AGENTS.md](AGENTS.md)。

## 从一个任务开始

1. 按 [Issue 模板](.github/ISSUE_TEMPLATE/task.md) 定义一个可独立交付的结果和验收条件。
2. 从最新主干创建独立分支和 worktree。例如，任务 #42 可以这样开工。

   ```sh
   git fetch origin
   git worktree add -b feat/42-search ../task-42 origin/main
   cd ../task-42
   ```

3. 小步提交，在该 worktree 自测后推送 `git push -u origin HEAD`。按 [PR 模板](.github/pull_request_template.md) 提交到 `main`，用 `Closes #42` 关联任务。
4. 作者跟进检查和评审，提交复验步骤、实际结果和剩余风险，交给主人验收。

## 多个 PR 如何并行

每项任务独占一个 Issue、worktree、分支和 PR。互不依赖的改动可以同时推进。若前后端共享接口，先提交接口契约 PR，再并行开发。依赖方保留 Draft，列出前置 PR、共享文件和合并顺序。

前置或相关 PR 合并后，其余作者在各自的干净工作树中执行 `git fetch origin` 和 `git merge origin/main`。冲突交给原作者协调处理。重新运行基础检查及受影响的测试，推送更新，补齐验收结果。前置条件满足后转为正式评审，失效的批准须重新确认。

## 本地与 CI

先把新文件加入版本控制。在仓库根目录运行以下命令，Windows 可用 Git Bash。

```sh
bash scripts/check.sh
```

[CI](.github/workflows/ci.yml) 在发往 `main` 的 PR 和 `main` 更新时运行同一脚本，检查关键文档非空、误跟踪的环境文件及冲突标记。保留服务示例时还会执行下方的配置校验。按项目需要把前端构建、后端测试、数据库迁移或接口契约测试加入检查。

CI 按 PR 编号分组，新提交只取消同一 PR 正在运行的旧检查。分支事件按 ref 分组。任务依赖、同步主干、评审与主人批准由团队落实，CI 不会自动合并。

## 可选的本地服务

仅在需要 PostgreSQL 或 Redis 时使用 [Compose 示例](compose.dev.yaml)。安装 Docker Compose 后可先校验配置，无需启动容器或提供密码。

```sh
docker compose -p ci -f compose.dev.yaml --profile dev config --quiet
```

启动前通过当前终端的环境变量为所需服务注入独立的临时密码，分别使用 `DEV_POSTGRES_PASSWORD` 和 `DEV_REDIS_PASSWORD`。每个 worktree 使用唯一的项目名，以下命令中的 `demo-42` 全部替换成自己的项目名。

```sh
# 前台运行。只需一个服务时，在 up 后加 postgres 或 redis。
docker compose -p demo-42 -f compose.dev.yaml --profile dev up

# 在同一工作树的另一个终端查询实际端口
docker compose -p demo-42 -f compose.dev.yaml --profile dev port postgres 5432
docker compose -p demo-42 -f compose.dev.yaml --profile dev port redis 6379

# 前台按 Ctrl+C 停止后清理本项目的容器和网络
docker compose -p demo-42 -f compose.dev.yaml --profile dev down
```

服务只发布到 `127.0.0.1` 的动态端口。各项目使用独立网络，数据放在容器的 `tmpfs`，**停止即丢失**。只用模拟数据，勿用于生产。
