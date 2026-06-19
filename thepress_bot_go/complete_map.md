# Complete Bot Architecture Map

## 1. Directory Tree
```
./
    bot_architecture_map.md
    bot_state.db
    bot_ultimate.db
    complete_map.md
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
                article.go
                feed.go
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
                downloader.go
                logger.go
                sanitizer.go
            publisher/
                linker.go
                wordpress.go
            scraper/
                client.go
                rss.go
                scraper_test.go
                stealth.go
                universal.go
                wrapper.go
            ai/
                factory.go
                modelslab.go
                nvidia.go
        usecase/
            article_usecase.go
            article_usecase_test.go
    cmd/
        bot/
            main.go
```

## 2. Database Schema (`bot_ultimate.db`)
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


## 3. Go Types and Functions

### File: ./cmd/bot/main.go
- **Types (Structs)**:
  - `BotRunner`
- **Functions/Methods**:
  - `NewBotRunner`
  - `SetServer`
  - `Start`
  - `Stop`
  - `main`
  - `runScrapeLoop`
  - `runAILoop`
  - `runPublishLoop`

### File: ./internal/config/config.go
- **Types (Structs)**:
  - `Config`
  - `Topic`
- **Functions/Methods**:
  - `InitDB`
  - `Load`
  - `loadFromSQLiteLocked`
  - `Save`
  - `Get`
  - `saveConfigToSQLiteLocked`

### File: ./internal/domain/models/article.go
- **Types (Structs)**:
  - `Article`

### File: ./internal/domain/models/feed.go
- **Types (Structs)**:
  - `Feed`

### File: ./internal/domain/repository/interfaces.go
- **Interfaces**:
  - `ArticleRepository`
  - `FeedRepository`

### File: ./internal/domain/services/ai_interface.go
- **Types (Structs)**:
  - `AIResult`
- **Interfaces**:
  - `AIProvider`

### File: ./internal/domain/services/interfaces.go
- **Interfaces**:
  - `Publisher`
  - `Linker`
  - `ScraperService`

### File: ./internal/infra/factory.go
- **Types (Structs)**:
  - `DefaultProviderFactory`
- **Functions/Methods**:
  - `NewDefaultProviderFactory`
  - `CreateAI`
  - `CreatePublisher`
  - `CreateScraper`

### File: ./internal/infra/ai/factory.go
- **Functions/Methods**:
  - `NewProvider`

### File: ./internal/infra/ai/modelslab.go
- **Types (Structs)**:
  - `ModelsLabProvider`
- **Functions/Methods**:
  - `NewModelsLabProvider`
  - `ProcessArticle`
  - `ProcessImage`

### File: ./internal/infra/ai/nvidia.go
- **Types (Structs)**:
  - `NvidiaProvider`
- **Functions/Methods**:
  - `NewNvidiaProvider`
  - `ProcessImage`
  - `ProcessArticle`
  - `runSimpleCompletion`
  - `tryModel`
  - `executeRequest`
  - `Close`

### File: ./internal/infra/api/server.go
- **Types (Structs)**:
  - `Server`
- **Functions/Methods**:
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

### File: ./internal/infra/database/sqlite.go
- **Functions/Methods**:
  - `NewSQLiteDB`

### File: ./internal/infra/publisher/linker.go
- **Types (Structs)**:
  - `InternalLinker`
- **Functions/Methods**:
  - `NewInternalLinker`
  - `InjectLinks`

### File: ./internal/infra/publisher/wordpress.go
- **Types (Structs)**:
  - `WPClient`
- **Functions/Methods**:
  - `NewWPClient`
  - `doRequest`
  - `UploadImageFromURL`
  - `UploadImageToMediaLibrary`
  - `ProcessInlineImages`
  - `Publish`

### File: ./internal/infra/repository/sqlite_article_repo.go
- **Types (Structs)**:
  - `SQLiteArticleRepository`
- **Functions/Methods**:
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

### File: ./internal/infra/scraper/client.go
- **Types (Structs)**:
  - `StealthClient`
- **Functions/Methods**:
  - `GetProxyURL`
  - `NewStealthClient`
  - `Get`

### File: ./internal/infra/scraper/rss.go
- **Functions/Methods**:
  - `FetchRSSLinks`

### File: ./internal/infra/scraper/scraper_test.go
- **Functions/Methods**:
  - `TestURLValidation`

### File: ./internal/infra/scraper/stealth.go
- **Functions/Methods**:
  - `NewStealthBrowser`
  - `PreparePage`

### File: ./internal/infra/scraper/universal.go
- **Types (Structs)**:
  - `UniversalScraper`
- **Functions/Methods**:
  - `NewUniversalScraper`
  - `Scrape`

### File: ./internal/infra/scraper/wrapper.go
- **Types (Structs)**:
  - `Wrapper`
- **Functions/Methods**:
  - `NewWrapper`
  - `FetchRSSLinks`
  - `ScrapeArticle`
  - `Close`

### File: ./internal/infra/utils/browser.go
- **Functions/Methods**:
  - `GetRandomUserAgent`
  - `OpenBrowser`

### File: ./internal/infra/utils/downloader.go
- **Functions/Methods**:
  - `isSafeURL`
  - `getSafeClient`
  - `ToBase64`
  - `DownloadFileToBytes`
  - `DownloadFileToPath`

### File: ./internal/infra/utils/logger.go
- **Types (Structs)**:
  - `LogHub`
  - `wsEvent`
- **Functions/Methods**:
  - `Register`
  - `Unregister`
  - `BroadcastEvent`
  - `BroadcastLog`

### File: ./internal/infra/utils/sanitizer.go
- **Functions/Methods**:
  - `SanitizeHTML`
  - `CleanJSON`

### File: ./internal/usecase/article_usecase.go
- **Types (Structs)**:
  - `ArticleUseCase`
- **Interfaces**:
  - `ProviderFactory`
- **Functions/Methods**:
  - `NewArticleUseCase`
  - `ExecuteScrapeCycle`
  - `ExecuteAICycle`
  - `processWithAI`
  - `PublishSingle`
  - `ExecutePublishCycle`

### File: ./internal/usecase/article_usecase_test.go
- **Functions/Methods**:
  - `TestExecutePublishCycle_EmptyTopics`
  - `TestContextTimeout`
