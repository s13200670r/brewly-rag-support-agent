# راهنمای راه‌اندازی (کاملاً لوکال، فقط کلید OpenRouter لازمه)

- **مدل چت:** از OpenRouter (پیش‌فرض `openai/gpt-4.1-mini`). می‌تونی توی نود OpenRouter Chat Model هر مدلی رو انتخاب کنی، مثلاً `anthropic/claude-sonnet-4.5`.
- **Embedding:** با Ollama و مدل `nomic-embed-text`، که روی لپ‌تاپ خودت اجرا می‌شه و رایگانه.
- **دیتابیس برداری:** Qdrant، اونم روی لپ‌تاپ خودت.

## کاری که تو باید بکنی (۵ دقیقه)
1. توی n8n برو به Credentials > Add credential > OpenRouter و کلیدت رو paste کن.
2. ورکفلوی **Brewly RAG · 1. Ingest documents** رو باز کن و Publish/Activate کن. credential مربوط به Ollama و Qdrant از قبل ست شده.
3. روی نود **Upload documents** لینک Production URL رو باز کن و ۴ فایل پوشه‌ی `docs/` رو آپلود کن.
4. ورکفلوی **Brewly RAG · 2. Support chat agent** رو باز کن، روی نود **OpenRouter Chat Model** credential رو انتخاب کن، Publish/Activate کن و چت رو باز کن.
5. سؤال‌های `demo_questions.md` رو امتحان کن.

## تبدیلش به نمونه‌کار
1. **GitHub:** یه ریپوی عمومی بساز و این پوشه رو push کن. README آماده‌ست.
2. **Loom (۲ دقیقه):** مسئله رو بگو، ورکفلوها رو نشون بده، یه فایل آپلود کن و ۵ تا ۶ سؤال بپرس، از جمله یکی که ربات باید بگه «نمی‌دونم».
3. **پورتفولیو:** عنوان رو مثلاً «AI Customer Support Agent (RAG + Product Catalog) – n8n, Qdrant, Ollama, OpenRouter» بذار، با لینک GitHub و Loom.
