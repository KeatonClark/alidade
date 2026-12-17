.PHONY: clean all install 

ALIDADE_HW_OUTPUTS ?=
ifeq ($(ALIDADE_HW_OUTPUTS),)
	$(error Set ALIDADE_HW_OUTPUTS to the outputs of alidade hw)
endif

PROJECT ?= alidade
PROJECT_ROOT ?= $(CURDIR)
BUILD_DIR ?= $(PROJECT_ROOT)/build
KICAD_PCB ?= $(ALIDADE_HW_OUTPUTS)/share/alidade/pcb/alidade.kicad_pcb
STEP ?= $(ALIDADE_HW_OUTPUTS)/share/alidade/3d/alidade.step
BUILD_SCRIPTS = $(PROJECT_ROOT)/scripts

CUTTER_LEFT         := $(BUILD_DIR)/3d/cutter_left.dxf
CUTTER_RIGHT        := $(BUILD_DIR)/3d/cutter_right.dxf
STEP_LEFT           := $(BUILD_DIR)/3d/alidade_left.step
STEP_RIGHT          := $(BUILD_DIR)/3d/alidade_right.step
GLB                 := $(BUILD_DIR)/3d/alidade.glb
GLB_LEFT            := $(BUILD_DIR)/3d/alidade_left.glb
GLB_RIGHT           := $(BUILD_DIR)/3d/alidade_right.glb

OUTPUTS_3D := \
	$(CUTTER_RIGHT) \
	$(CUTTER_LEFT) \
	$(STEP_LEFT) \
	$(STEP_RIGHT) \
	$(GLB) \
	$(GLB_LEFT) \
	$(GLB_RIGHT) \

OUTPUTS := \
	$(OUTPUTS_3D) \

all: $(OUTPUTS)

###########
# CUTTERS #
###########
CUTTER_FLAGS ?= 
CUTTER_SCRIPT = $(BUILD_SCRIPTS)/cookicad_cutter.py
CUTTER_LEFT_LAYER ?= "Eco1.User"
CUTTER_RIGHT_LAYER ?= "Eco2.User"
$(CUTTER_LEFT): $(KICAD_PCB) $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Extracting Left Outline from $(CUTTER_LEFT_LAYER)"
	@python3 $(CUTTER_SCRIPT) gen $< -l $(CUTTER_LEFT_LAYER) $@

$(CUTTER_RIGHT): $(KICAD_PCB) $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Extracting Right Outline from $(CUTTER_RIGHT_LAYER)"
	@python3 $(CUTTER_SCRIPT) gen $< -l $(CUTTER_RIGHT_LAYER) $@

$(STEP_LEFT): $(STEP) $(CUTTER_LEFT) $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Cutting Left Model"
	@QT_QPA_PLATFORM=offscreen freecad $(CUTTER_SCRIPT) --pass cut --pass $(STEP) --pass $(CUTTER_LEFT) --pass $@ 2>&1 > /dev/null

$(STEP_RIGHT): $(STEP) $(CUTTER_LEFT) $(CUTTER_RIGHT) $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Cutting Right Model"
	@QT_QPA_PLATFORM=offscreen freecad $(CUTTER_SCRIPT) --pass cut --pass $(STEP) --pass $(CUTTER_RIGHT) --pass $@ 2>&1 > /dev/null

#######
# GLB #
#######
%.glb: %.step $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Converting $< to $@"
	@QT_QPA_PLATFORM=offscreen freecad $(CUTTER_SCRIPT) --pass glb --pass $< --pass $@ 2>&1 > /dev/null

$(GLB): $(STEP) $(CUTTER_SCRIPT)
	@mkdir -p $(dir $@)
	@echo "Converting $< to $@"
	@QT_QPA_PLATFORM=offscreen freecad $(CUTTER_SCRIPT) --pass glb --pass $< --pass $@ 2>&1 > /dev/null

###########
# Install #
###########
PREFIX ?= /usr/local
DATAROOTDIR ?= $(PREFIX)/share
DATADIR ?= $(DATAROOTDIR)/$(PROJECT)
DESTDIR ?=

INSTALL_DIR := $(DESTDIR)$(DATADIR)
.PHONY: install_3d


install_3d: $(OUTPUTS_3D)
	@install -d $(INSTALL_DIR)/3d
	@install -m 0644 $^ $(INSTALL_DIR)/3d

install: $(OUTPUTS) install_3d

#########
# Clean #
#########
clean:
	@echo "Cleaning $(BUILD_DIR)"
	@rm -r $(BUILD_DIR)
