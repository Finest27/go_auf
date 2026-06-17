# Բոտի Ամբողջական Քարտեզ (Complete Bot Map)

Այս փաստաթուղթը պարունակում է բոտի ամբողջական կառուցվածքը, տվյալների բազայի սխեման և կոդի հիմնական բաղադրիչները:

## 1. Պանակների և Ֆայլերի Կառուցվածք (Directory Tree)
```text
./bot_architecture_map.md
./cmd/bot/main.go
./generate_map.py
./go.mod
./go.sum
./internal/config/config.go
./internal/domain/models/article.go
./internal/domain/models/feed.go
./internal/domain/repository/interfaces.go
./internal/domain/services/ai_interface.go
./internal/domain/services/interfaces.go
./internal/infra/ai/factory.go
./internal/infra/ai/modelslab.go
./internal/infra/ai/nvidia.go
./internal/infra/api/server.go
./internal/infra/api/static/index.html
./internal/infra/api/static/script.js
./internal/infra/api/static/style.css
./internal/infra/api/static/temp_image.jpg
./internal/infra/api/static/uploads/.gitkeep
./internal/infra/api/static/uploads/placeholder.txt
./internal/infra/database/sqlite.go
./internal/infra/factory.go
./internal/infra/publisher/linker.go
./internal/infra/publisher/wordpress.go
./internal/infra/repository/sqlite_article_repo.go
./internal/infra/scraper/client.go
./internal/infra/scraper/rss.go
./internal/infra/scraper/scraper_test.go
./internal/infra/scraper/stealth.go
./internal/infra/scraper/universal.go
./internal/infra/scraper/wrapper.go
./internal/infra/utils/browser.go
./internal/infra/utils/downloader.go
./internal/infra/utils/logger.go
./internal/infra/utils/sanitizer.go
./internal/usecase/article_usecase.go
./internal/usecase/article_usecase_test.go
./run_bot.bat
```

## 2. Տվյալների Բազայի Սխեմա (Database Schema)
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

## 3. Go Կոդի Կառուցվածք (Go Code Structure)
Այստեղ ներկայացված են հիմնական տեսակները (structs, interfaces) և ֆունկցիաները յուրաքանչյուր ֆայլի համար:

### Ֆայլ: ./cmd/bot/main.go
  **Structs (Կառույցներ):** BotRunner
  **Functions (Ֆունկցիաներ):** NewBotRunner, SetServer, Start, Stop, main, runScrapeLoop, runAILoop, runPublishLoop

### Ֆայլ: ./internal/config/config.go
  **Structs (Կառույցներ):** Config, Topic, flatSettings
  **Functions (Ֆունկցիաներ):** InitDB, Load, loadFromSQLiteLocked, Save, Get, saveConfigToSQLiteLocked

### Ֆայլ: ./internal/domain/models/article.go
  **Structs (Կառույցներ):** Article

### Ֆայլ: ./internal/domain/models/feed.go
  **Structs (Կառույցներ):** Feed

### Ֆայլ: ./internal/domain/repository/interfaces.go
  **Interfaces (Ինտերֆեյսներ):** ArticleRepository, FeedRepository

### Ֆայլ: ./internal/domain/services/ai_interface.go
  **Structs (Կառույցներ):** AIResult
  **Interfaces (Ինտերֆեյսներ):** AIProvider

### Ֆայլ: ./internal/domain/services/interfaces.go
  **Interfaces (Ինտերֆեյսներ):** Publisher, Linker, ScraperService

### Ֆայլ: ./internal/infra/ai/factory.go
  **Functions (Ֆունկցիաներ):** NewProvider

### Ֆայլ: ./internal/infra/ai/modelslab.go
  **Structs (Կառույցներ):** ModelsLabProvider
  **Functions (Ֆունկցիաներ):** NewModelsLabProvider, ProcessArticle, ProcessImage

### Ֆայլ: ./internal/infra/ai/nvidia.go
  **Structs (Կառույցներ):** NvidiaProvider
  **Functions (Ֆունկցիաներ):** NewNvidiaProvider, ProcessImage, ProcessArticle, runSimpleCompletion, tryModel, executeRequest, Close

### Ֆայլ: ./internal/infra/api/server.go
  **Structs (Կառույցներ):** Server
  **Functions (Ֆունկցիաներ):** NewServer, SetBotRunning, handleGetQueueItem, handleUpdateQueueItem, handlePublishItem, handleGetAnalytics, handleGetQueue, handleDeleteItem, handleClearQueue, handleStatus, handleToggle, handleGetSettings, handlePostSettings, Listen

### Ֆայլ: ./internal/infra/database/sqlite.go
  **Functions (Ֆունկցիաներ):** NewSQLiteDB

### Ֆայլ: ./internal/infra/factory.go
  **Structs (Կառույցներ):** DefaultProviderFactory
  **Functions (Ֆունկցիաներ):** NewDefaultProviderFactory, CreateAI, CreatePublisher, CreateScraper

### Ֆայլ: ./internal/infra/publisher/linker.go
  **Structs (Կառույցներ):** InternalLinker
  **Functions (Ֆունկցիաներ):** NewInternalLinker, InjectLinks

### Ֆայլ: ./internal/infra/publisher/wordpress.go
  **Structs (Կառույցներ):** WPClient, uploadResult
  **Functions (Ֆունկցիաներ):** NewWPClient, doRequest, UploadImageFromURL, UploadImageToMediaLibrary, ProcessInlineImages, Publish

### Ֆայլ: ./internal/infra/repository/sqlite_article_repo.go
  **Structs (Կառույցներ):** SQLiteArticleRepository
  **Functions (Ֆունկցիաներ):** NewSQLiteArticleRepository, Save, Update, GetUnprocessed, GetPending, GetFailed, Exists, GetByID, GetOneRewrittenByCategory, GetRelated, GetStats, Delete, ClearQueue

### Ֆայլ: ./internal/infra/scraper/client.go
  **Structs (Կառույցներ):** StealthClient
  **Functions (Ֆունկցիաներ):** GetProxyURL, NewStealthClient, Get

### Ֆայլ: ./internal/infra/scraper/rss.go
  **Functions (Ֆունկցիաներ):** FetchRSSLinks

### Ֆայլ: ./internal/infra/scraper/scraper_test.go
  **Functions (Ֆունկցիաներ):** TestURLValidation

### Ֆայլ: ./internal/infra/scraper/stealth.go
  **Functions (Ֆունկցիաներ):** NewStealthBrowser, PreparePage

### Ֆայլ: ./internal/infra/scraper/universal.go
  **Structs (Կառույցներ):** UniversalScraper
  **Functions (Ֆունկցիաներ):** NewUniversalScraper, Scrape

### Ֆայլ: ./internal/infra/scraper/wrapper.go
  **Structs (Կառույցներ):** Wrapper
  **Functions (Ֆունկցիաներ):** NewWrapper, FetchRSSLinks, ScrapeArticle, Close

### Ֆայլ: ./internal/infra/utils/browser.go
  **Functions (Ֆունկցիաներ):** GetRandomUserAgent, OpenBrowser

### Ֆայլ: ./internal/infra/utils/downloader.go
  **Functions (Ֆունկցիաներ):** isSafeURL, getSafeClient, ToBase64, DownloadFileToBytes, DownloadFileToPath

### Ֆայլ: ./internal/infra/utils/logger.go
  **Structs (Կառույցներ):** LogHub, wsEvent
  **Functions (Ֆունկցիաներ):** Register, Unregister, BroadcastEvent, BroadcastLog

### Ֆայլ: ./internal/infra/utils/sanitizer.go
  **Functions (Ֆունկցիաներ):** SanitizeHTML, CleanJSON

### Ֆայլ: ./internal/usecase/article_usecase.go
  **Structs (Կառույցներ):** ArticleUseCase
  **Interfaces (Ինտերֆեյսներ):** ProviderFactory
  **Functions (Ֆունկցիաներ):** NewArticleUseCase, ExecuteScrapeCycle, ExecuteAICycle, processWithAI, PublishSingle, ExecutePublishCycle

### Ֆայլ: ./internal/usecase/article_usecase_test.go
  **Functions (Ֆունկցիաներ):** TestExecutePublishCycle_EmptyTopics, TestContextTimeout
