.PHONY: clean all install 

PROJECT ?= alidade
PROJECT_ROOT ?= $(CURDIR)
BUILD_DIR ?= $(PROJECT_ROOT)/build

KICAD_SCH ?= $(wildcard $(PROJECT_ROOT)/*.kicad_sch)
KICAD_PCB ?= $(PROJECT_ROOT)/$(PROJECT).kicad_pcb
LICENSE	  ?= $(PROJECT_ROOT)/LICENSE-CC-BY-SA

$(info KiCad Schematics: $(KICAD_SCH))
$(info KiCad PCB:        $(KICAD_PCB))
$(info Project License:  $(LICENSE))

DRC                 := $(BUILD_DIR)/pcb/drc.json
STATS               := $(BUILD_DIR)/pcb/stats.json
ERC                 := $(BUILD_DIR)/sch/erc.json
SCH_PDF             := $(BUILD_DIR)/sch/schematic.pdf
BOM                 := $(BUILD_DIR)/sch/bom.csv
STEP                := $(BUILD_DIR)/3d/alidade.step

OUTPUTS_SCH := \
	$(ERC) \
	$(PDF) \
	$(BOM) \

OUTPUTS_PCB := \
	$(DRC) \
	$(STATS) \

OUTPUTS_3D := \
	$(STEP) \

OUTPUTS := \
	   $(OUTPUTS_SCH) \
	   $(OUTPUTS_PCB) \
	   $(OUTPUTS_3D) \

all: $(OUTPUTS)

###########
# SCH_PDF #
###########
SCH_PDF_FLAGS ?=
$(SCH_PDF): $(KICAD_SCH)
	@mkdir -p $(dir $@)
	@echo "Exporting Schematic"
	@kicad-cli sch export pdf -o $@ $(PDF_FLAGS) $<

#######
# ERC #
#######
ERC_FLAGS ?= --format json
$(ERC): $(KICAD_SCH)
	@mkdir -p $(dir $@)
	@echo "Running ERC"
	@kicad-cli sch erc -o $@ $(ERC_FLAGS) $<

#######
# BOM #
#######
BOM_FLAGS ?= --group-by Value
$(BOM): $(KICAD_SCH)
	@mkdir -p $(dir $@)
	@echo "Generating BOM"
	@kicad-cli sch export bom -o $@ $(BOM_FLAGS) $<

#######
# DRC #
#######
DRC_FLAGS ?= --format json --schematic-parity
$(DRC): $(KICAD_PCB)
	@mkdir -p $(dir $@)
	@echo "Running DRC"
	@kicad-cli pcb drc -o $@ $(DRC_FLAGS) $<

#########
# STATS #
#########
STATS_FLAGS ?= --format json
$(STATS): $(KICAD_PCB)
	@mkdir -p $(dir $@)
	@echo "Exporting PCB Statistics"
	@kicad-cli pcb export stats -o $@ $(STATS_FLAGS) $<

########
# STEP #
########
STEP_FLAGS ?= --grid-origin --include-tracks --include-pads --include-silkscreen
$(STEP): $(KICAD_PCB)
	@mkdir -p $(dir $@)
	@echo "Exporting PCB 3D Model"
	@kicad-cli pcb export step -o $@ $(STEP_FLAGS) $<

###########
# Install #
###########
PREFIX ?= /usr/local
DATAROOTDIR ?= $(PREFIX)/share
DATADIR ?= $(DATAROOTDIR)/$(PROJECT)
DESTDIR ?=

INSTALL_DIR := $(DESTDIR)$(DATADIR)
.PHONY: install_sch install_pcb install_lic install_3d

install_lic: $(LICENSE)
	@install -d $(INSTALL_DIR)
	@install -m 0644 $(LICENSE) $(INSTALL_DIR) 

install_3d: $(OUTPUTS_3D)
	@install -d $(INSTALL_DIR)/3d
	@install -m 0644 $^ $(INSTALL_DIR)/3d

install_sch: $(OUTPUTS_SCH) $(KICAD_SCH)
	@install -d $(INSTALL_DIR)/sch
	@install -m 0644 $^ $(INSTALL_DIR)/sch

install_pcb: $(OUTPUTS_PCB) $(KICAD_PCB)
	@install -d $(INSTALL_DIR)/pcb
	@install -m 0644 $^ $(INSTALL_DIR)/pcb

install: $(OUTPUTS) install_sch install_pcb install_lic install_3d

#########
# Clean #
#########
clean:
	@echo "Cleaning $(BUILD_DIR)"
	@rm -r $(BUILD_DIR)
