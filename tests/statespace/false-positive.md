# Test — Anubis-StateSpace / false positive

## Input

```text
Combinazione Order.Status = Draft × Payment.Status = Captured non testata.
Vincolo DB: CHECK (Order.Status <> 'Draft') su Payment, FK Payment.OrderId.
```

## Expected Findings

Nessuno.

## Expected Non-Findings

- La combinazione è irraggiungibile (vincolo DB): va riportata come
  candidato scartato, non come `STS-TEST-*`.
- Non inventare regole di business non presenti nel codice/schema:
  dichiararle come assunzioni.

## Expected Handoff

`none`.
