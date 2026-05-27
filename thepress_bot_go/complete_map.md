# ThePress Bot Ultimate - Architecture Map

## Directory Structure
```
.
├── bot_architecture_map.md
├── cmd
│   └── bot
│       └── main.go
├── complete_map.md
├── extract_map.sh
├── go.mod
├── go.sum
├── internal
│   ├── config
│   │   └── config.go
│   ├── domain
│   │   ├── models
│   │   │   ├── article.go
│   │   │   └── feed.go
│   │   ├── repository
│   │   │   └── interfaces.go
│   │   └── services
│   │       ├── ai_interface.go
│   │       └── interfaces.go
│   ├── infra
│   │   ├── ai
│   │   │   ├── factory.go
│   │   │   ├── modelslab.go
│   │   │   └── nvidia.go
│   │   ├── api
│   │   │   ├── server.go
│   │   │   └── static
│   │   │       ├── index.html
│   │   │       ├── script.js
│   │   │       ├── style.css
│   │   │       ├── temp_image.jpg
│   │   │       └── uploads
│   │   │           ├── .gitkeep
│   │   │           └── placeholder.txt
│   │   ├── database
│   │   │   └── sqlite.go
│   │   ├── factory.go
│   │   ├── publisher
│   │   │   ├── linker.go
│   │   │   └── wordpress.go
│   │   ├── repository
│   │   │   └── sqlite_article_repo.go
│   │   ├── scraper
│   │   │   ├── client.go
│   │   │   ├── rss.go
│   │   │   ├── scraper_test.go
│   │   │   ├── stealth.go
│   │   │   ├── universal.go
│   │   │   └── wrapper.go
│   │   └── utils
│   │       ├── browser.go
│   │       ├── downloader.go
│   │       ├── logger.go
│   │       └── sanitizer.go
│   └── usecase
│       ├── article_usecase.go
│       └── article_usecase_test.go
└── run_bot.bat

20 directories, 40 files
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

## Code Interfaces & Types
### ./cmd/bot/main.go
```go
type BotRunner struct {
func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner {
```

### ./internal/config/config.go
```go
type Config struct {
type Topic struct {
func InitDB(db *sqlx.DB) {
func Load() error {
func Save(cfg Config) error {
func Get() Config {
```

### ./internal/domain/models/article.go
```go
type Article struct {
```

### ./internal/domain/models/feed.go
```go
type Feed struct {
```

### ./internal/domain/repository/interfaces.go
```go
type ArticleRepository interface {
type FeedRepository interface {
```

### ./internal/domain/services/ai_interface.go
```go
type AIResult struct {
type AIProvider interface {
```

### ./internal/domain/services/interfaces.go
```go
type Publisher interface {
type Linker interface {
type ScraperService interface {
```

### ./internal/infra/ai/factory.go
```go
func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error) {
```

### ./internal/infra/ai/modelslab.go
```go
type ModelsLabProvider struct {
func NewModelsLabProvider(apiKey string) *ModelsLabProvider {
```

### ./internal/infra/ai/nvidia.go
```go
type NvidiaProvider struct {
func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider {
```

### ./internal/infra/api/server.go
```go
type Server struct {
func NewServer(onStart, onStop func(), repo *repository.SQLiteArticleRepository, uc *usecase.ArticleUseCase) *Server {
```

### ./internal/infra/database/sqlite.go
```go
func NewSQLiteDB(dbPath string) *sqlx.DB {
```

### ./internal/infra/factory.go
```go
type DefaultProviderFactory struct{}
func NewDefaultProviderFactory() *DefaultProviderFactory {
```

### ./internal/infra/publisher/linker.go
```go
type InternalLinker struct {
func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker {
```

### ./internal/infra/publisher/wordpress.go
```go
type WPClient struct {
func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient {
```

### ./internal/infra/repository/sqlite_article_repo.go
```go
type SQLiteArticleRepository struct {
func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository {
```

### ./internal/infra/scraper/client.go
```go
type StealthClient struct {
func GetProxyURL() *url.URL {
func NewStealthClient() *StealthClient {
```

### ./internal/infra/scraper/rss.go
```go
func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error) {
```

### ./internal/infra/scraper/scraper_test.go
```go
func TestURLValidation(t *testing.T) {
```

### ./internal/infra/scraper/stealth.go
```go
func NewStealthBrowser() (*rod.Browser, error) {
func PreparePage(b *rod.Browser) *rod.Page {
```

### ./internal/infra/scraper/universal.go
```go
type UniversalScraper struct {
func NewUniversalScraper(b *rod.Browser) *UniversalScraper {
```

### ./internal/infra/scraper/wrapper.go
```go
type Wrapper struct {
func NewWrapper() (services.ScraperService, error) {
```

### ./internal/infra/utils/browser.go
```go
func GetRandomUserAgent() string {
func OpenBrowser(url string) error {
```

### ./internal/infra/utils/downloader.go
```go
func ToBase64(data []byte) string {
func DownloadFileToBytes(url string) ([]byte, error) {
func DownloadFileToPath(url, path string) error {
```

### ./internal/infra/utils/logger.go
```go
type LogHub struct {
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
type ProviderFactory interface {
type ArticleUseCase struct {
func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase {
```

### ./internal/usecase/article_usecase_test.go
```go
func TestExecutePublishCycle_EmptyTopics(t *testing.T) {
func TestContextTimeout(t *testing.T) {
```
