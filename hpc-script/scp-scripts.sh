#!/bin/bash

# 获取本机信息
LOCAL_HOSTNAME=$(hostname -s)  # 短主机名
LOCAL_HOSTNAME_FULL=$(hostname -f)  # 全限定域名
LOCAL_IPS=$(hostname -I)       # 所有IP地址

# 显示帮助信息
show_help() {
    echo "用法: $0 源文件 目标路径 目标主机"
    echo "  源文件    - 要复制的本地文件/目录路径"
    echo "  目标路径  - 远程主机上的目标路径"
    echo "  目标主机  - 可以是以下之一:"
    echo "             all           - 使用 hosts.txt 中的所有主机"
    echo "             单个主机名     - 单个主机名"
    echo "             host1,host2   - 逗号分隔的主机列表"
    echo ""
    echo "示例:"
    echo "  $0 /本地/文件 /远程/路径 all"
    echo "  $0 /本地/文件 /远程/路径 compute01"
    echo "  $0 /本地/文件 /远程/路径 compute01,login01"
    exit 1
}

# 检查参数数量
if [ $# -ne 3 ]; then
    echo "错误: 参数数量不正确!"
    show_help
fi

SOURCE=$1
DEST=$2
TARGET=$3
HOSTS_FILE="hosts.txt"

# 检查源文件是否存在
if [ ! -e "$SOURCE" ]; then
    echo "错误: 源文件 '$SOURCE' 不存在!"
    exit 1
fi

# 读取主机列表
read_hosts() {
    if [ ! -f "$HOSTS_FILE" ]; then
        echo "错误: 主机文件 '$HOSTS_FILE' 未找到!"
        exit 1
    fi
    
    # 读取非空行并去重
    grep -v '^$' "$HOSTS_FILE" | sort -u
}

# 检查是否为本机
is_local_host() {
    host=$1
    # 检查主机名和全限定域名
    if [ "$host" = "$LOCAL_HOSTNAME" ] || [ "$host" = "$LOCAL_HOSTNAME_FULL" ]; then
        return 0
    fi
    
    # 检查所有IP地址
    for ip in $LOCAL_IPS; do
        if [ "$host" = "$ip" ]; then
            return 0
        fi
    done
    
    return 1
}

# 根据目标类型获取主机列表
if [ "$TARGET" = "all" ]; then
    HOSTS=$(read_hosts)
elif [[ "$TARGET" == *","* ]]; then
    HOSTS=$(echo "$TARGET" | tr ',' '\n')
else
    HOSTS="$TARGET"
fi

# 执行拷贝操作
TOTAL=0
SUCCESS=0
SKIPPED=0

echo "开始 SCP 文件传输操作..."
echo "本机标识: $LOCAL_HOSTNAME, $LOCAL_HOSTNAME_FULL, $LOCAL_IPS"
echo "--------------------------------------------------"

for host in $HOSTS; do
    ((TOTAL++))
    
    # 跳过本机
    if is_local_host "$host"; then
        echo -n "[$TOTAL] $host - "
        echo -e "\033[0;33m[已跳过 - 本机]\033[0m"
        ((SKIPPED++))
        continue
    fi
    
    # 执行SCP拷贝
    echo -n "[$TOTAL] $host - 传输中... "
    scp -o StrictHostKeyChecking=no -o ConnectTimeout=5 -r "$SOURCE" "$host:$DEST" >/dev/null 2>&1
    
    if [ $? -eq 0 ]; then
        echo -e "\033[0;32m成功\033[0m"
        ((SUCCESS++))
    else
        echo -e "\033[0;31m失败\033[0m"
    fi
done

# 输出汇总信息
echo "--------------------------------------------------"
echo "文件传输操作完成:"
echo "主机总数    : $TOTAL"
echo "成功        : $SUCCESS"
echo "跳过(本机)  : $SKIPPED"
echo "失败        : $((TOTAL - SUCCESS - SKIPPED))"
