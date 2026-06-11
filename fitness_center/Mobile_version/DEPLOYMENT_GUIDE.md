# Gym Pro Max - Deployment & Scaling Guide

## Production Checklist

### Backend Infrastructure
- [ ] Supabase Pro subscription ($25/month)
- [ ] Custom domain (app.yourgym.com)
- [ ] SSL certificate
- [ ] Email service (SendGrid/Mailgun)
- [ ] Push notifications (Firebase FCM)
- [ ] Analytics (Firebase Analytics)
- [ ] Crash reporting (Sentry)
- [ ] Monitoring (Supabase + Grafana)
- [ ] Daily backups enabled
- [ ] Rate limiting configured

### Security
- [x] RLS policies configured
- [x] SECURITY DEFINER functions secured
- [x] Missing indexes added (17 indexes)
- [x] Debug prints removed
- [x] Error messages sanitized
- [x] Input validation added
- [x] Rate limiting implemented
- [x] Code obfuscation (R8/ProGuard) active
- [x] allowBackup = false
- [x] debuggable = false

### App Configuration
- [x] Min SDK: 24 (Android 7.0)
- [x] Target SDK: 36
- [x] Version: 1.0.0
- [x] Permissions: INTERNET, CAMERA, ACCESS_NETWORK_STATE

---

## Supabase Plans & Limits

| Plan | Price | Database | Storage | Bandwidth | MAU | Queries/sec |
|------|-------|----------|---------|-----------|-----|-------------|
| Free | $0 | 500 MB | 1 GB | 2 GB | 50K | 200 |
| Pro | $25/month | 8 GB | 100 GB | 250 GB | Unlimited | 500 |
| Team | $599/month | 8 GB | Unlimited | Unlimited | Unlimited | 1000+ |

### User Capacity

| Users | Recommended Plan | Monthly Cost |
|-------|-----------------|--------------|
| 100-500 | Free | $0 |
| 500-5,000 | Pro | $25 |
| 5,000-50,000+ | Team | $599 |

---

## User Growth Strategy

### Phase 1: Month 1-2 (Target: 100 users)
- Current gym members
- Friends and family
- Beta testers
- Free trial period

### Phase 2: Month 3-4 (Target: 300 users)
- Instagram ads ($300/month)
- TikTok ads ($200/month)
- Content marketing
- Fitness influencer partnerships

### Phase 3: Month 5-6 (Target: 600 users)
- Referral program (10% discount per friend)
- Google Ads ($500/month)
- Local gym partnerships
- WhatsApp marketing

### Phase 4: Month 7-12 (Target: 1000 users)
- SEO optimization
- App Store optimization
- Corporate wellness programs
- Multi-gym expansion

---

## Session Management (1000 concurrent sessions)

### Database Optimization
- 17 indexes on foreign keys (already added)
- Connection pooling (Supabase automatic)
- Query optimization
- Caching with Redis (optional)

### Performance Tips
```sql
-- Check active connections
SELECT count(*) FROM pg_stat_activity;

-- Monitor slow queries
SELECT query, calls, mean_time
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 10;
```

---

## Backend Management Dashboard Options

| Solution | Cost | Best For |
|----------|------|----------|
| Supabase Dashboard | Free | Quick CRUD, RLS management |
|自制 Admin Panel | Development time | Fully customized |
| Retool | $50/month | Fast setup, drag-and-drop |
| Appsmith | Free (open source) | Self-hosted, customizable |

### Recommended Admin Panel Features
- [ ] User management (add/edit/delete members)
- [ ] Subscription management (activate/renew/cancel)
- [ ] Session scheduling & trainer management
- [ ] Financial reports & payments
- [ ] Inventory management (products & purchases)
- [ ] Attendance tracking
- [ ] Analytics dashboard

---

## Cost Breakdown

| Item | Monthly Cost |
|------|--------------|
| Supabase Pro | $25 |
| Domain + SSL | $1 |
| Email (SendGrid) | $0 (100 emails/day free) |
| Push Notifications | $0 (Firebase free) |
| Firebase Analytics | $0 |
| Google Ads (optional) | $500 |
| **Total (without ads)** | **~$26/month** |
| **Total (with ads)** | **~$526/month** |

---

## Migration Steps

### 1. Upgrade Supabase
```
Supabase Dashboard → Settings → Billing → Upgrade to Pro
```

### 2. Enable Point-in-Time Recovery
```
Supabase Dashboard → Settings → Database → PITR
```

### 3. Set up Monitoring
- Add Sentry for crash reporting
- Add Firebase Analytics
- Configure Supabase logs

### 4. Build & Deploy
```bash
# Build release APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release

# Submit to Google Play Store
```

---

## API Security

### Current Status
- ✅ Supabase anon key hardcoded (expected for mobile apps)
- ✅ RLS policies on all tables
- ✅ SECURITY DEFINER functions restricted
- ✅ Rate limiting on login (exponential backoff)
- ✅ Input validation (maxLength, email format)

### Recommendations
- Monitor Supabase logs for suspicious activity
- Set up alerts for failed login attempts
- Review RLS policies monthly
- Rotate API keys quarterly

---

## Monitoring & Alerts

### What to Monitor
- Database size & performance
- API response times
- Error rates
- Active user count
- Storage usage
- Bandwidth consumption

### Alert Thresholds
- Database > 80% capacity
- API response time > 500ms
- Error rate > 1%
- Storage > 90% capacity

---

## Backup Strategy

### Automatic Backups
- Supabase Pro: Daily backups included
- Supabase Team: Point-in-time recovery

### Manual Backup
```bash
# Export database
pg_dump -h db.xxx.supabase.co -U postgres postgres > backup.sql

# Upload to cloud storage
gsutil cp backup.sql gs://your-backup-bucket/
```

---

## Scaling Checklist

### When to Upgrade
- [ ] 500+ active users → Upgrade to Pro
- [ ] 5,000+ active users → Upgrade to Team
- [ ] Database > 80% capacity → Upgrade plan
- [ ] API response time > 500ms → Optimize queries
- [ ] Storage > 90% → Upgrade or archive old data

### Performance Optimization
1. Add database indexes (done: 17 indexes)
2. Enable connection pooling
3. Implement caching (Redis)
4. Optimize queries
5. Use edge functions for complex logic

---

## Notes

- All 10 APK audit findings are from third-party libraries (AndroidX, Google Play Services) — cannot be fixed
- App code is clean and secure
- Camera permission is required for barcode scanner
- MainActivity export is expected for Flutter apps
- R8/ProGuard obfuscation is active

---

*Last updated: June 2026*
