# Complete Codebase Map
Generated at: Fri Jun 26 04:25:27 UTC 2026

## Directory Tree
```
thepress_bot_go/
├── bot.exe
├── bot.exe~
├── bot_architecture_map.md
├── bot_state.db
├── bot_ultimate.db
├── bot_ultimate.db-shm
├── bot_ultimate.db-wal
├── cmd/
│   └── bot/
│       └── main.go
├── go.mod
├── go.sum
├── internal/
│   ├── config/
│   │   └── config.go
│   ├── domain/
│   │   ├── models/
│   │   │   ├── article.go
│   │   │   └── feed.go
│   │   ├── repository/
│   │   │   └── interfaces.go
│   │   └── services/
│   │       ├── ai_interface.go
│   │       └── interfaces.go
│   ├── infra/
│   │   ├── ai/
│   │   │   ├── factory.go
│   │   │   ├── modelslab.go
│   │   │   └── nvidia.go
│   │   ├── api/
│   │   │   ├── server.go
│   │   │   └── static/
│   │   │       ├── index.html
│   │   │       ├── script.js
│   │   │       ├── style.css
│   │   │       ├── temp_image.jpg
│   │   │       └── uploads/
│   │   │           └── placeholder.txt
│   │   ├── database/
│   │   │   └── sqlite.go
│   │   ├── factory.go
│   │   ├── publisher/
│   │   │   ├── linker.go
│   │   │   └── wordpress.go
│   │   ├── repository/
│   │   │   └── sqlite_article_repo.go
│   │   ├── scraper/
│   │   │   ├── client.go
│   │   │   ├── rss.go
│   │   │   ├── scraper_test.go
│   │   │   ├── stealth.go
│   │   │   ├── universal.go
│   │   │   └── wrapper.go
│   │   └── utils/
│   │       ├── browser.go
│   │       ├── downloader.go
│   │       ├── logger.go
│   │       └── sanitizer.go
│   └── usecase/
│       ├── article_usecase.go
│       └── article_usecase_test.go
├── run_bot.bat
└── test_build.exe

20 directories, 44 files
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

## Interfaces and Types
```go
thepress_bot_go/internal/domain/services/ai_interface.go:17:type AIProvider interface {
thepress_bot_go/internal/domain/services/interfaces.go:8:type Publisher interface {
thepress_bot_go/internal/domain/services/interfaces.go:12:type Linker interface {
thepress_bot_go/internal/domain/services/interfaces.go:17:type ScraperService interface {
thepress_bot_go/internal/domain/repository/interfaces.go:8:type ArticleRepository interface {
thepress_bot_go/internal/domain/repository/interfaces.go:23:type FeedRepository interface {
thepress_bot_go/internal/usecase/article_usecase.go:14:type ProviderFactory interface {
thepress_bot_go/internal/config/config.go:12:type Config struct {
thepress_bot_go/internal/config/config.go:39:type Topic struct {
thepress_bot_go/internal/config/config.go:93:	type flatSettings struct {
thepress_bot_go/internal/domain/services/ai_interface.go:7:type AIResult struct {
thepress_bot_go/internal/domain/models/feed.go:7:type Feed struct {
thepress_bot_go/internal/domain/models/article.go:8:type Article struct {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:11:type SQLiteArticleRepository struct {
thepress_bot_go/internal/infra/api/server.go:26:type Server struct {
thepress_bot_go/internal/infra/utils/logger.go:11:type LogHub struct {
thepress_bot_go/internal/infra/utils/logger.go:35:type wsEvent struct {
thepress_bot_go/internal/infra/publisher/wordpress.go:24:type WPClient struct {
thepress_bot_go/internal/infra/publisher/wordpress.go:151:	type uploadResult struct {
thepress_bot_go/internal/infra/publisher/linker.go:11:type InternalLinker struct {
thepress_bot_go/internal/infra/scraper/wrapper.go:11:type Wrapper struct {
thepress_bot_go/internal/infra/scraper/universal.go:15:type UniversalScraper struct {
thepress_bot_go/internal/infra/scraper/client.go:18:type StealthClient struct {
thepress_bot_go/internal/infra/ai/nvidia.go:16:type NvidiaProvider struct {
thepress_bot_go/internal/infra/ai/modelslab.go:15:type ModelsLabProvider struct {
thepress_bot_go/internal/usecase/article_usecase.go:20:type ArticleUseCase struct {
thepress_bot_go/cmd/bot/main.go:23:type BotRunner struct {
```

## Functions
```go
thepress_bot_go/internal/config/config.go:51:func InitDB(db *sqlx.DB) {
thepress_bot_go/internal/config/config.go:57:func Load() error {
thepress_bot_go/internal/config/config.go:92:func loadFromSQLiteLocked() error {
thepress_bot_go/internal/config/config.go:138:func Save(cfg Config) error {
thepress_bot_go/internal/config/config.go:164:func Get() Config {
thepress_bot_go/internal/config/config.go:170:func saveConfigToSQLiteLocked(cfg Config) error {
thepress_bot_go/internal/infra/database/sqlite.go:9:func NewSQLiteDB(dbPath string) *sqlx.DB {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:16:func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:20:func (r *SQLiteArticleRepository) Save(ctx context.Context, a *models.Article) error {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:41:func (r *SQLiteArticleRepository) Update(ctx context.Context, a *models.Article) error {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:58:func (r *SQLiteArticleRepository) GetUnprocessed(ctx context.Context, limit int) ([]models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:66:func (r *SQLiteArticleRepository) GetPending(ctx context.Context, limit int) ([]models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:74:func (r *SQLiteArticleRepository) GetFailed(ctx context.Context, limit int) ([]models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:85:func (r *SQLiteArticleRepository) Exists(ctx context.Context, url string) (bool, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:93:func (r *SQLiteArticleRepository) GetByID(ctx context.Context, id int64) (*models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:101:func (r *SQLiteArticleRepository) GetOneRewrittenByCategory(ctx context.Context, catID int) (*models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:112:func (r *SQLiteArticleRepository) GetRelated(ctx context.Context, id int64, limit int) ([]models.Article, error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:120:func (r *SQLiteArticleRepository) GetStats(ctx context.Context) (published, pending, failed int, err error) {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:131:func (r *SQLiteArticleRepository) Delete(ctx context.Context, id int64) error {
thepress_bot_go/internal/infra/repository/sqlite_article_repo.go:143:func (r *SQLiteArticleRepository) ClearQueue(ctx context.Context) error {
thepress_bot_go/internal/infra/api/server.go:36:func NewServer(onStart, onStop func(), repo *repository.SQLiteArticleRepository, uc *usecase.ArticleUseCase) *Server {
thepress_bot_go/internal/infra/api/server.go:104:func (s *Server) SetBotRunning(running bool) {
thepress_bot_go/internal/infra/api/server.go:110:func (s *Server) handleGetQueueItem(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:123:func (s *Server) handleUpdateQueueItem(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:162:func (s *Server) handlePublishItem(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:185:func (s *Server) handleGetAnalytics(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:197:func (s *Server) handleGetQueue(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:205:func (s *Server) handleDeleteItem(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:219:func (s *Server) handleClearQueue(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:227:func (s *Server) handleStatus(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:233:func (s *Server) handleToggle(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:247:func (s *Server) handleGetSettings(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:254:func (s *Server) handlePostSettings(c *fiber.Ctx) error {
thepress_bot_go/internal/infra/api/server.go:268:func (s *Server) Listen(addr string) error {
thepress_bot_go/internal/infra/utils/browser.go:17:func GetRandomUserAgent() string {
thepress_bot_go/internal/infra/utils/browser.go:21:func OpenBrowser(url string) error {
thepress_bot_go/internal/infra/utils/logger.go:20:func (h *LogHub) Register() chan string {
thepress_bot_go/internal/infra/utils/logger.go:28:func (h *LogHub) Unregister(ch chan string) {
thepress_bot_go/internal/infra/utils/logger.go:42:func BroadcastEvent(eventType string, data interface{}) {
thepress_bot_go/internal/infra/utils/logger.go:66:func BroadcastLog(format string, v ...interface{}) {
thepress_bot_go/internal/infra/utils/sanitizer.go:10:func SanitizeHTML(html string) string {
thepress_bot_go/internal/infra/utils/sanitizer.go:22:func CleanJSON(raw string) string {
thepress_bot_go/internal/infra/utils/downloader.go:14:func isSafeURL(rawURL string) error {
thepress_bot_go/internal/infra/utils/downloader.go:35:func getSafeClient() *http.Client {
thepress_bot_go/internal/infra/utils/downloader.go:50:func ToBase64(data []byte) string {
thepress_bot_go/internal/infra/utils/downloader.go:54:func DownloadFileToBytes(url string) ([]byte, error) {
thepress_bot_go/internal/infra/utils/downloader.go:73:func DownloadFileToPath(url, path string) error {
thepress_bot_go/internal/infra/publisher/wordpress.go:32:func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient {
thepress_bot_go/internal/infra/publisher/wordpress.go:42:func (wp *WPClient) doRequest(req *http.Request) (*http.Response, error) {
thepress_bot_go/internal/infra/publisher/wordpress.go:48:func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error) {
thepress_bot_go/internal/infra/publisher/wordpress.go:90:func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error) {
thepress_bot_go/internal/infra/publisher/wordpress.go:145:func (wp *WPClient) ProcessInlineImages(html string) (string, error) {
thepress_bot_go/internal/infra/publisher/wordpress.go:194:func (wp *WPClient) Publish(article *models.Article, catID int) (string, error) {
thepress_bot_go/internal/infra/publisher/linker.go:15:func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker {
thepress_bot_go/internal/infra/publisher/linker.go:19:func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string {
thepress_bot_go/internal/infra/scraper/wrapper.go:16:func NewWrapper() (services.ScraperService, error) {
thepress_bot_go/internal/infra/scraper/wrapper.go:27:func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error) {
thepress_bot_go/internal/infra/scraper/wrapper.go:31:func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error) {
thepress_bot_go/internal/infra/scraper/wrapper.go:35:func (w *Wrapper) Close() {
thepress_bot_go/internal/infra/scraper/universal.go:19:func NewUniversalScraper(b *rod.Browser) *UniversalScraper {
thepress_bot_go/internal/infra/scraper/universal.go:23:func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error) {
thepress_bot_go/internal/infra/scraper/client.go:24:func GetProxyURL() *url.URL {
thepress_bot_go/internal/infra/scraper/client.go:37:func NewStealthClient() *StealthClient {
thepress_bot_go/internal/infra/scraper/client.go:76:func (s *StealthClient) Get(url string) (string, error) {
thepress_bot_go/internal/infra/scraper/rss.go:14:func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error) {
thepress_bot_go/internal/infra/scraper/scraper_test.go:7:func TestURLValidation(t *testing.T) {
thepress_bot_go/internal/infra/scraper/stealth.go:13:func NewStealthBrowser() (*rod.Browser, error) {
thepress_bot_go/internal/infra/scraper/stealth.go:31:func PreparePage(b *rod.Browser) *rod.Page {
thepress_bot_go/internal/infra/ai/nvidia.go:24:func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider {
thepress_bot_go/internal/infra/ai/nvidia.go:38:func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {
thepress_bot_go/internal/infra/ai/nvidia.go:75:func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
thepress_bot_go/internal/infra/ai/nvidia.go:121:func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error) {
thepress_bot_go/internal/infra/ai/nvidia.go:133:func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services.AIResult, error) {
thepress_bot_go/internal/infra/ai/nvidia.go:155:func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface{}) (string, error) {
thepress_bot_go/internal/infra/ai/nvidia.go:188:func (n *NvidiaProvider) Close() {}
thepress_bot_go/internal/infra/ai/modelslab.go:20:func NewModelsLabProvider(apiKey string) *ModelsLabProvider {
thepress_bot_go/internal/infra/ai/modelslab.go:27:func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
thepress_bot_go/internal/infra/ai/modelslab.go:31:func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {
thepress_bot_go/internal/infra/ai/factory.go:8:func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error) {
thepress_bot_go/internal/infra/factory.go:13:func NewDefaultProviderFactory() *DefaultProviderFactory {
thepress_bot_go/internal/infra/factory.go:17:func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services.AIProvider {
thepress_bot_go/internal/infra/factory.go:24:func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services.Publisher {
thepress_bot_go/internal/infra/factory.go:34:func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error) {
thepress_bot_go/internal/usecase/article_usecase.go:26:func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase {
thepress_bot_go/internal/usecase/article_usecase.go:34:func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int {
thepress_bot_go/internal/usecase/article_usecase.go:133:func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config) {
thepress_bot_go/internal/usecase/article_usecase.go:153:func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider) {
thepress_bot_go/internal/usecase/article_usecase.go:185:func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article) {
thepress_bot_go/internal/usecase/article_usecase.go:209:func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int {
thepress_bot_go/internal/usecase/article_usecase_test.go:12:func TestExecutePublishCycle_EmptyTopics(t *testing.T) {
thepress_bot_go/internal/usecase/article_usecase_test.go:32:func TestContextTimeout(t *testing.T) {
thepress_bot_go/cmd/bot/main.go:31:func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner {
thepress_bot_go/cmd/bot/main.go:35:func (r *BotRunner) SetServer(s *api.Server) {
thepress_bot_go/cmd/bot/main.go:39:func (r *BotRunner) Start() {
thepress_bot_go/cmd/bot/main.go:61:func (r *BotRunner) Stop() {
thepress_bot_go/cmd/bot/main.go:78:func main() {
thepress_bot_go/cmd/bot/main.go:134:func (r *BotRunner) runScrapeLoop(ctx context.Context) {
thepress_bot_go/cmd/bot/main.go:164:func (r *BotRunner) runAILoop(ctx context.Context) {
thepress_bot_go/cmd/bot/main.go:188:func (r *BotRunner) runPublishLoop(ctx context.Context) {
```
