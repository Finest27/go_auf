# ThePress Bot Ultimate - Complete Architectural Map

## Directory Tree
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

## Code Entities (Go Files)
### `internal/config/config.go`
- Functions: InitDB, Load, loadFromSQLiteLocked, Save, Get, saveConfigToSQLiteLocked
- Structs: Config, Topic

### `internal/domain/services/ai_interface.go`
- Structs: AIResult
- Interfaces: AIProvider

### `internal/domain/services/interfaces.go`
- Interfaces: Publisher, Linker, ScraperService

### `internal/domain/repository/interfaces.go`
- Interfaces: ArticleRepository, FeedRepository

### `internal/domain/models/feed.go`
- Structs: Feed

### `internal/domain/models/article.go`
- Structs: Article

### `internal/infra/factory.go`
- Functions: NewDefaultProviderFactory, CreateAI, CreatePublisher, CreateScraper
- Structs: DefaultProviderFactory

### `internal/infra/database/sqlite.go`
- Functions: NewSQLiteDB

### `internal/infra/repository/sqlite_article_repo.go`
- Functions: NewSQLiteArticleRepository, Save, Update, GetUnprocessed, GetPending, GetFailed, Exists, GetByID, GetOneRewrittenByCategory, GetRelated, GetStats, Delete, ClearQueue
- Structs: SQLiteArticleRepository

### `internal/infra/api/server.go`
- Functions: NewServer, SetBotRunning, handleGetQueueItem, handleUpdateQueueItem, handlePublishItem, handleGetAnalytics, handleGetQueue, handleDeleteItem, handleClearQueue, handleStatus, handleToggle, handleGetSettings, handlePostSettings, Listen
- Structs: Server

### `internal/infra/utils/browser.go`
- Functions: GetRandomUserAgent, OpenBrowser

### `internal/infra/utils/logger.go`
- Functions: Register, Unregister, BroadcastEvent, BroadcastLog
- Structs: LogHub, wsEvent

### `internal/infra/utils/sanitizer.go`
- Functions: SanitizeHTML, CleanJSON

### `internal/infra/utils/downloader.go`
- Functions: isSafeURL, getSafeClient, ToBase64, DownloadFileToBytes, DownloadFileToPath

### `internal/infra/publisher/wordpress.go`
- Functions: NewWPClient, doRequest, UploadImageFromURL, UploadImageToMediaLibrary, ProcessInlineImages, Publish
- Structs: WPClient

### `internal/infra/publisher/linker.go`
- Functions: NewInternalLinker, InjectLinks
- Structs: InternalLinker

### `internal/infra/scraper/wrapper.go`
- Functions: NewWrapper, FetchRSSLinks, ScrapeArticle, Close
- Structs: Wrapper

### `internal/infra/scraper/universal.go`
- Functions: NewUniversalScraper, Scrape
- Structs: UniversalScraper

### `internal/infra/scraper/client.go`
- Functions: GetProxyURL, NewStealthClient, Get
- Structs: StealthClient

### `internal/infra/scraper/rss.go`
- Functions: FetchRSSLinks

### `internal/infra/scraper/scraper_test.go`
- Functions: TestURLValidation

### `internal/infra/scraper/stealth.go`
- Functions: NewStealthBrowser, PreparePage

### `internal/infra/ai/nvidia.go`
- Functions: NewNvidiaProvider, ProcessImage, ProcessArticle, runSimpleCompletion, tryModel, executeRequest, Close
- Structs: NvidiaProvider

### `internal/infra/ai/modelslab.go`
- Functions: NewModelsLabProvider, ProcessArticle, ProcessImage
- Structs: ModelsLabProvider

### `internal/infra/ai/factory.go`
- Functions: NewProvider

### `internal/usecase/article_usecase.go`
- Functions: NewArticleUseCase, ExecuteScrapeCycle, ExecuteAICycle, processWithAI, PublishSingle, ExecutePublishCycle
- Structs: ArticleUseCase
- Interfaces: ProviderFactory

### `internal/usecase/article_usecase_test.go`
- Functions: TestExecutePublishCycle_EmptyTopics, TestContextTimeout

### `cmd/bot/main.go`
- Functions: NewBotRunner, SetServer, Start, Stop, main, runScrapeLoop, runAILoop, runPublishLoop
- Structs: BotRunner

## Database Schema (SQLite)
```sql
Table: feeds
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)

Table: sqlite_sequence
CREATE TABLE sqlite_sequence(name,seq)

Table: articles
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

Table: app_settings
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

Table: rss_topics
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)

```
