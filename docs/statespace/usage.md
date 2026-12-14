# Anubis-StateSpace — uso

Analizza lo **spazio degli stati** e la **densità di regole**, non
schermate o righe di codice. Quattro modalità:

```text
Analizza lo spazio degli stati della gestione rimborsi.        # Feature
Analizza il ticket ABC-123 prima dello sviluppo.               # Ticket
Verifica se la PR introduce nuove combinazioni non coperte.    # Pull Request
Genera i test prioritari per le combinazioni scoperte.         # Test Generation
```

Aggiungi "quick" per un Quick Pass. L'output chiude con lo
State-Space Risk Index (`BASSO` | `MEDIO` | `ALTO` | `CRITICO`) e con gli
scenari di test mancanti pronti per `Anubis` / `Vulcan`.

Installazione singola: `./install.sh --suite statespace`.
Metodo e catalogo: [`references/state-space.md`](../../references/state-space.md).
