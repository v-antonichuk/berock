.PHONY: setup lint syntax check first-run apply ping smoke-test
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
	$(BIN)/python tests/check-user-apps.py

syntax:
	@for p in site.yml playbooks/*.yml; do $(BIN)/ansible-playbook $$p --syntax-check || exit 1; done

ping:
	$(BIN)/ansible bedrock -m ansible.builtin.ping

check:
	$(BIN)/ansible-playbook site.yml --check --diff

first-run:
	$(BIN)/ansible-playbook site.yml --diff -e ansible_become_method=su --ask-become-pass

apply:
	$(BIN)/ansible-playbook site.yml --diff

smoke-test:
	NODE=$$(awk '/bedrock_admin_user/{u=$$2} /bedrock_lan_ip/{i=$$2} END{print u"@"i}' inventory/host_vars/bedrock-01.yml) tests/smoke-test.sh
