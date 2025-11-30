const express = require("express");
const cors = require("cors");
const bodyParser = require("body-parser");
require("dotenv").config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// In-memory database (untuk development)
let users = [];
let orders = [];
let services = [
  {
    id: "s1",
    name: "Deep Clean",
    description: "Pembersihan menyeluruh untuk sepatu kotor berat",
    price: 25000,
    estimatedDays: 3,
    category: "Cleaning",
    isActive: true,
  },
  {
    id: "s2",
    name: "Fast Clean",
    description: "Pembersihan cepat untuk sepatu kotor ringan",
    price: 15000,
    estimatedDays: 1,
    category: "Cleaning",
    isActive: true,
  },
  {
    id: "s3",
    name: "Repair",
    description: "Perbaikan sol, jahitan, dan kerusakan sepatu",
    price: 35000,
    estimatedDays: 5,
    category: "Repair",
    isActive: true,
  },
  {
    id: "s4",
    name: "Whitening",
    description: "Pemutihan khusus untuk sepatu putih",
    price: 30000,
    estimatedDays: 3,
    category: "Treatment",
    isActive: true,
  },
  {
    id: "s5",
    name: "Repaint",
    description: "Pengecatan ulang sepatu sesuai warna pilihan",
    price: 50000,
    estimatedDays: 7,
    category: "Treatment",
    isActive: true,
  },
  {
    id: "s6",
    name: "Unyellowing",
    description: "Menghilangkan warna kuning pada midsole",
    price: 40000,
    estimatedDays: 4,
    category: "Treatment",
    isActive: true,
  },
];

// Routes

// Health check
app.get("/api/health", (req, res) => {
  res.json({
    status: "OK",
    message: "Buruh Sikat API is running",
    timestamp: new Date().toISOString(),
  });
});

// Get all services
app.get("/api/services", (req, res) => {
  res.json({
    success: true,
    data: services.filter((s) => s.isActive),
  });
});

// Get service by ID
app.get("/api/services/:id", (req, res) => {
  const service = services.find((s) => s.id === req.params.id);
  if (service) {
    res.json({
      success: true,
      data: service,
    });
  } else {
    res.status(404).json({
      success: false,
      message: "Service not found",
    });
  }
});

// Create order
app.post("/api/orders", (req, res) => {
  const { userId, serviceId, serviceName, servicePrice, quantity, totalPrice, pickupAddress, pickupLatitude, pickupLongitude, notes } = req.body;

  // Validate required fields
  if (!userId || !serviceId || !quantity || !pickupAddress) {
    return res.status(400).json({
      success: false,
      message: "Missing required fields",
    });
  }

  // Check if location is within service radius (5km)
  const tokoLat = -7.7524;
  const tokoLon = 110.4151;
  const distance = calculateDistance(tokoLat, tokoLon, pickupLatitude, pickupLongitude);

  if (distance > 5) {
    return res.status(400).json({
      success: false,
      message: "Lokasi pickup di luar jangkauan layanan (max 5km dari toko)",
      distance: distance.toFixed(2),
    });
  }

  const newOrder = {
    id: `ORD${Date.now()}`,
    userId,
    serviceId,
    serviceName,
    servicePrice,
    quantity,
    totalPrice,
    status: "menunggu",
    pickupAddress,
    pickupLatitude,
    pickupLongitude,
    notes,
    createdAt: new Date().toISOString(),
    pickedUpAt: null,
    processedAt: null,
    completedAt: null,
    deliveredAt: null,
    paymentMethod: "Dummy Payment",
    isPaid: false,
  };

  orders.push(newOrder);

  res.status(201).json({
    success: true,
    message: "Order created successfully",
    data: newOrder,
  });
});

// Get user orders
app.get("/api/orders/user/:userId", (req, res) => {
  const userOrders = orders.filter((o) => o.userId === req.params.userId);
  res.json({
    success: true,
    data: userOrders,
  });
});

// Get order by ID
app.get("/api/orders/:id", (req, res) => {
  const order = orders.find((o) => o.id === req.params.id);
  if (order) {
    res.json({
      success: true,
      data: order,
    });
  } else {
    res.status(404).json({
      success: false,
      message: "Order not found",
    });
  }
});

// Update order status
app.put("/api/orders/:id/status", (req, res) => {
  const { status } = req.body;
  const order = orders.find((o) => o.id === req.params.id);

  if (!order) {
    return res.status(404).json({
      success: false,
      message: "Order not found",
    });
  }

  const validStatuses = ["menunggu", "dijemput", "diproses", "selesai", "dikirim", "dibatalkan"];
  if (!validStatuses.includes(status)) {
    return res.status(400).json({
      success: false,
      message: "Invalid status",
    });
  }

  order.status = status;

  // Update timestamps based on status
  if (status === "dijemput") {
    order.pickedUpAt = new Date().toISOString();
  } else if (status === "diproses") {
    order.processedAt = new Date().toISOString();
  } else if (status === "selesai") {
    order.completedAt = new Date().toISOString();
  } else if (status === "dikirim") {
    order.deliveredAt = new Date().toISOString();
  }

  res.json({
    success: true,
    message: "Order status updated",
    data: order,
  });
});

// Helper function to calculate distance
function calculateDistance(lat1, lon1, lat2, lon2) {
  const p = 0.017453292519943295; // Math.PI / 180
  const a = 0.5 - Math.cos((lat2 - lat1) * p) / 2 + (Math.cos(lat1 * p) * Math.cos(lat2 * p) * (1 - Math.cos((lon2 - lon1) * p))) / 2;
  return 12742 * Math.asin(Math.sqrt(a)); // 2 * R; R = 6371 km
}

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: "Internal server error",
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Route not found",
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`
╔════════════════════════════════════════╗
║   Buruh Sikat API Server Running      ║
║   Port: ${PORT}                           ║
║   Environment: Development             ║
║   Timestamp: ${new Date().toLocaleString("id-ID")}   ║
╚════════════════════════════════════════╝

Available endpoints:
- GET  /api/health
- GET  /api/services
- GET  /api/services/:id
- POST /api/orders
- GET  /api/orders/user/:userId
- GET  /api/orders/:id
- PUT  /api/orders/:id/status

Test with Postman or curl!
  `);
});

module.exports = app;
