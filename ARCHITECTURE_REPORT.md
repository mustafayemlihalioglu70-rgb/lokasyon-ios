# Lokasyon — Sprint 9 Architecture Report

## Design Guidelines & Architectural Boundaries
The Event System adheres fully to Clean Architecture principles combined with Feature-First packaging and the locked Lokasyon v1.0 architecture.

```mermaid
graph TD
    UI[Presentation Screens] -->|Riverpod Notifiers| Repo[EventRepositoryImpl]
    Repo -->|Local Read/Write| LocalCache[(Isar Caches)]
    Repo -->|Remote Read/Write| RemoteDB[(Cloud Firestore)]
```

### 1. Layers Division
- **Domain Layer**: Clean interfaces and models (`Event`, `EventParticipant`, `EventComment`) independent of database providers.
- **Data Layer**:
  - DTO Models map incoming objects and calculate geohashes automatically.
  - local caching leverages Isar collections.
  - remote database reads/writes run on Cloud Firestore with transactional operations (e.g. participant joining capacity check).
- **Presentation Layer**: Riverpod state management. Notifiers watch connectivity and isolate database operations.

### 2. Location-first GPS-verification
- Enforces accuracy and performs 3 retry attempts to collect the best GPS coordinates.
- Detects mock location usage and flags metadata without locking interaction.
