# Complete Architectural Map

## Directory Tree
```
- ./
    - test_build.exe
    - run_bot.bat
    - bot_ultimate.db
    - go.sum
    - complete_map.md
    - bot_architecture_map.md
    - bot.exe
    - bot_state.db
    - go.mod
    - internal/
        - config/
            - config.go
        - domain/
            - services/
                - ai_interface.go
                - interfaces.go
            - repository/
                - interfaces.go
            - models/
                - feed.go
                - article.go
        - infra/
            - factory.go
            - database/
                - sqlite.go
            - repository/
                - sqlite_article_repo.go
            - api/
                - server.go
                - static/
                    - temp_image.jpg
                    - script.js
                    - index.html
                    - style.css
                    - uploads/
                        - placeholder.txt
                        - .gitkeep
            - utils/
                - browser.go
                - logger.go
                - sanitizer.go
                - downloader.go
            - publisher/
                - wordpress.go
                - linker.go
            - scraper/
                - wrapper.go
                - universal.go
                - client.go
                - rss.go
                - scraper_test.go
                - stealth.go
            - ai/
                - nvidia.go
                - modelslab.go
                - factory.go
        - usecase/
            - article_usecase.go
            - article_usecase_test.go
    - cmd/
        - bot/
            - main.go
```

## Database Schema (`bot_ultimate.db`)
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

## Go Types and Functions
### ./internal/config/config.go
**Types:**
- Config (struct)
- Topic (struct)
- flatSettings (struct)
**Functions/Methods:**
- Get
- Load
- Save
- saveConfigToSQLiteLocked
- loadFromSQLiteLocked
- InitDB

### ./internal/domain/services/ai_interface.go
**Types:**
- AIResult (struct)
- AIProvider (interface)

### ./internal/domain/services/interfaces.go
**Types:**
- Publisher (interface)
- Linker (interface)
- ScraperService (interface)

### ./internal/domain/repository/interfaces.go
**Types:**
- ArticleRepository (interface)
- FeedRepository (interface)

### ./internal/domain/models/feed.go
**Types:**
- Feed (struct)

### ./internal/domain/models/article.go
**Types:**
- Article (struct)

### ./internal/infra/factory.go
**Types:**
- DefaultProviderFactory (struct)
**Functions/Methods:**
- CreateScraper
- CreatePublisher
- NewDefaultProviderFactory
- CreateAI

### ./internal/infra/database/sqlite.go
**Functions/Methods:**
- NewSQLiteDB

### ./internal/infra/repository/sqlite_article_repo.go
**Types:**
- SQLiteArticleRepository (struct)
**Functions/Methods:**
- GetUnprocessed
- GetStats
- NewSQLiteArticleRepository
- ClearQueue
- Save
- GetRelated
- Delete
- Exists
- GetPending
- GetByID
- GetFailed
- GetOneRewrittenByCategory
- Update

### ./internal/infra/api/server.go
**Types:**
- Server (struct)
**Functions/Methods:**
- NewServer
- handleStatus
- handleGetQueueItem
- handleGetQueue
- handleGetSettings
- handlePostSettings
- handlePublishItem
- SetBotRunning
- handleToggle
- handleDeleteItem
- handleGetAnalytics
- handleClearQueue
- Listen
- handleUpdateQueueItem

### ./internal/infra/utils/browser.go
**Functions/Methods:**
- GetRandomUserAgent
- OpenBrowser

### ./internal/infra/utils/logger.go
**Types:**
- LogHub (struct)
- wsEvent (struct)
**Functions/Methods:**
- BroadcastLog
- BroadcastEvent
- Unregister
- Register

### ./internal/infra/utils/sanitizer.go
**Functions/Methods:**
- CleanJSON
- SanitizeHTML

### ./internal/infra/utils/downloader.go
**Functions/Methods:**
- ToBase64
- DownloadFileToBytes
- isSafeURL
- getSafeClient
- DownloadFileToPath

### ./internal/infra/publisher/wordpress.go
**Types:**
- WPClient (struct)
- uploadResult (struct)
**Functions/Methods:**
- NewWPClient
- UploadImageFromURL
- ProcessInlineImages
- UploadImageToMediaLibrary
- Publish
- doRequest

### ./internal/infra/publisher/linker.go
**Types:**
- InternalLinker (struct)
**Functions/Methods:**
- NewInternalLinker
- InjectLinks

### ./internal/infra/scraper/wrapper.go
**Types:**
- Wrapper (struct)
**Functions/Methods:**
- FetchRSSLinks
- Close
- NewWrapper
- ScrapeArticle

### ./internal/infra/scraper/universal.go
**Types:**
- UniversalScraper (struct)
**Functions/Methods:**
- Scrape
- NewUniversalScraper

### ./internal/infra/scraper/client.go
**Types:**
- StealthClient (struct)
**Functions/Methods:**
- Get
- NewStealthClient
- GetProxyURL

### ./internal/infra/scraper/rss.go
**Functions/Methods:**
- FetchRSSLinks

### ./internal/infra/scraper/scraper_test.go
**Functions/Methods:**
- TestURLValidation

### ./internal/infra/scraper/stealth.go
**Functions/Methods:**
- NewStealthBrowser
- PreparePage

### ./internal/infra/ai/nvidia.go
**Types:**
- NvidiaProvider (struct)
**Functions/Methods:**
- ProcessArticle
- tryModel
- executeRequest
- Close
- runSimpleCompletion
- ProcessImage
- NewNvidiaProvider

### ./internal/infra/ai/modelslab.go
**Types:**
- ModelsLabProvider (struct)
**Functions/Methods:**
- NewModelsLabProvider
- ProcessImage
- ProcessArticle

### ./internal/infra/ai/factory.go
**Functions/Methods:**
- NewProvider

### ./internal/usecase/article_usecase.go
**Types:**
- ProviderFactory (interface)
- ArticleUseCase (struct)
**Functions/Methods:**
- PublishSingle
- ExecuteScrapeCycle
- NewArticleUseCase
- ExecuteAICycle
- processWithAI
- ExecutePublishCycle

### ./internal/usecase/article_usecase_test.go
**Functions/Methods:**
- TestExecutePublishCycle_EmptyTopics
- TestContextTimeout

### ./cmd/bot/main.go
**Types:**
- BotRunner (struct)
**Functions/Methods:**
- Start
- runPublishLoop
- Stop
- runScrapeLoop
- NewBotRunner
- runAILoop
- main
- SetServer
