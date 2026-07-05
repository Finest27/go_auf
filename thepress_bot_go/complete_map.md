# ThePress Bot Ultimate - Complete Map

## 1. Directory Tree
```text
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

## 2. Database Schema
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

## 3. Go Types and Functions

### File: internal/config/config.go
Types:
  - Config
  - Topic
Functions:
  - InitDB
  - Load
  - loadFromSQLiteLocked
  - Save
  - Get
  - saveConfigToSQLiteLocked

### File: internal/domain/services/ai_interface.go
Types:
  - AIResult
  - AIProvider

### File: internal/domain/services/interfaces.go
Types:
  - Publisher
  - Linker
  - ScraperService

### File: internal/domain/repository/interfaces.go
Types:
  - ArticleRepository
  - FeedRepository

### File: internal/domain/models/feed.go
Types:
  - Feed

### File: internal/domain/models/article.go
Types:
  - Article

### File: internal/infra/factory.go
Types:
  - DefaultProviderFactory
Functions:
  - NewDefaultProviderFactory
  - CreateAI
  - CreatePublisher
  - CreateScraper

### File: internal/infra/database/sqlite.go
Functions:
  - NewSQLiteDB

### File: internal/infra/repository/sqlite_article_repo.go
Types:
  - SQLiteArticleRepository
Functions:
  - NewSQLiteArticleRepository
  - Save
  - Update
  - GetUnprocessed
  - GetPending
  - GetFailed
  - Exists
  - GetByID
  - GetOneRewrittenByCategory
  - GetRelated
  - GetStats
  - Delete
  - ClearQueue

### File: internal/infra/api/server.go
Types:
  - Server
Functions:
  - NewServer
  - SetBotRunning
  - handleGetQueueItem
  - handleUpdateQueueItem
  - handlePublishItem
  - handleGetAnalytics
  - handleGetQueue
  - handleDeleteItem
  - handleClearQueue
  - handleStatus
  - handleToggle
  - handleGetSettings
  - handlePostSettings
  - Listen

### File: internal/infra/utils/browser.go
Functions:
  - GetRandomUserAgent
  - OpenBrowser

### File: internal/infra/utils/logger.go
Types:
  - LogHub
  - wsEvent
Functions:
  - Register
  - Unregister
  - BroadcastEvent
  - BroadcastLog

### File: internal/infra/utils/sanitizer.go
Functions:
  - SanitizeHTML
  - CleanJSON

### File: internal/infra/utils/downloader.go
Functions:
  - isSafeURL
  - getSafeClient
  - ToBase64
  - DownloadFileToBytes
  - DownloadFileToPath

### File: internal/infra/publisher/wordpress.go
Types:
  - WPClient
Functions:
  - NewWPClient
  - doRequest
  - UploadImageFromURL
  - UploadImageToMediaLibrary
  - ProcessInlineImages
  - Publish

### File: internal/infra/publisher/linker.go
Types:
  - InternalLinker
Functions:
  - NewInternalLinker
  - InjectLinks

### File: internal/infra/scraper/wrapper.go
Types:
  - Wrapper
Functions:
  - NewWrapper
  - FetchRSSLinks
  - ScrapeArticle
  - Close

### File: internal/infra/scraper/universal.go
Types:
  - UniversalScraper
Functions:
  - NewUniversalScraper
  - Scrape

### File: internal/infra/scraper/client.go
Types:
  - StealthClient
Functions:
  - GetProxyURL
  - NewStealthClient
  - Get

### File: internal/infra/scraper/rss.go
Functions:
  - FetchRSSLinks

### File: internal/infra/scraper/scraper_test.go
Functions:
  - TestURLValidation

### File: internal/infra/scraper/stealth.go
Functions:
  - NewStealthBrowser
  - PreparePage

### File: internal/infra/ai/nvidia.go
Types:
  - NvidiaProvider
Functions:
  - NewNvidiaProvider
  - ProcessImage
  - ProcessArticle
  - runSimpleCompletion
  - tryModel
  - executeRequest
  - Close

### File: internal/infra/ai/modelslab.go
Types:
  - ModelsLabProvider
Functions:
  - NewModelsLabProvider
  - ProcessArticle
  - ProcessImage

### File: internal/infra/ai/factory.go
Functions:
  - NewProvider

### File: internal/usecase/article_usecase.go
Types:
  - ProviderFactory
  - ArticleUseCase
Functions:
  - NewArticleUseCase
  - ExecuteScrapeCycle
  - ExecuteAICycle
  - processWithAI
  - PublishSingle
  - ExecutePublishCycle

### File: internal/usecase/article_usecase_test.go
Functions:
  - TestExecutePublishCycle_EmptyTopics
  - TestContextTimeout

### File: cmd/bot/main.go
Types:
  - BotRunner
Functions:
  - NewBotRunner
  - SetServer
  - Start
  - Stop
  - main
  - runScrapeLoop
  - runAILoop
  - runPublishLoop
