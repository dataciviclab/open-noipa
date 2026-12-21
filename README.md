# open-noipa

**Dove vanno i soldi della PA? Quanto costano i dipendenti pubblici? Dove vivono vs dove lavorano?**

NoiPA è il sistema che paga ogni dipendente della Pubblica Amministrazione italiana — ministeri, agenzie, scuole, difesa. Questi dati aprono quello che prima era un bollino nero: stipendi reali, contributi previdenziali, assenze, pendolarismo, per ogni comune d'Italia.

## Cosa contengono

| Dataset | Righe/mese | Periodo | Cosa misura |
|---|---|---|---|
| `noipa_amministrati` | ~22k | 2019-2026 | Dipendenti per comune, fascia di età, genere |
| `noipa_contratti` | ~30k | 2019-2026 | Comparto, inquadramento, amministrazione |
| `noipa_ritenute_fiscali` | ~29k | 2019-2026 | Imponibile, IRPEF, numero cedolini |
| `noipa_pendolarismo` | ~25k | 2021-2026 | Domicilio vs sede di lavoro, distanza KM |
| `noipa_assenze` | ~169k | 2019-2026 | Assenze per causale — cumulato di carriera (giorni/ore), non mensile |
| `noipa_ritenute_previdenziali` | ~137k | 2019-2026 | Contributi INPS: split dipendente/datore |

**Totale**: ~410k righe/mese, ~31 milioni di righe dal 2019.

Fonte: [dati-noipa.mef.gov.it](https://dati-noipa.mef.gov.it/cl/web/open-data/dataset) (MEF/RGS, CC-BY-4.0).

> ⚠️ **Assenze — dato cumulativo, non mensile (aggiornato 04/12/2026).** MEF/RGS ha chiarito che `numero` è in **giorni interi** (`GG`) o **ore** (`HH`) ed è **cumulativo dall'inizio del rapporto di lavoro**, non riferito al mese di osservazione. Non è quindi un flusso mensile: per il mese servirebbe la differenza **per contratto** tra due mensilità, e il contratto non è presente in questo open data aggregato. Da **giugno 2025** la fonte ha anche cambiato tassonomia, copertura e base dati: le serie prima/dopo non sono confrontabili. Dettagli: issue [#13](https://github.com/dataciviclab/open-noipa/issues/13).

## Esempi di domande

- **Quanti dipendenti ha Roma vs Napoli?** E come crescono dal 2019?
- **Quanto guadagna in media un funzionario comunale?** (imponibile medio per cedolino)
- **Quanto costa all'erario ogni dipendente?** (stipendio + contributi previdenziali)
- **Dove vivono i dipendenti pubblici?** (pendolarismo: 62% commuta, distanza media 78 km)
- **Quanti giorni di assenza in carriera per dipendente?** (cumulato, non un dato mensile: vedi issue #13)
- **Quanto paga il datore di lavoro di contributi?** (73% del totale previdenziale INPDAP)

## Come accedere

### DuckDB (consigliato)

```sql
-- Esempio: top 10 comuni per dipendenti
SELECT comune_della_sede, SUM(totale_amministrati) as totale
FROM read_parquet('out/data/mart/noipa_amministrati/*/mart_amministrati.parquet')
GROUP BY 1 ORDER BY 2 DESC LIMIT 10;
```

### Parquet direttamente

I file `.parquet` in `out/data/mart/` sono leggibili da pandas, Polars, DuckDB, Spark.

### Pipeline completa

```bash
pip install -e ".[dev,pipeline]"
make run
make run-all YEARS=latest   # solo ultimo anno configurato
```

## Approfondimenti

- [Confronto NoiPA vs Conto Annuale](https://github.com/dataciviclab/open-conto-annuale) — NoiPA copre ~50% della PA (MEF), Conto Annuale tutta
- [Dati IPA](https://github.com/dataciviclab/indice-pa) — anagrafica enti pubblici

## Discussioni

Il forum è attivo. Ecco le discussioni principali:

- [Panoramica: 2,08 milioni di dipendenti dove lavorano](https://github.com/dataciviclab/open-noipa/discussions/7)
- [Pendolarismo: 62% commuta, a Roma 70%](https://github.com/dataciviclab/open-noipa/discussions/8)
- [Stipendi: da Roma a Civitavecchia](https://github.com/dataciviclab/open-noipa/discussions/9)
- [Assenze: 61,7 M giorni di malattia cumulati al nov 2026, non 64 M giorni/mese](https://github.com/dataciviclab/open-noipa/discussions/10)
- [Invecchiamento: Salerno 49% over 55](https://github.com/dataciviclab/open-noipa/discussions/11)
- [Contributi previdenziali: il datore paga il 73%](https://github.com/dataciviclab/open-noipa/discussions/12)

## Partecipa

Hai domande sui dipendenti pubblici? Vuoi analisi specifiche? [Aprile una Discussion](https://github.com/dataciviclab/open-noipa/discussions).

## Licenza

[CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/) — dati MEF/RGS, elaborazione DataCivicLab.
