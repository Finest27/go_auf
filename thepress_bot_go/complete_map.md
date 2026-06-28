# ThePress Bot - Complete Architecture Map

## Directory Structure

- thepress_bot_go/
    - bot_architecture_map.md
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
                    - uploads/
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


## Go Packages, Types, and Functions

### File: `thepress_bot_go/internal/config/config.go`

**Types:**
- `Config` (struct)
- `Topic` (struct)


**Functions/Methods:**
- `InitDB`
- `Load`
- `loadFromSQLiteLocked`
- `Save`
- `Get`
- `saveConfigToSQLiteLocked`


### File: `thepress_bot_go/internal/domain/services/ai_interface.go`

**Package:** `services`

**Types:**
- `AIResult` (struct)
- `AIProvider` (interface)


**Functions/Methods:**
- None


### File: `thepress_bot_go/internal/domain/services/interfaces.go`

**Package:** `services`

**Types:**
- `Publisher` (interface)
- `Linker` (interface)
- `ScraperService` (interface)


**Functions/Methods:**
- None


### File: `thepress_bot_go/internal/domain/repository/interfaces.go`

**Package:** `repository`

**Types:**
- `ArticleRepository` (interface)
- `FeedRepository` (interface)


**Functions/Methods:**
- None


### File: `thepress_bot_go/internal/domain/models/feed.go`

**Package:** `models`

**Types:**
- `Feed` (struct)


**Functions/Methods:**
- None


### File: `thepress_bot_go/internal/domain/models/article.go`

**Package:** `models`

**Types:**
- `Article` (struct)


**Functions/Methods:**
- None


### File: `thepress_bot_go/internal/infra/factory.go`

**Package:** `infra`

**Types:**
- `DefaultProviderFactory` (struct)


**Functions/Methods:**
- `NewDefaultProviderFactory`
- `(f *DefaultProviderFactory) CreateAI`
- `(f *DefaultProviderFactory) CreatePublisher`
- `(f *DefaultProviderFactory) CreateScraper`


### File: `thepress_bot_go/internal/infra/database/sqlite.go`

**Types:**
- None


**Functions/Methods:**
- `NewSQLiteDB`


### File: `thepress_bot_go/internal/infra/repository/sqlite_article_repo.go`

**Package:** `repository`

**Types:**
- `SQLiteArticleRepository` (struct)


**Functions/Methods:**
- `NewSQLiteArticleRepository`
- `(r *SQLiteArticleRepository) Save`
- `(r *SQLiteArticleRepository) Update`
- `(r *SQLiteArticleRepository) GetUnprocessed`
- `(r *SQLiteArticleRepository) GetPending`
- `(r *SQLiteArticleRepository) GetFailed`
- `(r *SQLiteArticleRepository) Exists`
- `(r *SQLiteArticleRepository) GetByID`
- `(r *SQLiteArticleRepository) GetOneRewrittenByCategory`
- `(r *SQLiteArticleRepository) GetRelated`
- `(r *SQLiteArticleRepository) GetStats`
- `(r *SQLiteArticleRepository) Delete`
- `(r *SQLiteArticleRepository) ClearQueue`


### File: `thepress_bot_go/internal/infra/api/server.go`

**Package:** `api`

**Types:**
- `Server` (struct)


**Functions/Methods:**
- `NewServer`
- `(s *Server) SetBotRunning`
- `(s *Server) handleGetQueueItem`
- `(s *Server) handleUpdateQueueItem`
- `(s *Server) handlePublishItem`
- `(s *Server) handleGetAnalytics`
- `(s *Server) handleGetQueue`
- `(s *Server) handleDeleteItem`
- `(s *Server) handleClearQueue`
- `(s *Server) handleStatus`
- `(s *Server) handleToggle`
- `(s *Server) handleGetSettings`
- `(s *Server) handlePostSettings`
- `(s *Server) Listen`


### File: `thepress_bot_go/internal/infra/utils/browser.go`

**Types:**
- None


**Functions/Methods:**
- `GetRandomUserAgent`
- `OpenBrowser`


### File: `thepress_bot_go/internal/infra/utils/logger.go`

**Package:** `utils`

**Types:**
- `LogHub` (struct)
- `wsEvent` (struct)


**Functions/Methods:**
- `(h *LogHub) Register`
- `(h *LogHub) Unregister`
- `BroadcastEvent`
- `BroadcastLog`


### File: `thepress_bot_go/internal/infra/utils/sanitizer.go`

**Types:**
- None


**Functions/Methods:**
- `SanitizeHTML`
- `CleanJSON`


### File: `thepress_bot_go/internal/infra/utils/downloader.go`

**Package:** `utils`

**Types:**
- None


**Functions/Methods:**
- `isSafeURL`
- `getSafeClient`
- `ToBase64`
- `DownloadFileToBytes`
- `DownloadFileToPath`


### File: `thepress_bot_go/internal/infra/publisher/wordpress.go`

**Package:** `publisher`

**Types:**
- `WPClient` (struct)


**Functions/Methods:**
- `NewWPClient`
- `(wp *WPClient) doRequest`
- `(wp *WPClient) UploadImageFromURL`
- `(wp *WPClient) UploadImageToMediaLibrary`
- `(wp *WPClient) ProcessInlineImages`
- `(wp *WPClient) Publish`


### File: `thepress_bot_go/internal/infra/publisher/linker.go`

**Package:** `publisher`

**Types:**
- `InternalLinker` (struct)


**Functions/Methods:**
- `NewInternalLinker`
- `(l *InternalLinker) InjectLinks`


### File: `thepress_bot_go/internal/infra/scraper/wrapper.go`

**Package:** `scraper`

**Types:**
- `Wrapper` (struct)


**Functions/Methods:**
- `NewWrapper`
- `(w *Wrapper) FetchRSSLinks`
- `(w *Wrapper) ScrapeArticle`
- `(w *Wrapper) Close`


### File: `thepress_bot_go/internal/infra/scraper/universal.go`

**Package:** `scraper`

**Types:**
- `UniversalScraper` (struct)


**Functions/Methods:**
- `NewUniversalScraper`
- `(s *UniversalScraper) Scrape`


### File: `thepress_bot_go/internal/infra/scraper/client.go`

**Types:**
- `StealthClient` (struct)


**Functions/Methods:**
- `GetProxyURL`
- `NewStealthClient`
- `(s *StealthClient) Get`


### File: `thepress_bot_go/internal/infra/scraper/rss.go`

**Package:** `scraper`

**Types:**
- None


**Functions/Methods:**
- `FetchRSSLinks`


### File: `thepress_bot_go/internal/infra/scraper/scraper_test.go`

**Package:** `scraper`

**Types:**
- None


**Functions/Methods:**
- `TestURLValidation`


### File: `thepress_bot_go/internal/infra/scraper/stealth.go`

**Types:**
- None


**Functions/Methods:**
- `NewStealthBrowser`
- `PreparePage`


### File: `thepress_bot_go/internal/infra/ai/nvidia.go`

**Package:** `ai`

**Types:**
- `NvidiaProvider` (struct)


**Functions/Methods:**
- `NewNvidiaProvider`
- `(n *NvidiaProvider) ProcessImage`
- `(n *NvidiaProvider) ProcessArticle`
- `(n *NvidiaProvider) runSimpleCompletion`
- `(n *NvidiaProvider) tryModel`
- `(n *NvidiaProvider) executeRequest`
- `(n *NvidiaProvider) Close`


### File: `thepress_bot_go/internal/infra/ai/modelslab.go`

**Package:** `ai`

**Types:**
- `ModelsLabProvider` (struct)


**Functions/Methods:**
- `NewModelsLabProvider`
- `(m *ModelsLabProvider) ProcessArticle`
- `(m *ModelsLabProvider) ProcessImage`


### File: `thepress_bot_go/internal/infra/ai/factory.go`

**Types:**
- None


**Functions/Methods:**
- `NewProvider`


### File: `thepress_bot_go/internal/usecase/article_usecase.go`

**Package:** `usecase`

**Types:**
- `ProviderFactory` (interface)
- `ArticleUseCase` (struct)


**Functions/Methods:**
- `NewArticleUseCase`
- `(u *ArticleUseCase) ExecuteScrapeCycle`
- `(u *ArticleUseCase) ExecuteAICycle`
- `(u *ArticleUseCase) processWithAI`
- `(u *ArticleUseCase) PublishSingle`
- `(u *ArticleUseCase) ExecutePublishCycle`


### File: `thepress_bot_go/internal/usecase/article_usecase_test.go`

**Package:** `usecase`

**Types:**
- None


**Functions/Methods:**
- `TestExecutePublishCycle_EmptyTopics`
- `TestContextTimeout`


### File: `thepress_bot_go/cmd/bot/main.go`

**Package:** `main`

**Types:**
- `BotRunner` (struct)


**Functions/Methods:**
- `NewBotRunner`
- `(r *BotRunner) SetServer`
- `(r *BotRunner) Start`
- `(r *BotRunner) Stop`
- `main`
- `(r *BotRunner) runScrapeLoop`
- `(r *BotRunner) runAILoop`
- `(r *BotRunner) runPublishLoop`
