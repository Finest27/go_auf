# ThePressUSA Auto-Journalist Bot - Complete Map

## 1. Directory Tree
```text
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

## 2. Database Schema (bot_ultimate.db)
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

CREATE INDEX idx_articles_status ON articles(status)

CREATE INDEX idx_articles_source_url ON articles(source_url)

CREATE INDEX idx_articles_created_at ON articles(created_at DESC)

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
### internal/config/config.go

- Type: Config (struct)
- Type: Topic (struct)
- Function: InitDB
- Function: Load
- Function: loadFromSQLiteLocked
- Function: Save
- Function: Get
- Function: saveConfigToSQLiteLocked


### internal/domain/services/ai_interface.go

- Type: AIResult (struct)
- Type: AIProvider (interface)


### internal/domain/services/interfaces.go

- Type: Publisher (interface)
- Type: Linker (interface)
- Type: ScraperService (interface)


### internal/domain/repository/interfaces.go

- Type: ArticleRepository (interface)
- Type: FeedRepository (interface)


### internal/domain/models/feed.go

- Type: Feed (struct)


### internal/domain/models/article.go

- Type: Article (struct)


### internal/infra/factory.go

- Type: DefaultProviderFactory (struct)
- Function: NewDefaultProviderFactory
- Function: CreateAI
- Function: CreatePublisher
- Function: CreateScraper


### internal/infra/database/sqlite.go

- Function: NewSQLiteDB


### internal/infra/repository/sqlite_article_repo.go

- Type: SQLiteArticleRepository (struct)
- Function: NewSQLiteArticleRepository
- Function: Save
- Function: Update
- Function: GetUnprocessed
- Function: GetPending
- Function: GetFailed
- Function: Exists
- Function: GetByID
- Function: GetOneRewrittenByCategory
- Function: GetRelated
- Function: GetStats
- Function: Delete
- Function: ClearQueue


### internal/infra/api/server.go

- Type: Server (struct)
- Function: NewServer
- Function: SetBotRunning
- Function: handleGetQueueItem
- Function: handleUpdateQueueItem
- Function: handlePublishItem
- Function: handleGetAnalytics
- Function: handleGetQueue
- Function: handleDeleteItem
- Function: handleClearQueue
- Function: handleStatus
- Function: handleToggle
- Function: handleGetSettings
- Function: handlePostSettings
- Function: Listen


### internal/infra/utils/browser.go

- Function: GetRandomUserAgent
- Function: OpenBrowser


### internal/infra/utils/logger.go

- Type: LogHub (struct)
- Type: wsEvent (struct)
- Function: Register
- Function: Unregister
- Function: BroadcastEvent
- Function: BroadcastLog


### internal/infra/utils/sanitizer.go

- Function: SanitizeHTML
- Function: CleanJSON


### internal/infra/utils/downloader.go

- Function: isSafeURL
- Function: getSafeClient
- Function: ToBase64
- Function: DownloadFileToBytes
- Function: DownloadFileToPath


### internal/infra/publisher/wordpress.go

- Type: WPClient (struct)
- Function: NewWPClient
- Function: doRequest
- Function: UploadImageFromURL
- Function: UploadImageToMediaLibrary
- Function: ProcessInlineImages
- Function: Publish


### internal/infra/publisher/linker.go

- Type: InternalLinker (struct)
- Function: NewInternalLinker
- Function: InjectLinks


### internal/infra/scraper/wrapper.go

- Type: Wrapper (struct)
- Function: NewWrapper
- Function: FetchRSSLinks
- Function: ScrapeArticle
- Function: Close


### internal/infra/scraper/universal.go

- Type: UniversalScraper (struct)
- Function: NewUniversalScraper
- Function: Scrape


### internal/infra/scraper/client.go

- Type: StealthClient (struct)
- Function: GetProxyURL
- Function: NewStealthClient
- Function: Get


### internal/infra/scraper/rss.go

- Function: FetchRSSLinks


### internal/infra/scraper/scraper_test.go

- Function: TestURLValidation


### internal/infra/scraper/stealth.go

- Function: NewStealthBrowser
- Function: PreparePage


### internal/infra/ai/nvidia.go

- Type: NvidiaProvider (struct)
- Function: NewNvidiaProvider
- Function: ProcessImage
- Function: ProcessArticle
- Function: runSimpleCompletion
- Function: tryModel
- Function: executeRequest
- Function: Close


### internal/infra/ai/modelslab.go

- Type: ModelsLabProvider (struct)
- Function: NewModelsLabProvider
- Function: ProcessArticle
- Function: ProcessImage


### internal/infra/ai/factory.go

- Function: NewProvider


### internal/usecase/article_usecase.go

- Type: ProviderFactory (interface)
- Type: ArticleUseCase (struct)
- Function: NewArticleUseCase
- Function: ExecuteScrapeCycle
- Function: ExecuteAICycle
- Function: processWithAI
- Function: PublishSingle
- Function: ExecutePublishCycle


### internal/usecase/article_usecase_test.go

- Function: TestExecutePublishCycle_EmptyTopics
- Function: TestContextTimeout


### cmd/bot/main.go

- Type: BotRunner (struct)
- Function: NewBotRunner
- Function: SetServer
- Function: Start
- Function: Stop
- Function: main
- Function: runScrapeLoop
- Function: runAILoop
- Function: runPublishLoop
