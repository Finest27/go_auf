# Complete Architecture Map for ThePress Bot Ultimate

## 1. Directory Tree

```
thepress_bot_go/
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

## 2. Database Schema (bot_ultimate.db)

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

## 3. Go Types and Functions

### File: internal/config/config.go
```
Type: Config (struct)
Type: Topic (struct)
Function: InitDB
Function: Load
Function: loadFromSQLiteLocked
Function: Save
Function: Get
Function: saveConfigToSQLiteLocked
```

### File: internal/domain/services/ai_interface.go
```
Type: AIResult (struct)
Type: AIProvider (interface)
```

### File: internal/domain/services/interfaces.go
```
Type: Publisher (interface)
Type: Linker (interface)
Type: ScraperService (interface)
```

### File: internal/domain/repository/interfaces.go
```
Type: ArticleRepository (interface)
Type: FeedRepository (interface)
```

### File: internal/domain/models/feed.go
```
Type: Feed (struct)
```

### File: internal/domain/models/article.go
```
Type: Article (struct)
```

### File: internal/infra/factory.go
```
Type: DefaultProviderFactory (struct)
Function: NewDefaultProviderFactory
Function: CreateAI
Function: CreatePublisher
Function: CreateScraper
```

### File: internal/infra/database/sqlite.go
```
Function: NewSQLiteDB
```

### File: internal/infra/repository/sqlite_article_repo.go
```
Type: SQLiteArticleRepository (struct)
Function: NewSQLiteArticleRepository
Function: Save
Function: Update
Function: GetUnprocessed
Function: GetPending
Function: GetFailed
Function: Exists
Function: GetByID
Function: GetOneRewrittenByCategory
Function: GetRelated
Function: GetStats
Function: Delete
Function: ClearQueue
```

### File: internal/infra/api/server.go
```
Type: Server (struct)
Function: NewServer
Function: SetBotRunning
Function: handleGetQueueItem
Function: handleUpdateQueueItem
Function: handlePublishItem
Function: handleGetAnalytics
Function: handleGetQueue
Function: handleDeleteItem
Function: handleClearQueue
Function: handleStatus
Function: handleToggle
Function: handleGetSettings
Function: handlePostSettings
Function: Listen
```

### File: internal/infra/utils/browser.go
```
Function: GetRandomUserAgent
Function: OpenBrowser
```

### File: internal/infra/utils/logger.go
```
Type: LogHub (struct)
Type: wsEvent (struct)
Function: Register
Function: Unregister
Function: BroadcastEvent
Function: BroadcastLog
```

### File: internal/infra/utils/sanitizer.go
```
Function: SanitizeHTML
Function: CleanJSON
```

### File: internal/infra/utils/downloader.go
```
Function: isSafeURL
Function: getSafeClient
Function: ToBase64
Function: DownloadFileToBytes
Function: DownloadFileToPath
```

### File: internal/infra/publisher/wordpress.go
```
Type: WPClient (struct)
Function: NewWPClient
Function: doRequest
Function: UploadImageFromURL
Function: UploadImageToMediaLibrary
Function: ProcessInlineImages
Function: Publish
```

### File: internal/infra/publisher/linker.go
```
Type: InternalLinker (struct)
Function: NewInternalLinker
Function: InjectLinks
```

### File: internal/infra/scraper/wrapper.go
```
Type: Wrapper (struct)
Function: NewWrapper
Function: FetchRSSLinks
Function: ScrapeArticle
Function: Close
```

### File: internal/infra/scraper/universal.go
```
Type: UniversalScraper (struct)
Function: NewUniversalScraper
Function: Scrape
```

### File: internal/infra/scraper/client.go
```
Type: StealthClient (struct)
Function: GetProxyURL
Function: NewStealthClient
Function: Get
```

### File: internal/infra/scraper/rss.go
```
Function: FetchRSSLinks
```

### File: internal/infra/scraper/scraper_test.go
```
Function: TestURLValidation
```

### File: internal/infra/scraper/stealth.go
```
Function: NewStealthBrowser
Function: PreparePage
```

### File: internal/infra/ai/nvidia.go
```
Type: NvidiaProvider (struct)
Function: NewNvidiaProvider
Function: ProcessImage
Function: ProcessArticle
Function: runSimpleCompletion
Function: tryModel
Function: executeRequest
Function: Close
```

### File: internal/infra/ai/modelslab.go
```
Type: ModelsLabProvider (struct)
Function: NewModelsLabProvider
Function: ProcessArticle
Function: ProcessImage
```

### File: internal/infra/ai/factory.go
```
Function: NewProvider
```

### File: internal/usecase/article_usecase.go
```
Type: ProviderFactory (interface)
Type: ArticleUseCase (struct)
Function: NewArticleUseCase
Function: ExecuteScrapeCycle
Function: ExecuteAICycle
Function: processWithAI
Function: PublishSingle
Function: ExecutePublishCycle
```

### File: internal/usecase/article_usecase_test.go
```
Function: TestExecutePublishCycle_EmptyTopics
Function: TestContextTimeout
```

### File: cmd/bot/main.go
```
Type: BotRunner (struct)
Function: NewBotRunner
Function: SetServer
Function: Start
Function: Stop
Function: main
Function: runScrapeLoop
Function: runAILoop
Function: runPublishLoop
```
