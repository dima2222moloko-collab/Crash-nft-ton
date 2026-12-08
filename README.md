# TON top-ups and admin tools (Supabase)

This Edge Function verifies Telegram WebApp `initData`. Admin actions are server-side and require `ADMIN_TG_ID` (default documented value below). Admin TON credit updates the **in-game balance ledger**, not a TON blockchain wallet. NFT actions create requests for manual fulfillment; they do not send, transfer, or prove ownership of a real NFT.

## Install / deploy
1. Run `schema.sql` in Supabase SQL Editor.
2. Run `schema-admin.sql` in SQL Editor.
3. Deploy `functions/topup/index.ts` as Edge Function named `topup`.
4. Set Edge Function secrets `TELEGRAM_BOT_TOKEN` and `ADMIN_TG_ID=8592420992`. Supabase injects URL/service role key.
5. Redeploy the function and deploy the updated HTML frontend.

Never put the bot token or service-role key in HTML. Without the DB migration and Edge Function deployment, the updated frontend reports server errors and does not fake successful credits or NFT sends. The main game balance remains local unless separately integrated with the ledger.

## Actions
- `admin_credit_balance`: admin only; `targetTgId`, `amountTon`; atomically increments the in-game ledger.
- `admin_issue_nft`: admin only; `targetTgId`, `collectionSlug`, `collectionName`; creates a pending request for manual fulfillment.
- `admin_list_nft_issues`: admin-only list of recent requests. The UI does not label these as sent; no verified Telegram NFT-transfer integration exists.
- `create_request`, `list_requests`, `credit_request`: existing manual top-up request flow.
