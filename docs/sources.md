# Fonti dati

## NoiPA Open Data

- **Portale**: https://dati-noipa.mef.gov.it/cl/web/open-data/dataset
- **Endpoint SPARQL**: https://sparql-noipa.mef.gov.it/sparql
  - accetta solo `GET` (il `POST` risponde 403 WAF);
  - ignora l'header `Accept`; per il CSV usare `?format=csv`, per JSON
    `?format=application/sparql-results+json`;
  - grafi mensili `entries-YYYYMM` (201901–202611), più `tipologiche` (label),
    `ontology` e `metadata`.
- **Gestore**: MEF/RGS via SOGEI S.p.A.
- **License**: CC-BY-4.0

## Accesso dati

Il canale primario è l'endpoint SPARQL. Il portlet Liferay che serviva i CSV
aggregati risponde 403 WAF sull'azione `getDettaglio` (issue
[#17](https://github.com/dataciviclab/open-noipa/issues/17)); tutti i dataset
usano query SPARQL per classe. Assenze e ritenute previdenziali usano **12
source mensili** perché l'endpoint tronca a 750.000 righe per risposta; gli
altri usano una query per anno.

## Anomalie note

- **Pendolarismo 2025-03**: quasi tutti i soggetti del grafo `entries-202503`
  hanno due valori per `hasPlace`/`howMany`/`hasDistanceRange`, non
  riconciliabili (collisione di ID). La migrazione esclude il mese invece di
  pubblicare un prodotto cartesiano. Il vecchio CSV del portlet aveva 30.000
  righe esatte, probabilmente un troncamento del portlet.
- **Contratti 2026**: le risorse `QualificaContrattuale` del 2026 non hanno
  `rdfs:label` nel grafo `tipologiche`. La query espone il codice IRI
  (`inquadramento_id`) e il clean usa la label se presente, altrimenti il
  codice — lo stesso valore che usava il CSV del portlet.
- **Previdenziali 2019-01**: il grafo è parziale — 27.001 entry e 1,44 M
  cedolini contro 41.134 righe e 2,22 M cedolini del CSV. La migrazione
  esclude il mese: la serie parte da 2019-02.

## Range temporale

- Personale: gen 2019 — nov 2026 (~95 mesi, `entries-201901`–`entries-202611`)
- Pensioni: gen 2017 — oggi (endpoint separato, non incluso)
