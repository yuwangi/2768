#!/bin/bash
echo "[mysqld]" > test.cnf
echo "port = 3306" >> test.cnf
sed -i 's/port[[:space:]]*=[[:space:]]*3306/port = 3368/' test.cnf
cat test.cnf
