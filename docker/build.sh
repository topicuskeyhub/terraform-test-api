#!/bin/bash

set -xe

# The newest version, so the tests keep running against current Terraform
TF_VERSION=$(wget -nv -O- https://releases.hashicorp.com/terraform/index.json | grep -oP '"version":"\K[0-9.]+(?=")' | sort -V | tail -1)

apt update
apt -y install unzip libicu76
# Checks HashiCorp's signature, unlike wget
go run github.com/hashicorp/hc-install/cmd/hc-install@latest install -version "${TF_VERSION}" -path /go/bin terraform

# Cached so a rebuild does not depend on GitHub serving the release download
KIOTA_URL=$(grep -om1 'https://github.com/microsoft/kiota/releases/download/[^ ]*' /work/sdk-go/generate.sh)
mkdir -p /opt/kiota
wget -O /opt/kiota/linux-x64.zip "${KIOTA_URL}"
echo "${KIOTA_URL}" > /opt/kiota/url
echo 'no_clobber = on' > /opt/kiota/wgetrc

cd /work
go work init
go work use ./sdk-go ./terraform-provider-keyhub-generator ./terraform-provider-keyhub ./terraform-test-api

cd terraform-provider-keyhub
go generate ./...
go install .

cd ../terraform-test-api
go install .
