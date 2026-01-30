# Java 容器化开发环境

通过 Docker Compose 提供多版本 JDK 环境和常用中间件，无需在本机安装 Java。

## 基本概念

你的代码放在本机的 `~/workspace` 目录，但**编译和运行都在 Docker 容器里**进行。

**好处：**
- **环境一致** - 容器里的 JDK、Maven 版本固定，不受本机配置影响
- **多版本切换** - JDK 8/17/21 自由切换，互不干扰
- **干净隔离** - 容器用完即删，不污染系统

**目录映射：**
```
本机 ~/workspace  <-->  容器 /workspace
```

## 快速开始

### 前置条件

- 安装 [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- 创建工作目录：`mkdir -p ~/workspace`

### 使用流程

1. 把 Java 项目放到 `~/workspace/` 下
2. 进入本项目目录：`cd java-dev-platform`
3. 用 `make` 命令操作

## 常用命令

输入 `make help` 可随时查看所有命令。

### JDK 交互环境

```bash
make jdk              # 进入 JDK 21 环境（默认）
make j8               # 快捷方式，进入 JDK 8
make j17              # 快捷方式，进入 JDK 17
make j21              # 快捷方式，进入 JDK 21
```

进入后可运行 `java`、`javac` 等命令，输入 `exit` 退出容器。

### Maven 构建

```bash
make mvn                          # 构建当前目录（clean install -DskipTests）
make mvn DIR=my-project           # 构建 ~/workspace/my-project
make mvn CMD=test                 # 运行测试
make mvn CMD="compile exec:java -Dexec.mainClass=Hello"  # 编译并运行
```

**命令解析示例：**
```bash
make mvn DIR=hello-java CMD="compile exec:java -Dexec.mainClass=Hello"
```
- `make mvn` - 启动 Maven 容器
- `DIR=hello-java` - 进入 `/workspace/hello-java` 目录
- `CMD="..."` - 执行 `mvn compile`（编译）+ `exec:java`（运行 Hello 类）

### 数据库管理

```bash
make db-up      # 启动 PostgreSQL 和 Redis
make db-down    # 停止数据库
make status     # 查看运行中的容器
make clean      # 清理所有容器和网络
```

## 实际操作示例

创建一个 `hello-java` 项目并运行：

**1. 创建项目目录**
```bash
mkdir -p ~/workspace/hello-java/src/main/java
```

**2. 编写代码**

在 `~/workspace/hello-java/src/main/java/Hello.java`：
```java
public class Hello {
    public static void main(String[] args) {
        System.out.println("你好，Java！");
    }
}
```

**3. 进入容器编译运行**
```bash
cd ~/java-dev-platform
make jdk DIR=hello-java
```

在容器内：
```bash
cd src/main/java
javac Hello.java      # 编译
java Hello            # 运行，输出：你好，Java！
exit                  # 退出容器
```

## 数据库连接

启动数据库：`make db-up`

### PostgreSQL

| 配置项 | 值 |
|--------|-----|
| 主机 | `localhost`（本机）或 `postgres`（容器内） |
| 端口 | `5432` |
| 数据库名 | `dev_db` |
| 用户名 | `dev` |
| 密码 | `postgres123` |

**JDBC 连接字符串：**
```
jdbc:postgresql://postgres:5432/dev_db
```

### Redis

| 配置项 | 值 |
|--------|-----|
| 主机 | `localhost` 或 `redis` |
| 端口 | `6389`（本机）/ `6379`（容器内） |
| 密码 | 无 |

**注意：** Java 程序在容器内运行时用 `postgres`/`redis` 作为主机名；在本机运行时用 `localhost`。

## 目录结构

```
java-dev-platform/
├── docker-compose.yml   # Docker 服务配置
├── makefile             # 快捷命令定义
├── .m2/                 # Maven 本地仓库缓存（自动生成）
└── .gradle/             # Gradle 缓存（自动生成）
```

## 支持的环境

| 组件 | 版本 |
|------|------|
| JDK | 8, 17, 21 (Eclipse Temurin) |
| Maven | 3.9 |
| PostgreSQL | 15 |
| Redis | 7 |
