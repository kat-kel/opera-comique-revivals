# Spec

## Vocabulary

- Theme: A story or theme that several Works may share, i.e. Richard the Lionheart. A Theme is not a WEMI entity; it groups Works (e.g. different operas adapting the same story) without merging them.
- Work: An opera as an abstract creation, i.e. Sedaine and Grétry's _Richard Cœur-de-lion_. A Work belongs to one or more Themes. Expressions that keep the same genre and language remain the same Work; a new setting of the same Theme (a different libretto or music) is a new Work.
- Expression: A realization of a Work, i.e. Grétry's _Richard Cœur-de-lion_ and Adam's reorchestration of it
- Manifestation: Performance of an expression
- Item: A materialisation, i.e. a copy of the score of Adam's reorchestration
- BNF: Bibliothèque nationale de France
- Charlton: David Charlton's anthology of opéras-comiques, in which each one (each work) has a unique ID.

## Database model

A static DuckDB database, built from the 2022 dissertation CSV, the BNF and the MEI-XML headers. Only a selection of attributes is shown.

```mermaid
erDiagram
    WORK {
        varchar charlton_id PK "or prefixed fallback id"
        varchar title
    }
    WORK ||--|{ EXPRESSION : isVersionOf
    EXPRESSION {
        varchar version_id PK
        varchar charlton_id FK "ref(Work.charlton_id)"
        varchar title
        date creation_date
        integer n_acts
        boolean has_ballet
        boolean has_borrowed_music
        varchar expression_type FK
    }

    EXPRESSION ||--o| EXPRESSION_DEPENDENCY : dependsOn
    EXPRESSION_DEPENDENCY {
        varchar parent_expression FK "ref(Expression.version_id)"
        varchar child_expression FK "ref(Expression.version_id)"
        varchar nature "reorchestration, translation, etc."
    }

    EXPRESSION ||--o{ CONTRIBUTION : "isOutcomeOf"
    CONTRIBUTION {
        varchar version_id PK, FK "ref(Expression.version_id)"
        integer contributor_id PK, FK "ref(Contributor.contributor_id)"
        varchar domain PK, FK "ref(Role.domain)"
        varchar role PK, FK "ref(Role.role)"
    }
    ROLE ||--o{ CONTRIBUTION : "hasRole"
    ROLE {
        varchar domain PK "music | text"
        varchar role PK "author, translator, composer, orchestrator, completer, source"
    }
    CONTRIBUTOR ||--o{ CONTRIBUTION : "isParticipantIn"
    CONTRIBUTOR {
        integer contributor_id PK "sequence"
        varchar label "nullable"
        integer person_id FK "nullable, ref(Person.person_id)"
    }
    CONTRIBUTOR ||--o| PERSON : "isPerson"
    PERSON {
        integer person_id PK
        varchar last_name
        varchar first_names "nullable"
        varchar title "nullable"
        varchar gender
        datetime date_of_birth "nullable"
    }

    EXPRESSION ||--|{ MANIFESTATION : "isPerformanceOf"
    MANIFESTATION {
        varch version_id FK "Expression.version_id"
        date performance_date FK "Performance.performance_date"
        integer bill_order
        varchar full_score FK "ref(Score.score_id)"
    }

    PERFORMANCE ||--|{ MANIFESTATION : "occuredDuring"
    PERFORMANCE {
        date performance_date PK
        time start_time
        varchar receipt_id FK "ref(Receipt.receipt_id)"
    }

    PERFORMANCE }|--o| RECEIPT : "isItemOf"
    RECEIPT {
        varchar receipt_id PK "BNF ARK"
        varchar gallica_ark
        integer net_revenue
    }

    MANIFESTATION ||--o{ SCORE : "isItemOf"
    SCORE {
        varchar score_id PK "BNF ARK"
        varchar gallica_ark "nullable"
        boolean is_full_score
        boolean is_arrangement
    }

    SCORE ||--o{ ENCODING : "isEncodingOf"
    ENCODING {
        integer encoding_id PK "sequence"
        varchar file_path
    }

```

## How the frontend reads the database

There is no server. The build step writes the database (as a `.duckdb` file or one Parquet file per table) and the MEI-XML files into the static site. The browser loads [DuckDB-WASM](https://duckdb.org/docs/api/wasm/overview), attaches the database once, and every page runs SQL against it locally.

```mermaid
flowchart LR
    CSV[2022 CSV + BNF + MEI headers] -->|build script| DB[(db.duckdb / parquet)]
    CSV -->|build script| XML[xml/*.xml]
    DB -->|static hosting| WASM[DuckDB-WASM in browser]
    XML -->|static hosting| VIEW[analysis view]
    WASM --> PAGES[page components]
```
