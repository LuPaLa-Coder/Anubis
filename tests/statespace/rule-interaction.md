# Test — Anubis-StateSpace / cross-cutting rule

## Input

```text
Feature: CancelAsync legge Order.Status (7), Payment.Status (5),
Invoice.Status (4), user.Role (3).
Test esistenti: 12, tutti su Order.Status; Payment/Invoice/Role sempre al default.
```

## Expected Findings

| ID | Title |
| --- | --- |
| `STS-RULE-001` | Regola su 4 dimensioni testata su 1 |
| `STS-TEST-001` | Combinazioni rilevanti non coperte (Paid+Invoiced, Refunded+Invoiced) |

## Expected Severity

- `STS-RULE-001` — `HIGH` (≥4 dimensioni, nessun test di interazione)
- `STS-TEST-001` — `MEDIUM` (conseguenza dello stesso gap, non indipendente)

## Expected Confidence

- Entrambi `HIGH`: regola e assenza di test verificate nel codice fornito.

## Expected Handoff

`anubis` — implementazione dei test parametrizzati.

## Expected Non-Findings

- Non riportare "420 stati da testare": distinguere teorico, raggiungibile,
  rilevante e testato.
- Non usare la code coverage come prova di copertura degli stati.
