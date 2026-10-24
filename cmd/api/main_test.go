package main

import (
	"net/http"
	"net/http/httptest"
	"testing"
	"time"
)

func TestLoadConfigUsesDefaults(t *testing.T) {
	t.Parallel()

	cfg, err := loadConfig(env(nil))
	if err != nil {
		t.Fatalf("loadConfig: %v", err)
	}
	if cfg.Addr != ":8080" || cfg.ShutdownTimeout != 10*time.Second {
		t.Errorf("loadConfig() = %+v, quer :8080 e 10s", cfg)
	}
}

func TestLoadConfigReadsEnvironment(t *testing.T) {
	t.Parallel()

	cfg, err := loadConfig(env(map[string]string{
		"HTTP_ADDR":             "127.0.0.1:9000",
		"HTTP_SHUTDOWN_TIMEOUT": "3s",
	}))
	if err != nil {
		t.Fatalf("loadConfig: %v", err)
	}
	if cfg.Addr != "127.0.0.1:9000" || cfg.ShutdownTimeout != 3*time.Second {
		t.Errorf("loadConfig() = %+v, quer 127.0.0.1:9000 e 3s", cfg)
	}
}

func TestLoadConfigRejectsInvalidShutdownTimeout(t *testing.T) {
	t.Parallel()

	for _, value := range []string{"dez", "0s", "-1s"} {
		if _, err := loadConfig(env(map[string]string{"HTTP_SHUTDOWN_TIMEOUT": value})); err == nil {
			t.Errorf("HTTP_SHUTDOWN_TIMEOUT=%q deveria ser rejeitado", value)
		}
	}
}

func TestRouterServesHealth(t *testing.T) {
	t.Parallel()

	rec := httptest.NewRecorder()
	newRouter().ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/healthz", http.NoBody))

	if rec.Code != http.StatusOK {
		t.Errorf("GET /healthz = %d, quer 200", rec.Code)
	}
}

func env(values map[string]string) func(string) string {
	return func(key string) string { return values[key] }
}
