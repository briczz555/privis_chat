package auth

import (
	"testing"
	"time"

	"github.com/briczz/privis_chat/backend/internal/user"
)

func testUser() user.User {
	return user.User{
		ID:    "11111111-1111-1111-1111-111111111111",
		OrgID: "22222222-2222-2222-2222-222222222222",
		Role:  user.RoleAdmin,
	}
}

func TestAccessTokenRoundTrip(t *testing.T) {
	manager := NewTokenManager("secret-test", time.Minute, time.Hour)

	raw, expiresIn, err := manager.NewAccessToken(testUser())
	if err != nil {
		t.Fatalf("buat token: %v", err)
	}
	if expiresIn <= 0 {
		t.Fatalf("expiresIn harus positif, dapat %d", expiresIn)
	}

	claims, err := manager.ParseAccessToken(raw)
	if err != nil {
		t.Fatalf("parse token: %v", err)
	}
	if claims.Subject != testUser().ID {
		t.Fatalf("subject = %q", claims.Subject)
	}
	if claims.OrgID != testUser().OrgID {
		t.Fatalf("org = %q", claims.OrgID)
	}
	if claims.Role != string(user.RoleAdmin) {
		t.Fatalf("role = %q", claims.Role)
	}
}

func TestAccessTokenExpired(t *testing.T) {
	manager := NewTokenManager("secret-test", -time.Minute, time.Hour)

	raw, _, err := manager.NewAccessToken(testUser())
	if err != nil {
		t.Fatalf("buat token: %v", err)
	}

	if _, err := manager.ParseAccessToken(raw); err == nil {
		t.Fatal("token kedaluwarsa harus ditolak")
	}
}

func TestAccessTokenSecretBerbeda(t *testing.T) {
	first := NewTokenManager("secret-satu", time.Minute, time.Hour)
	second := NewTokenManager("secret-dua", time.Minute, time.Hour)

	raw, _, err := first.NewAccessToken(testUser())
	if err != nil {
		t.Fatalf("buat token: %v", err)
	}

	if _, err := second.ParseAccessToken(raw); err == nil {
		t.Fatal("token dengan secret berbeda harus ditolak")
	}
}

func TestRefreshTokenHashStabil(t *testing.T) {
	raw, hash, err := NewRefreshToken()
	if err != nil {
		t.Fatalf("buat refresh token: %v", err)
	}
	if raw == "" || hash == "" {
		t.Fatal("token dan hash tidak boleh kosong")
	}
	if HashRefreshToken(raw) != hash {
		t.Fatal("hash refresh token harus deterministik")
	}
	if raw == hash {
		t.Fatal("token mentah tidak boleh sama dengan hash")
	}
}
