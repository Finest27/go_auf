# ThePressUSA Auto-Journalist Bot - Complete Map

## Directory Tree
```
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

## Database Schema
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

CREATE INDEX idx_articles_status ON articles(status);

CREATE INDEX idx_articles_source_url ON articles(source_url);

CREATE INDEX idx_articles_created_at ON articles(created_at DESC);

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

## Go Types and Functions
```

File: thepress_bot_go/internal/config/config.go
  Types: Config, Topic
  Functions: InitDB, Load, loadFromSQLiteLocked, Save, Get, saveConfigToSQLiteLocked

File: thepress_bot_go/internal/domain/services/ai_interface.go
  Types: AIResult, AIProvider

File: thepress_bot_go/internal/domain/services/interfaces.go
  Types: Publisher, Linker, ScraperService

File: thepress_bot_go/internal/domain/repository/interfaces.go
  Types: ArticleRepository, FeedRepository

File: thepress_bot_go/internal/domain/models/feed.go
  Types: Feed

File: thepress_bot_go/internal/domain/models/article.go
  Types: Article

File: thepress_bot_go/internal/infra/factory.go
  Types: DefaultProviderFactory
  Functions: NewDefaultProviderFactory, CreateAI, CreatePublisher, CreateScraper

File: thepress_bot_go/internal/infra/database/sqlite.go
  Functions: NewSQLiteDB

File: thepress_bot_go/internal/infra/repository/sqlite_article_repo.go
  Types: SQLiteArticleRepository
  Functions: NewSQLiteArticleRepository, Save, Update, GetUnprocessed, GetPending, GetFailed, Exists, GetByID, GetOneRewrittenByCategory, GetRelated, GetStats, Delete, ClearQueue

File: thepress_bot_go/internal/infra/api/server.go
  Types: Server
  Functions: NewServer, SetBotRunning, handleGetQueueItem, handleUpdateQueueItem, handlePublishItem, handleGetAnalytics, handleGetQueue, handleDeleteItem, handleClearQueue, handleStatus, handleToggle, handleGetSettings, handlePostSettings, Listen

File: thepress_bot_go/internal/infra/utils/browser.go
  Functions: GetRandomUserAgent, OpenBrowser

File: thepress_bot_go/internal/infra/utils/logger.go
  Types: LogHub, wsEvent
  Functions: Register, Unregister, BroadcastEvent, BroadcastLog

File: thepress_bot_go/internal/infra/utils/sanitizer.go
  Functions: SanitizeHTML, CleanJSON

File: thepress_bot_go/internal/infra/utils/downloader.go
  Functions: isSafeURL, getSafeClient, ToBase64, DownloadFileToBytes, DownloadFileToPath

File: thepress_bot_go/internal/infra/publisher/wordpress.go
  Types: WPClient
  Functions: NewWPClient, doRequest, UploadImageFromURL, UploadImageToMediaLibrary, ProcessInlineImages, Publish

File: thepress_bot_go/internal/infra/publisher/linker.go
  Types: InternalLinker
  Functions: NewInternalLinker, InjectLinks

File: thepress_bot_go/internal/infra/scraper/wrapper.go
  Types: Wrapper
  Functions: NewWrapper, FetchRSSLinks, ScrapeArticle, Close

File: thepress_bot_go/internal/infra/scraper/universal.go
  Types: UniversalScraper
  Functions: NewUniversalScraper, Scrape

File: thepress_bot_go/internal/infra/scraper/client.go
  Types: StealthClient
  Functions: GetProxyURL, NewStealthClient, Get

File: thepress_bot_go/internal/infra/scraper/rss.go
  Functions: FetchRSSLinks

File: thepress_bot_go/internal/infra/scraper/scraper_test.go
  Functions: TestURLValidation

File: thepress_bot_go/internal/infra/scraper/stealth.go
  Functions: NewStealthBrowser, PreparePage

File: thepress_bot_go/internal/infra/ai/nvidia.go
  Types: NvidiaProvider
  Functions: NewNvidiaProvider, ProcessImage, ProcessArticle, runSimpleCompletion, tryModel, executeRequest, Close

File: thepress_bot_go/internal/infra/ai/modelslab.go
  Types: ModelsLabProvider
  Functions: NewModelsLabProvider, ProcessArticle, ProcessImage

File: thepress_bot_go/internal/infra/ai/factory.go
  Functions: NewProvider

File: thepress_bot_go/internal/usecase/article_usecase.go
  Types: ProviderFactory, ArticleUseCase
  Functions: NewArticleUseCase, ExecuteScrapeCycle, ExecuteAICycle, processWithAI, PublishSingle, ExecutePublishCycle

File: thepress_bot_go/internal/usecase/article_usecase_test.go
  Functions: TestExecutePublishCycle_EmptyTopics, TestContextTimeout

File: thepress_bot_go/cmd/bot/main.go
  Types: BotRunner
  Functions: NewBotRunner, SetServer, Start, Stop, main, runScrapeLoop, runAILoop, runPublishLoop
```
