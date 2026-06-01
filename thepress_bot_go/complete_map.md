# Ճարտարապետական Քարտեզ (Architectural Map)

Այս ֆայլը պարունակում է նախագծի կառուցվածքը, տվյալների բազայի սխեմաները և ֆունկցիաների/տիպերի ցանկը:

## 1. Թղթապանակների Կառուցվածք (Directory Structure)

```
./
    bot_ultimate.db-wal
    generate_map.py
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

## 2. Տվյալների Բազայի Սխեմաներ (Database Schemas)

```sql
CREATE TABLE IF NOT EXISTS app_settings (
		id INTEGER PRIMARY KEY CHECK (id = 1),
		wp_url TEXT,
		wp_username TEXT,
		wp_app_password TEXT,
		ai_tool TEXT,
		nvidia_api_key TEXT,
		modelslab_api_key TEXT,
		min_article_len INTEGER,
		run_interval_hours INTEGER,
		run_interval_minutes INTEGER,
		publish_interval_minutes INTEGER,
		auto_publish BOOLEAN,
		system_prompt_nvidia TEXT,
		system_prompt_modelslab TEXT
	);

	CREATE TABLE IF NOT EXISTS rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	);

	CREATE TABLE IF NOT EXISTS articles (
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
		category_id INTEGER,
		tags TEXT,
		image_alt TEXT,
		status TEXT,
		retry_count INTEGER DEFAULT 0,
		next_retry_at DATETIME,
		publish_date DATETIME,
		created_at DATETIME DEFAULT CURRENT_TIMESTAMP
	);

	CREATE INDEX IF NOT EXISTS idx_articles_status ON articles(status);
	CREATE INDEX IF NOT EXISTS idx_articles_source_url ON articles(source_url);
	CREATE INDEX IF NOT EXISTS idx_articles_created_at ON articles(created_at DESC);
```

## 3. Go Տիպեր և Ֆունկցիաներ (Go Types and Functions)

### internal/config/config.go

**Տիպեր (Types):**
- `Config` (struct)
- `Topic` (struct)
**Ֆունկցիաներ (Functions):**
- `InitDB()`
- `Load()`
- `loadFromSQLiteLocked()`
- `Save()`
- `Get()`
- `saveConfigToSQLiteLocked()`

### internal/domain/services/ai_interface.go

**Տիպեր (Types):**
- `AIResult` (struct)
- `AIProvider` (interface)

### internal/domain/services/interfaces.go

**Տիպեր (Types):**
- `Publisher` (interface)
- `Linker` (interface)
- `ScraperService` (interface)

### internal/domain/repository/interfaces.go

**Տիպեր (Types):**
- `ArticleRepository` (interface)
- `FeedRepository` (interface)

### internal/domain/models/feed.go

**Տիպեր (Types):**
- `Feed` (struct)

### internal/domain/models/article.go

**Տիպեր (Types):**
- `Article` (struct)

### internal/infra/factory.go

**Տիպեր (Types):**
- `DefaultProviderFactory` (struct)
**Ֆունկցիաներ (Functions):**
- `NewDefaultProviderFactory()`
- `CreateAI()`
- `CreatePublisher()`
- `CreateScraper()`

### internal/infra/database/sqlite.go

**Ֆունկցիաներ (Functions):**
- `NewSQLiteDB()`

### internal/infra/repository/sqlite_article_repo.go

**Տիպեր (Types):**
- `SQLiteArticleRepository` (struct)
**Ֆունկցիաներ (Functions):**
- `NewSQLiteArticleRepository()`
- `Save()`
- `Update()`
- `GetUnprocessed()`
- `GetPending()`
- `GetFailed()`
- `Exists()`
- `GetByID()`
- `GetOneRewrittenByCategory()`
- `GetRelated()`
- `GetStats()`
- `Delete()`
- `ClearQueue()`

### internal/infra/api/server.go

**Տիպեր (Types):**
- `Server` (struct)
**Ֆունկցիաներ (Functions):**
- `NewServer()`
- `SetBotRunning()`
- `handleGetQueueItem()`
- `handleUpdateQueueItem()`
- `handlePublishItem()`
- `handleGetAnalytics()`
- `handleGetQueue()`
- `handleDeleteItem()`
- `handleClearQueue()`
- `handleStatus()`
- `handleToggle()`
- `handleGetSettings()`
- `handlePostSettings()`
- `Listen()`

### internal/infra/utils/browser.go

**Ֆունկցիաներ (Functions):**
- `GetRandomUserAgent()`
- `OpenBrowser()`

### internal/infra/utils/logger.go

**Տիպեր (Types):**
- `LogHub` (struct)
- `wsEvent` (struct)
**Ֆունկցիաներ (Functions):**
- `Register()`
- `Unregister()`
- `BroadcastEvent()`
- `BroadcastLog()`

### internal/infra/utils/sanitizer.go

**Ֆունկցիաներ (Functions):**
- `SanitizeHTML()`
- `CleanJSON()`

### internal/infra/utils/downloader.go

**Ֆունկցիաներ (Functions):**
- `isSafeURL()`
- `getSafeClient()`
- `ToBase64()`
- `DownloadFileToBytes()`
- `DownloadFileToPath()`

### internal/infra/publisher/wordpress.go

**Տիպեր (Types):**
- `WPClient` (struct)
**Ֆունկցիաներ (Functions):**
- `NewWPClient()`
- `doRequest()`
- `UploadImageFromURL()`
- `UploadImageToMediaLibrary()`
- `ProcessInlineImages()`
- `Publish()`

### internal/infra/publisher/linker.go

**Տիպեր (Types):**
- `InternalLinker` (struct)
**Ֆունկցիաներ (Functions):**
- `NewInternalLinker()`
- `InjectLinks()`

### internal/infra/scraper/wrapper.go

**Տիպեր (Types):**
- `Wrapper` (struct)
**Ֆունկցիաներ (Functions):**
- `NewWrapper()`
- `FetchRSSLinks()`
- `ScrapeArticle()`
- `Close()`

### internal/infra/scraper/universal.go

**Տիպեր (Types):**
- `UniversalScraper` (struct)
**Ֆունկցիաներ (Functions):**
- `NewUniversalScraper()`
- `Scrape()`

### internal/infra/scraper/client.go

**Տիպեր (Types):**
- `StealthClient` (struct)
**Ֆունկցիաներ (Functions):**
- `GetProxyURL()`
- `NewStealthClient()`
- `Get()`

### internal/infra/scraper/rss.go

**Ֆունկցիաներ (Functions):**
- `FetchRSSLinks()`

### internal/infra/scraper/scraper_test.go

**Ֆունկցիաներ (Functions):**
- `TestURLValidation()`

### internal/infra/scraper/stealth.go

**Ֆունկցիաներ (Functions):**
- `NewStealthBrowser()`
- `PreparePage()`

### internal/infra/ai/nvidia.go

**Տիպեր (Types):**
- `NvidiaProvider` (struct)
**Ֆունկցիաներ (Functions):**
- `NewNvidiaProvider()`
- `ProcessImage()`
- `ProcessArticle()`
- `runSimpleCompletion()`
- `tryModel()`
- `executeRequest()`
- `Close()`

### internal/infra/ai/modelslab.go

**Տիպեր (Types):**
- `ModelsLabProvider` (struct)
**Ֆունկցիաներ (Functions):**
- `NewModelsLabProvider()`
- `ProcessArticle()`
- `ProcessImage()`

### internal/infra/ai/factory.go

**Ֆունկցիաներ (Functions):**
- `NewProvider()`

### internal/usecase/article_usecase.go

**Տիպեր (Types):**
- `ProviderFactory` (interface)
- `ArticleUseCase` (struct)
**Ֆունկցիաներ (Functions):**
- `NewArticleUseCase()`
- `ExecuteScrapeCycle()`
- `ExecuteAICycle()`
- `processWithAI()`
- `PublishSingle()`
- `ExecutePublishCycle()`

### internal/usecase/article_usecase_test.go

**Ֆունկցիաներ (Functions):**
- `TestExecutePublishCycle_EmptyTopics()`
- `TestContextTimeout()`

### cmd/bot/main.go

**Տիպեր (Types):**
- `BotRunner` (struct)
**Ֆունկցիաներ (Functions):**
- `NewBotRunner()`
- `SetServer()`
- `Start()`
- `Stop()`
- `main()`
- `runScrapeLoop()`
- `runAILoop()`
- `runPublishLoop()`
