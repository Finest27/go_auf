# Complete Architecture Map

## Directory Structure

```text
thepress_bot_go/
    bot_ultimate.db
    bot_architecture_map.md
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
                    uploads/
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

## Database Schema (`bot_ultimate.db`)

### Table: `feeds`
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)
```

### Table: `articles`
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

### Table: `app_settings`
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

### Table: `rss_topics`
```sql
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```

## Go Code Structure (Packages, Types, Functions)

### `internal/config/config.go` (Package: `unknown`)
- **Structs**: Config, Topic
- **Functions**: InitDB, Load, loadFromSQLiteLocked, Save, Get, saveConfigToSQLiteLocked

### `internal/domain/services/ai_interface.go` (Package: `services`)
- **Structs**: AIResult
- **Interfaces**: AIProvider

### `internal/domain/services/interfaces.go` (Package: `services`)
- **Interfaces**: Publisher, Linker, ScraperService

### `internal/domain/repository/interfaces.go` (Package: `repository`)
- **Interfaces**: ArticleRepository, FeedRepository

### `internal/domain/models/feed.go` (Package: `models`)
- **Structs**: Feed

### `internal/domain/models/article.go` (Package: `models`)
- **Structs**: Article

### `internal/infra/factory.go` (Package: `infra`)
- **Structs**: DefaultProviderFactory
- **Functions**: NewDefaultProviderFactory, CreateAI, CreatePublisher, CreateScraper

### `internal/infra/database/sqlite.go` (Package: `unknown`)
- **Functions**: NewSQLiteDB

### `internal/infra/repository/sqlite_article_repo.go` (Package: `repository`)
- **Structs**: SQLiteArticleRepository
- **Functions**: NewSQLiteArticleRepository, Save, Update, GetUnprocessed, GetPending, GetFailed, Exists, GetByID, GetOneRewrittenByCategory, GetRelated, GetStats, Delete, ClearQueue

### `internal/infra/api/server.go` (Package: `api`)
- **Structs**: Server
- **Functions**: NewServer, SetBotRunning, handleGetQueueItem, handleUpdateQueueItem, handlePublishItem, handleGetAnalytics, handleGetQueue, handleDeleteItem, handleClearQueue, handleStatus, handleToggle, handleGetSettings, handlePostSettings, Listen

### `internal/infra/utils/browser.go` (Package: `unknown`)
- **Functions**: GetRandomUserAgent, OpenBrowser

### `internal/infra/utils/logger.go` (Package: `utils`)
- **Structs**: LogHub, wsEvent
- **Functions**: Register, Unregister, BroadcastEvent, BroadcastLog

### `internal/infra/utils/sanitizer.go` (Package: `unknown`)
- **Functions**: SanitizeHTML, CleanJSON

### `internal/infra/utils/downloader.go` (Package: `utils`)
- **Functions**: isSafeURL, getSafeClient, ToBase64, DownloadFileToBytes, DownloadFileToPath

### `internal/infra/publisher/wordpress.go` (Package: `publisher`)
- **Structs**: WPClient
- **Functions**: NewWPClient, doRequest, UploadImageFromURL, UploadImageToMediaLibrary, ProcessInlineImages, Publish

### `internal/infra/publisher/linker.go` (Package: `publisher`)
- **Structs**: InternalLinker
- **Functions**: NewInternalLinker, InjectLinks

### `internal/infra/scraper/wrapper.go` (Package: `scraper`)
- **Structs**: Wrapper
- **Functions**: NewWrapper, FetchRSSLinks, ScrapeArticle, Close

### `internal/infra/scraper/universal.go` (Package: `scraper`)
- **Structs**: UniversalScraper
- **Functions**: NewUniversalScraper, Scrape

### `internal/infra/scraper/client.go` (Package: `unknown`)
- **Structs**: StealthClient
- **Functions**: GetProxyURL, NewStealthClient, Get

### `internal/infra/scraper/rss.go` (Package: `scraper`)
- **Functions**: FetchRSSLinks

### `internal/infra/scraper/scraper_test.go` (Package: `scraper`)
- **Functions**: TestURLValidation

### `internal/infra/scraper/stealth.go` (Package: `unknown`)
- **Functions**: NewStealthBrowser, PreparePage

### `internal/infra/ai/nvidia.go` (Package: `ai`)
- **Structs**: NvidiaProvider
- **Functions**: NewNvidiaProvider, ProcessImage, ProcessArticle, runSimpleCompletion, tryModel, executeRequest, Close

### `internal/infra/ai/modelslab.go` (Package: `ai`)
- **Structs**: ModelsLabProvider
- **Functions**: NewModelsLabProvider, ProcessArticle, ProcessImage

### `internal/infra/ai/factory.go` (Package: `unknown`)
- **Functions**: NewProvider

### `internal/usecase/article_usecase.go` (Package: `usecase`)
- **Structs**: ArticleUseCase
- **Interfaces**: ProviderFactory
- **Functions**: NewArticleUseCase, ExecuteScrapeCycle, ExecuteAICycle, processWithAI, PublishSingle, ExecutePublishCycle

### `internal/usecase/article_usecase_test.go` (Package: `usecase`)
- **Functions**: TestExecutePublishCycle_EmptyTopics, TestContextTimeout

### `cmd/bot/main.go` (Package: `main`)
- **Structs**: BotRunner
- **Functions**: NewBotRunner, SetServer, Start, Stop, main, runScrapeLoop, runAILoop, runPublishLoop
