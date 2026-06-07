# MVP Launch Checklist

## Staging

- [ ] `config.staging.py` uses a separate Telegram test bot.
- [ ] Staging Postgres and Redis volumes are separate from production.
- [ ] One test 3x-ui server is connected.
- [ ] All 4-5 production-like 3x-ui hosts are tested before launch.
- [ ] Trial creates a key and expires correctly.
- [ ] Paid subscription creates a key and extends an existing key.
- [ ] Disabled server does not receive new users.

## Payments

- [ ] Telegram Stars provider is enabled and first in the payment flow.
- [ ] Stars invoice creates no access before `successful_payment`.
- [ ] Duplicate Stars callback does not double-credit the user.
- [ ] YooMoney or alternative physical-person provider is tested in staging.
- [ ] Provider webhook signature or secret check is enabled.
- [ ] Failed payment leaves user access unchanged.
- [ ] Admin can manually reconcile a disputed payment.

## Production

- [ ] Author permission for commercial use is stored outside the repo.
- [ ] Domain DNS points to the production host.
- [ ] nginx has valid TLS certificates.
- [ ] Webhook URLs use HTTPS.
- [ ] Redis and Postgres are not public.
- [ ] Backup and restore scripts were tested.
- [ ] Logs were checked for Telegram tokens, payment secrets, and 3x-ui passwords.
- [ ] A rollback tag exists before launch.
