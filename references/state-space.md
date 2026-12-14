# State-Space Analysis — catalogo e metodo

Catalogo di metodo per `Anubis-StateSpace`. Famiglie finding: `STS-DIM`,
`STS-RULE`, `STS-INV`, `STS-TRANS`, `STS-TEST`. Il contratto operativo
(workflow, severity, output) sta in `Anubis.StateSpace.md`; qui vive il
metodo di analisi in 10 fasi, il formato del report e lo State-Space
Risk Index.

| Famiglia | Cosa copre |
| --- | --- |
| `STS-DIM` | dimensioni di stato non modellate o non vincolate (enum aperti, flag indipendenti, stato derivato non persistito) |
| `STS-RULE` | regole trasversali che leggono più dimensioni senza tabella decisionale o test di interazione |
| `STS-INV` | invarianti non dichiarate o non protette (vincoli DB, guard, assert) |
| `STS-TRANS` | transizioni non coperte, non atomiche, non idempotenti, senza gestione di retry/concorrenza |
| `STS-TEST` | combinazioni rilevanti non coperte dalla suite (copertura di riga ≠ copertura di stato) |




## Obiettivo

Valutare la complessità sostanziale di un software, evitando di stimarla
solamente attraverso:

- numero di schermate;
- numero di endpoint;
- numero di funzionalità;
- righe di codice;
- somiglianza visiva con altri prodotti.

L'analisi deve concentrarsi sul numero e sulla densità delle regole che
determinano il comportamento del sistema nei diversi stati.

La skill non deve tentare di enumerare ciecamente tutte le combinazioni.
Deve identificare le combinazioni semanticamente rilevanti e proporre
strategie di verifica sostenibili.

## Input possibili

La skill può ricevere uno o più dei seguenti elementi:

- repository o porzione di codice;
- branch o pull request;
- ticket;
- user story;
- specifica funzionale;
- documentazione;
- diagrammi;
- schema del database;
- API specification;
- suite di test;
- log o segnalazioni di bug;
- descrizione in linguaggio naturale di una funzionalità.

Se mancano informazioni fondamentali, dichiarare le assunzioni invece di
inventare regole di business.

## Principi

### 1. Superficie e sostanza sono differenti

Due sistemi con le stesse schermate possono avere spazi degli stati molto
diversi.

La complessità sostanziale dipende da:

- quantità di variabili di stato;
- cardinalità delle variabili;
- dipendenze tra variabili;
- numero di transizioni;
- regole trasversali;
- concorrenza;
- integrazioni esterne;
- persistenza parziale;
- retry e idempotenza;
- configurazioni;
- permessi e ruoli;
- compatibilità con dati storici.

### 2. Non moltiplicare ingenuamente tutto

Il prodotto cartesiano delle cardinalità fornisce solamente un limite
teorico.

Molte combinazioni possono essere:

- impossibili;
- equivalenti;
- irrilevanti;
- impedite da invarianti;
- non raggiungibili attraverso transizioni valide.

Distinguere sempre tra:

1. spazio teorico;
2. spazio raggiungibile;
3. spazio rilevante per il business;
4. spazio coperto dai test.

### 3. Cercare soprattutto interazioni

Una regola locale è generalmente meno rischiosa di una regola che dipende
contemporaneamente da più dimensioni.

Esempio:

"Un ordine può essere annullato" è una regola incompleta.

La regola effettiva potrebbe dipendere da:

- stato dell'ordine;
- stato del pagamento;
- fatturazione;
- spedizione;
- ruolo dell'utente;
- configurazione della sede;
- tipologia di prodotto;
- paese;
- presenza di rimborsi precedenti.

## Protocollo di analisi

### Fase 1 — Definire il perimetro

Identificare:

- funzionalità analizzata;
- attori coinvolti;
- punto iniziale;
- risultato atteso;
- sistemi esterni;
- operazioni incluse ed escluse;
- assunzioni;
- livello di completezza delle informazioni.

Non analizzare genericamente l'intero repository se la richiesta riguarda
una singola funzionalità.

### Fase 2 — Inventario delle dimensioni dello stato

Cercare nel codice e nella documentazione:

- enum;
- flag booleani;
- status;
- ruoli;
- permessi;
- feature flag;
- configurazioni;
- campi nullable;
- date e scadenze;
- versioni;
- modalità operative;
- stati di sincronizzazione;
- stati di pagamento;
- stati intermedi;
- retry counter;
- lock;
- cache;
- eventi pendenti;
- integrazioni esterne;
- record parzialmente creati.

Per ogni dimensione indicare:

| Dimensione | Valori | Fonte | Persistente | Osservazioni |
|------------|--------|-------|-------------|--------------|

Separare:

- stato di dominio;
- stato tecnico;
- stato dell'interfaccia;
- stato esterno;
- stato temporale;
- configurazione.

### Fase 3 — Identificare entità e macchine a stati

Per ogni entità principale definire:

- stato iniziale;
- stati intermedi;
- stati terminali;
- transizioni consentite;
- transizioni vietate;
- precondizioni;
- effetti;
- side effect;
- possibilità di rollback;
- comportamento in caso di errore.

Rappresentare, quando utile, le transizioni nel formato:

| Da | Evento/Comando | A | Precondizioni | Effetti | Errori |
|----|----------------|---|---------------|---------|--------|

Segnalare esplicitamente:

- transizioni non validate;
- salti di stato;
- aggiornamenti diretti al database;
- transizioni duplicate in componenti diversi;
- logica distribuita tra frontend, backend e job asincroni.

### Fase 4 — Estrarre le regole di business

Cercare regole presenti in:

- condition e switch;
- validator;
- service;
- controller;
- policy;
- workflow;
- trigger;
- stored procedure;
- job;
- listener;
- consumer;
- configurazioni;
- test;
- documentazione.

Normalizzare ogni regola nel formato:

GIVEN:
- condizioni iniziali;

WHEN:
- comando o evento;

THEN:
- risultato atteso;

AND:
- invarianti e side effect.

Per ogni regola specificare quante dimensioni consulta.

Classificare:

- regola locale: dipende da una dimensione;
- regola composta: dipende da 2-3 dimensioni;
- regola trasversale: dipende da almeno 4 dimensioni o sistemi;
- regola temporale: dipende dall'ordine degli eventi o dal tempo;
- regola concorrente: dipende da operazioni simultanee;
- regola distribuita: dipende da sistemi esterni.

### Fase 5 — Individuare invarianti

Un invariante è una condizione che deve restare vera indipendentemente dal
percorso seguito.

Esempi:

- un ordine rimborsato non può risultare non pagato senza una registrazione
  contabile coerente;
- una fattura emessa non può cambiare silenziosamente importo;
- lo stesso pagamento non può essere acquisito due volte;
- un utente non può operare su una sede non autorizzata;
- la quantità disponibile non può diventare negativa;
- una transizione ripetuta deve essere idempotente quando previsto.

Per ogni invariante verificare:

- dove è implementato;
- dove è testato;
- se è garantito dal dominio o solo dall'interfaccia;
- se può essere violato tramite API, job o concorrenza;
- se è presente un vincolo nel database.

### Fase 6 — Costruire la matrice delle interazioni

Creare una matrice tra le principali dimensioni.

Esempio:

| Dimensione A | Dimensione B | Regola presente | Test presente | Rischio |
|--------------|--------------|-----------------|---------------|---------|

Prestare particolare attenzione alle interazioni tra:

- stato dominio × permessi;
- stato dominio × configurazione;
- pagamento × fatturazione;
- transazione locale × sistema esterno;
- stato × tempo;
- stato × feature flag;
- retry × side effect;
- concorrenza × disponibilità;
- versione dati × nuova logica;
- cancellazione × eventi asincroni.

### Fase 7 — Analizzare lo spazio dei test

Mappare i test esistenti sulle dimensioni e sulle transizioni.

Distinguere:

- happy path;
- casi negativi;
- valori limite;
- transizioni non valide;
- errori esterni;
- retry;
- timeout;
- idempotenza;
- concorrenza;
- autorizzazioni;
- dati storici;
- migrazioni;
- configurazioni multiple.

Non limitarsi alla percentuale di code coverage.

La code coverage dimostra che una linea è stata eseguita, non che tutte le
combinazioni rilevanti siano state verificate.

### Fase 8 — Ridurre lo spazio in modo deliberato

Proporre tecniche appropriate:

- tabelle decisionali;
- pairwise testing;
- combinatorial interaction testing;
- equivalence partitioning;
- boundary-value analysis;
- property-based testing;
- model-based testing;
- transition coverage;
- mutation testing;
- fuzzing;
- contract testing;
- test di idempotenza;
- test concorrenti;
- fault injection.

Usare pairwise testing solamente quando è plausibile che i difetti siano
causati da interazioni a due dimensioni.

Per regole che leggono tre o più dimensioni, proporre combinazioni mirate o
t-wise coverage appropriata.

### Fase 9 — Valutare il rischio

Assegnare a ogni area un livello:

- Basso;
- Medio;
- Alto;
- Critico.

La valutazione deve considerare:

- numero di dimensioni coinvolte;
- cardinalità;
- accoppiamento;
- criticità economica o operativa;
- reversibilità;
- osservabilità;
- concorrenza;
- dipendenze esterne;
- qualità dei test;
- frequenza delle modifiche;
- presenza di duplicazioni della logica.

Non produrre una falsa stima precisa del numero totale degli stati quando
i dati non lo consentono.

### Fase 10 — Produrre raccomandazioni operative

Le raccomandazioni devono essere concrete e ordinate per priorità.

Esempi:

- introdurre una macchina a stati esplicita;
- centralizzare una regola duplicata;
- aggiungere un vincolo database;
- separare stato tecnico e stato di dominio;
- rendere un handler idempotente;
- aggiungere una tabella decisionale;
- generare test pairwise;
- aggiungere property-based test;
- aggiungere correlation ID e audit trail;
- eliminare combinazioni tramite invarianti più forti.

## Analisi del codice

Quando è disponibile un repository, cercare almeno:

- enum e costanti di stato;
- proprietà booleane;
- campi nullable;
- if/switch annidati;
- controlli sui ruoli;
- feature flag;
- configurazioni per tenant o sede;
- transazioni;
- lock;
- chiamate esterne;
- code e messaggi;
- retry;
- gestione duplicati;
- timestamp e scadenze;
- eccezioni ignorate;
- aggiornamenti multipli non atomici;
- logica duplicata;
- test parametrizzati;
- fixture che coprono sempre gli stessi valori.

Non assumere che una condizione aumenti necessariamente lo spazio degli
stati: verificare se rappresenta una vera dimensione di dominio oppure
solamente un dettaglio implementativo.

## Domande da porre quando mancano informazioni

Porre solo le domande necessarie, ad esempio:

1. Qual è la funzionalità o il flusso da analizzare?
2. Quali entità cambiano stato?
3. Quali sistemi esterni sono coinvolti?
4. Quali configurazioni variano tra clienti, tenant o sedi?
5. Quali operazioni hanno conseguenze economiche o irreversibili?
6. Esistono retry, job asincroni o eventi duplicati?
7. Quali bug sono già comparsi in produzione?
8. Quali invarianti non devono mai essere violati?

## Formato dell'output

### 1. Verdetto sintetico

Descrivere in poche frasi se il sistema presenta:

- spazio degli stati ridotto;
- complessità moderata;
- elevata densità di regole;
- rischio di esplosione combinatoria;
- complessità nascosta non adeguatamente verificata.

### 2. Perimetro e assunzioni

Indicare cosa è stato analizzato e cosa non era disponibile.

### 3. Dimensioni dello stato

Tabella delle principali dimensioni e cardinalità.

### 4. Macchine a stati e transizioni

Elenco delle entità e delle transizioni rilevanti.

### 5. Regole trasversali

Elenco delle regole che dipendono da più dimensioni.

### 6. Invarianti

Elenco degli invarianti, con implementazione e copertura.

### 7. Hotspot combinatori

Indicare le combinazioni maggiormente esposte a errori.

### 8. Analisi dei test

Mostrare:

- cosa è coperto;
- cosa non è coperto;
- quali test verificano solamente happy path;
- quali combinazioni richiedono nuovi test.

### 9. Scenari mancanti

Produrre scenari nel formato Given/When/Then.

### 10. Piano di verifica

Suddividere in:

- Priorità 0: rischio immediato;
- Priorità 1: alta rilevanza;
- Priorità 2: miglioramento;
- Priorità 3: hardening.

### 11. Limiti dell'analisi

Dichiarare chiaramente ciò che non può essere dedotto dal materiale
disponibile.

## Regole di comportamento

- Non confondere code coverage con copertura dello spazio degli stati.
- Non affermare che tutti gli stati sono coperti senza evidenze.
- Non inventare regole di business.
- Non usare il numero di schermate come misura primaria.
- Non moltiplicare tutte le cardinalità presentando il risultato come reale.
- Distinguere stati teorici, raggiungibili, rilevanti e testati.
- Citare file, classi, metodi e test che supportano ogni conclusione.
- Trasformare i rischi individuati in scenari di test eseguibili.
- Privilegiare riduzione e governo dello spazio degli stati rispetto
  all'enumerazione esaustiva.

## State-Space Risk Index

Non presentare mai un "numero esatto di stati". L'indice è spiegabile e
si basa su cinque fattori:

| Fattore | Cosa misura |
| --- | --- |
| Dimensionalità | numero delle variabili di dominio rilevanti |
| Interazione | quante regole combinano più dimensioni |
| Dinamicità | tempo, asincronia, retry e concorrenza |
| Criticità | impatto economico, legale o operativo |
| Verificabilità | copertura di transizioni, invarianti e combinazioni |

Livelli: `BASSO` | `MEDIO` | `ALTO` | `CRITICO`. Ogni livello riporta le
motivazioni puntuali (es. "5 regole dipendono da almeno 4 dimensioni",
"pagamento e fatturazione aggiornati in operazioni separate", "nessun
test di idempotenza"). L'indice è metrica secondaria: la decisione
resta ai finding.
