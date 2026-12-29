# Entra App Access Auditor

A read-only PowerShell tool that finds risky app registrations in a Microsoft Entra tenant and ranks them, so you know which one to fix first and why.

![The report, with the worst app at the top](docs/report.png)

## Why

App registrations pile up. Some have expired secrets, some have no owner, and some can read every mailbox. Looking at each problem separately doesn't tell you where to start. This tool joins the problems for each app into one list, worst first, with a suggested fix for each.

## What it checks

| Check | Flags an app when | Points |
| --- | --- | --- |
| Permissions | It has been granted a high-risk Microsoft Graph application permission | 3 |
| Owners | It has no owner, or only disabled owners | 2 |
| Credentials | A secret or certificate has expired, or expires within 30 days | 1 |

Each failed check adds its points once, and the highest total comes first. The high-risk permissions, and the reason for each, are in [HighRiskPermissions.csv](src/HighRiskPermissions.csv).

## Run it

You need [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) and someone who can grant admin consent in the tenant.

**1. Install the Graph modules**

```powershell
Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Applications -Scope CurrentUser
```

**2. Create an app registration for the tool to sign in through**

In the [Entra admin center](https://entra.microsoft.com), create a new registration for accounts in your organization only.

- Redirect URI: **Public client/native**, `http://localhost`
- On Windows, also add this redirect URI under **Mobile and desktop applications**: `ms-appx-web://Microsoft.AAD.BrokerPlugin/YOUR_CLIENT_ID`
- API permissions: Microsoft Graph, **Delegated**, `Application.Read.All` and `User.Read.All`, with admin consent granted
- Don't create a secret. The tool doesn't use one.

**3. Run the audit**

```powershell
git clone https://github.com/yungkolt/AppAudit.git
cd AppAudit
./Invoke-AppAudit.ps1
```

Enter the client ID and tenant ID when asked, then sign in. The tool prints a summary and writes `report.html` and `report.csv` to the `reports` folder. That folder is ignored by Git, because reports describe real apps.

## Access it needs

| Delegated permission | Why |
| --- | --- |
| `Application.Read.All` | List apps with their credentials, owners and granted permissions |
| `User.Read.All` | See whether an owner's account is disabled |

Both are read-only, and the tool warns you if its session has any others. Someone who got hold of this access couldn't change anything, but they could see which apps are worth attacking, so treat the reports as sensitive.

## How it works

1. **Collect:** `Get-AppRegistration` reads everything from Graph and returns plain objects.
2. **Check:** three `Test-App...` functions look at those objects and return findings. They never contact Graph, so they can be tested offline.
3. **Score:** `Get-AppScore` adds up the findings for each app.
4. **Report:** `Export-AuditReport` writes the HTML and CSV files.

| Folder | Contents |
| --- | --- |
| `src` | The auditor's functions and the high-risk permission list |
| `tests` | Pester tests, run on every pull request |
| `test-tenant` | Scripts that create and remove 10 fake apps. They need write access, so only use them in a test tenant. |
| `docs` | Test results, expected findings and design decisions |

## Does it work?

I tested it against 10 fake apps with known problems, after writing down what it should find. It reported all 9 expected findings and didn't flag the 3 apps that were fine. See the [results](docs/RESULTS.md), including what it missed.

It has only been run in one small test tenant with 17 app registrations.

## What it doesn't check

- Delegated permissions
- Outside apps that were approved in the tenant but aren't registered there
- Permissions on APIs other than Microsoft Graph, such as Exchange or SharePoint
- High-risk permissions that aren't on the list

For much broader coverage of tenant security settings, use [Maester](https://maester.dev). This tool only answers one question: which app should I fix first, and why?

## Run the tests

```powershell
Install-Module Pester -Scope CurrentUser
Invoke-Pester -Output Detailed
```

The reasons behind the main design choices are in [DECISIONS.md](docs/DECISIONS.md).

