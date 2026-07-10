const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// Enable CORS and parse JSON request bodies
app.use(cors());
app.use(express.json());

// In-Memory Database Arrays (reinitialized on server restart)
let bills = [
  {
    id: '102',
    month: 'Juni 2026',
    dueDate: '10 Jun 2026',
    rentAmount: 1500000,
    electricityFee: 120000,
    waterFee: 30000,
    serviceFee: 50000,
    status: 'pending', // pending, paid
    paidDate: null
  },
  {
    id: '101',
    month: 'Mei 2026',
    dueDate: '10 Mei 2026',
    rentAmount: 1500000,
    electricityFee: 95000,
    waterFee: 30000,
    serviceFee: 50000,
    status: 'paid',
    paidDate: '05 Mei 2026, 09:14'
  },
  {
    id: '100',
    month: 'April 2026',
    dueDate: '10 Apr 2026',
    rentAmount: 1500000,
    electricityFee: 110000,
    waterFee: 30000,
    serviceFee: 50000,
    status: 'paid',
    paidDate: '07 Apr 2026, 14:32'
  }
];

let complaints = [
  {
    id: '1',
    title: 'AC Tidak Dingin',
    description: 'AC di kamar 204 mengeluarkan udara panas sejak kemarin sore. Remote AC berfungsi normal.',
    category: 'Air Conditioner',
    date: '24 Jun 2026',
    status: 'inProgress', // pending, inProgress, solved
    priority: 'high' // low, medium, high
  },
  {
    id: '2',
    title: 'Gagang Pintu Kamar Mandi Longgar',
    description: 'Gagang pintu kamar mandi luar dekat dapur longgar dan hampir lepas.',
    category: 'Fasilitas Umum',
    date: '20 Jun 2026',
    status: 'solved',
    priority: 'low'
  }
];

// Helper to format timestamps (WIB style)
function formatCurrentDateTime() {
  const now = new Date();
  const day = String(now.getDate()).padStart(2, '0');
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  const monthStr = months[now.getMonth()];
  const year = now.getFullYear();
  const hour = String(now.getHours()).padStart(2, '0');
  const minute = String(now.getMinutes()).padStart(2, '0');
  return `${day} ${monthStr} ${year}, ${hour}:${minute}`;
}

// Logger Middleware
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
  next();
});

// REST Endpoints

// 1. Authenticate user
app.post('/api/login', (req, res) => {
  const { email, password, role } = req.body;
  
  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  // Simple hardcoded check
  if (email.includes('pemilik') || role === 'landlord') {
    return res.json({ success: true, role: 'landlord', name: 'Ibu Maria' });
  } else {
    return res.json({ success: true, role: 'tenant', name: 'Rian' });
  }
});

// 2. Get all bills
app.get('/api/bills', (req, res) => {
  res.json(bills);
});

// 3. Record rent payment on a bill
app.post('/api/bills/:id/pay', (req, res) => {
  const { id } = req.params;
  const billIndex = bills.findIndex(b => b.id === id);

  if (billIndex === -1) {
    return res.status(404).json({ error: `Bill with ID ${id} not found` });
  }

  bills[billIndex].status = 'paid';
  bills[billIndex].paidDate = formatCurrentDateTime();

  console.log(`[PAYMENT SUCCESS] Bill ID ${id} marked as Paid at ${bills[billIndex].paidDate}`);
  res.json({ success: true, bill: bills[billIndex] });
});

// 4. Get all complaints
app.get('/api/complaints', (req, res) => {
  res.json(complaints);
});

// 5. Submit a new room complaint
app.post('/api/complaints', (req, res) => {
  const { title, description, category, priority } = req.body;

  if (!title || !description) {
    return res.status(400).json({ error: 'Title and description are required' });
  }

  const newComplaint = {
    id: String(Date.now()),
    title,
    description,
    category: category || 'Lainnya',
    date: 'Hari ini',
    status: 'pending',
    priority: priority || 'medium'
  };

  complaints.push(newComplaint);
  console.log(`[NEW COMPLAINT] ID: ${newComplaint.id}, Title: ${title}`);
  res.status(201).json({ success: true, complaint: newComplaint });
});

// 6. Update complaint status
app.post('/api/complaints/:id/status', (req, res) => {
  const { id } = req.params;
  const { status } = req.body; // pending, inProgress, solved

  const complaintIndex = complaints.findIndex(c => c.id === id);

  if (complaintIndex === -1) {
    return res.status(404).json({ error: `Complaint with ID ${id} not found` });
  }

  if (!['pending', 'inProgress', 'solved'].includes(status)) {
    return res.status(400).json({ error: 'Invalid status value' });
  }

  complaints[complaintIndex].status = status;
  console.log(`[COMPLAINT STATUS UPDATE] ID ${id} changed to: ${status}`);
  res.json({ success: true, complaint: complaints[complaintIndex] });
});

// Start Server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`=========================================`);
  console.log(` E-Kost Backend Server running on port ${PORT}`);
  console.log(` Local: http://localhost:${PORT}`);
  console.log(` API Endpoints are ready for integration!`);
  console.log(`=========================================`);
});
