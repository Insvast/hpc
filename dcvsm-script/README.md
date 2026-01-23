# Amazon DCV Session Manager CLI 使用教程

**Amazon DCV Session Manager 命令行界面 (CLI)** 是一款强大的工具，允许管理员和开发人员通过命令行 Shell 与 Session Manager Broker 进行交互，从而以编程方式管理 Amazon DCV 会话的生命周期。

本文档将指导您完成 CLI 的安装、配置及核心命令的使用。

---



## 1. 安装准备

在开始之前，请确保您的环境满足以下先决条件：

*   **操作系统**：Linux、macOS 或 Windows。
*   **Python**：必须安装 Python **3.6** 或更高版本。
*   **工具**：需要能够解压 `.zip` 文件的工具。

### Linux 和 macOS

1.  从 Amazon DCV 官方网站下载 CLI 压缩包。
2.  解压文件：
    ```bash
    unzip nice-dcv-session-manager-cli-1.0.0-37.zip
    ```
3.  进入解压后的目录并验证安装：
    ```bash
    ./dcvsm --version
    # 可以将dcvsm 执行文件连接至/usr/bin
    ln -s ./dcvsm /usr/bin/dcvsm
    ```

### Windows

1.  下载并解压 CLI 压缩包。
2.  确保 Python 已正确添加到系统的 `PATH` 环境变量中。
3.  在命令提示符中验证运行：
    ```cmd
    dcvsm --version
    ```

---



## 2. 配置 CLI

要使用 CLI，您必须配置连接 Broker 的地址及身份验证信息。CLI 读取配置的优先级顺序为：**命令行参数 > 环境变量 > 配置文件**。

您至少需要以下信息：
*   **Broker URL**：Session Manager Broker 的地址。
*   **Client ID**：在 Broker 中注册的客户端 ID。
*   **Client Password**：客户端密码。

Broker注册Client方法：

```
# dcv-session-manager-broker register-api-client -cn my-api-client

Using system default Java runtime

 client-id: 96b49386-3619-4310-b607-3ce6b849592b
 client-password: MWQyZjJmYmUtMzFiNC00NmIwLTk5MWQtOWM3NDgxMjkzN2Ew

```

### 方法一：使用环境变量

这是在会话期间临时设置凭证的常用方法，适合脚本化操作。

**Linux / macOS:**

```
export DCV_SM_AUTH_SERVER_URL="https://example.com"
export DCV_SM_CLIENT_ID="ExampleClientID"
export DCV_SM_CLIENT_PASSWORD="YourPassword"
```

**Windows (PowerShell):**

```
$Env:DCV_SM_AUTH_SERVER_URL="https://example.com"
$Env:DCV_SM_CLIENT_ID="ExampleClientID"
$Env:DCV_SM_CLIENT_PASSWORD="YourPassword"
```

### 方法二：使用配置文件

**Linux / macOS:**

```bash
# 配置文件 (dcvsmcli.conf)：
[output]
# The formatting style for command output.
output-format = json

# Turn on debug logging
debug = false

[security]
# Disable SSL certificates verification.
no-verify-ssl = true

# CA certificate bundle to use when verifying SSL certificates.
ca-bundle = /opt/ca.pem

[authentication]
# hostname of the authentication server used to request the token

auth-server-url = https://192.168.1.100:8448/oauth2/token?grant_type=client_credentials

# The client ID
# client-id = username

# The client password
# client-password = password

client-id = aaed74c5-d81d-4239-98f0-690068a06d0b
client-password = OTAxNDQ1YWItZGYzZi00Nzc3LThhNGEtN2YwMWE5MTUwMDMz

[broker]
# hostname or IP of the broker. This parameter is mandatory.
url = https://192.168.1.100:8448
```
---



## 3. 基本命令结构

所有命令遵循以下语法结构：
**dcvsm [全局选项] <命令> [参数]**
• 获取帮助：

​	◦ 全局帮助：dcvsm --help
​	◦ 特定命令帮助：dcvsm create-session --help

• 常用全局选项：

​	◦ --debug：启用调试日志，查看详细的运行诊断信息。
​	◦ --broker-url <url>：指定请求发送的目标 URL。
​	◦ --no-verify-ssl：禁用 SSL 证书验证。

### 列出所有服务器

```
# dcvsm describe-servers
# 默认以json格式输出

{
    "request_id": "2743f6da-db59-4711-9c00-550b99fe741f",
    "servers": [
        {
            "id": "cmhlbC1kY3YtMTkyLjE2OC4xLjI2LWFiNzE4MmRjZTZlZTQ1NWNhYTVhM2Y5NzYwZjJiODVi",
            "ip": "192.168.1.26",
            "hostname": "rhel-dcv",
            "endpoints": [
                {
                    "ip_address": "0.0.0.0",
                    "port": 8443,
                    "web_url_path": "/",
                    "protocol": "HTTP"
                },
                {
                    "ip_address": "::",
                    "port": 8443,
                    "web_url_path": "/",
                    "protocol": "HTTP"
                },
                {
                    "ip_address": "0.0.0.0",
                    "port": 8443,
                    "web_url_path": "",
                    "protocol": "QUIC"
                },
                {
                    "ip_address": "::",
                    "port": 8443,
                    "web_url_path": "",
                    "protocol": "QUIC"
                }
            ],
            "version": "2025.0.20103",
            "session_manager_agent_version": "2025.0.0",
            "availability": "AVAILABLE",
            "console_session_count": 0,
            "virtual_session_count": 1,
            "host": {
                "os": {
                    "family": "linux",
                    "name": "Red Hat Enterprise Linux",
                    "version": "8.8",
                    "kernel_version": "4.18.0-477.10.1.el8_8.x86_64"
                },
                "memory": {
                    "total_bytes": 8030679040,
                    "used_bytes": 3914153984
                },
                "swap": {
                    "total_bytes": 4294963200,
                    "used_bytes": 569507840
                },
                "cpu_info": {
                    "vendor": "GenuineIntel",
                    "model_name": "Intel(R) Xeon(R) Gold 6238R CPU @ 2.20GHz",
                    "architecture": "x86_64",
                    "number_of_cpus": 8,
                    "physical_cores_per_cpu": 8
                },
                "cpu_load_average": {
                    "one_minute": 0.0,
                    "five_minutes": 0.0,
                    "fifteen_minutes": 0.0
                },
                "gpus": [
                    {
                        "vendor": "Vendor",
                        "model_name": "Device"
                    },
                    {
                        "vendor": "NVIDIA Corporation",
                        "model_name": "TU104GL [Quadro RTX 4000]"
                    }
                ],
                "logged_in_users": []
            },
            "tags": [
                {
                    "key": "dcv:max-concurrent-sessions-per-user",
                    "value": "1"
                },
                {
                    "key": "dcv:max-virtual-sessions",
                    "value": "-1"
                },
                {
                    "key": "dcv:os-family",
                    "value": "linux"
                }
            ]
        }
    ]
}

```

### 会话管理 

这些命令用于创建和控制远程桌面会话。

1. 创建会话 (create-session) 这是最常用的命令。您必须指定会话名称、所有者和类型。

  ```
  dcvsm create-session \
    --name "MySession" \
    --owner "user1" \
    --type Virtual \
    --requirements "server:Host.Os.Family = 'linux'"
  ```

  参数说明：
  • --type: 可选 Console (物理屏幕) 或 Virtual (虚拟桌面)。

  注意：Linux支持多个Virtual，Console与Virtual不能同时启用

  • --requirements: 可选，用于指定放置会话的服务器条件。

2. 查看会话列表 (describe-sessions) 列出当前运行的会话。

  ```
  # dcvsm describe-sessions
  {
      "request_id": "eb4f0c03-5a68-4ad7-9d2f-1f6ebe06cb89",
      "sessions": [
          {
              "id": "d18b91e4-b7af-4f43-b216-f533a69953aa",
              "name": "efadmin_dcv_linux",
              "owner": "efadmin",
              "server": {
                  "id": "cmhlbC1kY3YtMTkyLjE2OC4xLjI2LWFiNzE4MmRjZTZlZTQ1NWNhYTVhM2Y5NzYwZjJiODVi",
                  "ip": "192.168.1.26",
                  "hostname": "rhel-dcv",
                  "port": "8443",
                  "endpoints": [
                      {
                          "ip_address": "0.0.0.0",
                          "port": 8443,
                          "web_url_path": "/",
                          "protocol": "HTTP"
                      },
                      {
                          "ip_address": "::",
                          "port": 8443,
                          "web_url_path": "/",
                          "protocol": "HTTP"
                      },
                      {
                          "ip_address": "0.0.0.0",
                          "port": 8443,
                          "web_url_path": "",
                          "protocol": "QUIC"
                      },
                      {
                          "ip_address": "::",
                          "port": 8443,
                          "web_url_path": "",
                          "protocol": "QUIC"
                      }
                  ],
                  "web_url_path": "/",
                  "version": "2025.0.20103",
                  "session_manager_agent_version": "2025.0.0",
                  "availability": "AVAILABLE",
                  "console_session_count": 0,
                  "virtual_session_count": 1,
                  "tags": [
                      {
                          "key": "dcv:max-concurrent-sessions-per-user",
                          "value": "1"
                      },
                      {
                          "key": "dcv:max-virtual-sessions",
                          "value": "-1"
                      },
                      {
                          "key": "dcv:os-family",
                          "value": "linux"
                      }
                  ]
              },
              "type": "VIRTUAL",
              "state": "READY",
              "creation_time": "2026-01-21T05:49:29.764000+00:00",
              "last_disconnection_time": "2026-01-23T02:24:35.364000+00:00",
              "num_of_connections": 0,
              "storage_root": "%home%"
          }
      ]
  }
  
  ```

3. 获取连接数据 (get-session-connection-data) 获取客户端连接所需的详细文内容（如authToken）。

```
dcvsm get-session-connection-data --session-id "session123" --user "user1"
```

4. 获取会话截图 (get-session-screenshots) 获取一个或多个会话的当前屏幕截图。

```
dcvsm get-session-screenshots --session-ids "session123" --max-width 800
```

5. 删除会话 (delete-session) 终止并删除一个会话。

```
dcvsm delete-session --session-id "session123" --owner "user1" --force
```

注意：--force 选项可强制从 Broker 缓存中删除会话。

### 筛选会话

```
dcvsm describe-sessions --owner "user1"
```

### 命令帮助

```
# dcvsm --help
Usage: dcvsm [OPTIONS] COMMAND [ARGS]...

  NICE DCV Session Manager CLI

Options:
  --conf TEXT           Name of the configuration file to read the
                        configuration parameters
  --broker-url TEXT     The URL of the broker
  --debug               Specify to enable the debug mode. By default is
                        disabled
  --no-verify-ssl       Specify to disable the verification of SSL
                        certification. By default is enabled
  --output-format TEXT  Specify the format of the output
  --ca-bundle TEXT      Specifies the path to a custom certificate bundle (a
                        file with a .pem extension) of CA to use when
                        establishing SSL/TLS connections
  --auth-server TEXT    URL of the authentication server used to request the
                        token
  --version             Show the version and exit.
  -h, --help            Show this message and exit.

Commands:
  close-servers                Closes one or more NICE DCV servers.
  create-session               Creates a new NICE DCV session.
  delete-session               Deletes the specified NICE DCV session.
  describe-servers             Describes one or more NICE DCV servers.
  describe-sessions            Describes one or more NICE DCV sessions.
  get-session-connection-data  Gets connection data for a specific NICE DCV
                               session.
  get-session-screenshots      Gets screenshots of one or more NICE DCV
                               sessions.
  open-servers                 Opens one or more NICE DCV servers.
  update-session-permissions   Updates the user permissions for a specific
                               NICE DCV session.

```



---
