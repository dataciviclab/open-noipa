# Contributing

Guida alla contribuzione per open-noipa.

## Setup

```bash
git clone https://github.com/dataciviclab/open-noipa.git
cd open-noipa
pip install -e ".[dev,pipeline]"
```

## Pipeline

I dati vengono letti dall'endpoint SPARQL NoiPA per classe e per mese, poi
passati attraverso clean (cast) e mart (aggregazione).

### Aggiungere un nuovo entry type

1. Creare `datasets/noipa_<slug>/dataset.yml` con una source `type: sparql`
   (endpoint `https://sparql-noipa.mef.gov.it/sparql`, `format: csv`);
2. Creare `sql/clean.sql` e `sql/mart_<slug>.sql`;
3. Se il mese supera ~750.000 righe, usare 12 source mensili e
   `clean.read.mode: all` (l'endpoint tronca le risposte più grandi).

### Eseguire

```bash
make run      # alias run-all: batch di tutti i dataset
make run/<slug>        # un solo dataset (es. run/noipa_assenze)
make run-raw|run-clean|run-mart  # batch su un solo layer (input in locale)
make run-all YEARS=latest        # solo ultimo anno configurato (es. 2026)
make run-all YEARS=2024,2025     # lista esplicita
make check    # preflight aggregato di tutte le config
make clean    # pulisci output
```

In CI `years` si passa da `workflow_dispatch` (il reusable lo esporta come
`DCL_PIPELINE_YEARS`); default vuoto = tutti gli anni.

## Fonte dati

- Endpoint SPARQL: https://sparql-noipa.mef.gov.it/sparql (GET, `format=csv`)
- Portale: https://dati-noipa.mef.gov.it/cl/web/open-data/dataset (portlet CSV
  bloccato da WAF, issue #17)
- License: CC-BY-4.0
- Dati mensili 2019-2026, 19 entry types disponibili
