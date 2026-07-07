# ThePress Bot Ultimate - Complete Architectural Map

## Directory Tree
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

## Database Schema
### Table: feeds
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)
```

### Table: sqlite_sequence
```sql
CREATE TABLE sqlite_sequence(name,seq)
```

### Table: articles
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

### Table: app_settings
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

### Table: rss_topics
```sql
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```


## Go Files, Types, and Functions
### internal/config/config.go
**Types:**
- Config (struct)
- Topic (struct)
- flatSettings (struct)
**Functions:**
- saveConfigToSQLiteLocked
- loadFromSQLiteLocked
- InitDB
- Get
- Save
- Load

### internal/domain/services/ai_interface.go
**Types:**
- AIResult (struct)
- AIProvider (interface)

### internal/domain/services/interfaces.go
**Types:**
- Publisher (interface)
- Linker (interface)
- ScraperService (interface)

### internal/domain/repository/interfaces.go
**Types:**
- ArticleRepository (interface)
- FeedRepository (interface)

### internal/domain/models/feed.go
**Types:**
- Feed (struct)

### internal/domain/models/article.go
**Types:**
- Article (struct)

### internal/infra/factory.go
**Types:**
- DefaultProviderFactory (struct)
**Functions:**
- CreateAI
- CreatePublisher
- NewDefaultProviderFactory
- CreateScraper

### internal/infra/database/sqlite.go
**Functions:**
- NewSQLiteDB

### internal/infra/repository/sqlite_article_repo.go
**Types:**
- SQLiteArticleRepository (struct)
**Functions:**
- NewSQLiteArticleRepository
- GetUnprocessed
- Exists
- GetStats
- GetByID
- ClearQueue
- Update
- GetRelated
- GetOneRewrittenByCategory
- Save
- GetPending
- Delete
- GetFailed

### internal/infra/api/server.go
**Types:**
- Server (struct)
**Functions:**
- SetBotRunning
- NewServer
- handleToggle
- handleGetAnalytics
- handleGetSettings
- handleClearQueue
- handleGetQueueItem
- handlePostSettings
- handleUpdateQueueItem
- handlePublishItem
- handleDeleteItem
- handleGetQueue
- Listen
- handleStatus

### internal/infra/utils/browser.go
**Functions:**
- OpenBrowser
- GetRandomUserAgent

### internal/infra/utils/logger.go
**Types:**
- LogHub (struct)
- wsEvent (struct)
**Functions:**
- Register
- BroadcastLog
- BroadcastEvent
- Unregister

### internal/infra/utils/sanitizer.go
**Functions:**
- CleanJSON
- SanitizeHTML

### internal/infra/utils/downloader.go
**Functions:**
- DownloadFileToBytes
- DownloadFileToPath
- ToBase64
- isSafeURL
- getSafeClient

### internal/infra/publisher/wordpress.go
**Types:**
- WPClient (struct)
- uploadResult (struct)
**Functions:**
- UploadImageToMediaLibrary
- Publish
- doRequest
- ProcessInlineImages
- NewWPClient
- UploadImageFromURL

### internal/infra/publisher/linker.go
**Types:**
- InternalLinker (struct)
**Functions:**
- InjectLinks
- NewInternalLinker

### internal/infra/scraper/wrapper.go
**Types:**
- Wrapper (struct)
**Functions:**
- Close
- NewWrapper
- FetchRSSLinks
- ScrapeArticle

### internal/infra/scraper/universal.go
**Types:**
- UniversalScraper (struct)
**Functions:**
- NewUniversalScraper
- Scrape

### internal/infra/scraper/client.go
**Types:**
- StealthClient (struct)
**Functions:**
- NewStealthClient
- GetProxyURL
- Get

### internal/infra/scraper/rss.go
**Functions:**
- FetchRSSLinks

### internal/infra/scraper/scraper_test.go
**Functions:**
- TestURLValidation

### internal/infra/scraper/stealth.go
**Functions:**
- NewStealthBrowser
- PreparePage

### internal/infra/ai/nvidia.go
**Types:**
- NvidiaProvider (struct)
**Functions:**
- Close
- ProcessArticle
- runSimpleCompletion
- NewNvidiaProvider
- tryModel
- executeRequest
- ProcessImage

### internal/infra/ai/modelslab.go
**Types:**
- ModelsLabProvider (struct)
**Functions:**
- ProcessArticle
- NewModelsLabProvider
- ProcessImage

### internal/infra/ai/factory.go
**Functions:**
- NewProvider

### internal/usecase/article_usecase.go
**Types:**
- ProviderFactory (interface)
- ArticleUseCase (struct)
**Functions:**
- ExecutePublishCycle
- NewArticleUseCase
- PublishSingle
- ExecuteAICycle
- ExecuteScrapeCycle
- processWithAI

### internal/usecase/article_usecase_test.go
**Functions:**
- TestContextTimeout
- TestExecutePublishCycle_EmptyTopics

### cmd/bot/main.go
**Types:**
- BotRunner (struct)
**Functions:**
- runScrapeLoop
- runPublishLoop
- Start
- main
- NewBotRunner
- SetServer
- runAILoop
- Stop
