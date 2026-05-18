# Docker Images Pusher

使用Github Action将国外的Docker镜像转存到阿里云私有仓库，供国内服务器使用，免费易用<br>
- 支持DockerHub, gcr.io, k8s.io, ghcr.io等任意仓库<br>
- 支持最大40GB的大型镜像<br>
- 使用阿里云的官方线路，速度快<br>

视频教程：https://www.bilibili.com/video/BV1Zn4y19743/

作者：**[技术爬爬虾](https://github.com/tech-shrimp/me)**<br>
B站，抖音，Youtube全网同名，转载请注明作者<br>

## 使用方式


### 配置阿里云
登录阿里云容器镜像服务<br>
https://cr.console.aliyun.com/<br>
启用个人实例，创建一个命名空间（**ALIYUN_NAME_SPACE**）
![](/doc/命名空间.png)

访问凭证–>获取环境变量<br>
用户名（**ALIYUN_REGISTRY_USER**)<br>
密码（**ALIYUN_REGISTRY_PASSWORD**)<br>
仓库地址（**ALIYUN_REGISTRY**）<br>

![](/doc/用户名密码.png)


### Fork本项目
Fork本项目<br>
#### 启动Action
进入您自己的项目，点击Action，启用Github Action功能<br>
#### 配置环境变量
进入Settings->Secret and variables->Actions->New Repository secret
![](doc/配置环境变量.png)
将上一步的**四个值**<br>
ALIYUN_NAME_SPACE,ALIYUN_REGISTRY_USER，ALIYUN_REGISTRY_PASSWORD，ALIYUN_REGISTRY<br>
配置成环境变量

### 添加镜像
打开images.txt文件，添加你想要的镜像 
可以加tag，也可以不用(默认latest)<br>
可添加 --platform=xxxxx 的参数指定镜像架构<br>
可使用 k8s.gcr.io/kube-state-metrics/kube-state-metrics 格式指定私库<br>
可使用 #开头作为注释<br>
![](doc/images.png)
文件提交后，自动进入Github Action构建

### 使用镜像
回到阿里云，镜像仓库，点击任意镜像，可查看镜像状态。(可以改成公开，拉取镜像免登录)
![](doc/开始使用.png)

在国内服务器pull镜像, 例如：<br>
```
docker pull registry.cn-hangzhou.aliyuncs.com/shrimp-images/alpine
```
registry.cn-hangzhou.aliyuncs.com 即 ALIYUN_REGISTRY(阿里云仓库地址)<br>
shrimp-images 即 ALIYUN_NAME_SPACE(阿里云命名空间)<br>
alpine 即 阿里云中显示的镜像名<br>

### 多架构
需要在images.txt中用 --platform=xxxxx手动指定镜像架构
指定后的架构会以前缀的形式放在镜像名字前面
![](doc/多架构.png)

### 镜像重名
程序自动判断是否存在名称相同, 但是属于不同命名空间的情况。
如果存在，会把命名空间作为前缀加在镜像名称前。
例如:
```
xhofe/alist
xiaoyaliu/alist
```
![](doc/镜像重名.png)

### 定时执行
修改/.github/workflows/docker.yaml文件
添加 schedule即可定时执行(此处cron使用UTC时区)
![](doc/定时执行.png)

## Codex 对话卡住的一键排查
如果 Codex 上的智能体对话卡住、一直转圈或无法继续回复，可以先在仓库根目录运行下面的非破坏性排查脚本：

```bash
./scripts/codex_chat_repair.sh
```

如需同时尝试升级本机 Codex CLI，可运行：

```bash
./scripts/codex_chat_repair.sh --upgrade-codex
```

脚本会检查 Git 工作区、Node.js/npm/Codex CLI、`OPENAI_API_KEY` 是否存在、OpenAI 状态接口和 API 连通性，并给出下一步恢复建议；不会打印密钥内容，也不会自动重置或删除本地配置。

### Codex 里某个对话/任务不见了怎么办
如果 Codex 任务列表里找不到某个对话（例如“股票量化交易智能体”），先按下面顺序排查：

1. 确认当前登录的是创建该任务的同一个 ChatGPT/Codex 账号，以及同一个团队或工作区。
2. 在 Codex 任务列表里清空搜索词、仓库、环境、分支、状态等筛选条件，然后重新搜索任务标题关键词。
3. 检查是否误进了归档视图；如果 URL 里有 `tab=archived`，切回普通任务列表；如果普通列表没有，也到归档视图里找一次。
4. 用浏览器历史记录搜索任务标题、仓库名、分支名或 Codex 页面，尝试直接打开旧任务 URL。
5. 到 GitHub 仓库里查看最近的分支、commit 和 PR；即使 Codex 任务卡片不见了，已经推送的代码或 PR 通常仍可在仓库侧找回。
6. 如果换浏览器、无痕窗口、刷新页面后仍找不到，记录任务名称、仓库、分支、最后可见时间和当前账号，联系 OpenAI 支持排查任务列表/账号侧问题。

如果只是想继续开发，不要等旧对话恢复：直接新建一个 Codex 任务，把“股票量化交易智能体”的目标、仓库路径、分支名、上一次做到哪里，以及需要修复的问题贴进去继续。
