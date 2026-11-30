// Pruebas de humo de la API: arrancan el servidor real contra PostgreSQL.
// Requieren la variable DATABASE_URL. Se ejecutan con: npm test
import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';

const PUERTO = 3999;
const BASE = `http://localhost:${PUERTO}`;
let proceso;

before(async () => {
  proceso = spawn('node', ['src/server.js'], {
    env: { ...process.env, PORT: String(PUERTO), APP_VERSION: 'test' },
    stdio: 'ignore',
  });
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`${BASE}/health/ready`);
      if (r.ok) return;
    } catch { /* todavía arrancando */ }
    await new Promise((r) => setTimeout(r, 200));
  }
  throw new Error('La API no arrancó en 10 segundos');
});

after(() => proceso.kill('SIGTERM'));

test('liveness responde 200', async () => {
  const r = await fetch(`${BASE}/health/live`);
  assert.equal(r.status, 200);
});

test('crea una tarea y la devuelve en la lista', async () => {
  const titulo = `Prueba ${Date.now()}`;
  const r = await fetch(`${BASE}/v1/tareas`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ titulo, fechaEntrega: '2026-12-04' }),
  });
  assert.equal(r.status, 201);
  const lista = await (await fetch(`${BASE}/v1/tareas`)).json();
  assert.ok(lista.some((t) => t.titulo === titulo));
});

test('rechaza una tarea sin título', async () => {
  const r = await fetch(`${BASE}/v1/tareas`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ descripcion: 'sin título' }),
  });
  assert.equal(r.status, 400);
});
