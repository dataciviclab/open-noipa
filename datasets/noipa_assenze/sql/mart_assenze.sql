-- noipa_assenze: mart principale
-- Sintesi per causale e granularità: stock cumulato, n_comuni, n_amministrazioni.
-- Le ore (HH) e i giorni (GG) restano separati — non si sommano.
-- ATTENZIONE: `numero` è cumulativo dall'inizio del rapporto, non mensile.
-- `totale_cumulato` è la somma dei cumulati di carriera del gruppo nel mese,
-- non un flusso di assenze del mese.
SELECT
    motivazione_assenza,
    granularita_assenza,
    SUM(numero) AS totale_cumulato,
    COUNT(DISTINCT comune_della_sede) AS n_comuni,
    COUNT(DISTINCT amministrazione) AS n_amministrazioni,
    month
FROM clean_input
GROUP BY motivazione_assenza, granularita_assenza, month
