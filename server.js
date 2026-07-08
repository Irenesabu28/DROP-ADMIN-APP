// server.js - Express API for local store admin app
import express from 'express';
import cors from 'cors';
import bodyParser from 'body-parser';
import { readFileSync, writeFileSync, existsSync, renameSync } from 'fs';
import multer from 'multer';
import { fileURLToPath } from 'url';
import path from 'path';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = 4001;

app.use(cors()); // allow all origins
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, 'public')));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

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

const upload = multer({
  dest: path.join(__dirname, 'uploads'),
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const allowed = ['image/jpeg', 'image/png', 'image/webp'];
    if (allowed.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Invalid file type'), false);
  }
});

app.post('/api/products/:id/image', upload.single('image'), (req, res) => {
  const productId = req.params.id;
  if (!req.file) return res.status(400).json({ error: 'No image uploaded' });
  const ext = path.extname(req.file.originalname);
  const newFileName = `${productId}-${Date.now()}${ext}`;
  const newPath = path.join(__dirname, 'uploads', newFileName);
  renameSync(req.file.path, newPath);
  const products = readJSON(productsFile);
  const product = products.find(p => p.id === productId);
  if (!product) return res.status(404).json({ error: 'Product not found' });
  product.imageUrl = `/uploads/${newFileName}`;
  writeJSON(productsFile, products);
  res.json({ imageUrl: product.imageUrl });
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
