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
make run      # tutti i dataset
make check    # valida config
make clean    # pulisci output
```

## Fonte dati

- Endpoint SPARQL: https://sparql-noipa.mef.gov.it/sparql (GET, `format=csv`)
- Portale: https://dati-noipa.mef.gov.it/cl/web/open-data/dataset (portlet CSV
  bloccato da WAF, issue #17)
- License: CC-BY-4.0
- Dati mensili 2019-2026, 19 entry types disponibili
