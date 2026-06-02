# Ամբողջական Քարտեզ (Complete Map)

Այս փաստաթուղթը պարունակում է բոտի ամբողջական ճարտարապետության, տվյալների բազայի և կոդի քարտեզը:

## Ծրագրի կառուցվածքը (Directory Tree)

```
thepress_bot_go/
    bot_ultimate.db-wal
    test_build.exe
    run_bot.bat
    bot_ultimate.db
    go.sum
    complete_map.md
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

## Տվյալների բազայի կառուցվածքը (Database Schema)

### Աղյուսակ: feeds
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)
```

### Աղյուսակ: articles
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

### Աղյուսակ: app_settings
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

### Աղյուսակ: rss_topics
```sql
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```

## Go Կոդի Կառուցվածք (Types and Functions)

### Ֆայլ: internal/config/config.go
**Տիպեր (Types):**
- `Topic`
- `Config`
**Ֆունկցիաներ (Functions):**
- `Load`
- `InitDB`
- `loadFromSQLiteLocked`
- `saveConfigToSQLiteLocked`
- `Save`
- `Get`

### Ֆայլ: internal/domain/services/ai_interface.go
**Տիպեր (Types):**
- `AIProvider`
- `AIResult`

### Ֆայլ: internal/domain/services/interfaces.go
**Տիպեր (Types):**
- `ScraperService`
- `Publisher`
- `Linker`

### Ֆայլ: internal/domain/repository/interfaces.go
**Տիպեր (Types):**
- `FeedRepository`
- `ArticleRepository`

### Ֆայլ: internal/domain/models/feed.go
**Տիպեր (Types):**
- `Feed`

### Ֆայլ: internal/domain/models/article.go
**Տիպեր (Types):**
- `Article`

### Ֆայլ: internal/infra/factory.go
**Տիպեր (Types):**
- `DefaultProviderFactory`
**Ֆունկցիաներ (Functions):**
- `CreateAI`
- `CreatePublisher`
- `NewDefaultProviderFactory`
- `CreateScraper`

### Ֆայլ: internal/infra/database/sqlite.go
**Ֆունկցիաներ (Functions):**
- `NewSQLiteDB`

### Ֆայլ: internal/infra/repository/sqlite_article_repo.go
**Տիպեր (Types):**
- `SQLiteArticleRepository`
**Ֆունկցիաներ (Functions):**
- `GetOneRewrittenByCategory`
- `Delete`
- `GetByID`
- `GetFailed`
- `GetRelated`
- `GetStats`
- `Save`
- `ClearQueue`
- `NewSQLiteArticleRepository`
- `GetUnprocessed`
- `Exists`
- `Update`
- `GetPending`

### Ֆայլ: internal/infra/api/server.go
**Տիպեր (Types):**
- `Server`
**Ֆունկցիաներ (Functions):**
- `handleDeleteItem`
- `SetBotRunning`
- `handleStatus`
- `handleClearQueue`
- `handleGetQueue`
- `handleGetQueueItem`
- `handlePostSettings`
- `Listen`
- `handleGetSettings`
- `handlePublishItem`
- `handleUpdateQueueItem`
- `NewServer`
- `handleGetAnalytics`
- `handleToggle`

### Ֆայլ: internal/infra/utils/browser.go
**Ֆունկցիաներ (Functions):**
- `GetRandomUserAgent`
- `OpenBrowser`

### Ֆայլ: internal/infra/utils/logger.go
**Տիպեր (Types):**
- `LogHub`
- `wsEvent`
**Ֆունկցիաներ (Functions):**
- `Unregister`
- `Register`
- `BroadcastLog`
- `BroadcastEvent`

### Ֆայլ: internal/infra/utils/sanitizer.go
**Ֆունկցիաներ (Functions):**
- `CleanJSON`
- `SanitizeHTML`

### Ֆայլ: internal/infra/utils/downloader.go
**Ֆունկցիաներ (Functions):**
- `getSafeClient`
- `ToBase64`
- `DownloadFileToPath`
- `DownloadFileToBytes`
- `isSafeURL`

### Ֆայլ: internal/infra/publisher/wordpress.go
**Տիպեր (Types):**
- `WPClient`
**Ֆունկցիաներ (Functions):**
- `ProcessInlineImages`
- `doRequest`
- `Publish`
- `NewWPClient`
- `UploadImageFromURL`
- `UploadImageToMediaLibrary`

### Ֆայլ: internal/infra/publisher/linker.go
**Տիպեր (Types):**
- `InternalLinker`
**Ֆունկցիաներ (Functions):**
- `InjectLinks`
- `NewInternalLinker`

### Ֆայլ: internal/infra/scraper/wrapper.go
**Տիպեր (Types):**
- `Wrapper`
**Ֆունկցիաներ (Functions):**
- `ScrapeArticle`
- `Close`
- `NewWrapper`
- `FetchRSSLinks`

### Ֆայլ: internal/infra/scraper/universal.go
**Տիպեր (Types):**
- `UniversalScraper`
**Ֆունկցիաներ (Functions):**
- `Scrape`
- `NewUniversalScraper`

### Ֆայլ: internal/infra/scraper/client.go
**Տիպեր (Types):**
- `StealthClient`
**Ֆունկցիաներ (Functions):**
- `Get`
- `NewStealthClient`
- `GetProxyURL`

### Ֆայլ: internal/infra/scraper/rss.go
**Ֆունկցիաներ (Functions):**
- `FetchRSSLinks`

### Ֆայլ: internal/infra/scraper/scraper_test.go
**Ֆունկցիաներ (Functions):**
- `TestURLValidation`

### Ֆայլ: internal/infra/scraper/stealth.go
**Ֆունկցիաներ (Functions):**
- `NewStealthBrowser`
- `PreparePage`

### Ֆայլ: internal/infra/ai/nvidia.go
**Տիպեր (Types):**
- `NvidiaProvider`
**Ֆունկցիաներ (Functions):**
- `Close`
- `tryModel`
- `ProcessImage`
- `NewNvidiaProvider`
- `executeRequest`
- `runSimpleCompletion`
- `ProcessArticle`

### Ֆայլ: internal/infra/ai/modelslab.go
**Տիպեր (Types):**
- `ModelsLabProvider`
**Ֆունկցիաներ (Functions):**
- `ProcessImage`
- `ProcessArticle`
- `NewModelsLabProvider`

### Ֆայլ: internal/infra/ai/factory.go
**Ֆունկցիաներ (Functions):**
- `NewProvider`

### Ֆայլ: internal/usecase/article_usecase.go
**Տիպեր (Types):**
- `ProviderFactory`
- `ArticleUseCase`
**Ֆունկցիաներ (Functions):**
- `PublishSingle`
- `processWithAI`
- `ExecuteAICycle`
- `ExecuteScrapeCycle`
- `ExecutePublishCycle`
- `NewArticleUseCase`

### Ֆայլ: internal/usecase/article_usecase_test.go
**Ֆունկցիաներ (Functions):**
- `TestExecutePublishCycle_EmptyTopics`
- `TestContextTimeout`

### Ֆայլ: cmd/bot/main.go
**Տիպեր (Types):**
- `BotRunner`
**Ֆունկցիաներ (Functions):**
- `Stop`
- `runPublishLoop`
- `Start`
- `runAILoop`
- `main`
- `runScrapeLoop`
- `NewBotRunner`
- `SetServer`
