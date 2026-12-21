TOOLKIT = toolkit

# Selezione anni: vuoto = tutti gli anni configurati;
# "latest" = ultimo anno configurato per ogni dataset; oppure lista
# esplicita comma-separated (es. 2024,2025).
# In CI arriva dal reusable (input `years` -> DCL_PIPELINE_YEARS).
YEARS ?= $(DCL_PIPELINE_YEARS)
STEP ?= all

DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort)
DATASET_BATCH := .tmp/datasets.txt
YEAR_FLAG = $(if $(strip $(YEARS)),--years "$(strip $(YEARS))",)

# config_for(<slug>): dataset.yml di un singolo dataset
config_for = $(firstword $(wildcard datasets/$(1)/dataset.yml))

.PHONY: check run run-all run-batch run-raw run-clean run-mart batch-all \
        registry registry-write clean clean-runs help FORCE

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

run-all: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all $(YEAR_FLAG)

run: run-all

# Fasi del batch completa: richiedono gli input del layer in locale
# (raw per clean, clean per mart).
run-raw: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw $(YEAR_FLAG)

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean $(YEAR_FLAG)

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart $(YEAR_FLAG)

# Batch selettivo: batch.txt generato dal workflow (solo i dataset toccati
# dalla PR mergiata); su schedule/dispatch la CI usa run-all.
run-batch:
	@if [ -s batch.txt ]; then \
		$(TOOLKIT) run --batch batch.txt --step $(STEP) $(YEAR_FLAG); \
	else \
		echo "Nessun dataset da processare"; \
	fi

batch-all:
	@printf '%s\n' $(DATASETS) > batch.txt
	@echo "📦 $$(grep -c . batch.txt) dataset in batch.txt"

# Singolo dataset: make run/<slug> (compat: make run-<slug>)
run/% run-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) run --config "$$cfg" $(YEAR_FLAG)

status/% status-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) inspect runs --config "$$cfg"

# Preflight aggregato su tutte le config.
check: $(DATASET_BATCH)
	@$(TOOLKIT) run preflight --batch $(DATASET_BATCH) $(YEAR_FLAG)

registry:
	$(TOOLKIT) registry build --prefix open-noipa

registry-write:
	$(TOOLKIT) registry build --prefix open-noipa --write

clean:
	rm -rf out/data/_runs out/data/probe out/data/raw out/data/clean out/data/mart out/data/cross .tmp/ batch.txt

clean-runs:
	rm -rf out/data/_runs/

FORCE:

help:
	@echo "open-noipa — Makefile (toolkit)"
	@echo ""
	@echo "  make check                       preflight aggregato di tutte le config"
	@echo "  make run-all | run               batch completo (RAW → CLEAN → MART)"
	@echo "  make run-raw|run-clean|run-mart  batch su un solo layer (input del layer in locale)"
	@echo "  make run/<slug>                  pipeline di un dataset (es. run/noipa_assenze)"
	@echo "  make status/<slug>               ultimo run e stato di un dataset"
	@echo "  make batch-all + run-batch       esecuzione selettiva da batch.txt"
	@echo "  make registry | registry-write   catalogo artifact"
	@echo "  make clean | clean-runs          pulizia output / run record"
	@echo ""
	@echo "Variabili: YEARS=latest|2024,2025  STEP=all|raw|clean|mart (run-batch)"
