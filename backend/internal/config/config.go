package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

// Config berisi seluruh konfigurasi runtime yang dibaca dari environment.
type Config struct {
	Env            string
	HTTPAddr       string
	DatabaseURL    string
	MigrateOnStart bool

	JWTSecret       string
	AccessTokenTTL  time.Duration
	RefreshTokenTTL time.Duration

	// Bootstrap admin hanya dibuat saat tabel users masih kosong.
	BootstrapAdminEmail    string
	BootstrapAdminPassword string

	S3Endpoint  string
	S3Bucket    string
	S3AccessKey string
	S3SecretKey string

	LLMBaseURL       string
	LLMAPIKey        string
	LLMModel         string
	LLMContextWindow int
	LLMMaxOutput     int
}

// Load membaca konfigurasi dan memvalidasi nilai wajib.
func Load() (*Config, error) {
	cfg := &Config{
		Env:             getString("APP_ENV", "development"),
		HTTPAddr:        getString("HTTP_ADDR", ":8080"),
		DatabaseURL:     os.Getenv("DATABASE_URL"),
		MigrateOnStart:  getBool("MIGRATE_ON_START", true),
		JWTSecret:       getString("JWT_SECRET", "dev-secret-change-me"),
		AccessTokenTTL:  getDuration("ACCESS_TTL", 15*time.Minute),
		RefreshTokenTTL: getDuration("REFRESH_TTL", 30*24*time.Hour),

		BootstrapAdminEmail:    strings.TrimSpace(os.Getenv("BOOTSTRAP_ADMIN_EMAIL")),
		BootstrapAdminPassword: os.Getenv("BOOTSTRAP_ADMIN_PASSWORD"),
		S3Endpoint:             os.Getenv("S3_ENDPOINT"),
		S3Bucket:               getString("S3_BUCKET", "privis"),
		S3AccessKey:            os.Getenv("S3_ACCESS_KEY"),
		S3SecretKey:            os.Getenv("S3_SECRET_KEY"),
		LLMBaseURL:             os.Getenv("LLM_BASE_URL"),
		LLMAPIKey:              os.Getenv("LLM_API_KEY"),
		LLMModel:               getString("LLM_MODEL", "deepseek-v4.1-flash"),
		LLMContextWindow:       getInt("LLM_CONTEXT_WINDOW", 131072),
		LLMMaxOutput:           getInt("LLM_MAX_OUTPUT", 8192),
	}

	if cfg.DatabaseURL == "" {
		return nil, fmt.Errorf("DATABASE_URL wajib diisi")
	}
	if cfg.Env == "production" && cfg.JWTSecret == "dev-secret-change-me" {
		return nil, fmt.Errorf("JWT_SECRET wajib diganti saat APP_ENV=production")
	}
	if cfg.Env == "production" && cfg.BootstrapAdminPassword == "Admin12345678" {
		return nil, fmt.Errorf("BOOTSTRAP_ADMIN_PASSWORD default tidak boleh dipakai di production")
	}

	if (cfg.BootstrapAdminEmail == "") != (cfg.BootstrapAdminPassword == "") {
		return nil, fmt.Errorf("BOOTSTRAP_ADMIN_EMAIL dan BOOTSTRAP_ADMIN_PASSWORD harus diisi bersamaan")
	}
	if cfg.BootstrapAdminPassword != "" && len(cfg.BootstrapAdminPassword) < 10 {
		return nil, fmt.Errorf("BOOTSTRAP_ADMIN_PASSWORD minimal 10 karakter")
	}

	return cfg, nil
}

func (c *Config) IsDevelopment() bool {
	return c.Env == "development"
}

func getString(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

func getBool(key string, fallback bool) bool {
	value := os.Getenv(key)
	if value == "" {
		return fallback
	}
	parsed, err := strconv.ParseBool(value)
	if err != nil {
		return fallback
	}
	return parsed
}

func getInt(key string, fallback int) int {
	value := os.Getenv(key)
	if value == "" {
		return fallback
	}
	parsed, err := strconv.Atoi(value)
	if err != nil {
		return fallback
	}
	return parsed
}

func getDuration(key string, fallback time.Duration) time.Duration {
	value := os.Getenv(key)
	if value == "" {
		return fallback
	}
	parsed, err := time.ParseDuration(value)
	if err != nil {
		return fallback
	}
	return parsed
}
