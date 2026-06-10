# Բոտի Ամբողջական Քարտեզ (Complete Bot Map)

## 1. Ֆայլերի և պանակների կառուցվածքը (Directory Tree)
```text
./
    bot_ultimate.db-wal
    generate_map.py
    test_build.exe
    run_bot.bat
    bot_ultimate.db
    go.sum
    bot_ultimate.db-shm
    bot_architecture_map.md
    bot.exe
    bot.exe~
    bot_state.db
    go.mod
    internal/
        config/
            config.go
        domain/
            services/
                ai_interface.go
                interfaces.go
            repository/
                interfaces.go
            models/
                feed.go
                article.go
        infra/
            factory.go
            database/
                sqlite.go
            repository/
                sqlite_article_repo.go
            api/
                server.go
                static/
                    temp_image.jpg
                    script.js
                    index.html
                    style.css
                    uploads/
                        placeholder.txt
                        .gitkeep
            utils/
                browser.go
                logger.go
                sanitizer.go
                downloader.go
            publisher/
                wordpress.go
                linker.go
            scraper/
                wrapper.go
                universal.go
                client.go
                rss.go
                scraper_test.go
                stealth.go
            ai/
                nvidia.go
                modelslab.go
                factory.go
        usecase/
            article_usecase.go
            article_usecase_test.go
    cmd/
        bot/
            main.go
```

## 2. Տվյալների բազայի կառուցվածքը (Database Schema)
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)

CREATE TABLE sqlite_sequence(name,seq)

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

CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```

## 3. Ֆունկցիաներ և Տիպեր (Functions and Types)
### Ֆայլ: `internal/config/config.go` (Փաթեթ: `unknown`)
**Տիպեր (Types):**
- `Config`
- `Topic`

**Ֆունկցիաներ (Functions):**
- `InitDB`
- `Load`
- `loadFromSQLiteLocked`
- `Save`
- `Get`
- `saveConfigToSQLiteLocked`

### Ֆայլ: `internal/domain/services/ai_interface.go` (Փաթեթ: `services`)
**Տիպեր (Types):**
- `AIResult`
- `AIProvider`

### Ֆայլ: `internal/domain/services/interfaces.go` (Փաթեթ: `services`)
**Տիպեր (Types):**
- `Publisher`
- `Linker`
- `ScraperService`

### Ֆայլ: `internal/domain/repository/interfaces.go` (Փաթեթ: `repository`)
**Տիպեր (Types):**
- `ArticleRepository`
- `FeedRepository`

### Ֆայլ: `internal/domain/models/feed.go` (Փաթեթ: `models`)
**Տիպեր (Types):**
- `Feed`

### Ֆայլ: `internal/domain/models/article.go` (Փաթեթ: `models`)
**Տիպեր (Types):**
- `Article`

### Ֆայլ: `internal/infra/factory.go` (Փաթեթ: `infra`)
**Տիպեր (Types):**
- `DefaultProviderFactory`

**Ֆունկցիաներ (Functions):**
- `NewDefaultProviderFactory`
- `CreateAI`
- `CreatePublisher`
- `CreateScraper`

### Ֆայլ: `internal/infra/database/sqlite.go` (Փաթեթ: `unknown`)
**Ֆունկցիաներ (Functions):**
- `NewSQLiteDB`

### Ֆայլ: `internal/infra/repository/sqlite_article_repo.go` (Փաթեթ: `repository`)
**Տիպեր (Types):**
- `SQLiteArticleRepository`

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

### Ֆայլ: `internal/infra/api/server.go` (Փաթեթ: `api`)
**Տիպեր (Types):**
- `Server`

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

### Ֆայլ: `internal/infra/utils/browser.go` (Փաթեթ: `unknown`)
**Ֆունկցիաներ (Functions):**
- `GetRandomUserAgent`
- `OpenBrowser`

### Ֆայլ: `internal/infra/utils/logger.go` (Փաթեթ: `utils`)
**Տիպեր (Types):**
- `LogHub`
- `wsEvent`

**Ֆունկցիաներ (Functions):**
- `Register`
- `Unregister`
- `BroadcastEvent`
- `BroadcastLog`

### Ֆայլ: `internal/infra/utils/sanitizer.go` (Փաթեթ: `unknown`)
**Ֆունկցիաներ (Functions):**
- `SanitizeHTML`
- `CleanJSON`

### Ֆայլ: `internal/infra/utils/downloader.go` (Փաթեթ: `utils`)
**Ֆունկցիաներ (Functions):**
- `isSafeURL`
- `getSafeClient`
- `ToBase64`
- `DownloadFileToBytes`
- `DownloadFileToPath`

### Ֆայլ: `internal/infra/publisher/wordpress.go` (Փաթեթ: `publisher`)
**Տիպեր (Types):**
- `WPClient`

**Ֆունկցիաներ (Functions):**
- `NewWPClient`
- `doRequest`
- `UploadImageFromURL`
- `UploadImageToMediaLibrary`
- `ProcessInlineImages`
- `Publish`

### Ֆայլ: `internal/infra/publisher/linker.go` (Փաթեթ: `publisher`)
**Տիպեր (Types):**
- `InternalLinker`

**Ֆունկցիաներ (Functions):**
- `NewInternalLinker`
- `InjectLinks`

### Ֆայլ: `internal/infra/scraper/wrapper.go` (Փաթեթ: `scraper`)
**Տիպեր (Types):**
- `Wrapper`

**Ֆունկցիաներ (Functions):**
- `NewWrapper`
- `FetchRSSLinks`
- `ScrapeArticle`
- `Close`

### Ֆայլ: `internal/infra/scraper/universal.go` (Փաթեթ: `scraper`)
**Տիպեր (Types):**
- `UniversalScraper`

**Ֆունկցիաներ (Functions):**
- `NewUniversalScraper`
- `Scrape`

### Ֆայլ: `internal/infra/scraper/client.go` (Փաթեթ: `unknown`)
**Տիպեր (Types):**
- `StealthClient`

**Ֆունկցիաներ (Functions):**
- `GetProxyURL`
- `NewStealthClient`
- `Get`

### Ֆայլ: `internal/infra/scraper/rss.go` (Փաթեթ: `scraper`)
**Ֆունկցիաներ (Functions):**
- `FetchRSSLinks`

### Ֆայլ: `internal/infra/scraper/scraper_test.go` (Փաթեթ: `scraper`)
**Ֆունկցիաներ (Functions):**
- `TestURLValidation`

### Ֆայլ: `internal/infra/scraper/stealth.go` (Փաթեթ: `unknown`)
**Ֆունկցիաներ (Functions):**
- `NewStealthBrowser`
- `PreparePage`

### Ֆայլ: `internal/infra/ai/nvidia.go` (Փաթեթ: `ai`)
**Տիպեր (Types):**
- `NvidiaProvider`

**Ֆունկցիաներ (Functions):**
- `NewNvidiaProvider`
- `ProcessImage`
- `ProcessArticle`
- `runSimpleCompletion`
- `tryModel`
- `executeRequest`
- `Close`

### Ֆայլ: `internal/infra/ai/modelslab.go` (Փաթեթ: `ai`)
**Տիպեր (Types):**
- `ModelsLabProvider`

**Ֆունկցիաներ (Functions):**
- `NewModelsLabProvider`
- `ProcessArticle`
- `ProcessImage`

### Ֆայլ: `internal/infra/ai/factory.go` (Փաթեթ: `unknown`)
**Ֆունկցիաներ (Functions):**
- `NewProvider`

### Ֆայլ: `internal/usecase/article_usecase.go` (Փաթեթ: `usecase`)
**Տիպեր (Types):**
- `ProviderFactory`
- `ArticleUseCase`

**Ֆունկցիաներ (Functions):**
- `NewArticleUseCase`
- `ExecuteScrapeCycle`
- `ExecuteAICycle`
- `processWithAI`
- `PublishSingle`
- `ExecutePublishCycle`

### Ֆայլ: `internal/usecase/article_usecase_test.go` (Փաթեթ: `usecase`)
**Ֆունկցիաներ (Functions):**
- `TestExecutePublishCycle_EmptyTopics`
- `TestContextTimeout`

### Ֆայլ: `cmd/bot/main.go` (Փաթեթ: `main`)
**Տիպեր (Types):**
- `BotRunner`

**Ֆունկցիաներ (Functions):**
- `NewBotRunner`
- `SetServer`
- `Start`
- `Stop`
- `main`
- `runScrapeLoop`
- `runAILoop`
- `runPublishLoop`
