# p1-surprise-bill-shield

# A1–A2 · WSL Ubuntu Kurma

WSL : Windows Subsystem for Linux

```powershell
wsl --install -d Ubuntu --web-download
```

klasik wsl -install Ubuntu yapmadim cunku reboot etsem bile kendiliginden acilmiyordu

```bash
sudo apt update
sudo apt upgrade -y
```

# A3–A5 · Ubuntu’ya Terraform, Azure ve Git Kurma

```bash
sudo apt install -y git
git config --global user.name "GITHUB_ADIN"
git config --global user.email "GITHUB_EPOSTAN"
```

```bash
sudo apt install -y gnupg software-properties-common curl
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update
sudo apt install -y terraform
```

```jsx
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

```bash
git --version
terraform version
az version
```

# B1 · Azure Portal’da Hesap Acma

[azure.microsoft.com/free](http://azure.microsoft.com/free) > **Azure Free Account secmelisin**

# C1 · SSH’tan Git’e Baglan

```bash
ssh-keygen -t ed25519 -C "GITHUB_EPOSTAN"
```

Uc soru soracak, hepsine **enter**

```bash
cat ~/.ssh/id_ed25519.pub
```

Ciktiyi, GitHub'da **Settings → SSH and GPG keys → New SSH key** yoluyla yapıştır.

Baglantiyi test et, sordugu soruya **yes** de 

```bash
ssh -T git@github.com
```

# C2 · Repoyu Olusturma ve Clone’lama

**2. Repoyu aç.** GitHub'da **New repository** ile yeni repo oluştur:

- İsim: `azure-job-hunt-platform`
- **Public** seç
- **Add a README file**'ı işaretle

```bash
mkdir -p ~/dev && cd ~/dev
git clone git@github.com:GITHUB_KULLANICI_ADI/REPO_ADI.git
cd azure-job-hunt-platform
mkdir -p infra/envs/dev docs/journal
code .
```

Eger VS Code acildiginda sol altta WSL: Ubuntu yazmiyorsa Extensions’tan Microsoft’un WSL eklentisini kur.

# C3 · .gitignore Dosyasini Olusturalim ve .gitkeep

```bash
.terraform/

*.tfstate

*.tfstate.*

*.tfvars

crash.log
```

```bash
touch docs/journal/.gitkeep infra/envs/dev/.gitkeep
```

boylece ici bos olan bu klasorleri de push yapar

# C4 · p1 Icin Branch Olusturma

```bash
git switch -c p1-surprise-bill-shield #-c, eger bu branch yoksa create yap demek
git branch #branchi goster
git add . #her seyi sepete ekle
git commit -m "very-first-commit"
git push -u origin p1-surprise-bill-shield #ilk defa branch push ederken. sonrasinda git push yeterli
```

# B2–B3 · Azure’a Baglanma

```bash
az login --use-device-code
az account show --output table
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
echo $ARM_SUBSCRIPTION_ID
```

# D1–D2 · Terraform Ilk [main.tf](http://main.tf) Dosyasi

infra/envs/dev/main.tf dosyasini ac

```bash
terraform {
    required_providers {
        azurerm = {
            source = "hashicorp/azurerm"
            version = "~> 4.0"
        }
    }
}

provider "azurerm" {
    features {}
}

resource "azurerm_resource_group" "jobhunt" {
    name = "rg-jobhunt"
    location = "australiaeast"
}
```

Sonra terminale bunu yaz

```bash
cd infra/envs/dev
terraform fmt
terraform init #providerleri yani Azure kuracak
```

# D3–D4 · Ilk Terraform Plan ve Apply

```bash
terraform plan
```

Mevcut degisikliklerini ve ne yapilacagini gosterir

```bash
terraform apply
```

Bu da plan’da double check yaptigin seyleri gerceklestirir yani deploy eder

# D4+ (Bonus) · Tfplan Kavrami???

```bash
.terraform/

*.tfstate

*.tfstate.*

*.tfvars

crash.log

tfplan
```

.gitignore’a tfplan ekle

infra/envs/dev/main.tf dosyasini ac, resource’a tags ekle

```bash
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "jobhunt" {
  name     = "rg-jobhunt-dev"
  location = "australiaeast"
  tags  = {
    project = "jobhunt"
    managed_by = "terraform"
  }
}
```

```bash
cd ~/dev/azure-job-hunt-platform/infra/envs/dev
```

```bash
terraform plan -out=tfplan
```

```bash
terraform show tfplan
```

```bash
terraform apply tfplan
```

isini bitirince de tfplani sil

```bash
rm tfplan
```

# D6–D7 · Subscription Budget ve Notification Kurma

infra/envs/dev/main.tf dosyasini ac

```bash
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "jobhunt" {
  name     = "rg-jobhunt-dev"
  location = "australiaeast"
  tags = {
    project    = "jobhunt"
    managed_by = "terraform"
  }
}

#alttaki kismi ekledik

data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "shield" {
  name = "budget-jobhunt-monthly"
  subscription_id = data.azurerm_subscription.current.id #id cekiyoruz
  amount = 1 #1 dolar
  time_grain = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z" #Bu time kismi da onemli
   }
  notification {
    enabled = true
    operator = "GreaterThan"
    threshold = 50 #yukaridaki amount'un yuzde 50si
    threshold_type = "Actual" #bu degerin kendisine ulastigi an
    contact_emails = ["c.tr.muslu@gmail.com","alex@muslu.co"]
    }
    notification {
    enabled = true
    operator = "GreaterThan"
    threshold = 100
    threshold_type = "Forecasted" #bu degere vuracagini anladigi an
    contact_emails = ["c.tr.muslu@gmail.com","alex@muslu.co"]
    }
  }
```

***data*** keyword’u, zaten sistemde var olan bir kaynagi point etmene yarar ki ileriki satirlarda mention edip kullanabilesin. ***resource*** ise yeni bir kaynak (variable) yaratmayi belirtir.

```bash
cd ~/dev/azure-job-hunt-platform/infra/envs/dev
terraform fmt
terraform validate
terraform plan
terraform apply
```

<aside>
❗

Her yeni terminal acisinda Terraform uzerinden Azure icin calisacaksan su kodu yaz

```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
```

</aside>

# D7+ (Bonus) · RG icin Budget ve Notification Kurma

infra/envs/dev/main.tf dosyasini ac

```bash
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "jobhunt" {
  name     = "rg-jobhunt-dev"
  location = "australiaeast"
  tags = {
    project    = "jobhunt"
    managed_by = "terraform"
  }
}

data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "shield" {
  name            = "budget-jobhunt-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 1
  time_grain      = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 50
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}

resource "azurerm_consumption_budget_resource_group" "jobhunt" {
  name = "budget-rg-jobhunt-dev"
  resource_group_id = azurerm_resource_group.jobhunt.id
  amount = 1
  time_grain = "Monthly"
    time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}
```

```bash
cd ~/dev/azure-job-hunt-platform/infra/envs/dev
terraform fmt
terraform plan
terraform apply
```

# E1–E3 · Portaldan Degisiklik Yapip Conflict Olusturma

1. Portalda **rg-jobhunt-dev**'i aç.
2. Sol menüden **Tags**'e gir.
3. Yeni bir etiket ekle: Name `owner`, Value **`alex`**.
4. Var olan `managed_by` etiketinin değerini `terraform` yerine **`portal`** yap.
5. **Apply**'a tıkla.

Sonra bash’e donup terraform plan yapmaya calistiginda, portal’daki degisikliklerini override yapmak icin seni uyardigini goreceksin. ama terraform apply demedigin surece override olmaz

```bash
cd ~/dev/azure-job-hunt-platform/infra/envs/dev
terraform plan
```

Ama tabii bu degisiklikleri geri almak yani override etmek istiyoruz.

```bash
terraform apply
```

# F1–F2 · Destroy Kavrami

```bash
terraform plan -destroy
```

Bir bak bakalim destroy neymis. Neleri silecek.

Destroy, apply’in tam tersidir.

Silecegi seyler sadece Azure uzerindeki kaynaklardir. Senin dosyalarini silmez.

```bash
terraform destroy
```

Ama unutma, hangi klasor konumunda destroy yaparsan oraya isler. Yani biz ust dizinde global klasoru acip oraya silinmesini istemediklerimizi koyacagiz ve devde calisirken zaman zaman silmek istediklerimizi destroy edecegiz.

```bash
mkdir -p ~/dev/azure-job-hunt-platform/infra/global
touch main.tf
```

Bu main dosyasini ac.

```bash
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_subscription" "current" {}

resource "azurerm_consumption_budget_subscription" "shield" {
  name            = "budget-jobhunt-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount          = 1
  time_grain      = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 50
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}
```

Alttaki de dev icindeki [main.tf](http://main.tf) dosyan olarak kalmali.

```bash
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "jobhunt" {
  name     = "rg-jobhunt-dev"
  location = "australiaeast"
  tags = {
    project    = "jobhunt"
    managed_by = "terraform"
  }
}

resource "azurerm_consumption_budget_resource_group" "jobhunt" {
  name              = "budget-rg-jobhunt-dev"
  resource_group_id = azurerm_resource_group.jobhunt.id
  amount            = 1
  time_grain        = "Monthly"
  time_period {
    start_date = "2026-12-01T00:00:00Z"
  }
  notification {
    enabled        = true
    operator       = "GreaterThan"
    threshold      = 80
    threshold_type = "Actual"
    contact_emails = ["c.tr.muslu@gmail.com", "alex@muslu.co"]
  }
}
```

Boylece yeni bir projeye gecerken eski RG destroy etmek istesen bile global ayarlarin korunur. 

# F3 · GitHub Issue ve Branch’ini Main ile Merge Etme

## Issue

1. GitHub'da reponu aç, **Issues → New issue**
    - **Başlık:** P1: Surprise bill shield with Azure budgets
    - **Status**: In progress
    - **Aciklama :**

```markdown
## Problem
While learning Azure, forgotten resources can quietly generate costs and lead to a surprise bill at the end of the month.

## Goal
Create an always-on cost alarm for the whole subscription and a separate budget for each project, all managed with Terraform.

## Acceptance criteria
- [x] Resource group `rg-jobhunt-dev` is created with Terraform and tagged (`project`, `managed_by`)
- [x] Subscription budget (`budget-jobhunt-monthly`, $1) alerts at 50% actual and 100% forecasted spend
- [x] Resource group budget (`budget-rg-jobhunt-dev`, $1) alerts at 80% actual spend
- [x] Manual change in the portal (drift) is detected by `terraform plan` and reverted with `terraform apply`
- [x] Subscription budget lives in `infra/global` with its own state, so `terraform destroy` in `infra/envs/dev` cannot remove it
- [x] Project resources are destroyed after testing
```

1. **Create** butonuna bas.

## **Pull Request**

1. Repo sayfanda sarı bir kutu çıkacak: "**p1-surprise-bill-shield** had recent pushes". Yanındaki **Compare & pull request**'e tıkla.
    - **base:** `main` ← **compare:** `p1-surprise-bill-shield`
2. Açıklama 

```markdown
## What changed
- Added `infra/envs/dev`: resource group `rg-jobhunt-dev` (tagged) and a resource group budget (80% actual alert)
- Added `infra/global`: subscription budget `budget-jobhunt-monthly` ($1, 50% actual + 100% forecasted alerts) with its own state
- Added `.gitignore` for Terraform files (`.terraform/`, state files, `*.tfvars`, `tfplan`)

## Why `infra/global` is separate
The subscription budget must stay on all the time. Keeping it in its own folder (and its own state) means `terraform destroy` in a project folder can never remove it.

## How it was tested
- `terraform plan` / `apply` for all resources, verified in the Azure portal
- Drift test: changed tags in the portal → `terraform plan` detected it → `terraform apply` reverted it
- Saved plan test: `terraform apply tfplan` twice → second run failed with "Saved plan is stale" (expected)
- `terraform destroy` in `infra/envs/dev` removed project resources; subscription budget in `infra/global` stayed

Closes #1
```

1. Sagda **assignees**’e kendini ekleyebilirsin.
2. **Create pull request** butonuna bas.

## Merge

1. Pull request sayfasının altındaki yeşil butonun yanında bir **ok (▾)** var. Tıklayınca üç seçenek çıkar:
    - **Create a merge commit**: Branch'teki bütün commit'leri olduğu gibi `main`'e taşır.
    - **Squash and merge**: Branch'teki bütün commit'leri **tek bir commit'e** sıkıştırıp `main`'e koyar.
    - **Rebase and merge**: Commit'leri tek tek `main`'in üstüne dizer.
2. **Squast and merge** olana bas.
3. **Delete branch** butonuna BASMA.

## Pull Main Branch

Proje ana dizinine gel.

```bash
git switch main
git pull
```

## Main’i Kilitleme

1. **Repo Sayfasi → Settings** → sol menüde **Rules** → **Rulesets** → **New ruleset** → **New branch ruleset**
2. **Ruleset Name:** `protect-main`
3. **Enforcement status:** **Active**
4. **Target branches** → **Add target** → **Include default branch**. Default branch `main` olduğu için bu kural `main`'e uygulanacak.
5. **Rules** bölümünde şunları işaretle:
    - ✅ **Restrict deletions**: `main` silinemesin
    - ✅ **Block force pushes**: `main`'in geçmişi zorla değiştirilemesin
    - ✅ **Require a pull request before merging**: Açılan ayarlarda **Required approvals**'ı **0** yap. Tek başına çalıştığın için kendi PR'ını onaylayamazsın, 1 yaparsan hiçbir şeyi merge edemezsin. Gerçek bir takımda bu değer genelde 1 ya da 2 olur.
    - ❌ Require an additional approval for unattributed Copilot pull requests (unselect yap)
6. En alttaki **Create**'e bas.