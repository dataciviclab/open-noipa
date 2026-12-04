# Dizionario dati

## Nota comune

`entry_id` è l'IRI della entry aggregata nel grafo NoiPA (chiave tecnica della
riga), **non un identificativo di persona**. È presente nei clean di
`noipa_assenze`, `noipa_contratti`, `noipa_pendolarismo`,
`noipa_ritenute_fiscali` e `noipa_ritenute_previdenziali`. `noipa_amministrati`
non lo espone: il suo grano coincide con il CSV e non serve una chiave di entry.

## noipa_amministrati

| Colonna | Tipo | Descrizione |
|---|---|---|
| comune_della_sede | VARCHAR | Comune della sede di servizio |
| eta_min | INTEGER | Limite inferiore fascia di età |
| eta_max | INTEGER | Limite superiore fascia di età |
| sesso | VARCHAR | F / M |
| numero | BIGINT | Numero di amministrati |
| month | VARCHAR | YYYYMM (es. 202608) |

## noipa_contratti

| Colonna | Tipo | Descrizione |
|---|---|---|
| provincia_della_sede | VARCHAR | Provincia della sede |
| amministrazione | VARCHAR | Nome amministrazione |
| eta_min | INTEGER | Limite inferiore fascia di età |
| eta_max | INTEGER | Limite superiore fascia di età |
| sesso | VARCHAR | F / M |
| comparto | VARCHAR | Comparto di appartenenza |
| inquadramento | VARCHAR | Livello/tipo di inquadramento |
| numero | BIGINT | Numero di amministrati |
| month | VARCHAR | YYYYMM |

## noipa_assenze

| Colonna | Tipo | Descrizione |
|---|---|---|
| comune_della_sede | VARCHAR | Comune della sede di servizio |
| amministrazione | VARCHAR | Nome amministrazione |
| eta_min | INTEGER | Limite inferiore fascia di età |
| eta_max | INTEGER | Limite superiore fascia di età (999 = aperta) |
| sesso | VARCHAR | F / M |
| motivazione_assenza | VARCHAR | Causale (malattia, congedi, aspettative, ...) |
| granularita_assenza | VARCHAR | `GG` giornaliera / `HH` oraria (prima di 2025-06: `G` / `H`) |
| numero | DOUBLE | Quantità di assenza. `GG` = giorni interi, `HH` = ore. **Cumulativo dall'inizio del rapporto di lavoro**, non il mese di osservazione. Fonte: MEF/RGS, risposta 04/12/2026 |
| month | VARCHAR | YYYYMM, mese di osservazione dello snapshot |

### Come leggere `numero`

`numero` è un **cumulato di carriera** per il gruppo (causale, granularità,
comune, amministrazione, fascia d'età, sesso), non un flusso mensile. Il valore
pubblicato per `month` è lo stock a quel mese.

Con dati aggregati per gruppo non si può ricostruire il flusso mensile: la
differenza tra due mesi mescola variazioni della popolazione (assunzioni,
cessazioni) con le assenze del periodo. Il MEF indica la differenza **per
contratto** tra due mensilità; il contratto non è presente in questo open data.

Fonte: risposta dell'Ufficio 9 DSI I DAG del MEF, 04/12/2026 (issue #13).

Nel mart, `totale_cumulato` è la somma dei cumulati di carriera del gruppo nel
mese: non è un flusso mensile e non va usato per «giorni/mese».

### Discontinuità giugno 2025

Da `2025-06` la fonte ha cambiato tassonomia, copertura e base dati
(reingegnerizzazione):

- granularità `G`/`H` → `GG`/`HH`;
- causali rinominate o accorpate (es. `ALTRE ASSENZE` → `ALTRE RIDUZIONI`; spariscono `CONGEDI PARENTALI`, `INDENNITA' ART.42`, `ASSEGNI ALIMENTARI`, ...);
- amministrazioni distinte 83 → 56, poi 51-57; spariscono 27 enti locali (ASL, comuni, ARPAL, ...);
- lo stesso calo di enti si osserva in `noipa_contratti` (56 → 51), `noipa_ritenute_fiscali` (63 → 50) e `noipa_ritenute_previdenziali` (64 → 49).

Le serie prima e dopo giugno 2025 **non sono confrontabili** per causale, ente
e base del cumulato. Per le analisi, trattare i due periodi separatamente.

## noipa_ritenute_fiscali

| Colonna | Tipo | Descrizione |
|---|---|---|
| comune_della_sede | VARCHAR | Comune della sede |
| amministrazione | VARCHAR | Nome amministrazione |
| eta_min | INTEGER | Limite inferiore fascia di età |
| eta_max | INTEGER | Limite superiore fascia di età |
| sesso | VARCHAR | F / M |
| imponibile_fiscale | DOUBLE | Totale imponibile fiscale (€) |
| importo_IRPEF | DOUBLE | Totale importo IRPEF (€) |
| numero_cedolini | BIGINT | Numero di cedolini |
| month | VARCHAR | YYYYMM |
