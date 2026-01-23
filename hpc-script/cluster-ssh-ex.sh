#!/bin/bash

# 获取本机信息
LOCAL_HOSTNAME=$(hostname -s)  # 短主机名
LOCAL_HOSTNAME_FULL=$(hostname -f)  # 全限定域名


# 配置SSH免密登录
setup_ssh() {
    echo "开始配置SSH免密登录..."
    local host_list="$1"
    local username="$2"
    local key_path="${3:-$HOME/.ssh/id_rsa}"

    # 生成SSH密钥
    if [ ! -f "$key_path" ]; then
        ssh-keygen -t rsa -f "$key_path" -N "" -q
        echo "已生成新的SSH密钥: $key_path"
    fi

    # 读取有效主机列表
    local valid_hosts=()
    while IFS= read -r host; do
        host=$(echo "$host" | tr -d '\r' | xargs)  # 去除回车符和前后空格
        [[ -z "$host" || "$host" == \#* ]] && continue  # 跳过空行和注释行
        valid_hosts+=("$host")
    done < "$host_list"
    
    # 复制公钥到各节点
    for host in "${valid_hosts[@]}"; do
        if [ "$host" = "$LOCAL_HOSTNAME" ] || [ "$host" = "$LOCAL_HOSTNAME_FULL" ]; then
	    echo -n "$host - "
            echo -e "\033[0;33m[已跳过 - 本机]\033[0m"
	    continue
        fi
        echo "正在配置节点: $host"
        ssh-copy-id -i "${key_path}.pub" -o StrictHostKeyChecking=no "${username}@${host}" &> /dev/null
        
        if [ $? -eq 0 ]; then
            echo "  ✅ 成功: $host 免密登录已配置"
        else
            echo "  ❌ 失败: 无法配置 $host 请检查网络/认证"
        fi
    done
}

# 在远程节点执行命令并收集结果
run_remote_command() {
    local host_file="$1"
    local username="$2"
    local command="$3"
    local selected_nodes="$4"
    
    echo "开始执行命令: $command"
    echo "========================================"
    
    # 读取有效主机列表到数组
    local valid_hosts=()
    while IFS= read -r host; do
        host=$(echo "$host" | tr -d '\r' | xargs)  # 去除回车符和前后空格
        [[ -z "$host" || "$host" == \#* ]] && continue  # 跳过空行和注释行
        valid_hosts+=("$host")
    done < "$host_file"
    
    # 检查是否有有效主机
    if [ ${#valid_hosts[@]} -eq 0 ]; then
        echo "错误: 没有找到有效的主机"
        return 1
    fi
    
    # 如果指定了节点列表，则过滤主机
    local filtered_hosts=()
    if [ -n "$selected_nodes" ]; then
        IFS=' ' read -ra selected_array <<< "$selected_nodes"
        for host in "${valid_hosts[@]}"; do
            for selected in "${selected_array[@]}"; do
                if [ "$host" == "$selected" ]; then
                    filtered_hosts+=("$host")
                    break
                fi
            done
        done
        
        if [ ${#filtered_hosts[@]} -eq 0 ]; then
            echo "错误: 未找到匹配的节点 ($selected_nodes)"
            return 1
        fi
        valid_hosts=("${filtered_hosts[@]}")
    fi
    
    # 执行节点命令
    for host in "${valid_hosts[@]}"; do
        # 执行远程命令并捕获输出
        echo "节点: ${username}@$host"
        
        # 使用临时文件捕获输出
        local output_file=$(mktemp)
        local exit_status
        
        # 执行SSH命令并保存退出状态
        ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no "${username}@$host" "$command" > "$output_file" 2>&1
        exit_status=$?
        
        # 格式化输出
        sed 's/^/  ➤ /' "$output_file"
        
        # 检查执行状态
        if [ $exit_status -eq 0 ]; then
            echo "  ✅ 命令执行成功"
        elif [ $exit_status -eq 255 ]; then
            echo "  ❌ SSH连接失败"
        else
            echo "  ⚠️ 命令返回非零状态: $exit_status"
        fi
        
        echo "----------------------------------------"
        
        # 清理临时文件
        rm -f "$output_file"
    done
}

# 主程序
main() {
    if [ $# -lt 3 ]; then
        echo "使用方法:"
        echo "  1. 配置免密登录: $0 setup 主机列表文件 用户名 [SSH密钥路径]"
        echo "  2. 执行远程命令: $0 run 主机列表文件 用户名 '命令' [节点列表]"
        echo "  3. 节点列表: 可选参数，空格分隔的节点名/IP (例: 'node1 192.168.1.10')"
        echo "  4. hosts.txt 支持混合格式: 主机名、FQDN 或 IP 地址"
        echo ""
        echo "示例:"
        echo "  $0 setup hosts.txt root"
        echo "  $0 run hosts.txt root 'systemctl restart slurmd'"
        echo "  $0 run hosts.txt root 'hostname' 'compute01 192.168.1.100'"
        exit 1
    fi

    mode=$1
    host_file=$2
    username=$3

    if [ ! -f "$host_file" ]; then
        echo "错误: 主机列表文件 $host_file 不存在!"
        exit 1
    fi

    case $mode in
        setup)
            key_path=$4
            setup_ssh "$host_file" "$username" "$key_path"
            ;;
        run)
            command=$4
            selected_nodes=$5
            
            if [ -z "$command" ]; then
                echo "错误: 必须提供要执行的命令"
                exit 1
            fi
            run_remote_command "$host_file" "$username" "$command" "$selected_nodes"
            ;;
        *)
            echo "错误: 未知模式 '$mode'"
            echo "可用模式: setup, run"
            exit 1
            ;;
    esac
}

main "$@"