import express from 'express';
import sqlite3 from 'sqlite3';
import fs from 'fs';

const LOG_FILE = '/var/log/xp_access.log';
const DB_PATH = process.env.DB_PATH || '/var/lib/sprint4os/app.db';
sqlite3.verbose();
const db = new sqlite3.Database(DB_PATH);

db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS users(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT, email TEXT, cpf TEXT, rg TEXT,
    pii_masked INTEGER DEFAULT 0
  )`);
});

const app = express();
app.use(express.json());

app.get('/healthz', (_req, res) => res.json({ ok: true, name: 'sprint4OS' }));

app.post('/users', (req, res) => {
  const { nome, email, cpf, rg } = req.body || {};
  console.log(nome, email, cpf, rg)
  if (!nome || !email || !cpf || !rg) {
    return res.status(400).json({ ok: false, error: 'nome,email,cpf,rg são obrigatórios' });
  }
  const stmt = db.prepare('INSERT INTO users (nome,email,cpf,rg) VALUES (?,?,?,?)');
  stmt.run([nome, email, cpf, rg], function (err) {
    if (err) {
      console.error("ERRO NO INSERT:", err);
      return res.status(500).json({ ok:false, error: err.message });
    }
    res.json({ ok:true, id:this.lastID });
  });
  stmt.finalize();
});

app.get('/users', (_req, res) => {
  db.all('SELECT id, nome, email, cpf, rg FROM users ORDER BY id', (err, rows) => {
    if (err) return res.status(500).json({ ok: false, error: 'falha ao listar' });
    res.json(rows);
  });
});

app.post('/log', (req, res) => {
  const { source = 'app', level = 'INFO', message = '', meta = null } = req.body || {};
  if (!message || typeof message !== 'string') {
    return res.status(400).json({ ok: false, error: 'message é obrigatório' });
  }
  const line = JSON.stringify({
    ts: new Date().toISOString(),
    source, level: String(level).toUpperCase(), message, meta
  });
  try {
    fs.appendFileSync(LOG_FILE, line + '\n', { encoding: 'utf8' });
    return res.json({ ok: true });
  } catch (e) {
    console.error('Falha ao escrever em', LOG_FILE, e.message);
    return res.status(500).json({ ok: false, error: 'falha ao gravar log' });
  }
});

app.listen(3000, () => console.log('sprint4OS API :3000 DB=', DB_PATH));
