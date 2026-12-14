package user

import (
	"context"
	"time"
)

type Role string

const (
	RoleAdmin  Role = "admin"
	RoleMember Role = "member"
)

func (r Role) Valid() bool {
	return r == RoleAdmin || r == RoleMember
}

type Status string

const (
	StatusActive   Status = "active"
	StatusDisabled Status = "disabled"
)

func (s Status) Valid() bool {
	return s == StatusActive || s == StatusDisabled
}

type User struct {
	ID                 string     `json:"id"`
	OrgID              string     `json:"orgId"`
	Email              string     `json:"email"`
	Name               string     `json:"name"`
	PasswordHash       string     `json:"-"`
	Role               Role       `json:"role"`
	Status             Status     `json:"status"`
	MustChangePassword bool       `json:"mustChangePassword"`
	FailedLoginCount   int        `json:"-"`
	LockedUntil        *time.Time `json:"-"`
	LastLoginAt        *time.Time `json:"lastLoginAt"`
	CreatedAt          time.Time  `json:"createdAt"`
	UpdatedAt          time.Time  `json:"updatedAt"`
}

type actorKey struct{}

func WithActor(ctx context.Context, actor User) context.Context {
	return context.WithValue(ctx, actorKey{}, actor)
}

func Actor(ctx context.Context) (User, bool) {
	actor, ok := ctx.Value(actorKey{}).(User)
	return actor, ok
}
