# ThePress Bot Ultimate - Ամբողջական Քարտեզ (Complete Architecture Map)

Այս փաստաթուղթը պարունակում է բոտի ամբողջական կոդի կառուցվածքը, ֆայլերի նշանակությունը և տվյալների բազայի (DB) սխեման:

## 1. Թղթապանակների և Ֆայլերի Կառուցվածք (Directory Structure)

Բոտը կառուցված է **Clean Architecture** (Մաքուր Ճարտարապետություն) սկզբունքներով:

### `cmd/bot/` - Գլխավոր Մուտքի Կետ
*   **`main.go`**: Այստեղից է միանում բոտը: Պարունակում է `BotRunner` կառույցը, որն աշխատեցնում է ֆոնային պրոցեսները (Scraping, AI processing, Publishing) միաժամանակ (concurrently):

### `internal/config/` - Կարգավորումներ
*   **`config.go`**: Կառավարում է բոտի կարգավորումները: Կարդում և պահպանում է դրանք տվյալների բազայի `app_settings` աղյուսակում:

### `internal/domain/` - Հիմնական Մոդելներ և Ինտերֆեյսներ
*   **`models/article.go`**: `Article` (Հոդված) ստրուկտուրան (struct), որը համապատասխանում է DB-ի `articles` աղյուսակին:
*   **`models/feed.go`**: `Feed` (Աղբյուր/RSS) ստրուկտուրան, որը համապատասխանում է DB-ի `rss_topics` աղյուսակին:
*   **`repository/interfaces.go`**: Տվյալների բազայի հետ աշխատելու համար նախատեսված ինտերֆեյսները (`ArticleRepository`, `FeedRepository`):
*   **`services/interfaces.go`, `ai_interface.go`**: Արտաքին սերվիսների (Scraper, Publisher, AI, Linker) ինտերֆեյսները:

### `internal/usecase/` - Բիզնես Տրամաբանություն
*   **`article_usecase.go`**: Ամենակարևոր ֆայլերից մեկը: Պարունակում է հիմնական ցիկլերը.
    *   `ExecuteScrapeCycle()`: Քաշում է նոր հոդվածները RSS-ներից:
    *   `ExecuteAICycle()`: Թարգմանում և վերագրում է (rewrite) հոդվածները արհեստական բանականության (AI) միջոցով:
    *   `ExecutePublishCycle()`: Տեղադրում է պատրաստի հոդվածները WordPress-ում:

### `internal/infra/` - Ենթակառուցվածք (Արտաքին կապեր և DB)
*   **`api/server.go`**: Fiber վեբ-սերվեր, որն ապահովում է բոտի կառավարման վահանակը (dashboard) և REST API-ն: Պարունակում է նաև `/ws/logs` WebSocket-ը իրական ժամանակում լոգեր ուղարկելու համար:
*   **`database/sqlite.go`**: Միանում է SQLite բազային (`bot_ultimate.db`): Այստեղ են գրված աղյուսակների ստեղծման (`CREATE TABLE`) հրամանները:
*   **`repository/sqlite_article_repo.go`**: `ArticleRepository` ինտերֆեյսի իրականացումն է: SQL հարցումներն են՝ հոդվածները բազայում պահելու, թարմացնելու, կարդալու համար:
*   **`scraper/`**: Հոդվածներ քաշելու լոգիկան է:
    *   `universal.go`, `wrapper.go`: Օգտագործում են `go-rod` (Headless բրաուզեր) կայքերից ինֆորմացիա քաշելու համար:
    *   `client.go`, `stealth.go`: Stealth ռեժիմ՝ արգելափակումներից (Cloudflare) խուսափելու համար:
    *   `rss.go`: RSS լինքեր կարդալու համար:
*   **`ai/`**: Արհեստական բանականության հետ կապը:
    *   `nvidia.go`: Nvidia NIM-ի API-ի հետ աշխատանքը:
    *   `modelslab.go`: ModelsLab API-ի հետ աշխատանքը (հիմնականում նկարների մշակման համար):
    *   `factory.go`: Որոշում է, թե որ AI պրովայդերին օգտագործել:
*   **`publisher/`**: Տեղադրման լոգիկան:
    *   `wordpress.go`: WordPress REST API-ի հետ կապը: Ստեղծում է post-եր, բեռնում է նկարներ (media):
    *   `linker.go`: Ներքին լինքեր (internal links) է ավելացնում հոդվածի վերջում (SEO-ի համար):
*   **`utils/`**: Օժանդակ ֆունկցիաներ:
    *   `logger.go`: Լոգերի համակարգ և WebSocket event-ների ուղարկում (`BroadcastLog`, `BroadcastEvent`):
    *   `sanitizer.go`: HTML-ը մաքրելու համար (բացառում է վիրուսային/XSS կոդերը):
    *   `downloader.go`: Նկարներ և ֆայլեր ինտերնետից քաշելու համար:

---

## 2. Տվյալների Բազա (Database Schema)

Բոտն օգտագործում է **SQLite** (`bot_ultimate.db` ֆայլը): Հիմնական աղյուսակները (Tables) հետևյալն են.

### `app_settings` (Կարգավորումներ)
Պարունակում է բոտի գլոբալ պարամետրերը: Միշտ ունի միայն 1 տող (id = 1):
*   `wp_url`, `wp_username`, `wp_app_password` - WordPress-ի մուտքային տվյալներ:
*   `ai_tool` - Ընտրված AI գործիքը (օրինակ՝ "nvidia"):
*   `nvidia_api_key`, `modelslab_api_key` - API բանալիներ:
*   `run_interval_minutes`, `publish_interval_minutes` - Ֆոնային պրոցեսների հաճախականությունը (րոպեներով):
*   `system_prompt_nvidia`, `system_prompt_modelslab` - AI-ին տրվող հրահանգները (prompts):

### `rss_topics` (Աղբյուրներ)
Ցուցակ, թե որ RSS լինքերից պետք է բոտը ինֆորմացիա քաշի:
*   `id` - Հերթական համար:
*   `name` - Աղբյուրի անվանումը:
*   `rss_url` - RSS ֆիդի հասցեն (օրինակ՝ `https://example.com/feed`):
*   `wp_category_id` - Որ կատեգորիայում (WordPress-ում) պետք է տեղադրվեն այս աղբյուրի հոդվածները:

### `articles` (Հոդվածներ)
Այստեղ պահվում են քաշված, մշակված և տեղադրված բոլոր հոդվածները:
*   `id` - Ներքին համար (Primary Key):
*   `source_url` - Հոդվածի բնօրինակ լինքը (UNIQUE, որպեսզի կրկնակի չքաշի):
*   `title` - Բնօրինակ վերնագիրը:
*   `content` - Բնօրինակ տեքստը:
*   `rewritten_content` - AI-ի կողմից վերամշակված (թարգմանված) տեքստը:
*   `status` - Հոդվածի կարգավիճակը: Կարող է լինել՝
    *   `pending` (քաշված է, սպասում է AI մշակման)
    *   `rewritten` (մշակված է, սպասում է տեղադրման)
    *   `published` (հաջողությամբ տեղադրված է WP-ում)
    *   `failed` (ինչ-որ սխալ է եղել)
*   `image_url`, `image_alt` - Գլխավոր նկարի լինքը և նկարագրությունը (SEO Alt text):
*   `meta_description`, `focus_keywords`, `slug`, `tags` - SEO տվյալներ, որոնք գեներացրել է AI-ը:
*   `retry_count`, `next_retry_at` - Սխալի դեպքում կրկին փորձելու տվյալներ:

---

## 3. Հիմնական Գործընթացի Քայլերը (Bot Workflow)

1. **Scraping Loop (`runScrapeLoop`)**:
   Կարդում է բոլոր `rss_topics`-ները, մտնում է `rss_url`-ներով, գտնում է նոր հոդվածների լինքերը, քաշում է տեքստն ու նկարը (`scraper` պանակի կոդերով) և պահում է DB-ում `status="pending"` կարգավիճակով:
2. **AI Processing Loop (`runAILoop`)**:
   Վերցնում է `pending` կարգավիճակով հոդվածները: Ուղարկում է տեքստը Nvidia կամ ModelsLab AI-ին թարգմանելու և SEO տվյալներ ստեղծելու համար: Հաջողության դեպքում դնում է `status="rewritten"`:
3. **Publishing Loop (`runPublishLoop`)**:
   Վերցնում է `rewritten` կարգավիճակով հոդվածները: `InternalLinker`-ը ավելացնում է նախկինում հրապարակված հոդվածների լինքեր: Ապա `WPClient`-ը նկարը բեռնում է WordPress-ի Media Library, ստեղծում է նոր Post և DB-ում դնում է `status="published"`:
