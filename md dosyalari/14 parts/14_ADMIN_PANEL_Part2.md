
# Lokasyon Engineering Handbook
# 14_ADMIN_PANEL.md
## PART 2 — User & Business Moderation

Document:
  Name: 14_ADMIN_PANEL
  Version: 1.0
  Part: 2
  Status: Approved

# 9. User Management

Administrators can:

- Search users
- View profiles
- View reports
- Suspend accounts
- Restore accounts

User deletion is never immediate.

Soft-delete policy is mandatory.

---

# 10. Business Management

Actions

- Approve applications
- Reject applications
- Suspend businesses
- Restore businesses
- Review campaigns

Every action generates an audit log.

---

# 11. Report Workflow

Report Created
↓
Pending
↓
Assigned
↓
Investigated
↓
Resolved
↓
Archived

Every state transition is timestamped.

---

# 12. Moderation Actions

Supported

- Warning
- Content Removal
- Temporary Suspension
- Permanent Suspension
- Business Suspension
- Campaign Removal

Reason codes are mandatory.

---

# 13. Firestore Collections

reports/

report_comments/

moderation_actions/

user_suspensions/

business_suspensions/

---

# 14. Repository Contract

AdminRepository

Methods

getReports()

assignReport()

resolveReport()

suspendUser()

restoreUser()

approveBusiness()

rejectBusiness()

---

# 15. Riverpod Providers

adminDashboardProvider

reportQueueProvider

moderationProvider

businessApprovalProvider

auditLogProvider

---

# 16. Acceptance Criteria

✓ Moderation workflow documented

✓ User management defined

✓ Business management defined

✓ Repository contracts approved

END OF PART 2
