#!/bin/bash
dnf install -y nodejs
mkdir -p /opt/api
cat > /opt/api/server.js <<'FIN'
// API REFACTORIZADA: mismo comportamiento, mejor organizada.
const http = require('http');

const PUERTO = process.env.PORT || 80;
const NOTA_MINIMA = 3.0;
const NOTAS = [4.5, 3.5, 2.5, 4.0];
const NOMBRE_EQUIPO = 'Equipo NN';

// --- logica: se puede probar sola, sin servidor ---
function calcularPromedio(notas) {
  return notas.reduce((suma, nota) => suma + nota, 0) / notas.length;
}

function estaAprobado(promedio) {
  return promedio >= NOTA_MINIMA;
}

function resumirNotas(notas) {
  const promedio = calcularPromedio(notas);
  return { promedio, aprobado: estaAprobado(promedio) };
}

// --- presentacion: una sola forma de responder ---
function responder(res, codigo, datos) {
  res.writeHead(codigo, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(datos));
}

// --- rutas ---
const rutas = {
  '/salud': () => ({ estado: 'ok' }),
  '/equipo': () => ({ equipo: NOMBRE_EQUIPO }),
  '/notas': () => resumirNotas(NOTAS),
};

const servidor = http.createServer((req, res) => {
  const manejarRuta = rutas[req.url];
  if (manejarRuta) {
    responder(res, 200, manejarRuta());
  } else {
    responder(res, 404, { error: 'Ruta no encontrada' });
  }
});

servidor.listen(PUERTO);
FIN
cat > /etc/systemd/system/api.service <<'FIN'
[Unit]
Description=API de notas
After=network.target

[Service]
ExecStart=/usr/bin/node /opt/api/server.js
Restart=always

[Install]
WantedBy=multi-user.target
FIN
systemctl daemon-reload
systemctl enable --now api
