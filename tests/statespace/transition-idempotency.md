# Test — Anubis-StateSpace / transition atomicity

## Input

```text
Due chiamate consecutive RefundAsync + CreditNoteAsync senza transazione.
Retry automatico (Polly, 3 tentativi) sul chiamante. Nessuna idempotency key.
```

## Expected Findings

| ID | Title |
| --- | --- |
| `STS-TRANS-001` | Transizione non atomica né idempotente su percorso di pagamento |

## Expected Severity

- `STS-TRANS-001` — `CRITICAL` (percorso monetario, retry attivo)

## Expected Confidence

- `HIGH` (chiamate e policy di retry visibili nel codice).

## Expected Handoff

`anubis` — transazione/outbox e idempotency key. `anubis-runtime` solo se
si chiede conferma della race a livello di trace.

## Expected Non-Findings

- Nessun finding di performance sul retry: fuori scope (Anubis-Runtime).
