package agent

import "time"

type Profile struct {
	SoulMD       string    `json:"soulMd"`
	MemoryMD     string    `json:"memoryMd"`
	Model        string    `json:"model"`
	VersionCount int       `json:"versionCount"`
	UpdatedAt    time.Time `json:"updatedAt"`
}

type Version struct {
	ID           string    `json:"id"`
	Note         string    `json:"note"`
	SoulLength   int       `json:"soulLength"`
	MemoryLength int       `json:"memoryLength"`
	CreatedAt    time.Time `json:"createdAt"`
}

type VersionContent struct {
	ID        string
	SoulMD    string
	MemoryMD  string
	Note      string
	CreatedAt time.Time
}
