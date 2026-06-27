# ThePress Bot Ultimate - Complete Architecture Map

## Directory Structure
```
.
├── bot_architecture_map.md
├── bot_state.db
├── cmd
│   └── bot
│       └── main.go
├── complete_map.md
├── generate_map.sh
├── go.mod
├── go.sum
└── internal
    ├── config
    │   └── config.go
    ├── domain
    │   ├── models
    │   │   ├── article.go
    │   │   └── feed.go
    │   ├── repository
    │   │   └── interfaces.go
    │   └── services
    │       ├── ai_interface.go
    │       └── interfaces.go
    ├── infra
    │   ├── ai
    │   │   ├── factory.go
    │   │   ├── modelslab.go
    │   │   └── nvidia.go
    │   ├── api
    │   │   ├── server.go
    │   │   └── static
    │   │       ├── index.html
    │   │       ├── script.js
    │   │       ├── style.css
    │   │       ├── temp_image.jpg
    │   │       └── uploads
    │   │           ├── .gitkeep
    │   │           └── placeholder.txt
    │   ├── database
    │   │   └── sqlite.go
    │   ├── factory.go
    │   ├── publisher
    │   │   ├── linker.go
    │   │   └── wordpress.go
    │   ├── repository
    │   │   └── sqlite_article_repo.go
    │   ├── scraper
    │   │   ├── client.go
    │   │   ├── rss.go
    │   │   ├── scraper_test.go
    │   │   ├── stealth.go
    │   │   ├── universal.go
    │   │   └── wrapper.go
    │   └── utils
    │       ├── browser.go
    │       ├── downloader.go
    │       ├── logger.go
    │       └── sanitizer.go
    └── usecase
        ├── article_usecase.go
        └── article_usecase_test.go

20 directories, 40 files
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

## Go Types and Functions (Domain)
```go
// --- File: internal/domain/services/ai_interface.go ---
type AIResult struct
type AIProvider interface

// --- File: internal/domain/services/interfaces.go ---
type Publisher interface
type Linker interface
type ScraperService interface

// --- File: internal/domain/repository/interfaces.go ---
type ArticleRepository interface
type FeedRepository interface

// --- File: internal/domain/models/feed.go ---
type Feed struct

// --- File: internal/domain/models/article.go ---
type Article struct

```

## Go Types and Functions (Usecases)
```go
// --- File: internal/usecase/article_usecase.go ---
type ProviderFactory interface
type ArticleUseCase struct
func NewArticleUseCase(repo repository.ArticleRepository, linker services.Linker, factory ProviderFactory) *ArticleUseCase
func (u *ArticleUseCase) ExecuteScrapeCycle(ctx context.Context, cfg config.Config, startIndex int) int
func (u *ArticleUseCase) ExecuteAICycle(ctx context.Context, cfg config.Config)
func (u *ArticleUseCase) processWithAI(ctx context.Context, art *models.Article, aiProv services.AIProvider)
func (u *ArticleUseCase) PublishSingle(ctx context.Context, cfg config.Config, art *models.Article)
func (u *ArticleUseCase) ExecutePublishCycle(ctx context.Context, cfg config.Config, startIndex int) int

// --- File: internal/usecase/article_usecase_test.go ---
func TestExecutePublishCycle_EmptyTopics(t *testing.T)
func TestContextTimeout(t *testing.T)

```
