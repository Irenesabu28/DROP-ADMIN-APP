// admin.js - UI logic for Store Admin Dashboard

// Helper to create list items
function createListItem(text) {
  const li = document.createElement('li');
  li.textContent = text;
  return li;
}

// Load and render products
function loadProducts() {
  fetch('http://localhost:4000/api/products')
    .then(res => res.json())
    .then(products => {
      const list = document.getElementById('productList');
      list.innerHTML = '';
      products.forEach(p => {
        const txt = `${p.name} – $${p.price.toFixed(2)}`;
        list.appendChild(createListItem(txt));
      });
    })
    .catch(err => console.error('Failed to load products', err));
}

// Load and render orders
function loadOrders() {
  fetch('http://localhost:4000/api/orders')
    .then(res => res.json())
    .then(orders => {
      const list = document.getElementById('orderList');
      list.innerHTML = '';
      orders.forEach(o => {
        const items = o.items.map(i => `${i.name}×${i.quantity}=$${i.subtotal.toFixed(2)}`).join(', ');
        const txt = `Order #${o.id} – Total: $${o.total.toFixed(2)} – Items: ${items}`;
        list.appendChild(createListItem(txt));
      });
    })
    .catch(err => console.error('Failed to load orders', err));
}

// Handle new product submission
document.getElementById('productForm').addEventListener('submit', e => {
  e.preventDefault();
  const name = document.getElementById('productName').value.trim();
  const price = parseFloat(document.getElementById('productPrice').value);
  const imageUrl = document.getElementById('productImage').value.trim();
  if (!name || isNaN(price)) return alert('Please provide valid name and price');
  fetch('http://localhost:4000/api/products', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name, price, imageUrl })
  })
    .then(res => res.json())
    .then(() => {
      document.getElementById('productForm').reset();
      loadProducts();
    })
    .catch(err => console.error('Add product failed', err));
});

// Initial load
document.addEventListener('DOMContentLoaded', () => {
  loadProducts();
  loadOrders();
});
