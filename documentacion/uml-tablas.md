# UML de la base de datos

Diagrama de las tablas funcionales de la aplicacion, basado en `db/schema.rb`.
Se puede visualizar en un visor compatible con Mermaid.

```mermaid
erDiagram
    CRYPTIC_TYPES {
        integer id PK
        string code UK
        string name
        integer points
        datetime created_at
        datetime updated_at
    }

    DIFFICULTIES {
        integer id PK
        string code UK
        string name
        decimal multiplier
        integer reference_seconds
        datetime created_at
        datetime updated_at
    }

    CRYPTICS {
        integer id PK
        string source_id UK
        text clue
        string enumeration
        string answer
        json definitions
        json indicators
        json material
        integer cryptic_type_id FK
        integer difficulty_id FK
        text hint
        text explanation
        string author
        boolean active
        boolean daily_eligible
        datetime created_at
        datetime updated_at
    }

    DAILY_CRYPTICS {
        integer id PK
        date day UK
        integer cryptic_id FK
        datetime created_at
        datetime updated_at
    }

    PLAYERS {
        integer id PK
        string name
        string token UK
        boolean blocked
        integer current_streak
        integer best_streak
        date last_played_on
        datetime created_at
        datetime updated_at
    }

    GAMES {
        integer id PK
        integer player_id FK
        integer cryptic_id FK
        string status
        datetime started_at
        datetime finished_at
        integer attempts_count
        integer hints_used
        integer duration_seconds
        integer points
        boolean daily
        datetime created_at
        datetime updated_at
    }

    USERS {
        integer id PK
        string email UK
        string password_digest
        string role
        boolean active
        datetime created_at
        datetime updated_at
    }

    SESSIONS {
        integer id PK
        integer user_id FK
        string ip_address
        string user_agent
        datetime created_at
        datetime updated_at
    }

    SYNCHRONIZATIONS {
        integer id PK
        integer user_id FK
        string version
        string status
        integer created_count
        integer updated_count
        integer deactivated_count
        integer rejected_count
        json rejections
        text error_message
        datetime created_at
        datetime updated_at
    }

    SETTINGS {
        integer id PK
        string source_url
        text welcome_text
        datetime leaderboard_reset_at
        datetime created_at
        datetime updated_at
    }

    CRYPTIC_TYPES ||--o{ CRYPTICS : "clasifica"
    DIFFICULTIES ||--o{ CRYPTICS : "determina dificultad"
    CRYPTICS ||--o{ DAILY_CRYPTICS : "se programa como"
    PLAYERS ||--o{ GAMES : "juega"
    CRYPTICS ||--o{ GAMES : "se resuelve en"
    USERS ||--o{ SESSIONS : "inicia"
    USERS o|--o{ SYNCHRONIZATIONS : "ejecuta"
```

## Restricciones y notas

- `CRYPTICS.source_id`, `CRYPTIC_TYPES.code`, `DIFFICULTIES.code`, `PLAYERS.token`,
  `USERS.email` y `DAILY_CRYPTICS.day` tienen índice unico.
- `PLAYERS.name` tiene indice unico sin distinguir mayusculas/minusculas.
- `GAMES` tiene una restriccion unica compuesta por `(player_id, cryptic_id)`.
- `SYNCHRONIZATIONS.user_id` es opcional; las demas claves foraneas del diagrama
  son obligatorias.
- Tambien pueden ser nulos: `CRYPTICS.hint`, `CRYPTICS.explanation`,
  `CRYPTICS.author`, `GAMES.started_at`, `GAMES.finished_at`,
  `GAMES.duration_seconds`, `PLAYERS.last_played_on`, `SESSIONS.ip_address`,
  `SESSIONS.user_agent`, `SETTINGS.welcome_text`,
  `SETTINGS.leaderboard_reset_at`, `SYNCHRONIZATIONS.version` y
  `SYNCHRONIZATIONS.error_message`.
- `SETTINGS` no tiene relaciones con otras tablas.
- Las tablas de Solid Cache, Solid Queue y Solid Cable estan definidas en
  esquemas auxiliares separados (`db/cache_schema.rb`, `db/queue_schema.rb` y
  `db/cable_schema.rb`); no forman parte del modelo funcional de la aplicacion.
