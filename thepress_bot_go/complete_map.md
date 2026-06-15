# ThePressUSA Auto-Journalist Bot - Complete Map

## 1. Directory Tree
```text
thepress_bot_go/
    bot_ultimate.db-wal
    test_build.exe
    run_bot.bat
    bot_ultimate.db
    go.sum
    complete_map.md
    bot_ultimate.db-shm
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

## 2. Database Schema (`bot_ultimate.db`)
```sql
CREATE TABLE feeds (
		id INTEGER PRIMARY KEY AUTOINCREMENT,
		url TEXT UNIQUE,
		name TEXT,
		last_check DATETIME,
		active BOOLEAN DEFAULT 1
	);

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

## 3. Go Types and Functions

### internal/config/config.go (package config)

**Structs:**
- Config
- Topic
- flatSettings
**Functions/Methods:**
- InitDB
- Load
- loadFromSQLiteLocked
- Save
- Get
- saveConfigToSQLiteLocked

### internal/domain/services/ai_interface.go (package services)

**Structs:**
- AIResult
**Interfaces:**
- AIProvider

### internal/domain/services/interfaces.go (package services)

**Interfaces:**
- Publisher
- Linker
- ScraperService

### internal/domain/repository/interfaces.go (package repository)

**Interfaces:**
- ArticleRepository
- FeedRepository

### internal/domain/models/feed.go (package models)

**Structs:**
- Feed

### internal/domain/models/article.go (package models)

**Structs:**
- Article

### internal/infra/factory.go (package infra)

**Structs:**
- DefaultProviderFactory
**Functions/Methods:**
- NewDefaultProviderFactory
- CreateAI
- CreatePublisher
- CreateScraper

### internal/infra/database/sqlite.go (package database)

**Functions/Methods:**
- NewSQLiteDB

### internal/infra/repository/sqlite_article_repo.go (package repository)

**Structs:**
- SQLiteArticleRepository
**Functions/Methods:**
- NewSQLiteArticleRepository
- Save
- Update
- GetUnprocessed
- GetPending
- GetFailed
- Exists
- GetByID
- GetOneRewrittenByCategory
- GetRelated
- GetStats
- Delete
- ClearQueue

### internal/infra/api/server.go (package api)

**Structs:**
- Server
**Functions/Methods:**
- NewServer
- SetBotRunning
- handleGetQueueItem
- handleUpdateQueueItem
- handlePublishItem
- handleGetAnalytics
- handleGetQueue
- handleDeleteItem
- handleClearQueue
- handleStatus
- handleToggle
- handleGetSettings
- handlePostSettings
- Listen

### internal/infra/utils/browser.go (package utils)

**Functions/Methods:**
- GetRandomUserAgent
- OpenBrowser

### internal/infra/utils/logger.go (package utils)

**Structs:**
- LogHub
- wsEvent
**Functions/Methods:**
- Register
- Unregister
- BroadcastEvent
- BroadcastLog

### internal/infra/utils/sanitizer.go (package utils)

**Functions/Methods:**
- SanitizeHTML
- CleanJSON

### internal/infra/utils/downloader.go (package utils)

**Functions/Methods:**
- isSafeURL
- getSafeClient
- ToBase64
- DownloadFileToBytes
- DownloadFileToPath

### internal/infra/publisher/wordpress.go (package publisher)

**Structs:**
- WPClient
- uploadResult
**Functions/Methods:**
- NewWPClient
- doRequest
- UploadImageFromURL
- UploadImageToMediaLibrary
- ProcessInlineImages
- Publish

### internal/infra/publisher/linker.go (package publisher)

**Structs:**
- InternalLinker
**Functions/Methods:**
- NewInternalLinker
- InjectLinks

### internal/infra/scraper/wrapper.go (package scraper)

**Structs:**
- Wrapper
**Functions/Methods:**
- NewWrapper
- FetchRSSLinks
- ScrapeArticle
- Close

### internal/infra/scraper/universal.go (package scraper)

**Structs:**
- UniversalScraper
**Functions/Methods:**
- NewUniversalScraper
- Scrape

### internal/infra/scraper/client.go (package scraper)

**Structs:**
- StealthClient
**Functions/Methods:**
- GetProxyURL
- NewStealthClient
- Get

### internal/infra/scraper/rss.go (package scraper)

**Functions/Methods:**
- FetchRSSLinks

### internal/infra/scraper/scraper_test.go (package scraper)

**Functions/Methods:**
- TestURLValidation

### internal/infra/scraper/stealth.go (package scraper)

**Functions/Methods:**
- NewStealthBrowser
- PreparePage

### internal/infra/ai/nvidia.go (package ai)

**Structs:**
- NvidiaProvider
**Functions/Methods:**
- NewNvidiaProvider
- ProcessImage
- ProcessArticle
- runSimpleCompletion
- tryModel
- executeRequest
- Close

### internal/infra/ai/modelslab.go (package ai)

**Structs:**
- ModelsLabProvider
**Functions/Methods:**
- NewModelsLabProvider
- ProcessArticle
- ProcessImage

### internal/infra/ai/factory.go (package ai)

**Functions/Methods:**
- NewProvider

### internal/usecase/article_usecase.go (package usecase)

**Structs:**
- ArticleUseCase
**Interfaces:**
- ProviderFactory
**Functions/Methods:**
- NewArticleUseCase
- ExecuteScrapeCycle
- ExecuteAICycle
- processWithAI
- PublishSingle
- ExecutePublishCycle

### internal/usecase/article_usecase_test.go (package usecase)

**Functions/Methods:**
- TestExecutePublishCycle_EmptyTopics
- TestContextTimeout

### cmd/bot/main.go (package main)

**Structs:**
- BotRunner
**Functions/Methods:**
- NewBotRunner
- SetServer
- Start
- Stop
- main
- runScrapeLoop
- runAILoop
- runPublishLoop
