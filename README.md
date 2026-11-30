# Mozaic full app (prototype)

## What is inside
- Welcome > Quiz (15 questions, tie-break) > Result > Sign up > About you
- Log in, Log out, "Try the demo"
- Feed: posts, likes, comments
- Vibe Match: ranked people with "why you match", filters, Connect / Requested / Accept / Message
- Messages: requests, chats, unread badges. Demo people accept requests and reply after a moment
- Profile: themed profile page (5 themes), blocks you can show, hide and reorder, favorites, quote
- My Mozaic Card (drawn in code; the final card designs can replace it later)

## How the data works
All data lives in `lib/data/app_store.dart` and is saved in the browser (shared_preferences).
Demo people come from `lib/data/seed.dart`. This is a prototype: nothing is sent to a server.
The same file is the one to replace if a real backend (for example Supabase) is added later.
The old Supabase setup is kept in `later_supabase/`.

## Logos
Used exactly as designed (only renamed):
- assets/images/logo_full.png  (welcome screen)
- assets/images/logo_text.png  (feed header, card)
- assets/images/app_icon.png and web/favicon.png (browser tab icon)

## Not built yet
Sharing the card as an image, photo uploads, real accounts on a server, notifications,
moderation tools, the Plus subscription screens.
