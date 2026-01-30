# ==========================================
# 可调参数 (可以通过 make 指令覆盖)
# ==========================================
DIR ?= .
CMD ?= clean install -DskipTests
PROFILE ?= jdk21

# ==========================================
# 核心指令
# ==========================================

.PHONY: help db-up db-down mvn jdk clean status

help:
	@echo "🚀 Java 容器化开发环境"
	@echo ""
	@echo "数据库管理:"
	@echo "  make db-up          - 启动 PostgreSQL, Redis"
	@echo "  make db-down        - 停止数据库"
	@echo ""
	@echo "构建指令 (支持 DIR 和 CMD 参数):"
	@echo "  make mvn            - 默认构建当前目录"
	@echo "  make mvn DIR=app1   - 构建子目录 app1"
	@echo "  make mvn CMD=test   - 执行单元测试"
	@echo ""
	@echo "交互环境:"
	@echo "  make jdk            - 进入默认 JDK 环境 (21)"
	@echo "  make jdk PROFILE=8  - 进入 JDK 8 环境"
	@echo ""
	@echo "状态查询:"
	@echo "  make status         - 查看当前运行的开发组件"
	@echo "  make clean          - 彻底清理容器和网络"

# 启动数据库
db-up:
	docker-compose --profile db up -d

# 关闭数据库
db-down:
	docker-compose --profile db stop

# 状态查看
status:
	docker-compose ps

# ==========================================
# 参数说明：
# PROFILE: 可选 8, 11, 17, 21 (默认 21)
# DIR: 项目子目录路径 (默认当前目录 .)
# ==========================================
PROFILE ?= 8
DIR ?= .
CMD ?= clean install -DskipTests

.PHONY: jdk mvn

# 核心：进入 JDK 环境
# 逻辑：通过 jdk$(PROFILE) 动态拼接服务名，如 jdk8, jdk17
jdk:
	@echo "------- 🛠️  进入 JDK $(PROFILE) 环境 -------"
	@echo "📍 目录: /workspace/$(DIR)"
	docker-compose --profile jdk run --rm \
		--workdir /workspace/$(DIR) \
		jdk$(PROFILE) bash

# 核心：执行 Maven 指令
# 这里默认用 JDK 17 的 Maven 镜像，如果你想 Maven 也切版本，
# 可以参考 jdk 的逻辑把 image 也参数化。
mvn:
	@echo "🛠️  正在使用 Maven 镜像构建 [$(DIR)]..."
	docker-compose --profile tool run --rm \
		--workdir /workspace/$(DIR) \
		maven mvn $(CMD)

# 清理环境
clean:
	docker-compose down --remove-orphans


# 快捷入口
j8:
	$(MAKE) jdk PROFILE=8
j17:
	$(MAKE) jdk PROFILE=17
j21:
	$(MAKE) jdk PROFILE=21