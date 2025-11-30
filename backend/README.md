# Buruh Sikat API

Backend API untuk aplikasi Buruh Sikat - Layanan Cuci Sepatu

## Instalasi

```bash
cd backend
npm install
```

## Menjalankan Server

Development mode (dengan nodemon):

```bash
npm run dev
```

Production mode:

```bash
npm start
```

Server akan berjalan di `http://localhost:3000`

## API Endpoints

### 1. Health Check

```
GET /api/health
```

### 2. Get All Services

```
GET /api/services
```

### 3. Get Service by ID

```
GET /api/services/:id
```

### 4. Create Order

```
POST /api/orders

Body (JSON):
{
  "userId": "string",
  "serviceId": "string",
  "serviceName": "string",
  "servicePrice": number,
  "quantity": number,
  "totalPrice": number,
  "pickupAddress": "string",
  "pickupLatitude": number,
  "pickupLongitude": number,
  "notes": "string" (optional)
}
```

### 5. Get User Orders

```
GET /api/orders/user/:userId
```

### 6. Get Order by ID

```
GET /api/orders/:id
```

### 7. Update Order Status

```
PUT /api/orders/:id/status

Body (JSON):
{
  "status": "menunggu|dijemput|diproses|selesai|dikirim|dibatalkan"
}
```

## Testing dengan Postman

1. Import collection dari file `buruh_sikat_api.postman_collection.json`
2. Atau buat request manual sesuai endpoint di atas
3. Pastikan server sudah berjalan sebelum testing

## Status Order

- `menunggu` - Pesanan menunggu pickup
- `dijemput` - Sepatu sedang dijemput
- `diproses` - Sepatu sedang dicuci/diperbaiki
- `selesai` - Sepatu selesai dicuci
- `dikirim` - Sepatu sedang dikirim ke customer
- `dibatalkan` - Pesanan dibatalkan

## Lokasi Toko

Koordinat toko: -7.7524, 110.4151 (Sembego, Maguwoharjo, Depok, Sleman)
Radius layanan: 5 km dari toko
