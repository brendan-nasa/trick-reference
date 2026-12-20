.PHONY: check setup lint format format-check typecheck test generate verify

TRICK_TAG := 25.2.0
TRICK_REV := bde5a265b0b81a013999a61b1ac3144288d5ac9a

DJLINT = PYTHON_CPU_COUNT=1 djlint

check: lint format-check typecheck test

setup:
	@if [ ! -e trick ]; then \
		git clone --depth 1 --branch $(TRICK_TAG) https://github.com/nasa/trick.git trick; \
	fi
	@test -e trick/.git && git -C trick rev-parse HEAD | grep -qx $(TRICK_REV) || { \
		echo 'Expected Trick $(TRICK_TAG) at $(TRICK_REV). Move trick/ aside and rerun make setup.' >&2; \
		exit 1; \
	}

test generate verify: setup

lint:
	ruff check .
	$(DJLINT) --lint templates test_browser.html
	biome lint --error-on-warnings --diagnostic-level=warn .

format:
	ruff format .
	biome format --write .
	# djLint otherwise exits with 1 after successfully rewriting files.
	$(DJLINT) --reformat --warn --quiet templates

format-check:
	ruff format --check .
	biome format .
	$(DJLINT) --check templates

typecheck:
	ty check --exclude probe
	# The checkout is not the embedded Python module imported by the probe.
	ty check --config 'environment.root = ["probe"]' --python-version 3.7 probe

test:
	python -m unittest -v

generate:
	python generate.py

verify:
	python generate.py --verify
