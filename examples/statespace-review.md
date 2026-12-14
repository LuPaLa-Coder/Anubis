# Example — Anubis-StateSpace / Full Review (annullamento ordine)

## Input

Feature: `OrderService.CancelAsync`. Codice: `Orders/OrderService.cs`,
`Orders/OrderStatus.cs` (enum a 7 valori), `Payments/PaymentStatus.cs`
(5 valori), `Invoicing/InvoiceStatus.cs` (4 valori). Test:
`OrderServiceTests.cs` (12 test, tutti su `OrderStatus` con pagamento e
fattura nel valore di default).

## Verdetto sintetico

Rischio dello spazio degli stati: **ALTO**

- 3 dimensioni di dominio rilevanti (ordine, pagamento, fattura) più
  il ruolo utente;
- `CancelAsync` legge 4 dimensioni ma i test ne variano 1;
- rimborso e storno fattura sono due operazioni separate, senza
  idempotency key.

Spazio teorico 7 × 5 × 4 × 3 = 420; raggiungibile ≈ 60 (vincoli
`Shipped ⇒ Paid`); rilevante per il business 14 combinazioni; testate 6.

## Findings

```yaml
- id: STS-RULE-001
  title: Annullamento dipende da 4 dimensioni, testata 1
  category: state-space
  severity: HIGH
  confidence: HIGH
  file: Orders/OrderService.cs
  location: CancelAsync, righe 88-131
  evidence: >
    CancelAsync legge Order.Status, Payment.Status, Invoice.Status e
    user.Role. OrderServiceTests.cs varia solo Order.Status (12 test,
    nessuno con Payment.Status != Pending).
  impact: ordini Paid+Invoiced annullabili senza storno fattura
  recommendation: tabella decisionale esplicita delle 14 combinazioni rilevanti
  verification: test parametrizzato sulla tabella, 14 casi
- id: STS-TRANS-001
  title: Rimborso e storno fattura non atomici né idempotenti
  category: concurrency
  severity: CRITICAL
  confidence: HIGH
  file: Orders/OrderService.cs
  location: CancelAsync, righe 112-124
  evidence: >
    RefundAsync e CreditNoteAsync sono due chiamate consecutive senza
    transazione né idempotency key; un retry dopo timeout rilancia il
    rimborso.
  impact: doppio rimborso su retry
  recommendation: idempotency key per operazione e outbox
  verification: test che riesegue CancelAsync dopo fallimento
    simulato del secondo passo e verifica un solo rimborso
```

## Rejected candidate (false positive)

Candidato: "`OrderStatus.Draft` × `PaymentStatus.Captured` non testata".
Scartato in fase di riduzione: la combinazione è irraggiungibile
(`Draft` non ha un `Payment` associato, vincolo FK `Payment.OrderId`
con `CHECK (Order.Status <> 'Draft')` in `20240311_AddPayment.sql`).

## Handoff

`anubis` — implementare idempotency key e transazione (STS-TRANS-001).

## Decisioni chiave
## Assunzioni
## Rischi
## Blocchi
## Artefatti prodotti
## Handoff al prossimo agente
