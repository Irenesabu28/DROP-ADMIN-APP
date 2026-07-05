// server.js - Express API for local store admin app
import express from 'express';
import cors from 'cors';
import bodyParser from 'body-parser';
import { readFileSync, writeFileSync, existsSync } from 'fs';
import { fileURLToPath } from 'url';
import path from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = 4000;

app.use(cors()); // allow all origins
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'public')));

const dataDir = path.join(__dirname, 'data');
const productsFile = path.join(dataDir, 'products.json');
const ordersFile = path.join(dataDir, 'orders.json');

// Ensure data files exist
if (!existsSync(dataDir)) {
  // create directory
  require('fs').mkdirSync(dataDir, { recursive: true });
}
if (!existsSync(productsFile)) writeFileSync(productsFile, JSON.stringify([]));
if (!existsSync(ordersFile)) writeFileSync(ordersFile, JSON.stringify([]));

function readJSON(file) {
  const data = readFileSync(file, 'utf-8');
  try { return JSON.parse(data); } catch { return []; }
}
function writeJSON(file, obj) {
  writeFileSync(file, JSON.stringify(obj, null, 2));
}

// ---- Products API ----
app.get('/api/products', (req, res) => {
  res.json(readJSON(productsFile));
});

app.post('/api/products', (req, res) => {
  const { name, price, imageUrl } = req.body;
  if (!name || !price) return res.status(400).json({ error: 'Missing fields' });
  const products = readJSON(productsFile);
  const newProduct = {
    id: Date.now().toString(),
    name,
    price: Number(price),
    imageUrl: imageUrl || ''
  };
  products.push(newProduct);
  writeJSON(productsFile, products);
  res.status(201).json(newProduct);
});

// ---- Orders API ----
app.get('/api/orders', (req, res) => {
  res.json(readJSON(ordersFile));
});

app.post('/api/orders', (req, res) => {
  const { items, total, customerInfo } = req.body;
  if (!items || !total) return res.status(400).json({ error: 'Invalid order payload' });
  const orders = readJSON(ordersFile);
  const newOrder = {
    id: Date.now().toString(),
    items,
    total,
    customerInfo: customerInfo || {},
    date: new Date().toISOString()
  };
  orders.push(newOrder);
  writeJSON(ordersFile, orders);
  res.status(201).json(newOrder);
});

app.listen(PORT, () => {
  console.log(`Store admin server running at http://localhost:${PORT}`);
});
