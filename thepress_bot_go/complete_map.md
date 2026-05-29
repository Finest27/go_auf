# Բոտի Ամբողջական Քարտեզ (Complete Bot Architecture Map)

## Ֆայլերի և պանակների կառուցվածք (Directory Tree)
```text
.
./bot.exe
./bot.exe~
./bot_architecture_map.md
./bot_state.db
./bot_ultimate.db
./bot_ultimate.db-shm
./bot_ultimate.db-wal
./cmd
./cmd/bot
./cmd/bot/main.go
./complete_map.md
./generate_map.sh
./go.mod
./go.sum
./internal
./internal/config
./internal/config/config.go
./internal/domain
./internal/domain/models
./internal/domain/models/article.go
./internal/domain/models/feed.go
./internal/domain/repository
./internal/domain/repository/interfaces.go
./internal/domain/services
./internal/domain/services/ai_interface.go
./internal/domain/services/interfaces.go
./internal/infra
./internal/infra/ai
./internal/infra/ai/factory.go
./internal/infra/ai/modelslab.go
./internal/infra/ai/nvidia.go
./internal/infra/api
./internal/infra/api/server.go
./internal/infra/api/static
./internal/infra/api/static/index.html
./internal/infra/api/static/script.js
./internal/infra/api/static/style.css
./internal/infra/api/static/temp_image.jpg
./internal/infra/api/static/uploads
./internal/infra/api/static/uploads/placeholder.txt
./internal/infra/database
./internal/infra/database/sqlite.go
./internal/infra/factory.go
./internal/infra/publisher
./internal/infra/publisher/linker.go
./internal/infra/publisher/wordpress.go
./internal/infra/repository
./internal/infra/repository/sqlite_article_repo.go
./internal/infra/scraper
./internal/infra/scraper/client.go
./internal/infra/scraper/rss.go
./internal/infra/scraper/scraper_test.go
./internal/infra/scraper/stealth.go
./internal/infra/scraper/universal.go
./internal/infra/scraper/wrapper.go
./internal/infra/utils
./internal/infra/utils/browser.go
./internal/infra/utils/downloader.go
./internal/infra/utils/logger.go
./internal/infra/utils/sanitizer.go
./internal/usecase
./internal/usecase/article_usecase.go
./internal/usecase/article_usecase_test.go
./run_bot.bat
./test_build.exe
```

## Տվյալների բազայի կառուցվածք (Database Schema)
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

## Go Տիպեր և Ֆունկցիաներ (Go Types and Functions)
### ./cmd/bot/main.go
```go
package main
type BotRunner struct {
	mu         sync.Mutex
	cancelFunc context.CancelFunc
	ctx        context.Context
	useCase    *usecase.ArticleUseCase
	server     *api.Server
}
func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner {
func (r *BotRunner) SetServer(s *api.Server) {
func (r *BotRunner) Start() {
func (r *BotRunner) Stop() {
func main() {
func (r *BotRunner) runScrapeLoop(ctx context.Context) {
func (r *BotRunner) runAILoop(ctx context.Context) {
func (r *BotRunner) runPublishLoop(ctx context.Context) {
```

### ./internal/config/config.go
```go
type Config struct {
	WordPress struct {
		URL         string `json:"url" db:"wp_url"`
		Username    string `json:"username" db:"wp_username"`
		AppPassword string `json:"app_password" db:"wp_app_password"`
	} `json:"wordpress"`
	AI struct {
		Tool         string `json:"tool" db:"ai_tool"`
		NvidiaAPIKey string `json:"nvidia_api_key" db:"nvidia_api_key"`
		ModelsLabKey string `json:"modelslab_api_key" db:"modelslab_api_key"`
	} `json:"ai"`
	Advanced struct {
		MinArticleLen int `json:"min_article_len" db:"min_article_len"`
	} `json:"advanced"`
	Bot struct {
		RunIntervalHours       int  `json:"run_interval_hours" db:"run_interval_hours"`
		RunIntervalMinutes     int  `json:"run_interval_minutes" db:"run_interval_minutes"`
		PublishIntervalMinutes int  `json:"publish_interval_minutes" db:"publish_interval_minutes"`
		AutoPublish            bool `json:"auto_publish" db:"auto_publish"`
	} `json:"bot"`
	Topics  []Topic `json:"topics"`
	Prompts struct {
		SystemPromptNvidia    string `json:"system_prompt_nvidia" db:"system_prompt_nvidia"`
		SystemPromptModelsLab string `json:"system_prompt_modelslab" db:"system_prompt_modelslab"`
	} `json:"prompts"`
}
type Topic struct {
	Name         string `json:"name" db:"name"`
	WPCategoryID int    `json:"wp_category_id" db:"wp_category_id"`
	RSSURL       string `json:"rss_url" db:"rss_url"`
}
func InitDB(db *sqlx.DB) {
func Load() error {
func loadFromSQLiteLocked() error {
func Save(cfg Config) error {
func Get() Config {
func saveConfigToSQLiteLocked(cfg Config) error {
```

### ./internal/domain/models/article.go
```go
package models
type Article struct {
	ID               int64          `db:"id" json:"id"`
	SourceURL        string         `db:"source_url" json:"source_url"`
	Title            string         `db:"title" json:"title"`
	Content          string         `db:"content" json:"content"`
	RewrittenContent sql.NullString `db:"rewritten_content" json:"rewritten_content"`
	ImageURL         sql.NullString `db:"image_url" json:"image_url"`
	MetaDescription  sql.NullString `db:"meta_description" json:"meta_description"`
	FocusKeywords    sql.NullString `db:"focus_keywords" json:"focus_keywords"`
	Slug             sql.NullString `db:"slug" json:"slug"`
	Category         sql.NullString `db:"category" json:"category"`
	CategoryID       sql.NullInt64  `db:"category_id" json:"category_id"`
	Tags             sql.NullString `db:"tags" json:"tags"`
	ImageAlt         sql.NullString `db:"image_alt" json:"image_alt"`
	Status           string         `db:"status" json:"status"`
	RetryCount       int            `db:"retry_count" json:"retry_count"`
	NextRetryAt      sql.NullTime   `db:"next_retry_at" json:"next_retry_at"`
	PublishDate      sql.NullTime   `db:"publish_date" json:"publish_date"`
	CreatedAt        time.Time      `db:"created_at" json:"created_at"`
}
```

### ./internal/domain/models/feed.go
```go
package models
type Feed struct {
	ID        int64
	URL       string
	Name      string
	LastCheck sql.NullTime
	Active    bool
}
```

### ./internal/domain/repository/interfaces.go
```go
package repository
type ArticleRepository interface {
	Save(ctx context.Context, article *models.Article) error
	Update(ctx context.Context, article *models.Article) error
	GetByID(ctx context.Context, id int64) (*models.Article, error)
	GetUnprocessed(ctx context.Context, limit int) ([]models.Article, error)
	GetPending(ctx context.Context, limit int) ([]models.Article, error)
	GetFailed(ctx context.Context, limit int) ([]models.Article, error)
	GetOneRewrittenByCategory(ctx context.Context, catID int) (*models.Article, error)
	Exists(ctx context.Context, url string) (bool, error)
	GetRelated(ctx context.Context, articleID int64, limit int) ([]models.Article, error)
	GetStats(ctx context.Context) (published, pending, failed int, err error)
	Delete(ctx context.Context, id int64) error
	ClearQueue(ctx context.Context) error
}
type FeedRepository interface {
	Add(ctx context.Context, feed *models.Feed) error
	GetAllActive(ctx context.Context) ([]models.Feed, error)
	UpdateLastCheck(ctx context.Context, id int64) error
}
```

### ./internal/domain/services/ai_interface.go
```go
package services
type AIResult struct {
	RewrittenContent string `json:"rewritten"`
	MetaDescription  string `json:"description"`
	FocusKeywords    string `json:"keywords"`
	Slug             string `json:"slug"`
	Category         string `json:"category"`
	Tags             string `json:"tags"`
	ImageAlt         string `json:"image_alt"`
}
type AIProvider interface {
	ProcessArticle(ctx context.Context, title, content string) (*AIResult, error)
	ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error)
}
```

### ./internal/domain/services/interfaces.go
```go
package services
type Publisher interface {
	Publish(article *models.Article, catID int) (string, error)
}
type Linker interface {
	InjectLinks(ctx context.Context, excludeID int64, htmlContent string) string
}
type ScraperService interface {
	FetchRSSLinks(ctx context.Context, url string) ([]string, error)
	ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error)
	Close()
}
```

### ./internal/infra/ai/factory.go
```go
func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error) {
```

### ./internal/infra/ai/modelslab.go
```go
package ai
type ModelsLabProvider struct {
	APIKey string
	Client *http.Client
}
func NewModelsLabProvider(apiKey string) *ModelsLabProvider {
func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {
```

### ./internal/infra/ai/nvidia.go
```go
package ai
type NvidiaProvider struct {
	APIKey       string
	SystemPrompt string
	TextModels   []string
	ImageModel   string
	Client       *http.Client
}
func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider {
func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {
func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error) {
func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services.AIResult, error) {
func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface{}) (string, error) {
func (n *NvidiaProvider) Close() {}
```

### ./internal/infra/api/server.go
```go
package api
type Server struct {
	app          *fiber.App
	isBotRunning bool
	mu           sync.Mutex
	onStart      func()
	onStop       func()
	articleRepo  *repository.SQLiteArticleRepository
	useCase      *usecase.ArticleUseCase
}
func NewServer(onStart, onStop func(), repo *repository.SQLiteArticleRepository, uc *usecase.ArticleUseCase) *Server {
func (s *Server) SetBotRunning(running bool) {
func (s *Server) handleGetQueueItem(c *fiber.Ctx) error {
func (s *Server) handleUpdateQueueItem(c *fiber.Ctx) error {
func (s *Server) handlePublishItem(c *fiber.Ctx) error {
func (s *Server) handleGetAnalytics(c *fiber.Ctx) error {
func (s *Server) handleGetQueue(c *fiber.Ctx) error {
func (s *Server) handleDeleteItem(c *fiber.Ctx) error {
func (s *Server) handleClearQueue(c *fiber.Ctx) error {
func (s *Server) handleStatus(c *fiber.Ctx) error {
func (s *Server) handleToggle(c *fiber.Ctx) error {
func (s *Server) handleGetSettings(c *fiber.Ctx) error {
func (s *Server) handlePostSettings(c *fiber.Ctx) error {
func (s *Server) Listen(addr string) error {
```

### ./internal/infra/database/sqlite.go
```go
func NewSQLiteDB(dbPath string) *sqlx.DB {
```

### ./internal/infra/factory.go
```go
package infra
func NewDefaultProviderFactory() *DefaultProviderFactory {
func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services.AIProvider {
func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services.Publisher {
func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error) {
```

### ./internal/infra/publisher/linker.go
```go
package publisher
type InternalLinker struct {
	repo repository.ArticleRepository
}
func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker {
func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string {
```

### ./internal/infra/publisher/wordpress.go
```go
package publisher
type WPClient struct {
	BaseURL  string
	Username string
	Password string
	Client   *http.Client
	AI       services.AIProvider
}
func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient {
func (wp *WPClient) doRequest(req *http.Request) (*http.Response, error) {
func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error) {
func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error) {
func (wp *WPClient) ProcessInlineImages(html string) (string, error) {
func (wp *WPClient) Publish(article *models.Article, catID int) (string, error) {
```

### ./internal/infra/repository/sqlite_article_repo.go
```go
package repository
type SQLiteArticleRepository struct {
	db *sqlx.DB
	mu sync.RWMutex // Use RWMutex for better concurrency
}
func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository {
func (r *SQLiteArticleRepository) Save(ctx context.Context, a *models.Article) error {
func (r *SQLiteArticleRepository) Update(ctx context.Context, a *models.Article) error {
func (r *SQLiteArticleRepository) GetUnprocessed(ctx context.Context, limit int) ([]models.Article, error) {
func (r *SQLiteArticleRepository) GetPending(ctx context.Context, limit int) ([]models.Article, error) {
func (r *SQLiteArticleRepository) GetFailed(ctx context.Context, limit int) ([]models.Article, error) {
func (r *SQLiteArticleRepository) Exists(ctx context.Context, url string) (bool, error) {
func (r *SQLiteArticleRepository) GetByID(ctx context.Context, id int64) (*models.Article, error) {
func (r *SQLiteArticleRepository) GetOneRewrittenByCategory(ctx context.Context, catID int) (*models.Article, error) {
func (r *SQLiteArticleRepository) GetRelated(ctx context.Context, id int64, limit int) ([]models.Article, error) {
func (r *SQLiteArticleRepository) GetStats(ctx context.Context) (published, pending, failed int, err error) {
func (r *SQLiteArticleRepository) Delete(ctx context.Context, id int64) error {
func (r *SQLiteArticleRepository) ClearQueue(ctx context.Context) error {
```

### ./internal/infra/scraper/client.go
```go
type StealthClient struct {
	client *http.Client
}
func GetProxyURL() *url.URL {
func NewStealthClient() *StealthClient {
func (s *StealthClient) Get(url string) (string, error) {
```

### ./internal/infra/scraper/rss.go
```go
package scraper
func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error) {
```

### ./internal/infra/scraper/scraper_test.go
```go
package scraper
func TestURLValidation(t *testing.T) {
```

### ./internal/infra/scraper/stealth.go
```go
func NewStealthBrowser() (*rod.Browser, error) {
func PreparePage(b *rod.Browser) *rod.Page {
```

### ./internal/infra/scraper/universal.go
```go
package scraper
type UniversalScraper struct {
	browser *rod.Browser
}
func NewUniversalScraper(b *rod.Browser) *UniversalScraper {
func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error) {
```

### ./internal/infra/scraper/wrapper.go
```go
package scraper
type Wrapper struct {
	browser *rod.Browser
	univ    *UniversalScraper
}
func NewWrapper() (services.ScraperService, error) {
func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error) {
func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error) {
func (w *Wrapper) Close() {
```

### ./internal/infra/utils/browser.go
```go
func GetRandomUserAgent() string {
func OpenBrowser(url string) error {
```

### ./internal/infra/utils/downloader.go
```go
package utils
func isSafeURL(rawURL string) error {
func getSafeClient() *http.Client {
func ToBase64(data []byte) string {
func DownloadFileToBytes(url string) ([]byte, error) {
func DownloadFileToPath(url, path string) error {
```

### ./internal/infra/utils/logger.go
```go
package utils
type LogHub struct {
	mu      sync.Mutex
	clients map[chan string]bool
}
func (h *LogHub) Register() chan string {
func (h *LogHub) Unregister(ch chan string) {
type wsEvent struct {
	Type      string      `json:"type"`
	Message   string      `json:"message,omitempty"`
	Timestamp string      `json:"timestamp"`
	Data      interface{} `json:"data,omitempty"`
}
func BroadcastEvent(eventType string, data interface{}) {
func BroadcastLog(format string, v ...interface{}) {
```

### ./internal/infra/utils/sanitizer.go
```go
func SanitizeHTML(html string) string {
func CleanJSON(raw string) string {
```

### ./internal/usecase/article_usecase.go
```go
package usecase
type ProviderFactory interface {
	CreateAI(cfg config.Config) services.AIProvider
	CreatePublisher(cfg config.Config) services.Publisher
	CreateScraper() (services.ScraperService, error)
}
type ArticleUseCase struct {
	repo    repository.ArticleRepository
	linker  services.Linker
	factory ProviderFactory
}
func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase {
func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int {
func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config) {
func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider) {
func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article) {
func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int {
```

### ./internal/usecase/article_usecase_test.go
```go
package usecase
func TestExecutePublishCycle_EmptyTopics(t *testing.T) {
func TestContextTimeout(t *testing.T) {
```
