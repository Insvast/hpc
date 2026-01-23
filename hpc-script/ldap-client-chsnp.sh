#rehl-8-9 ldap-client deploy powered by nierdemon

#!/bin/sh

### Start Configuration Part

# The host of the LDAP server
ServHost="192.168.3.75"

# The values below matches the values in the provider.sh
dn=chsnp
ou=hpc

### End Configuration Part

#  Install LDAP-client

#   remove openldap before install

#  yum -y remove openldap-clients nss-pam-ldapd
#
# This part should be executed on both LDAP-Server and
# on all clients that should authenticate against the
# LDAP-server

echo "Install OpenLDAP Client."
yum -y install openldap openldap-clients nss-pam-ldapd sssd sssd-ldap oddjob-mkhomedir authselect
# ldapserver=(LDAP server's hostname or IP address)
# ldapbasedn="dc=(your own domain name)"

# The address of ldap server
basedn="dc=$ou,dc=$dn"
binddn="cn=Manager,dc=$ou,dc=$dn"

authselect select sssd with-mkhomedir --force

rm -rf /etc/sssd/sssd.conf
cat >>/etc/sssd/sssd.conf<<EOF
[domain/default]

autofs_provider = ldap
cache_credentials = True
ldap_search_base = $basedn
id_provider = ldap
auth_provider = ldap
chpass_provider = ldap
ldap_uri = ldap://$ServHost/
ldap_tls_reqcert = allow
ldap_tls_cacertdir = /etc/openldap/cacerts
ldap_id_use_start_tls = True
[sssd]
services = nss, pam, autofs

domains = default
[nss]
homedir_substring = /home

[pam]

[sudo]

[autofs]

[ssh]

[pac]

[ifp]
EOF

chown root:root /etc/sssd/sssd.conf
chmod 600 /etc/sssd/sssd.conf
systemctl restart sssd

systemctl enable oddjobd
systemctl start oddjobd
