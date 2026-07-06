# ThePress Bot - Ամբողջական Քարտեզ (Complete Map)

Այս փաստաթուղթը պարունակում է նախագծի ամբողջական կառուցվածքը, ֆայլերի պարունակությունը (Go ֆունկցիաներ և տիպեր) և տվյալների բազայի կառուցվածքը։

## 1. Նախագծի Կառուցվածքը (Directory Tree)

```
thepress_bot_go/
├── bot.exe~
├── bot_architecture_map.md
├── bot_state.db
├── bot_ultimate.db
├── cmd/
│   └── bot/
│       └── main.go
├── go.mod
├── go.sum
├── internal/
│   ├── config/
│   │   └── config.go
│   ├── domain/
│   │   ├── models/
│   │   │   ├── article.go
│   │   │   └── feed.go
│   │   ├── repository/
│   │   │   └── interfaces.go
│   │   └── services/
│   │       ├── ai_interface.go
│   │       └── interfaces.go
│   ├── infra/
│   │   ├── ai/
│   │   │   ├── factory.go
│   │   │   ├── modelslab.go
│   │   │   └── nvidia.go
│   │   ├── api/
│   │   │   ├── server.go
│   │   │   └── static/
│   │   │       ├── index.html
│   │   │       ├── script.js
│   │   │       ├── style.css
│   │   │       ├── temp_image.jpg
│   │   │       └── uploads/
│   │   │           ├── .gitkeep
│   │   │           └── placeholder.txt
│   │   ├── database/
│   │   │   └── sqlite.go
│   │   ├── factory.go
│   │   ├── publisher/
│   │   │   ├── linker.go
│   │   │   └── wordpress.go
│   │   ├── repository/
│   │   │   └── sqlite_article_repo.go
│   │   ├── scraper/
│   │   │   ├── client.go
│   │   │   ├── rss.go
│   │   │   ├── scraper_test.go
│   │   │   ├── stealth.go
│   │   │   ├── universal.go
│   │   │   └── wrapper.go
│   │   └── utils/
│   │       ├── browser.go
│   │       ├── downloader.go
│   │       ├── logger.go
│   │       └── sanitizer.go
│   └── usecase/
│       ├── article_usecase.go
│       └── article_usecase_test.go
├── run_bot.bat
```

## 2. Տվյալների Բազայի Կառուցվածք (Database Schema)

### Աղյուսակ (Table): feeds
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)
```

### Աղյուսակ (Table): sqlite_sequence
```sql
CREATE TABLE sqlite_sequence(name,seq)
```

### Աղյուսակ (Table): articles
```sql
CREATE TABLE articles (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		source_url TEXT UNIQUE,
		title TEXT,
		content TEXT,
		rewritten_content TEXT,
		image_url TEXT,
		meta_description TEXT,
		focus_keywords TEXT,
		slug TEXT,
		category TEXT,
		tags TEXT,
		status TEXT,
		publish_date DATETIME,
		created_at DATETIME DEFAULT CURRENT_TIMESTAMP
	, category_id INTEGER, image_alt TEXT, retry_count INTEGER DEFAULT 0, next_retry_at DATETIME)
```

### Աղյուսակ (Table): app_settings
```sql
CREATE TABLE app_settings (
		id INTEGER PRIMARY KEY CHECK (id = 1),
		wp_url TEXT,
		wp_username TEXT,
		wp_app_password TEXT,
		ai_tool TEXT,
		nvidia_api_key TEXT,
		gemini_api_key TEXT,
		modelslab_api_key TEXT,
		min_article_len INTEGER,
		run_interval_hours INTEGER,
		run_interval_minutes INTEGER,
		publish_interval_minutes INTEGER,
		auto_publish BOOLEAN,
		system_prompt TEXT
	, system_prompt_gemini TEXT, system_prompt_nvidia TEXT, system_prompt_modelslab TEXT)
```

### Աղյուսակ (Table): rss_topics
```sql
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```

## 3. Go Ֆայլերի Պարունակություն (Go Files Content)

### Ֆայլ (File): `internal/config/config.go`
**Տիպեր (Types):**
- `Config (struct)`
- `Topic (struct)`
- `flatSettings (struct)`
**Ֆունկցիաներ (Functions):**
- `InitDB`
- `Load`
- `loadFromSQLiteLocked`
- `Save`
- `Get`
- `saveConfigToSQLiteLocked`

### Ֆայլ (File): `internal/domain/services/ai_interface.go`
**Տիպեր (Types):**
- `AIResult (struct)`
- `AIProvider (interface)`

### Ֆայլ (File): `internal/domain/services/interfaces.go`
**Տիպեր (Types):**
- `Publisher (interface)`
- `Linker (interface)`
- `ScraperService (interface)`

### Ֆայլ (File): `internal/domain/repository/interfaces.go`
**Տիպեր (Types):**
- `ArticleRepository (interface)`
- `FeedRepository (interface)`

### Ֆայլ (File): `internal/domain/models/feed.go`
**Տիպեր (Types):**
- `Feed (struct)`

### Ֆայլ (File): `internal/domain/models/article.go`
**Տիպեր (Types):**
- `Article (struct)`

### Ֆայլ (File): `internal/infra/factory.go`
**Տիպեր (Types):**
- `DefaultProviderFactory (struct)`
**Ֆունկցիաներ (Functions):**
- `NewDefaultProviderFactory`
- `CreateAI`
- `CreatePublisher`
- `CreateScraper`

### Ֆայլ (File): `internal/infra/database/sqlite.go`
**Ֆունկցիաներ (Functions):**
- `NewSQLiteDB`

### Ֆայլ (File): `internal/infra/repository/sqlite_article_repo.go`
**Տիպեր (Types):**
- `SQLiteArticleRepository (struct)`
**Ֆունկցիաներ (Functions):**
- `NewSQLiteArticleRepository`
- `Save`
- `Update`
- `GetUnprocessed`
- `GetPending`
- `GetFailed`
- `Exists`
- `GetByID`
- `GetOneRewrittenByCategory`
- `GetRelated`
- `GetStats`
- `Delete`
- `ClearQueue`

### Ֆայլ (File): `internal/infra/api/server.go`
**Տիպեր (Types):**
- `Server (struct)`
**Ֆունկցիաներ (Functions):**
- `NewServer`
- `SetBotRunning`
- `handleGetQueueItem`
- `handleUpdateQueueItem`
- `handlePublishItem`
- `handleGetAnalytics`
- `handleGetQueue`
- `handleDeleteItem`
- `handleClearQueue`
- `handleStatus`
- `handleToggle`
- `handleGetSettings`
- `handlePostSettings`
- `Listen`

### Ֆայլ (File): `internal/infra/utils/browser.go`
**Ֆունկցիաներ (Functions):**
- `GetRandomUserAgent`
- `OpenBrowser`

### Ֆայլ (File): `internal/infra/utils/logger.go`
**Տիպեր (Types):**
- `LogHub (struct)`
- `wsEvent (struct)`
**Ֆունկցիաներ (Functions):**
- `Register`
- `Unregister`
- `BroadcastEvent`
- `BroadcastLog`

### Ֆայլ (File): `internal/infra/utils/sanitizer.go`
**Ֆունկցիաներ (Functions):**
- `SanitizeHTML`
- `CleanJSON`

### Ֆայլ (File): `internal/infra/utils/downloader.go`
**Ֆունկցիաներ (Functions):**
- `isSafeURL`
- `getSafeClient`
- `ToBase64`
- `DownloadFileToBytes`
- `DownloadFileToPath`

### Ֆայլ (File): `internal/infra/publisher/wordpress.go`
**Տիպեր (Types):**
- `WPClient (struct)`
- `uploadResult (struct)`
**Ֆունկցիաներ (Functions):**
- `NewWPClient`
- `doRequest`
- `UploadImageFromURL`
- `UploadImageToMediaLibrary`
- `ProcessInlineImages`
- `Publish`

### Ֆայլ (File): `internal/infra/publisher/linker.go`
**Տիպեր (Types):**
- `InternalLinker (struct)`
**Ֆունկցիաներ (Functions):**
- `NewInternalLinker`
- `InjectLinks`

### Ֆայլ (File): `internal/infra/scraper/wrapper.go`
**Տիպեր (Types):**
- `Wrapper (struct)`
**Ֆունկցիաներ (Functions):**
- `NewWrapper`
- `FetchRSSLinks`
- `ScrapeArticle`
- `Close`

### Ֆայլ (File): `internal/infra/scraper/universal.go`
**Տիպեր (Types):**
- `UniversalScraper (struct)`
**Ֆունկցիաներ (Functions):**
- `NewUniversalScraper`
- `Scrape`

### Ֆայլ (File): `internal/infra/scraper/client.go`
**Տիպեր (Types):**
- `StealthClient (struct)`
**Ֆունկցիաներ (Functions):**
- `GetProxyURL`
- `NewStealthClient`
- `Get`

### Ֆայլ (File): `internal/infra/scraper/rss.go`
**Ֆունկցիաներ (Functions):**
- `FetchRSSLinks`

### Ֆայլ (File): `internal/infra/scraper/scraper_test.go`
**Ֆունկցիաներ (Functions):**
- `TestURLValidation`

### Ֆայլ (File): `internal/infra/scraper/stealth.go`
**Ֆունկցիաներ (Functions):**
- `NewStealthBrowser`
- `PreparePage`

### Ֆայլ (File): `internal/infra/ai/nvidia.go`
**Տիպեր (Types):**
- `NvidiaProvider (struct)`
**Ֆունկցիաներ (Functions):**
- `NewNvidiaProvider`
- `ProcessImage`
- `ProcessArticle`
- `runSimpleCompletion`
- `tryModel`
- `executeRequest`
- `Close`

### Ֆայլ (File): `internal/infra/ai/modelslab.go`
**Տիպեր (Types):**
- `ModelsLabProvider (struct)`
**Ֆունկցիաներ (Functions):**
- `NewModelsLabProvider`
- `ProcessArticle`
- `ProcessImage`

### Ֆայլ (File): `internal/infra/ai/factory.go`
**Ֆունկցիաներ (Functions):**
- `NewProvider`

### Ֆայլ (File): `internal/usecase/article_usecase.go`
**Տիպեր (Types):**
- `ProviderFactory (interface)`
- `ArticleUseCase (struct)`
**Ֆունկցիաներ (Functions):**
- `NewArticleUseCase`
- `ExecuteScrapeCycle`
- `ExecuteAICycle`
- `processWithAI`
- `PublishSingle`
- `ExecutePublishCycle`

### Ֆայլ (File): `internal/usecase/article_usecase_test.go`
**Ֆունկցիաներ (Functions):**
- `TestExecutePublishCycle_EmptyTopics`
- `TestContextTimeout`

### Ֆայլ (File): `cmd/bot/main.go`
**Տիպեր (Types):**
- `BotRunner (struct)`
**Ֆունկցիաներ (Functions):**
- `NewBotRunner`
- `SetServer`
- `Start`
- `Stop`
- `main`
- `runScrapeLoop`
- `runAILoop`
- `runPublishLoop`
