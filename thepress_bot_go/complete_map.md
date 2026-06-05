# ThePressUSA Auto-Journalist Bot - Complete Map

Այս քարտեզը պարունակում է բոտի ամբողջական կառուցվածքը, ֆայլերը և դրանց ֆունկցիաները, ինչպես նաև տվյալների բազայի կառուցվածքը:

## 1. Directory Tree (Կառուցվածք)

```
thepress_bot_go/
    test_build.exe
    run_bot.bat
    bot_ultimate.db
    go.sum
    complete_map.md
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

## 2. Database Schema (Տվյալների բազայի կառուցվածք)

### Table: `feeds`
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	)
```

### Table: `sqlite_sequence`
```sql
CREATE TABLE sqlite_sequence(name,seq)
```

### Table: `articles`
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

### Table: `app_settings`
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

### Table: `rss_topics`
```sql
CREATE TABLE rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	)
```

## 3. Key Files and Functions (Հիմնական ֆայլեր և ֆունկցիաներ)

### `internal/config/config.go`
- Struct: `Config`
- Struct: `Topic`
- Function: `func InitDB(db *sqlx.DB)`
- Function: `func Load() error`
- Function: `func loadFromSQLiteLocked() error`
- Struct: `flatSettings`
- Function: `func Save(cfg Config) error`
- Function: `func Get() Config`
- Function: `func saveConfigToSQLiteLocked(cfg Config) error`

### `internal/domain/services/ai_interface.go`
- Struct: `AIResult`
- Interface: `AIProvider`

### `internal/domain/services/interfaces.go`
- Interface: `Publisher`
- Interface: `Linker`
- Interface: `ScraperService`

### `internal/domain/repository/interfaces.go`
- Interface: `ArticleRepository`
- Interface: `FeedRepository`

### `internal/domain/models/feed.go`
- Struct: `Feed`

### `internal/domain/models/article.go`
- Struct: `Article`

### `internal/infra/factory.go`
- Struct: `DefaultProviderFactory`
- Function: `func NewDefaultProviderFactory() *DefaultProviderFactory`
- Function: `func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services.AIProvider`
- Function: `func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services.Publisher`
- Function: `func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error)`

### `internal/infra/database/sqlite.go`
- Function: `func NewSQLiteDB(dbPath string) *sqlx.DB`

### `internal/infra/repository/sqlite_article_repo.go`
- Struct: `SQLiteArticleRepository`
- Function: `func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository`
- Function: `func (r *SQLiteArticleRepository) Save(ctx context.Context, a *models.Article) error`
- Function: `func (r *SQLiteArticleRepository) Update(ctx context.Context, a *models.Article) error`
- Function: `func (r *SQLiteArticleRepository) GetUnprocessed(ctx context.Context, limit int) ([]models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) GetPending(ctx context.Context, limit int) ([]models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) GetFailed(ctx context.Context, limit int) ([]models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) Exists(ctx context.Context, url string) (bool, error)`
- Function: `func (r *SQLiteArticleRepository) GetByID(ctx context.Context, id int64) (*models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) GetOneRewrittenByCategory(ctx context.Context, catID int) (*models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) GetRelated(ctx context.Context, id int64, limit int) ([]models.Article, error)`
- Function: `func (r *SQLiteArticleRepository) GetStats(ctx context.Context) (published, pending, failed int, err error)`
- Function: `func (r *SQLiteArticleRepository) Delete(ctx context.Context, id int64) error`
- Function: `func (r *SQLiteArticleRepository) ClearQueue(ctx context.Context) error`

### `internal/infra/api/server.go`
- Struct: `Server`
- Function: `func NewServer(onStart, onStop func(), repo *repository.SQLiteArticleRepository, uc *usecase.ArticleUseCase) *Server`
- Function: `func (s *Server) SetBotRunning(running bool)`
- Function: `func (s *Server) handleGetQueueItem(c *fiber.Ctx) error`
- Function: `func (s *Server) handleUpdateQueueItem(c *fiber.Ctx) error`
- Function: `func (s *Server) handlePublishItem(c *fiber.Ctx) error`
- Function: `func (s *Server) handleGetAnalytics(c *fiber.Ctx) error`
- Function: `func (s *Server) handleGetQueue(c *fiber.Ctx) error`
- Function: `func (s *Server) handleDeleteItem(c *fiber.Ctx) error`
- Function: `func (s *Server) handleClearQueue(c *fiber.Ctx) error`
- Function: `func (s *Server) handleStatus(c *fiber.Ctx) error`
- Function: `func (s *Server) handleToggle(c *fiber.Ctx) error`
- Function: `func (s *Server) handleGetSettings(c *fiber.Ctx) error`
- Function: `func (s *Server) handlePostSettings(c *fiber.Ctx) error`
- Function: `func (s *Server) Listen(addr string) error`

### `internal/infra/utils/browser.go`
- Function: `func GetRandomUserAgent() string`
- Function: `func OpenBrowser(url string) error`

### `internal/infra/utils/logger.go`
- Struct: `LogHub`
- Function: `func (h *LogHub) Register() chan string`
- Function: `func (h *LogHub) Unregister(ch chan string)`
- Struct: `wsEvent`
- Function: `func BroadcastEvent(eventType string, data interface`
- Function: `func BroadcastLog(format string, v ...interface`

### `internal/infra/utils/sanitizer.go`
- Function: `func SanitizeHTML(html string) string`
- Function: `func CleanJSON(raw string) string`

### `internal/infra/utils/downloader.go`
- Function: `func isSafeURL(rawURL string) error`
- Function: `func getSafeClient() *http.Client`
- Function: `func ToBase64(data []byte) string`
- Function: `func DownloadFileToBytes(url string) ([]byte, error)`
- Function: `func DownloadFileToPath(url, path string) error`

### `internal/infra/publisher/wordpress.go`
- Struct: `WPClient`
- Function: `func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient`
- Function: `func (wp *WPClient) doRequest(req *http.Request) (*http.Response, error)`
- Function: `func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error)`
- Function: `func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error)`
- Function: `func (wp *WPClient) ProcessInlineImages(html string) (string, error)`
- Struct: `uploadResult`
- Function: `func (wp *WPClient) Publish(article *models.Article, catID int) (string, error)`

### `internal/infra/publisher/linker.go`
- Struct: `InternalLinker`
- Function: `func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker`
- Function: `func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string`

### `internal/infra/scraper/wrapper.go`
- Struct: `Wrapper`
- Function: `func NewWrapper() (services.ScraperService, error)`
- Function: `func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error)`
- Function: `func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error)`
- Function: `func (w *Wrapper) Close()`

### `internal/infra/scraper/universal.go`
- Struct: `UniversalScraper`
- Function: `func NewUniversalScraper(b *rod.Browser) *UniversalScraper`
- Function: `func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error)`

### `internal/infra/scraper/client.go`
- Struct: `StealthClient`
- Function: `func GetProxyURL() *url.URL`
- Function: `func NewStealthClient() *StealthClient`
- Function: `func (s *StealthClient) Get(url string) (string, error)`

### `internal/infra/scraper/rss.go`
- Function: `func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error)`

### `internal/infra/scraper/scraper_test.go`
- Function: `func TestURLValidation(t *testing.T)`

### `internal/infra/scraper/stealth.go`
- Function: `func NewStealthBrowser() (*rod.Browser, error)`
- Function: `func PreparePage(b *rod.Browser) *rod.Page`

### `internal/infra/ai/nvidia.go`
- Struct: `NvidiaProvider`
- Function: `func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider`
- Function: `func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error)`
- Function: `func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error)`
- Function: `func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error)`
- Function: `func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services.AIResult, error)`
- Function: `func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface`
- Function: `func (n *NvidiaProvider) Close()`

### `internal/infra/ai/modelslab.go`
- Struct: `ModelsLabProvider`
- Function: `func NewModelsLabProvider(apiKey string) *ModelsLabProvider`
- Function: `func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error)`
- Function: `func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error)`

### `internal/infra/ai/factory.go`
- Function: `func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error)`

### `internal/usecase/article_usecase.go`
- Interface: `ProviderFactory`
- Struct: `ArticleUseCase`
- Function: `func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase`
- Function: `func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int`
- Function: `func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config)`
- Function: `func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider)`
- Function: `func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article)`
- Function: `func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int`

### `internal/usecase/article_usecase_test.go`
- Function: `func TestExecutePublishCycle_EmptyTopics(t *testing.T)`
- Function: `func TestContextTimeout(t *testing.T)`

### `cmd/bot/main.go`
- Struct: `BotRunner`
- Function: `func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner`
- Function: `func (r *BotRunner) SetServer(s *api.Server)`
- Function: `func (r *BotRunner) Start()`
- Function: `func (r *BotRunner) Stop()`
- Function: `func main()`
- Function: `func (r *BotRunner) runScrapeLoop(ctx context.Context)`
- Function: `func (r *BotRunner) runAILoop(ctx context.Context)`
- Function: `func (r *BotRunner) runPublishLoop(ctx context.Context)`
