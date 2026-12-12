# azure-job-hunt-platform

Azure infrastructure for my own job search, built with Terraform.

Version 1 is a **surprise bill shield**: cost alarms that warn me before forgotten Azure resources turn into a bill.

## Features

- A $1 monthly budget on the whole subscription, with an email at 50% actual spend and at 100% forecast spend.
- A separate $1 budget for the project's resource group, with an email at 80% actual spend.
- The subscription budget lives in its own folder and state, so destroying the project can never remove it.
- Every resource is tagged with `project = jobhunt` and `managed_by = terraform`.
- Manual changes in the Azure portal (drift) are caught by `terraform plan` and reverted by `terraform apply`.

## Architecture

```mermaid
flowchart LR
    dev["Developer (WSL Ubuntu)"] -->|"terraform plan / apply"| azure["Azure subscription"]
    azure --> global["infra/global: subscription budget"]
    azure --> rg["rg-jobhunt-dev"]
    rg --> rgbudget["Resource group budget"]
    global -->|"alert emails"| mail["Email"]
    rgbudget -->|"alert emails"| mail
    dev -->|"pull request"| github["GitHub: main protected"]
```

Running costs are zero: resource groups and budgets are free.

## Technologies

| Area | What it uses |
|---|---|
| Infrastructure as code | Terraform 1.17, `azurerm` provider 4.x |
| Cloud | Microsoft Azure: resource groups, Cost Management budgets |
| Terraform features | `resource`, `data`, references between resources, tags, separate state per folder, saved plans |
| Development | WSL2 + Ubuntu, Azure CLI, VS Code with the HashiCorp Terraform extension |
| Version control | Git, GitHub Issues, pull requests, squash merge, branch rulesets, Conventional Commits |

## Design decisions

- **Budgets on two levels:** the subscription budget is the safety net; the resource group budget tracks the project's own spend.
- **Separate state for things that must never be destroyed:** the subscription budget lives in `infra/global`, so `terraform destroy` in `infra/envs/dev` cannot touch it.
- **Budgets are alarms, not brakes:** Azure keeps running resources after a budget is passed, so resources are destroyed after testing.
- **No secrets in the repo:** state files, `.terraform/`, `*.tfvars` and saved plans are ignored by Git; the subscription ID comes from an environment variable.
- **Protected `main`:** no direct pushes, no force pushes, no deletion; every change goes through an issue and a pull request.
- **Drift is tested on purpose:** tags were changed in the portal, caught with `terraform plan` and put back with `terraform apply`.

## Project layout

```
infra/global/       Subscription budget, always on, its own state
infra/envs/dev/     Resource group and its budget
.gitignore          Terraform state, .terraform/, *.tfvars, tfplan, crash.log
```

## Usage

Log in to Azure and point Terraform at the subscription:

```bash
az login
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
```

Create the subscription budget first, then the project:

```bash
cd infra/global
terraform init
terraform plan
terraform apply

cd ../envs/dev
terraform init
terraform plan
terraform apply
```

Run Terraform inside `infra/global` or `infra/envs/dev`, never in the repo root.

## Runbook

**Tear down the project**

```bash
cd infra/envs/dev
terraform plan -destroy
terraform destroy
```

The subscription budget in `infra/global` is not affected.

**Check for manual changes (drift)**

```bash
terraform plan
```

Any change made in the portal shows up as `~` (update) or `-` (remove). `terraform apply` puts the code's version back.
