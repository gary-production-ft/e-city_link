# Nashik Transit — Operations Runbook

## 1. Monitoring & Alerts
- **Health Endpoint**: `GET /health` (checks server + active adapter modes).
- **Alert Thresholds**:
  - HTTP 5xx rate > 1% over 5 minutes -> Page on-call.
  - `feedStatus === "degraded"` for > 5 minutes -> Notify transit feed ops.
  - Payment webhook signature failure spike -> Security alert.

## 2. Backups & Restore Drill
- **Schedule**: Daily `pg_dump -Fc` of PostgreSQL + PostGIS to encrypted object storage (30-day retention).
- **Monthly Restore Drill**: Restore latest dump into staging DB and run `npm test`.

## 3. Staged Rollout & Rollback
1. **Staging**: Deploy backend + `staging` flavor APK; run smoke tests.
2. **Closed Pilot**: 5%–10% Play Store closed track; monitor crash-free sessions (>= 99.5%) and API p95 (< 300ms).
3. **Staged Rollout**: 20% -> 50% -> 100%.
4. **Rollback**: Halt Play Store rollout, revert backend container image, and set `TRANSIT_ADAPTER=simulator` if live feed is corrupted.
