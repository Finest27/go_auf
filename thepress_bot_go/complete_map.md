# ThePress Bot Ultimate - Ամբողջական Քարտեզ (Complete Map)

Այս փաստաթուղթը պարունակում է նախագծի ամբողջական կառուցվածքը, բազայի սխեման և կոդի հիմնական բաղադրիչները (ֆունկցիաներ, ստրուկտուրաներ, ինտերֆեյսներ): (This document contains the complete project structure, database schema, and main code components.)

## 1. Ֆայլային Կառուցվածք (Directory Structure)
Նախագծի ֆայլերի և պապկաների ծառը (Project file and folder tree):

```text
thepress_bot_go/
    bot_ultimate.db-wal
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

## 2. Տվյալների Բազայի Սխեմա (Database Schema)
SQLite բազայի սխեման կարդացված `thepress_bot_go/bot_ultimate.db` ֆայլից (SQLite database schema read from `thepress_bot_go/bot_ultimate.db`):

```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	);

CREATE TABLE sqlite_sequence(name,seq);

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
	, category_id INTEGER, image_alt TEXT, retry_count INTEGER DEFAULT 0, next_retry_at DATETIME);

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
	, system_prompt_gemini TEXT, system_prompt_nvidia TEXT, system_prompt_modelslab TEXT);

CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	);

```

## 3. Կոդի Բաղադրիչներ (Code Components)
Հիմնական ֆունկցիաները, ստրուկտուրաներն ու ինտերֆեյսները ըստ ֆայլերի (Main functions, structs, and interfaces by file):

### `cmd/bot/main.go`
**Ստրուկտուրաներ (Structs):**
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

### `internal/config/config.go`
**Ստրուկտուրաներ (Structs):**
- `Config`
- `Topic`
**Ֆունկցիաներ (Functions):**
- `InitDB`
- `Load`
- `loadFromSQLiteLocked`
- `Save`
- `Get`
- `saveConfigToSQLiteLocked`

### `internal/domain/models/article.go`
**Ստրուկտուրաներ (Structs):**
- `Article`

### `internal/domain/models/feed.go`
**Ստրուկտուրաներ (Structs):**
- `Feed`

### `internal/domain/repository/interfaces.go`
**Ինտերֆեյսներ (Interfaces):**
- `ArticleRepository`
- `FeedRepository`

### `internal/domain/services/ai_interface.go`
**Ստրուկտուրաներ (Structs):**
- `AIResult`
**Ինտերֆեյսներ (Interfaces):**
- `AIProvider`

### `internal/domain/services/interfaces.go`
**Ինտերֆեյսներ (Interfaces):**
- `Publisher`
- `Linker`
- `ScraperService`

### `internal/infra/ai/factory.go`
**Ֆունկցիաներ (Functions):**
- `NewProvider`

### `internal/infra/ai/modelslab.go`
**Ստրուկտուրաներ (Structs):**
- `ModelsLabProvider`
**Ֆունկցիաներ (Functions):**
- `NewModelsLabProvider`
- `ProcessArticle`
- `ProcessImage`

### `internal/infra/ai/nvidia.go`
**Ստրուկտուրաներ (Structs):**
- `NvidiaProvider`
**Ֆունկցիաներ (Functions):**
- `NewNvidiaProvider`
- `ProcessImage`
- `ProcessArticle`
- `runSimpleCompletion`
- `tryModel`
- `executeRequest`
- `Close`

### `internal/infra/api/server.go`
**Ստրուկտուրաներ (Structs):**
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

### `internal/infra/database/sqlite.go`
**Ֆունկցիաներ (Functions):**
- `NewSQLiteDB`

### `internal/infra/factory.go`
**Ստրուկտուրաներ (Structs):**
- `DefaultProviderFactory`
**Ֆունկցիաներ (Functions):**
- `NewDefaultProviderFactory`
- `CreateAI`
- `CreatePublisher`
- `CreateScraper`

### `internal/infra/publisher/linker.go`
**Ստրուկտուրաներ (Structs):**
- `InternalLinker`
**Ֆունկցիաներ (Functions):**
- `NewInternalLinker`
- `InjectLinks`

### `internal/infra/publisher/wordpress.go`
**Ստրուկտուրաներ (Structs):**
- `WPClient`
**Ֆունկցիաներ (Functions):**
- `NewWPClient`
- `doRequest`
- `UploadImageFromURL`
- `UploadImageToMediaLibrary`
- `ProcessInlineImages`
- `Publish`

### `internal/infra/repository/sqlite_article_repo.go`
**Ստրուկտուրաներ (Structs):**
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

### `internal/infra/scraper/client.go`
**Ստրուկտուրաներ (Structs):**
- `StealthClient`
**Ֆունկցիաներ (Functions):**
- `GetProxyURL`
- `NewStealthClient`
- `Get`

### `internal/infra/scraper/rss.go`
**Ֆունկցիաներ (Functions):**
- `FetchRSSLinks`

### `internal/infra/scraper/scraper_test.go`
**Ֆունկցիաներ (Functions):**
- `TestURLValidation`

### `internal/infra/scraper/stealth.go`
**Ֆունկցիաներ (Functions):**
- `NewStealthBrowser`
- `PreparePage`

### `internal/infra/scraper/universal.go`
**Ստրուկտուրաներ (Structs):**
- `UniversalScraper`
**Ֆունկցիաներ (Functions):**
- `NewUniversalScraper`
- `Scrape`

### `internal/infra/scraper/wrapper.go`
**Ստրուկտուրաներ (Structs):**
- `Wrapper`
**Ֆունկցիաներ (Functions):**
- `NewWrapper`
- `FetchRSSLinks`
- `ScrapeArticle`
- `Close`

### `internal/infra/utils/browser.go`
**Ֆունկցիաներ (Functions):**
- `GetRandomUserAgent`
- `OpenBrowser`

### `internal/infra/utils/downloader.go`
**Ֆունկցիաներ (Functions):**
- `isSafeURL`
- `getSafeClient`
- `ToBase64`
- `DownloadFileToBytes`
- `DownloadFileToPath`

### `internal/infra/utils/logger.go`
**Ստրուկտուրաներ (Structs):**
- `LogHub`
- `wsEvent`
**Ֆունկցիաներ (Functions):**
- `Register`
- `Unregister`
- `BroadcastEvent`
- `BroadcastLog`

### `internal/infra/utils/sanitizer.go`
**Ֆունկցիաներ (Functions):**
- `SanitizeHTML`
- `CleanJSON`

### `internal/usecase/article_usecase.go`
**Ստրուկտուրաներ (Structs):**
- `ArticleUseCase`
**Ինտերֆեյսներ (Interfaces):**
- `ProviderFactory`
**Ֆունկցիաներ (Functions):**
- `NewArticleUseCase`
- `ExecuteScrapeCycle`
- `ExecuteAICycle`
- `processWithAI`
- `PublishSingle`
- `ExecutePublishCycle`

### `internal/usecase/article_usecase_test.go`
**Ֆունկցիաներ (Functions):**
- `TestExecutePublishCycle_EmptyTopics`
- `TestContextTimeout`
