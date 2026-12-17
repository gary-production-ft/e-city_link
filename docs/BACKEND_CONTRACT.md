# Nashik Transit — Backend Integration Contract

Base URL is configured per flavor in `lib/core/config/app_env.dart`:
- `dev`: `https://dev-api.nashiktransit.in/v1`
- `staging`: `https://staging-api.nashiktransit.in/v1`
- `prod`: `https://api.nashiktransit.in/v1`

All endpoints accept `Accept-Language: en | mr | hi` and optional `X-City-Id: nashik`.

---

## 1. Routes (`RouteRepository`)

### `GET /routes?q={query}&electric={bool}`
```json
{
  "routes": [
    {
      "id": "401E",
      "number": "401E",
      "name": "Green Line: Nashik Rd ↔ Satpur",
      "origin": "Nashik Road Railway Station",
      "destination": "Satpur Bus Stop",
      "stopIds": ["nashik-road", "bytco-point", "cbs", "satpur"],
      "polyline": [{"lat": 19.9493, "lng": 73.8421}],
      "isElectric": true,
      "frequencyMinutes": 10,
      "fareInr": 30,
      "operatingHours": "06:00 – 22:30"
    }
  ]
}
```

### `GET /routes/{routeId}`
Returns a single route object with full `stopIds` and `polyline`.

---

## 2. Stops & Arrivals (`StopRepository`)

### `GET /stops?lat={double}&lng={double}&q={query}`
```json
{
  "stops": [
    {
      "id": "cbs",
      "code": "NK-001",
      "name": "CBS (Central Bus Stand)",
      "area": "City Centre",
      "location": {"lat": 19.9969, "lng": 73.7834},
      "routeIds": ["101", "102", "204A", "401E"],
      "isWheelchairAccessible": true,
      "hasShelter": true,
      "hasDigitalDisplay": true
    }
  ]
}
```

### `GET /stops/{stopId}/arrivals`
```json
{
  "arrivals": [
    {
      "routeId": "101",
      "routeNumber": "101",
      "destination": "Nashik Road Railway Station",
      "busId": "bus-101-1",
      "etaMinutes": 4,
      "isLive": true,
      "isElectric": false,
      "status": "success"
    }
  ]
}
```

---

## 3. Live Buses (`LiveBusRepository`)

### `WS /live/buses` (or `GET /live/buses?routeId={id}` polling)
```json
{
  "buses": [
    {
      "id": "bus-401e-1",
      "routeId": "401E",
      "routeNumber": "401E",
      "vehicleNumber": "MH-15-EV-2208",
      "operatorName": "Nashik Citylink E-Fleet",
      "isElectric": true,
      "isVerified": true,
      "hasAc": true,
      "capacityPercent": 74,
      "location": {"lat": 19.9969, "lng": 73.7834},
      "currentStopIndex": 5,
      "nextStopId": "canada-corner",
      "nextStopName": "Canada Corner",
      "etaMinutes": 5,
      "status": "success"
    }
  ]
}
```

---

## 4. Journey Planner (`JourneyRepository`)

### `POST /journeys/plan`
Request:
```json
{
  "origin": "CBS",
  "destination": "College Road",
  "departAt": "2026-12-17T08:30:00+05:30"
}
```
Response:
```json
{
  "plans": [
    {
      "id": "plan-direct-204A",
      "originName": "CBS (Central Bus Stand)",
      "destinationName": "College Road",
      "departureTimeLabel": "08:30",
      "arrivalTimeLabel": "08:58",
      "totalDurationMinutes": 28,
      "walkingMinutes": 4,
      "transfers": 0,
      "totalFareInr": 15,
      "segments": [
        {
          "mode": "bus",
          "instruction": "Take Route 204A toward Gangapur Road",
          "durationMinutes": 24,
          "routeId": "204A",
          "routeNumber": "204A",
          "fromStopName": "CBS (Central Bus Stand)",
          "toStopName": "College Road",
          "stopsCount": 6,
          "isElectric": true,
          "polyline": [{"lat": 19.9969, "lng": 73.7834}]
        }
      ]
    }
  ]
}
```

---

## 5. Service Alerts & Push Notifications (`AlertRepository`)

### `GET /alerts`
```json
{
  "alerts": [
    {
      "id": "alert-1",
      "title": "Godavari Ghat Evening Diversion",
      "description": "Routes 102 and 205 bypass Ramkund between 18:00 and 20:30.",
      "severity": "warning",
      "affectedRouteIds": ["102", "205"],
      "updatedLabel": "Updated 15m ago"
    }
  ]
}
```
- **Push Notification Integration Point**: Register FCM/APNs device tokens via `POST /notifications/devices` with `{ "token": "...", "topics": ["arrivals", "disruptions", "electric"] }` matching `NotificationSettingsNotifier`.

---

## 6. Digital Ticketing & Payments (`PaymentRepository`)

### `POST /tickets/purchase`
Request:
```json
{
  "routeId": "401E",
  "passengerCount": 1,
  "paymentMethod": "upi"
}
```
Response:
```json
{
  "transactionId": "TXN-981234",
  "amountInr": 30,
  "paidAt": "2026-12-17T08:30:00Z",
  "ticket": {
    "id": "NT-482910",
    "routeId": "401E",
    "routeNumber": "401E",
    "routeName": "Green Line: Nashik Rd ↔ Satpur",
    "farePerPassengerInr": 30,
    "passengerCount": 1,
    "purchasedAt": "2026-12-17T08:30:00Z",
    "validUntil": "2026-12-17T10:30:00Z",
    "status": "active",
    "qrPayload": "<signed-jwt-or-hmac-payload>"
  }
}
```
