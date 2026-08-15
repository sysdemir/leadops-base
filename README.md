# LeadOps Base

> **Reliable business automation — not just connected nodes.**

LeadOps Base is a production-oriented **n8n + PostgreSQL automation foundation** built for workflows where lost leads, duplicate records, malformed input, and poor traceability can directly affect revenue.

Most automation demos prove only one thing:

```text
Form → CRM → Email
```

LeadOps focuses on the harder question:

> **What happens when real-world data is not perfect?**

---

## Why LeadOps?

Connecting applications is usually the easy part.

Reliable automation needs to handle situations such as:

* the same webhook arriving twice,
* malformed customer data,
* missing contact information,
* inconsistent payload structures,
* duplicate database records,
* rejected requests,
* and the need to understand exactly what happened later.

LeadOps was designed around those cases.

---

## Architecture

```text
Incoming Lead
      │
      ▼
Normalize
      │
      ▼
Validate
      │
      ├──── INVALID ───► Audit Trail ───► HTTP 400
      │
      ▼
Database-Level Deduplication
      │
      ▼
PostgreSQL
      │
      ▼
Audit Trail
      │
      ▼
Clean API Response
```

---

## Reliability Features

### Input Normalization

Different incoming payloads are converted into a predictable internal structure before business logic runs.

This makes the core reusable across different lead sources without rebuilding the reliability layer each time.

---

### Safe Validation

Malformed or incomplete requests are rejected safely.

Example:

```json
{
  "success": false,
  "status": "invalid",
  "errors": [
    "invalid email format"
  ]
}
```

Invalid requests receive a clean HTTP `400` response and are recorded in the audit history.

---

### Database-Level Duplicate Protection

Duplicate prevention does not depend only on workflow conditions.

PostgreSQL enforces uniqueness with:

```sql
UNIQUE (source, external_id)
```

and atomic conflict handling:

```sql
ON CONFLICT (source, external_id)
DO NOTHING
```

First request:

```json
{
  "success": true,
  "status": "created",
  "duplicate": false
}
```

Same lead again:

```json
{
  "success": true,
  "status": "duplicate",
  "duplicate": true
}
```

Only **one business record** is stored.

---

### Automatic Deduplication Keys

When the source provides an external lead ID, LeadOps uses it.

When no external ID is available, a deterministic key can be generated from contact information such as email or phone.

This allows the same core to work with systems that do not provide their own IDs.

---

### Execution Audit Trail

Business data and workflow history are intentionally separated.

`leadops_leads`

Stores accepted lead records.

`leadops_runs`

Stores each processing attempt:

```text
created
duplicate
invalid
```

This makes questions such as:

> "Did this lead arrive twice?"

or:

> "Why was this request rejected?"

much easier to investigate.

---

## Automated Reliability Tests

LeadOps includes an automated smoke-test suite.

```text
PASS  Valid lead                   HTTP=200 status=created
PASS  Duplicate lead               HTTP=200 status=duplicate
PASS  Invalid email                HTTP=400 status=invalid
PASS  Missing contact              HTTP=400 status=invalid
PASS  Generated dedupe key         HTTP=200 status=created

==============================
LeadOps Smoke Test
PASS: 5
FAIL: 0
==============================
```

**5 tests passed. 0 failed.**

The objective is not only to prove that the happy path works.

The objective is to prove that the system also behaves predictably when input is invalid or repeated.

---

## Fresh Installation Verified

The PostgreSQL schema was tested against a completely fresh PostgreSQL 16 instance.

Fresh initialization successfully created:

```text
leadops_leads
leadops_runs
```

Database-level uniqueness protection was also verified after initialization.

This helps ensure the system is reproducible instead of depending on one development machine.

---

## Tech Stack

* n8n
* PostgreSQL 16
* Docker
* REST / Webhooks
* JavaScript
* SQL
* Bash automated tests

---

## Adaptable Integrations

The LeadOps core can be adapted to workflows involving:

* HubSpot
* GoHighLevel
* Pipedrive
* Google Sheets
* Gmail
* Airtable
* Slack
* REST APIs
* website forms
* booking systems
* lead-generation platforms
* internal business systems

The integration layer changes.

**The reliability foundation stays the same.**

---

## Example Use Cases

### Lead Automation

```text
Website / Form
      ↓
Validation
      ↓
Duplicate Protection
      ↓
CRM / Database
      ↓
Sales Notification
```

### CRM Integration

```text
Webhook
   ↓
Normalize
   ↓
Validate
   ↓
Deduplicate
   ↓
CRM
```

### Google Workspace Automation

```text
Lead
 ↓
Google Sheets
 ↓
Gmail
 ↓
Audit Trail
```

### Existing Workflow Stabilization

```text
Existing Workflow
        ↓
Validation
        ↓
Duplicate Protection
        ↓
Logging
        ↓
Reliability Improvements
```

---

## Engineering Approach

I do not measure automation quality by how many nodes are on the canvas.

Before building, I ask:

1. What enters the workflow?
2. What information is required?
3. What can fail?
4. What must never happen twice?
5. What needs to be traceable?
6. What happens when input is invalid?
7. How will the workflow be tested before handover?

The goal is not simply:

> **"The workflow runs."**

The goal is:

> **"The workflow is understandable, testable, maintainable, and safe to operate."**

---

## Need a Similar Automation?

This foundation can be adapted for:

* lead automation,
* CRM integrations,
* API and webhook workflows,
* Google Sheets / Gmail automation,
* PostgreSQL-backed business processes,
* duplicate prevention,
* workflow troubleshooting,
* reliability improvements,
* reusable agency automation templates.

### Core principle

> **If an automation touches revenue, customer data, or daily operations, it should do more than simply work during the demo.**
