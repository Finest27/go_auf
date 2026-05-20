# Բոտի Ամբողջական Քարտեզ (Complete Bot Architecture Map)

## Տվյալների Բազա (Database Schema - SQLite)
Բազան գտնվում է `bot_ultimate.db` ֆայլում:

### Աղյուսակներ (Tables)
- **feeds**: Պահում է RSS feed-երի հղումները (id, url, name, last_check, active):
- **articles**: Պահում է հոդվածները (id, source_url, title, content, rewritten_content, image_url, meta_description, focus_keywords, slug, category, tags, status, publish_date, created_at, category_id, image_alt, retry_count, next_retry_at):
- **app_settings**: Պահում է կարգավորումները (id, wp_url, wp_username, wp_app_password, ai_tool, api keys, intervals, system_prompts):
- **rss_topics**: Պահում է RSS թեմաները (id, name, wp_category_id, rss_url):

## Ֆայլերի Կառուցվածք և Ֆունկցիաներ (Directory Structure and Functions)

### internal/config
#### `config.go`
- **Structs**: Config, Topic
- **Functions/Methods**: InitDB, Load, loadFromSQLiteLocked, Save, Get, saveConfigToSQLiteLocked

### internal/domain/services
#### `ai_interface.go`
- **Structs**: AIResult
- **Interfaces**: AIProvider

#### `interfaces.go`
- **Interfaces**: Publisher, Linker, ScraperService

### internal/domain/repository
#### `interfaces.go`
- **Interfaces**: ArticleRepository, FeedRepository

### internal/domain/models
#### `feed.go`
- **Structs**: Feed

#### `article.go`
- **Structs**: Article

### internal/infra
#### `factory.go`
- **Structs**: DefaultProviderFactory
- **Functions/Methods**: NewDefaultProviderFactory, CreateAI, CreatePublisher, CreateScraper

### internal/infra/database
#### `sqlite.go`
- **Functions/Methods**: NewSQLiteDB

### internal/infra/repository
#### `sqlite_article_repo.go`
- **Structs**: SQLiteArticleRepository
- **Functions/Methods**: NewSQLiteArticleRepository, Save, Update, GetUnprocessed, GetPending, GetFailed, Exists, GetByID, GetOneRewrittenByCategory, GetRelated, GetStats, Delete, ClearQueue

### internal/infra/api
#### `server.go`
- **Structs**: Server
- **Functions/Methods**: NewServer, SetBotRunning, handleGetQueueItem, handleUpdateQueueItem, handlePublishItem, handleGetAnalytics, handleGetQueue, handleDeleteItem, handleClearQueue, handleStatus, handleToggle, handleGetSettings, handlePostSettings, Listen

### internal/infra/utils
#### `browser.go`
- **Functions/Methods**: GetRandomUserAgent, OpenBrowser

#### `logger.go`
- **Structs**: LogHub, wsEvent
- **Functions/Methods**: Register, Unregister, BroadcastEvent, BroadcastLog

#### `sanitizer.go`
- **Functions/Methods**: SanitizeHTML, CleanJSON

#### `downloader.go`
- **Functions/Methods**: isSafeURL, getSafeClient, ToBase64, DownloadFileToBytes, DownloadFileToPath

### internal/infra/publisher
#### `wordpress.go`
- **Structs**: WPClient
- **Functions/Methods**: NewWPClient, doRequest, UploadImageFromURL, UploadImageToMediaLibrary, ProcessInlineImages, Publish

#### `linker.go`
- **Structs**: InternalLinker
- **Functions/Methods**: NewInternalLinker, InjectLinks

### internal/infra/scraper
#### `wrapper.go`
- **Structs**: Wrapper
- **Functions/Methods**: NewWrapper, FetchRSSLinks, ScrapeArticle, Close

#### `universal.go`
- **Structs**: UniversalScraper
- **Functions/Methods**: NewUniversalScraper, Scrape

#### `client.go`
- **Structs**: StealthClient
- **Functions/Methods**: GetProxyURL, NewStealthClient, Get

#### `rss.go`
- **Functions/Methods**: FetchRSSLinks

#### `scraper_test.go`
- **Functions/Methods**: TestURLValidation

#### `stealth.go`
- **Functions/Methods**: NewStealthBrowser, PreparePage

### internal/infra/ai
#### `nvidia.go`
- **Structs**: NvidiaProvider
- **Functions/Methods**: NewNvidiaProvider, ProcessImage, ProcessArticle, runSimpleCompletion, tryModel, executeRequest, Close

#### `modelslab.go`
- **Structs**: ModelsLabProvider
- **Functions/Methods**: NewModelsLabProvider, ProcessArticle, ProcessImage

#### `factory.go`
- **Functions/Methods**: NewProvider

### internal/usecase
#### `article_usecase.go`
- **Structs**: ArticleUseCase
- **Interfaces**: ProviderFactory
- **Functions/Methods**: NewArticleUseCase, ExecuteScrapeCycle, ExecuteAICycle, processWithAI, PublishSingle, ExecutePublishCycle

#### `article_usecase_test.go`
- **Functions/Methods**: TestExecutePublishCycle_EmptyTopics, TestContextTimeout

### cmd/bot
#### `main.go`
- **Structs**: BotRunner
- **Functions/Methods**: NewBotRunner, SetServer, Start, Stop, main, runScrapeLoop, runAILoop, runPublishLoop
