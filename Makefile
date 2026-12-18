PI_AGENT_DIR ?= $(HOME)/.pi/agent
PI_EXTENSIONS_DIR ?= $(PI_AGENT_DIR)/extensions

.DEFAULT_GOAL := help

.PHONY: help apply verify-apply test typecheck check verify-git-install

help:
	@echo "make apply               Link this checkout into $(PI_EXTENSIONS_DIR)"
	@echo "make verify-apply        Verify the local extension link"
	@echo "make check               Run tests, typechecking, and package checks"
	@echo "make verify-git-install  Verify an isolated immutable Git package install"

# The workspace supplies its reviewed planner for digest-bound runs only.
.PHONY: apply-plan
export PI_EXTENSIONS_DIR
ifeq ($(origin EXPECT_PLAN_SHA256),undefined)
apply:
	mkdir -p "$(PI_EXTENSIONS_DIR)"
	ln -sfn "$(CURDIR)" "$(PI_EXTENSIONS_DIR)/flurdy-statusline"
	$(MAKE) verify-apply
	@echo "Restart Pi after first linking; use /reload for later source changes."
else
export EXPECT_PLAN_SHA256
apply: run-planned-install
	@$(MAKE) verify-apply
endif

.PHONY: run-planned-install
apply-plan run-planned-install:
	@python3 "$${WORKSPACE_LINK_PLANNER:?workspace link planner required}" $(if $(filter apply-plan,$@),apply-plan,apply) pi-statusline \
		PI_EXTENSIONS_DIR:flurdy-statusline:.

verify-apply:
	test "$$(readlink "$(PI_EXTENSIONS_DIR)/flurdy-statusline")" = "$(CURDIR)"

test:
	npm test

typecheck:
	npm run typecheck

check:
	npm run check

verify-git-install:
	npm run verify:git-install
