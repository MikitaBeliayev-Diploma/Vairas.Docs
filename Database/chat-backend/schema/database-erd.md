# Chat Backend Database Schema

```mermaid
erDiagram
    conversation ||--o{ chat_message : contains
    conversation ||--o{ assistant_run : has
    chat_message ||--o{ assistant_run : triggers
    chat_message ||--o| assistant_run : answers
    ai_model_deployment ||--o{ assistant_run : serves
    assistant_run ||--o{ tool_invocation : makes
    tool_invocation ||--o| action_confirmation : confirmed_by

    conversation {
        uuid school_id PK
        uuid id PK
        uuid owner_user_id
        varchar title
        conversation_status status
        bigint revision
        timestamptz created_at
        timestamptz archived_at
        uuid creation_request_id
        varchar execution_profile
    }
    chat_message {
        uuid school_id PK,FK
        uuid conversation_id PK,FK
        uuid id PK
        bigint sequence_no
        message_role role
        text content
        uuid client_request_id
        timestamptz created_at
    }
    assistant_run {
        uuid school_id PK,FK
        uuid conversation_id PK,FK
        uuid id PK
        uuid trigger_message_id FK
        uuid response_message_id FK
        uuid model_deployment_id FK
        varchar prompt_version
        run_status status
        bigint input_tokens
        bigint output_tokens
        timestamptz deadline_at
    }
    tool_invocation {
        uuid school_id PK,FK
        uuid conversation_id PK,FK
        uuid id PK
        uuid run_id FK
        varchar tool_name
        tool_effect effect
        jsonb canonical_arguments
        jsonb preview
        char action_digest
        timestamptz expires_at
        uuid operation_id
        invocation_status status
    }
    action_confirmation {
        uuid school_id PK,FK
        uuid conversation_id PK,FK
        uuid invocation_id PK,FK
        uuid confirmed_by_user_id
        char confirmed_digest
        timestamptz confirmed_at
    }
    ai_model_deployment {
        uuid id PK
        varchar provider
        varchar model_name
        varchar deployment_name
        varchar region
        boolean enabled
    }
```

Source: [schema.dbml](schema.dbml). Columns, constraints and triggers: [data dictionary](../docs/data-dictionary.md).
