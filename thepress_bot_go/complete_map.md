# ThePress Bot Architecture Map

## Project Files
```
thepress_bot_go/bot_ultimate.db-wal
thepress_bot_go/internal/config/config.go
thepress_bot_go/internal/domain/services/ai_interface.go
thepress_bot_go/internal/domain/services/interfaces.go
thepress_bot_go/internal/domain/repository/interfaces.go
thepress_bot_go/internal/domain/models/feed.go
thepress_bot_go/internal/domain/models/article.go
thepress_bot_go/internal/infra/database/sqlite.go
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go
thepress_bot_go/internal/infra/api/static/temp_image.jpg
thepress_bot_go/internal/infra/api/static/uploads/placeholder.txt
thepress_bot_go/internal/infra/api/static/script.js
thepress_bot_go/internal/infra/api/static/index.html
thepress_bot_go/internal/infra/api/static/style.css
thepress_bot_go/internal/infra/api/server.go
thepress_bot_go/internal/infra/utils/browser.go
thepress_bot_go/internal/infra/utils/logger.go
thepress_bot_go/internal/infra/utils/sanitizer.go
thepress_bot_go/internal/infra/utils/downloader.go
thepress_bot_go/internal/infra/publisher/wordpress.go
thepress_bot_go/internal/infra/publisher/linker.go
thepress_bot_go/internal/infra/scraper/wrapper.go
thepress_bot_go/internal/infra/scraper/universal.go
thepress_bot_go/internal/infra/scraper/client.go
thepress_bot_go/internal/infra/scraper/rss.go
thepress_bot_go/internal/infra/scraper/scraper_test.go
thepress_bot_go/internal/infra/scraper/stealth.go
thepress_bot_go/internal/infra/ai/nvidia.go
thepress_bot_go/internal/infra/ai/modelslab.go
thepress_bot_go/internal/infra/ai/factory.go
thepress_bot_go/internal/infra/factory.go
thepress_bot_go/internal/usecase/article_usecase.go
thepress_bot_go/internal/usecase/article_usecase_test.go
thepress_bot_go/run_bot.bat
thepress_bot_go/bot_ultimate.db
thepress_bot_go/cmd/bot/main.go
thepress_bot_go/go.sum
thepress_bot_go/complete_map.md
thepress_bot_go/bot_ultimate.db-shm
thepress_bot_go/bot_architecture_map.md
thepress_bot_go/bot_state.db
thepress_bot_go/go.mod
```

## Database Schema (bot_ultimate.db)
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

## Go Files, Types, and Functions
### `thepress_bot_go/cmd/bot/main.go`
```go
type BotRunner struct
type BotRunner struct
func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner
func (r *BotRunner) SetServer(s *api.Server)
func (r *BotRunner) Start()
func (r *BotRunner) Stop()
func main()
func (r *BotRunner) runScrapeLoop(ctx context.Context)
func (r *BotRunner) runAILoop(ctx context.Context)
func (r *BotRunner) runPublishLoop(ctx context.Context)
```

### `thepress_bot_go/internal/config/config.go`
```go
type Config struct
type Topic struct
type Config struct
type Topic struct
func InitDB(db *sqlx.DB)
func Load() error
func loadFromSQLiteLocked() error
func Save(cfg Config) error
func Get() Config
func saveConfigToSQLiteLocked(cfg Config) error
```

### `thepress_bot_go/internal/domain/models/article.go`
```go
type Article struct
type Article struct
```

### `thepress_bot_go/internal/domain/models/feed.go`
```go
type Feed struct
type Feed struct
```

### `thepress_bot_go/internal/domain/repository/interfaces.go`
```go
type ArticleRepository interface
type FeedRepository interface
type ArticleRepository interface
type FeedRepository interface
```

### `thepress_bot_go/internal/domain/services/ai_interface.go`
```go
type AIResult struct
type AIProvider interface
type AIResult struct
type AIProvider interface
```

### `thepress_bot_go/internal/domain/services/interfaces.go`
```go
type Publisher interface
type Linker interface
type ScraperService interface
type Publisher interface
type Linker interface
type ScraperService interface
```

### `thepress_bot_go/internal/infra/ai/factory.go`
```go
func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services
```

### `thepress_bot_go/internal/infra/ai/modelslab.go`
```go
type ModelsLabProvider struct
type ModelsLabProvider struct
func NewModelsLabProvider(apiKey string) *ModelsLabProvider
func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services
func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error)
```

### `thepress_bot_go/internal/infra/ai/nvidia.go`
```go
type NvidiaProvider struct
type NvidiaProvider struct
func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider
func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error)
func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services
func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error)
func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services
func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface{}) (string, error)
func (n *NvidiaProvider) Close()
```

### `thepress_bot_go/internal/infra/api/server.go`
```go
type Server struct
type Server struct
func NewServer(onStart, onStop func(), repo *repository
func (s *Server) SetBotRunning(running bool)
func (s *Server) handleGetQueueItem(c *fiber.Ctx) error
func (s *Server) handleUpdateQueueItem(c *fiber.Ctx) error
func (s *Server) handlePublishItem(c *fiber.Ctx) error
func (s *Server) handleGetAnalytics(c *fiber.Ctx) error
func (s *Server) handleGetQueue(c *fiber.Ctx) error
func (s *Server) handleDeleteItem(c *fiber.Ctx) error
func (s *Server) handleClearQueue(c *fiber.Ctx) error
func (s *Server) handleStatus(c *fiber.Ctx) error
func (s *Server) handleToggle(c *fiber.Ctx) error
func (s *Server) handleGetSettings(c *fiber.Ctx) error
func (s *Server) handlePostSettings(c *fiber.Ctx) error
func (s *Server) Listen(addr string) error
```

### `thepress_bot_go/internal/infra/database/sqlite.go`
```go
func NewSQLiteDB(dbPath string) *sqlx
```

### `thepress_bot_go/internal/infra/factory.go`
```go
type DefaultProviderFactory struct
type DefaultProviderFactory struct
func NewDefaultProviderFactory() *DefaultProviderFactory
func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services
func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services
func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error)
```

### `thepress_bot_go/internal/infra/publisher/linker.go`
```go
type InternalLinker struct
type InternalLinker struct
func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker
func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string
```

### `thepress_bot_go/internal/infra/publisher/wordpress.go`
```go
type WPClient struct
type WPClient struct
func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient
func (wp *WPClient) doRequest(req *http.Request) (*http
func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error)
func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error)
func (wp *WPClient) ProcessInlineImages(html string) (string, error)
func (wp *WPClient) Publish(article *models.Article, catID int) (string, error)
```

### `thepress_bot_go/internal/infra/repository/sqlite_article_repo.go`
```go
type SQLiteArticleRepository struct
type SQLiteArticleRepository struct
func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository
func (r *SQLiteArticleRepository) Save(ctx context.Context, a *models.Article) error
func (r *SQLiteArticleRepository) Update(ctx context.Context, a *models.Article) error
func (r *SQLiteArticleRepository) GetUnprocessed(ctx context.Context, limit int) ([]models
func (r *SQLiteArticleRepository) GetPending(ctx context.Context, limit int) ([]models
func (r *SQLiteArticleRepository) GetFailed(ctx context.Context, limit int) ([]models
func (r *SQLiteArticleRepository) Exists(ctx context.Context, url string) (bool, error)
func (r *SQLiteArticleRepository) GetByID(ctx context.Context, id int64) (*models
func (r *SQLiteArticleRepository) GetOneRewrittenByCategory(ctx context.Context, catID int) (*models
func (r *SQLiteArticleRepository) GetRelated(ctx context.Context, id int64, limit int) ([]models
func (r *SQLiteArticleRepository) GetStats(ctx context.Context) (published, pending, failed int, err error)
func (r *SQLiteArticleRepository) Delete(ctx context.Context, id int64) error
func (r *SQLiteArticleRepository) ClearQueue(ctx context.Context) error
```

### `thepress_bot_go/internal/infra/scraper/client.go`
```go
type StealthClient struct
type StealthClient struct
func GetProxyURL() *url
func NewStealthClient() *StealthClient
func (s *StealthClient) Get(url string) (string, error)
```

### `thepress_bot_go/internal/infra/scraper/rss.go`
```go
func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error)
```

### `thepress_bot_go/internal/infra/scraper/scraper_test.go`
```go
func TestURLValidation(t *testing.T)
```

### `thepress_bot_go/internal/infra/scraper/stealth.go`
```go
func NewStealthBrowser() (*rod.Browser, error)
func PreparePage(b *rod.Browser) *rod
```

### `thepress_bot_go/internal/infra/scraper/universal.go`
```go
type UniversalScraper struct
type UniversalScraper struct
func NewUniversalScraper(b *rod.Browser) *UniversalScraper
func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error)
```

### `thepress_bot_go/internal/infra/scraper/wrapper.go`
```go
type Wrapper struct
type Wrapper struct
func NewWrapper() (services.ScraperService, error)
func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error)
func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error)
func (w *Wrapper) Close()
```

### `thepress_bot_go/internal/infra/utils/browser.go`
```go
func GetRandomUserAgent() string
func OpenBrowser(url string) error
```

### `thepress_bot_go/internal/infra/utils/downloader.go`
```go
func isSafeURL(rawURL string) error
func getSafeClient() *http
func ToBase64(data []byte) string
func DownloadFileToBytes(url string) ([]byte, error)
func DownloadFileToPath(url, path string) error
```

### `thepress_bot_go/internal/infra/utils/logger.go`
```go
type LogHub struct
type wsEvent struct
type LogHub struct
type wsEvent struct
func (h *LogHub) Register() chan string
func (h *LogHub) Unregister(ch chan string)
func BroadcastEvent(eventType string, data interface{})
func BroadcastLog(format string, v ...interface{})
```

### `thepress_bot_go/internal/infra/utils/sanitizer.go`
```go
func SanitizeHTML(html string) string
func CleanJSON(raw string) string
```

### `thepress_bot_go/internal/usecase/article_usecase.go`
```go
type ProviderFactory interface
type ArticleUseCase struct
type ProviderFactory interface
type ArticleUseCase struct
func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase
func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int
func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config)
func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider)
func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article)
func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int
```

### `thepress_bot_go/internal/usecase/article_usecase_test.go`
```go
func TestExecutePublishCycle_EmptyTopics(t *testing.T)
func TestContextTimeout(t *testing.T)
```
