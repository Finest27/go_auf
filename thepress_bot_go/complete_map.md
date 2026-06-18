# ThePress Bot Ultimate - Ամբողջական Ճարտարապետական Քարտեզ (Complete Map)

## 1. Պանակների կառուցվածք (Directory Structure)
```text
./
    bot_architecture_map.md
    complete_map.md
    generate_map.py
    go.mod
    go.sum
    run_bot.bat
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
                    index.html
                    script.js
                    style.css
                    temp_image.jpg
                    uploads/
                        .gitkeep
                        placeholder.txt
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

## 2. Տվյալների Բազա (Database Schema - SQLite)
Հիմնական բազան `bot_ultimate.db`-ն է, և օգտագործվում է `modernc.org/sqlite`:
```sql
CREATE TABLE IF NOT EXISTS app_settings (
		id INTEGER PRIMARY KEY CHECK (id = 1),
		wp_url TEXT,
		wp_username TEXT,
		wp_app_password TEXT,
		ai_tool TEXT,
		nvidia_api_key TEXT,
		modelslab_api_key TEXT,
		min_article_len INTEGER,
		run_interval_hours INTEGER,
		run_interval_minutes INTEGER,
		publish_interval_minutes INTEGER,
		auto_publish BOOLEAN,
		system_prompt_nvidia TEXT,
		system_prompt_modelslab TEXT
	);

	CREATE TABLE IF NOT EXISTS rss_topics (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		name TEXT,
		wp_category_id INTEGER,
		rss_url TEXT UNIQUE
	);

	CREATE TABLE IF NOT EXISTS articles (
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
		category_id INTEGER,
		tags TEXT,
		image_alt TEXT,
		status TEXT,
		retry_count INTEGER DEFAULT 0,
		next_retry_at DATETIME,
		publish_date DATETIME,
		created_at DATETIME DEFAULT CURRENT_TIMESTAMP
	);

	CREATE INDEX IF NOT EXISTS idx_articles_status ON articles(status);
	CREATE INDEX IF NOT EXISTS idx_articles_source_url ON articles(source_url);
	CREATE INDEX IF NOT EXISTS idx_articles_created_at ON articles(created_at DESC);
```

## 3. Հիմնական Ֆայլեր և Ֆունկցիաներ (Key Files and Functions)

### `./internal/config/config.go`
- **Տիպ**: `type Config struct {`
- **Տիպ**: `type Topic struct {`
- **Ֆունկցիա**: `func InitDB(db *sqlx.DB) {`
- **Ֆունկցիա**: `func Load() error {`
- **Ֆունկցիա**: `func loadFromSQLiteLocked() error {`
- **Ֆունկցիա**: `func Save(cfg Config) error {`
- **Ֆունկցիա**: `func Get() Config {`
- **Ֆունկցիա**: `func saveConfigToSQLiteLocked(cfg Config) error {`

### `./internal/domain/services/ai_interface.go`
- **Տիպ**: `type AIResult struct {`
- **Տիպ**: `type AIProvider interface {`

### `./internal/domain/services/interfaces.go`
- **Տիպ**: `type Publisher interface {`
- **Տիպ**: `type Linker interface {`
- **Տիպ**: `type ScraperService interface {`

### `./internal/domain/repository/interfaces.go`
- **Տիպ**: `type ArticleRepository interface {`
- **Տիպ**: `type FeedRepository interface {`

### `./internal/domain/models/article.go`
- **Տիպ**: `type Article struct {`

### `./internal/domain/models/feed.go`
- **Տիպ**: `type Feed struct {`

### `./internal/infra/factory.go`
- **Տիպ**: `type DefaultProviderFactory struct{}`
- **Ֆունկցիա**: `func NewDefaultProviderFactory() *DefaultProviderFactory {`
- **Ֆունկցիա**: `func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services.AIProvider {`
- **Ֆունկցիա**: `func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services.Publisher {`
- **Ֆունկցիա**: `func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error) {`

### `./internal/infra/database/sqlite.go`
- **Ֆունկցիա**: `func NewSQLiteDB(dbPath string) *sqlx.DB {`

### `./internal/infra/repository/sqlite_article_repo.go`
- **Տիպ**: `type SQLiteArticleRepository struct {`
- **Ֆունկցիա**: `func NewSQLiteArticleRepository(db *sqlx.DB) *SQLiteArticleRepository {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) Save(ctx context.Context, a *models.Article) error {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) Update(ctx context.Context, a *models.Article) error {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetUnprocessed(ctx context.Context, limit int) ([]models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetPending(ctx context.Context, limit int) ([]models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetFailed(ctx context.Context, limit int) ([]models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) Exists(ctx context.Context, url string) (bool, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetByID(ctx context.Context, id int64) (*models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetOneRewrittenByCategory(ctx context.Context, catID int) (*models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetRelated(ctx context.Context, id int64, limit int) ([]models.Article, error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) GetStats(ctx context.Context) (published, pending, failed int, err error) {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) Delete(ctx context.Context, id int64) error {`
- **Ֆունկցիա**: `func (r *SQLiteArticleRepository) ClearQueue(ctx context.Context) error {`

### `./internal/infra/api/server.go`
- **Տիպ**: `type Server struct {`
- **Ֆունկցիա**: `func NewServer(onStart, onStop func(), repo *repository.SQLiteArticleRepository, uc *usecase.ArticleUseCase) *Server {`
- **Ֆունկցիա**: `func (s *Server) SetBotRunning(running bool) {`
- **Ֆունկցիա**: `func (s *Server) handleGetQueueItem(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleUpdateQueueItem(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handlePublishItem(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleGetAnalytics(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleGetQueue(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleDeleteItem(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleClearQueue(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleStatus(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleToggle(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handleGetSettings(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) handlePostSettings(c *fiber.Ctx) error {`
- **Ֆունկցիա**: `func (s *Server) Listen(addr string) error {`

### `./internal/infra/utils/browser.go`
- **Ֆունկցիա**: `func GetRandomUserAgent() string {`
- **Ֆունկցիա**: `func OpenBrowser(url string) error {`

### `./internal/infra/utils/downloader.go`
- **Ֆունկցիա**: `func isSafeURL(rawURL string) error {`
- **Ֆունկցիա**: `func getSafeClient() *http.Client {`
- **Ֆունկցիա**: `func ToBase64(data []byte) string {`
- **Ֆունկցիա**: `func DownloadFileToBytes(url string) ([]byte, error) {`
- **Ֆունկցիա**: `func DownloadFileToPath(url, path string) error {`

### `./internal/infra/utils/logger.go`
- **Տիպ**: `type LogHub struct {`
- **Ֆունկցիա**: `func (h *LogHub) Register() chan string {`
- **Ֆունկցիա**: `func (h *LogHub) Unregister(ch chan string) {`
- **Տիպ**: `type wsEvent struct {`
- **Ֆունկցիա**: `func BroadcastEvent(eventType string, data interface{}) {`
- **Ֆունկցիա**: `func BroadcastLog(format string, v ...interface{}) {`

### `./internal/infra/utils/sanitizer.go`
- **Ֆունկցիա**: `func SanitizeHTML(html string) string {`
- **Ֆունկցիա**: `func CleanJSON(raw string) string {`

### `./internal/infra/publisher/linker.go`
- **Տիպ**: `type InternalLinker struct {`
- **Ֆունկցիա**: `func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker {`
- **Ֆունկցիա**: `func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string {`

### `./internal/infra/publisher/wordpress.go`
- **Տիպ**: `type WPClient struct {`
- **Ֆունկցիա**: `func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient {`
- **Ֆունկցիա**: `func (wp *WPClient) doRequest(req *http.Request) (*http.Response, error) {`
- **Ֆունկցիա**: `func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error) {`
- **Ֆունկցիա**: `func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error) {`
- **Ֆունկցիա**: `func (wp *WPClient) ProcessInlineImages(html string) (string, error) {`
- **Ֆունկցիա**: `func (wp *WPClient) Publish(article *models.Article, catID int) (string, error) {`

### `./internal/infra/scraper/client.go`
- **Տիպ**: `type StealthClient struct {`
- **Ֆունկցիա**: `func GetProxyURL() *url.URL {`
- **Ֆունկցիա**: `func NewStealthClient() *StealthClient {`
- **Ֆունկցիա**: `func (s *StealthClient) Get(url string) (string, error) {`

### `./internal/infra/scraper/rss.go`
- **Ֆունկցիա**: `func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error) {`

### `./internal/infra/scraper/scraper_test.go`
- **Ֆունկցիա**: `func TestURLValidation(t *testing.T) {`

### `./internal/infra/scraper/stealth.go`
- **Ֆունկցիա**: `func NewStealthBrowser() (*rod.Browser, error) {`
- **Ֆունկցիա**: `func PreparePage(b *rod.Browser) *rod.Page {`

### `./internal/infra/scraper/universal.go`
- **Տիպ**: `type UniversalScraper struct {`
- **Ֆունկցիա**: `func NewUniversalScraper(b *rod.Browser) *UniversalScraper {`
- **Ֆունկցիա**: `func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error) {`

### `./internal/infra/scraper/wrapper.go`
- **Տիպ**: `type Wrapper struct {`
- **Ֆունկցիա**: `func NewWrapper() (services.ScraperService, error) {`
- **Ֆունկցիա**: `func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error) {`
- **Ֆունկցիա**: `func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error) {`
- **Ֆունկցիա**: `func (w *Wrapper) Close() {`

### `./internal/infra/ai/factory.go`
- **Ֆունկցիա**: `func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error) {`

### `./internal/infra/ai/modelslab.go`
- **Տիպ**: `type ModelsLabProvider struct {`
- **Ֆունկցիա**: `func NewModelsLabProvider(apiKey string) *ModelsLabProvider {`
- **Ֆունկցիա**: `func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {`
- **Ֆունկցիա**: `func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {`

### `./internal/infra/ai/nvidia.go`
- **Տիպ**: `type NvidiaProvider struct {`
- **Ֆունկցիա**: `func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error) {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services.AIResult, error) {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface{}) (string, error) {`
- **Ֆունկցիա**: `func (n *NvidiaProvider) Close() {}`

### `./internal/usecase/article_usecase.go`
- **Տիպ**: `type ProviderFactory interface {`
- **Տիպ**: `type ArticleUseCase struct {`
- **Ֆունկցիա**: `func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase {`
- **Ֆունկցիա**: `func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int {`
- **Ֆունկցիա**: `func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config) {`
- **Ֆունկցիա**: `func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider) {`
- **Ֆունկցիա**: `func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article) {`
- **Ֆունկցիա**: `func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int {`

### `./internal/usecase/article_usecase_test.go`
- **Ֆունկցիա**: `func TestExecutePublishCycle_EmptyTopics(t *testing.T) {`
- **Ֆունկցիա**: `func TestContextTimeout(t *testing.T) {`

### `./cmd/bot/main.go`
- **Տիպ**: `type BotRunner struct {`
- **Ֆունկցիա**: `func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner {`
- **Ֆունկցիա**: `func (r *BotRunner) SetServer(s *api.Server) {`
- **Ֆունկցիա**: `func (r *BotRunner) Start() {`
- **Ֆունկցիա**: `func (r *BotRunner) Stop() {`
- **Ֆունկցիա**: `func main() {`
- **Ֆունկցիա**: `func (r *BotRunner) runScrapeLoop(ctx context.Context) {`
- **Ֆունկցիա**: `func (r *BotRunner) runAILoop(ctx context.Context) {`
- **Ֆունկցիա**: `func (r *BotRunner) runPublishLoop(ctx context.Context) {`
