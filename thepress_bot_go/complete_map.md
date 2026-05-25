# Complete Architecture Map

## Directory Tree
```
./bot_architecture_map.md
./cmd/bot/main.go
./complete_map.md
./extract_map.sh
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

## SQLite Schema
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

## Go Types and Functions
```go
--- ./cmd/bot/main.go ---
type BotRunner struct {
func NewBotRunner(uc *usecase.ArticleUseCase) *BotRunner {
func (r *BotRunner) SetServer(s *api.Server) {
func (r *BotRunner) Start() {
func (r *BotRunner) Stop() {
func main() {
func (r *BotRunner) runScrapeLoop(ctx context.Context) {
func (r *BotRunner) runAILoop(ctx context.Context) {
func (r *BotRunner) runPublishLoop(ctx context.Context) {

--- ./internal/config/config.go ---
type Config struct {
type Topic struct {
func InitDB(db *sqlx.DB) {
func Load() error {
func loadFromSQLiteLocked() error {
func Save(cfg Config) error {
func Get() Config {
func saveConfigToSQLiteLocked(cfg Config) error {

--- ./internal/domain/models/article.go ---
type Article struct {

--- ./internal/domain/models/feed.go ---
type Feed struct {

--- ./internal/domain/repository/interfaces.go ---
type ArticleRepository interface {
type FeedRepository interface {

--- ./internal/domain/services/ai_interface.go ---
type AIResult struct {
type AIProvider interface {

--- ./internal/domain/services/interfaces.go ---
type Publisher interface {
type Linker interface {
type ScraperService interface {

--- ./internal/infra/ai/factory.go ---
func NewProvider(ctx context.Context, tool, apiKey, sysPrompt string) (services.AIProvider, error) {

--- ./internal/infra/ai/modelslab.go ---
type ModelsLabProvider struct {
func NewModelsLabProvider(apiKey string) *ModelsLabProvider {
func (m *ModelsLabProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
func (m *ModelsLabProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {

--- ./internal/infra/ai/nvidia.go ---
type NvidiaProvider struct {
func NewNvidiaProvider(apiKey, sysPrompt string) *NvidiaProvider {
func (n *NvidiaProvider) ProcessImage(ctx context.Context, imageBytes []byte, prompt string) ([]byte, error) {
func (n *NvidiaProvider) ProcessArticle(ctx context.Context, title, content string) (*services.AIResult, error) {
func (n *NvidiaProvider) runSimpleCompletion(ctx context.Context, url, model, prompt string) (string, error) {
func (n *NvidiaProvider) tryModel(ctx context.Context, url, model, prompt string) (*services.AIResult, error) {
func (n *NvidiaProvider) executeRequest(ctx context.Context, url string, bodyData interface{}) (string, error) {
func (n *NvidiaProvider) Close() {}

--- ./internal/infra/api/server.go ---
type Server struct {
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

--- ./internal/infra/database/sqlite.go ---
func NewSQLiteDB(dbPath string) *sqlx.DB {

--- ./internal/infra/factory.go ---
type DefaultProviderFactory struct{}
func NewDefaultProviderFactory() *DefaultProviderFactory {
func (f *DefaultProviderFactory) CreateAI(cfg config.Config) services.AIProvider {
func (f *DefaultProviderFactory) CreatePublisher(cfg config.Config) services.Publisher {
func (f *DefaultProviderFactory) CreateScraper() (services.ScraperService, error) {

--- ./internal/infra/publisher/linker.go ---
type InternalLinker struct {
func NewInternalLinker(repo repository.ArticleRepository) *InternalLinker {
func (l *InternalLinker) InjectLinks(ctx context.Context, articleID int64, htmlContent string) string {

--- ./internal/infra/publisher/wordpress.go ---
type WPClient struct {
func NewWPClient(url, user, pass string, ai services.AIProvider) *WPClient {
func (wp *WPClient) doRequest(req *http.Request) (*http.Response, error) {
func (wp *WPClient) UploadImageFromURL(imageURL, altText string) (int, error) {
func (wp *WPClient) UploadImageToMediaLibrary(imagePath, altText string) (int, string, error) {
func (wp *WPClient) ProcessInlineImages(html string) (string, error) {
func (wp *WPClient) Publish(article *models.Article, catID int) (string, error) {

--- ./internal/infra/repository/sqlite_article_repo.go ---
type SQLiteArticleRepository struct {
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

--- ./internal/infra/scraper/client.go ---
type StealthClient struct {
func GetProxyURL() *url.URL {
func NewStealthClient() *StealthClient {
func (s *StealthClient) Get(url string) (string, error) {

--- ./internal/infra/scraper/rss.go ---
func FetchRSSLinks(ctx context.Context, browser *rod.Browser, url string) ([]string, error) {

--- ./internal/infra/scraper/scraper_test.go ---
func TestURLValidation(t *testing.T) {

--- ./internal/infra/scraper/stealth.go ---
func NewStealthBrowser() (*rod.Browser, error) {
func PreparePage(b *rod.Browser) *rod.Page {

--- ./internal/infra/scraper/universal.go ---
type UniversalScraper struct {
func NewUniversalScraper(b *rod.Browser) *UniversalScraper {
func (s *UniversalScraper) Scrape(ctx context.Context, rawURL string) (string, string, string, error) {

--- ./internal/infra/scraper/wrapper.go ---
type Wrapper struct {
func NewWrapper() (services.ScraperService, error) {
func (w *Wrapper) FetchRSSLinks(ctx context.Context, url string) ([]string, error) {
func (w *Wrapper) ScrapeArticle(ctx context.Context, url string) (title string, content string, image string, err error) {
func (w *Wrapper) Close() {

--- ./internal/infra/utils/browser.go ---
func GetRandomUserAgent() string {
func OpenBrowser(url string) error {

--- ./internal/infra/utils/downloader.go ---
func isSafeURL(rawURL string) error {
func getSafeClient() *http.Client {
func ToBase64(data []byte) string {
func DownloadFileToBytes(url string) ([]byte, error) {
func DownloadFileToPath(url, path string) error {

--- ./internal/infra/utils/logger.go ---
type LogHub struct {
func (h *LogHub) Register() chan string {
func (h *LogHub) Unregister(ch chan string) {
type wsEvent struct {
func BroadcastEvent(eventType string, data interface{}) {
func BroadcastLog(format string, v ...interface{}) {

--- ./internal/infra/utils/sanitizer.go ---
func SanitizeHTML(html string) string {
func CleanJSON(raw string) string {

--- ./internal/usecase/article_usecase.go ---
type ProviderFactory interface {
type ArticleUseCase struct {
func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase {
func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int {
func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config) {
func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider) {
func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article) {
func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int {

--- ./internal/usecase/article_usecase_test.go ---
func TestExecutePublishCycle_EmptyTopics(t *testing.T) {
func TestContextTimeout(t *testing.T) {

```
