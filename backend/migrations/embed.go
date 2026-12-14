package migrations

import "embed"

// FS berisi seluruh file migrasi SQL yang ikut di-embed ke binary.
//
//go:embed *.sql
var FS embed.FS
