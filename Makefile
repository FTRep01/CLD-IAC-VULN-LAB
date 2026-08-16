.PHONY: init-vuln init-secure plan-vuln plan-secure scan-vuln scan-secure test-policies clean

init-vuln:
	cd environments/vulnerable-stack && terraform init

init-secure:
	cd environments/secure-stack && terraform init

plan-vuln:
	cd environments/vulnerable-stack && terraform plan -out=plan.tfplan && terraform show -json plan.tfplan > plan.json

plan-secure:
	cd environments/secure-stack && terraform plan -out=plan.tfplan && terraform show -json plan.tfplan > plan.json

scan-vuln:
	bash scans/run-checkov.sh
	bash scans/run-tfsec.sh

test-policies:
	conftest test -p tests/policies environments/vulnerable-stack/plan.json || true
	conftest test -p tests/policies environments/secure-stack/plan.json

clean:
	find . -name "*.tfplan" -delete
	find . -name "plan.json" -delete
	find . -name ".terraform" -type d -exec rm -rf {} +
