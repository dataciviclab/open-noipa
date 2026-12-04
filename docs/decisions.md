# Decisioni

## 2026-09-28: CSV dal portale invece di SPARQL

**Decisione**: Usare i CSV aggregati dal portale open data anziché interrogare
l'endpoint SPARQL.

**Motivazione**: L'endpoint SPARQL ha un hard limit Virtuoso di 10k righe per
query. Con ~500k triples/mese × 80 mesi, il fetch richiedeva ~10 ore.
Il portale fornisce CSV già puliti e aggregati (~18-36k righe/mese) in
~100-300KB ZIP, scaricabili in ~1 secondo.

**Trade-off**: I CSV sono aggregati (non triples raw) — meno flessibili
per query SPARQL arbitrarie, ma perfetti per analisi tabulare.

**Stato**: **superato** dalla migrazione a SPARQL del 2026-12-04 (issue #17,
vedi sotto).

## 2026-12-04: migrazione a SPARQL (issue #17)

**Stato**: completata la migrazione dei 6 dataset; `scripts/fetch_noipa.py`
rimosso e gate `TOOLKIT_ALLOW_SCRIPT_SOURCE` tolto dalla CI.

**Motivo**: il portlet Liferay risponde 403 WAF sull'azione `getDettaglio`;
l'endpoint SPARQL è raggiungibile in GET ed è aggiornato al mese corrente.

**Come**:
- una query per classe/anno per amministrati, pendolarismo, contratti, fiscali;
- 12 source mensili per assenze e previdenziali: l'endpoint tronca a 750.000
  righe per risposta e le query annuali superano il cap; `clean.read.mode: all`
  unisce i 12 file;
- `format=csv` sul query param (l'endpoint ignora `Accept`);
- `entry_id` conserva il grano del grafo, il mart aggrega come prima;
- 2019-01 previdenziali (grafo parziale) e 2025-03 pendolarismo (grafo
  corrotto) esclusi, documentati in `docs/sources.md`.

**Verifica**: confronto mensile con il clean pubblicato; conteggi e somme
coincidono, con più entry dove il grafo è più fine (dettaglio nei commit).

## 2026-11-26: `noipa_assenze` sospeso dalle analisi finché la fonte non chiarisce l'unità

**Stato**: **superato** dalla risposta MEF del 04/12/2026 (vedi sotto). Il
punto 2 di #13 è chiuso; restano il punto 1 e il punto 4.

**Evidenza**:
- `howManyAssenze`/`numero` è descritto dalla fonte come «numero di ore o
  giorni», senza scala né periodo di cumulo.
- I valori `GG` sono incompatibili con giorni per dipendente al mese
  (2024-04: 199,36 M unità / 1,81 M amministrati ≈ 110; per età 2,5–157).
- L'ipotesi più coerente è **centesimi di giornata** (÷100): per età
  0,03–1,57 giorni/mese; `HH` tornano come ore.
- Da **2025-06** la fonte ha cambiato tassonomia (`G`/`H` → `GG`/`HH`,
  causali rinominate/accorpate) e copertura (83 → 56 enti; spariscono ASL,
  comuni, ARPAL, ...). Lo stesso calo di enti è in contratti, fiscali e
  previdenziali: è un cambio di fonte, non dell'extract.

**Decisione**:
- non applicare conversioni (÷100) a clean/mart: la risposta del 04/12/2026
  conferma che non serve (vedi sotto);
- non usare `noipa_assenze` per confronti pre/post giugno 2025 né per claim
  su «giorni di malattia»;
- aggiornare README, data dictionary e Discussion #10 con l'avvertenza;
- chiarimento chiesto a `ufficio9dsii.dag@mef.gov.it` (punto di contatto
  DCAT); risposta ricevuta il 04/12/2026 (vedi sotto).

**Riferimenti**: manuale LOD NoiPA §2.27, OWL `howManyAssenze`,
metadati DCAT del dataset, Discussion #10.

## 2026-12-04: MEF chiarisce `noipa_assenze` — giorni/ore, cumulativo di carriera

**Fonte**: risposta dell'Ufficio 9 DSI I DAG del MEF, 04/12/2026 16:04, alla
PEC del 26/11/2026. Il messaggio è arrivato in `ANOMALIA` (firma non
attendibile) perché la casella di destinazione è posta ordinaria: contenuto
leggibile, senza valore legale.

**Cosa ha detto**:
- `GG` = giorni interi; `HH` = ore;
- `howManyAssenze` è **cumulativo dall'inizio del rapporto di lavoro**, non
  il mese di osservazione;
- da giugno 2025, reingegnerizzazione della base dati: cambiate descrizioni
  delle causali e regole di inclusione delle amministrazioni.

**Conseguenze**:
- l'ipotesi «centesimi di giornata (÷100)» è **sbagliata**: non applicare
  conversioni;
- il dataset **non è una misura mensile**: il mart attuale somma cumulati di
  carriera per gruppo e non va letto come flusso del mese;
- per un flusso mensile servirebbe la differenza per contratto tra due
  mensilità; il contratto non è nell'open data aggregato;
- la discontinuità giugno 2025 resta: separare le serie pre/post;
- aggiornare README, `docs/data_dictionary.md` e Discussion #10.

**Decisione**: usare `noipa_assenze` solo come **stock cumulato per gruppo**,
con il caveat; nessun claim su «giorni/mese» né confronti pre/post giugno 2025.
Il punto 2 di #13 è chiuso; restano punto 1 (verifica diretta sul portale) e
punto 4.
