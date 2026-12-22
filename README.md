# Azure Container Apps with Terraform

## Start here · environment-based demo

Choose [dev](environment/dev/terraform.tfvars), [test](environment/test/terraform.tfvars) or [prod](environment/prod/terraform.tfvars). Each folder is an independent Terraform root with its own state. Start in dev. Never apply both layouts to manage the same deployment.

| File | Purpose |
| --- | --- |
| main.tf | Calls the shared platform and service modules |
| provider.tf | Pins AzureRM and configures authentication through the environment |
| variable.tf | Defines the typed maps and validates service settings |
| terraform.tfvars | Provides public demo names, location, images, ports and replica limits |

Edit the maps in the chosen folder. Terraform loads terraform.tfvars automatically. Keep credentials out of these tracked files. The [platform module](modules/platform) creates a resource group, Log Analytics workspace and Container Apps environment for each platform key. Each app references its platform key and uses the [Container Apps module](modules/container_apps).

### How for_each works

The [resource](modules/container_apps/main.tf) uses `for_each = var.services`. Each key in `terraform.tfvars` identifies one app. To add a service, copy the internal block, choose a new map key and a unique name, and keep `public = false`. No extra module call is needed.

Run `terraform init` again after upgrading. The `moved` blocks cover the original `web` and `internal` instances. Add moves for any custom keys and check the plan before applying.

Run from the repository root after checking the subscription and prerequisites below. Use an isolated subscription with no existing rg-demo-dev-01 resource group. The plan does not deploy resources.

```bash
az login
az account show --query '{name:name,id:id}' -o table
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
cd environment/dev
terraform init
terraform validate
terraform plan -out=dev.tfplan
# Optional after reviewing cost and plan
# terraform apply dev.tfplan
# terraform output -raw public_url
# terraform destroy
```

When adapting the smoke tests below for this layout, use rg-demo-dev-01 instead of rg-aca-dev. Prod keeps at least two replicas per app and can incur charges. CI uses mock plans without Azure credentials.

## Original root example and architecture

Deploy two HTTP containers in a shared Azure Container Apps environment. Only NGINX accepts requests from the internet. The Apache demo service is reachable from inside the environment. Both services send logs to one Log Analytics workspace.

```mermaid
flowchart TB
    client[Internet] -->|HTTPS| web
    subgraph env[Container Apps environment]
      web[NGINX · external ingress]
      internal[Apache · internal ingress]
      probe[Console inside web replica] -. HTTP smoke test .-> internal
    end
    web --> logs[Log Analytics]
    internal --> logs
```

The two images serve independent demo pages. The web server does not proxy to Apache. Use the internal smoke test below to demonstrate the network boundary.

## Design

- One reusable [service module](modules/service/main.tf) per entry in the services map. Stable keys let you add a service without reindexing the others.
- HTTP scaling targets 20 concurrent requests per replica. Dev can scale to zero. The prod example keeps two replicas per service to reduce cold starts. Web scales to five, Apache to three.
- Each app has a system-assigned identity with no role grants. Readiness checks use the HTTP root path. A single active revision gets all traffic.
- Terraform rejects multiple public services, invalid ports, untagged images and explicit latest tags. Version tags can still change. Use immutable image digests for repeatable releases.

## Check without Azure credentials

Use Terraform 1.11.4 on Linux. GitHub Actions runs these checks on pushes and pull requests. Mock plans exercise both replica policies and reject a second public endpoint.

```bash
terraform fmt -check -recursive
terraform init -backend=false -lockfile=readonly
terraform validate
terraform test -var-file=environments/dev.tfvars
terraform test -var-file=environments/prod.tfvars
```

## Launch the dev lab

Use an isolated Azure subscription, Azure CLI and Bash. Check that Central India has Container Apps quota. The deployment needs permission to create a resource group and resources. Ask the subscription owner to register Microsoft.App and Microsoft.OperationalInsights if needed. Ensure rg-aca-dev is unused.

**Cost:** Public ingress serves a sample page. Log ingestion and compute can incur charges. The prod example keeps four replicas running at minimum. Review the plan before approval.

```bash
az login
az account show --query '{name:name,id:id}' -o table
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init
terraform workspace select -or-create dev
terraform plan -var-file=environments/dev.tfvars -out=dev.tfplan
terraform show dev.tfplan
# Only after reviewing the saved plan
terraform apply dev.tfplan
```

## Verify both endpoints

```bash
curl -fsS --retry 5 --retry-all-errors "$(terraform output -raw public_url)"
az containerapp list -g rg-aca-dev --query '[].{App:name,Public:properties.configuration.ingress.external,Status:properties.runningStatus}' -o table
az containerapp logs show -g rg-aca-dev -n aca-dev-web --tail 20
```

Expect the NGINX welcome page and only aca-dev-web marked public. If the web replica has scaled to zero, request the public URL again. In the Azure portal, open the web app console, choose /bin/sh and run:

```sh
wget -qO- http://aca-dev-internal
```

Expect Apache's default page. If startup fails, inspect revision events for image pull limits and check that the container listens on the configured port.

## Change and clean up

Edit a replica cap in environments/dev.tfvars and review a fresh plan. To roll back, restore the previous configuration and re-plan. Keep state until cleanup finishes.

```bash
terraform workspace show  # confirm dev
terraform destroy -var-file=environments/dev.tfvars
```

The prod file is a sizing example. Use a separate workspace and matching variable file. Local state is for individual labs only. For a team, use separate Azure Blob state keys, Entra ID access, protected deployment environments and workload identity federation. Never commit state or saved plans.
