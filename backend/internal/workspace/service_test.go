package workspace

import (
	"strings"
	"testing"
)

func TestMakeSlug(t *testing.T) {
	slug := makeSlug("Proyek Alpha & Beta!")

	if !strings.HasPrefix(slug, "proyek-alpha-beta-") {
		t.Fatalf("slug tidak sesuai: %q", slug)
	}
	if strings.Contains(slug, " ") || strings.Contains(slug, "&") {
		t.Fatalf("slug mengandung karakter tidak valid: %q", slug)
	}
	if len(slug) > 80 {
		t.Fatalf("slug terlalu panjang: %d", len(slug))
	}
}

func TestMakeSlugNamaKosong(t *testing.T) {
	slug := makeSlug("!!!")

	if !strings.HasPrefix(slug, "workspace-") {
		t.Fatalf("slug fallback tidak sesuai: %q", slug)
	}
}

func TestNormalizeName(t *testing.T) {
	if _, err := normalizeName("   "); err == nil {
		t.Fatal("nama kosong harus ditolak")
	}
	if name, err := normalizeName("  Proyek Satu  "); err != nil || name != "Proyek Satu" {
		t.Fatalf("trim nama gagal: %q, %v", name, err)
	}
}
