#!/bin/bash

# 用户列表
users=(
    "USER1"
    "USER2"
    "USER3"
    "USER4"
    "USER5"
)

# 起始UID
uid=1110
# 默认密码
default_password="user@123"
# 默认Shell
default_shell="/bin/bash"
# 家目录基础路径
home_base="/home/users"

echo "开始创建用户..."
echo "=============================="

# 确保家目录基础路径存在
if [ ! -d "$home_base" ]; then
    mkdir -p "$home_base"
    echo "创建家目录基础路径: $home_base"
fi

# 遍历用户列表并创建用户
for user in "${users[@]}"; do
    # 检查用户是否已存在
    if id "$user" &>/dev/null; then
        echo "用户 $user 已存在，跳过创建。"
    else
        # 设置用户家目录路径
        user_home="$home_base/$user"
        
        # 创建用户并指定UID、Shell和家目录
        useradd -m -u "$uid" -s "$default_shell" -d "$user_home" "$user"
        
        if [ $? -eq 0 ]; then
            # 设置密码
            echo "$user:$default_password" | chpasswd
            echo "✓ 成功创建用户: $user (UID: $uid, Shell: $default_shell, 家目录: $user_home) 密码: $default_password"
        else
            echo "✗ 创建用户 $user 失败！"
        fi
    fi
    # UID递增
    ((uid++))
done

echo "=============================="
echo "用户创建完成。"
echo "所有用户初始密码均为: $default_password"
echo "所有用户默认Shell均为: $default_shell"
echo "所有用户家目录位于: $home_base/"