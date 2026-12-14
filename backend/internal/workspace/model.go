package workspace

import "time"

type Kind string

const (
	KindPersonal Kind = "personal"
	KindProject  Kind = "project"
)

type Role string

const (
	RoleOwner  Role = "owner"
	RoleAdmin  Role = "admin"
	RoleEditor Role = "editor"
	RoleViewer Role = "viewer"
)

func (r Role) Valid() bool {
	return r == RoleOwner || r == RoleAdmin || r == RoleEditor || r == RoleViewer
}

func (r Role) CanManageMembers() bool {
	return r == RoleOwner || r == RoleAdmin
}

func (r Role) CanEditContent() bool {
	return r == RoleOwner || r == RoleAdmin || r == RoleEditor
}

type Workspace struct {
	ID           string     `json:"id"`
	OrgID        string     `json:"orgId"`
	Kind         Kind       `json:"kind"`
	Name         string     `json:"name"`
	Slug         string     `json:"slug"`
	OwnerID      string     `json:"ownerId"`
	Instructions string     `json:"instructions"`
	Role         Role       `json:"role"`
	MemberCount  int        `json:"memberCount"`
	ArchivedAt   *time.Time `json:"archivedAt"`
	CreatedAt    time.Time  `json:"createdAt"`
	UpdatedAt    time.Time  `json:"updatedAt"`
}

type Member struct {
	UserID   string    `json:"userId"`
	Name     string    `json:"name"`
	Email    string    `json:"email"`
	Role     Role      `json:"role"`
	JoinedAt time.Time `json:"joinedAt"`
}
