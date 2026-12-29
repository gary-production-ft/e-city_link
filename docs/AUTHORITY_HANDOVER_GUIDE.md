# Transit Authority Handover Guide

To switch from **Demo / Simulator** mode to **Live Production**:

1. **Transit Feeds**: Provide `GTFS_STATIC_URL` and `GTFS_RT_VEHICLE_POSITIONS_URL` in `backend/.env` and set `TRANSIT_ADAPTER=gtfs`.
2. **Payments (Razorpay)**: Provide `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, and `RAZORPAY_WEBHOOK_SECRET` in `backend/.env`, and set `PAYMENT_ADAPTER=razorpay`.
3. **Helpline**: Set `HELPLINE_NUMBER` in `backend/.env` and pass `--dart-define=HELPLINE_NUMBER=...` at Flutter build time.
4. **QR Signing Keys**: Generate an Ed25519 keypair and set `QR_SIGNING_PRIVATE_KEY` and `QR_SIGNING_PUBLIC_KEY` in `backend/.env`.
5. **Approval**: Confirm sign-off on [PILOT_LAUNCH_CHECKLIST.md](PILOT_LAUNCH_CHECKLIST.md) before enabling live payments.
