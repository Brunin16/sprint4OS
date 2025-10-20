#!/usr/bin/env bash
set -euo pipefail
DB="/var/lib/sprint4os/app.db"
RUNLOG="/var/log/xp_anonymizer.log"

ts(){ date -Iseconds; }
echo "{\"ts\":\"$(ts)\",\"event\":\"start_anonymization\"}" >> "$RUNLOG"

sqlite3 "$DB" "CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY, nome TEXT, email TEXT, cpf TEXT, rg TEXT, pii_masked INTEGER DEFAULT 0);"
sqlite3 "$DB" "
UPDATE users SET
  nome = CASE WHEN nome IS NOT NULL AND length(nome)>0 THEN substr(nome,1,1) || '***' ELSE nome END,
  email = CASE WHEN email IS NOT NULL THEN '***@***' ELSE email END,
  cpf = CASE WHEN cpf IS NOT NULL THEN '***.***.***-**' ELSE cpf END,
  rg  = CASE WHEN rg  IS NOT NULL THEN substr(rg,1,2) || '*******' ELSE rg END,
  pii_masked = 1
WHERE ifnull(pii_masked,0)=0;
"

echo "{\"ts\":\"$(ts)\",\"event\":\"end_anonymization\"}" >> "$RUNLOG"
