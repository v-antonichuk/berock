.PHONY: setup lint syntax check first-run apply ping
VENV := .venv
BIN := $(VENV)/bin

setup:
	python3 -m venv $(VENV)
	$(BIN)/pip install -q -r requirements.txt
	SSL_CERT_FILE=$$($(BIN)/python -c "import certifi;print(certifi.where())") \
		$(BIN)/ansible-galaxy collection install -r requirements.yml -p .collections

lint:
	$(BIN)/yamllint .
	$(BIN)/ansible-lint

syntax:
	$(BIN)/ansible-playbook site.yml --syntax-check

ping:
	$(BIN)/ansible bedrock -m ansible.builtin.ping

check:
	$(BIN)/ansible-playbook site.yml --check --diff

first-run:
	$(BIN)/ansible-playbook site.yml --diff -e ansible_become_method=su --ask-become-pass

apply:
	$(BIN)/ansible-playbook site.yml --diff
