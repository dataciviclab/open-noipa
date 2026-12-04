-- noipa_contratti: clean layer
-- Solo typing/cast. Niente aggregazioni.
-- La label di QualificaContrattuale manca nel 2026: fallback al codice IRI.
SELECT
    entry_id,
    normalize_string(provincia_della_sede) AS provincia_della_sede,
    normalize_string(amministrazione) AS amministrazione,
    cast_int(eta_min) AS eta_min,
    COALESCE(cast_int(eta_max), 999) AS eta_max,
    normalize_string(sesso) AS sesso,
    normalize_string(comparto) AS comparto,
    COALESCE(NULLIF(normalize_string(inquadramento), ''), normalize_string(inquadramento_id)) AS inquadramento,
    normalize_string(inquadramento_id) AS inquadramento_id,
    cast_bigint(numero) AS numero,
    month
FROM raw_input
