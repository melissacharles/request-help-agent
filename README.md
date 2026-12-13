# Request Help agent

A Copilot Studio agent that answers questions about my request intake platform and checks the status of a request, right in Teams.

It builds on [request-intake-approval](https://github.com/melissacharles/request-intake-approval), the Power Platform intake and approval system I built before this. People submit requests there through a Microsoft Form and track them in the My Requests app. This agent gives them a quicker way to ask "how long does stage 1 take?" or "where is request 12?" without opening anything.

![Avery asks the agent in Teams how to cancel a request](docs/images/teams-conversation.png)

## What it does

- **Answers questions from a help library.** Six short help articles live in a SharePoint document library called Request Help. The agent answers only from those, with citations, and gives the platform admin contact when the library doesn't cover the question.
- **Checks the status of a request.** Ask about a request number and the agent calls an agent flow that reads the Requests list. It returns the title, status, current stage and approver, but only if the person asking is the requester.
- **Keeps people to their own requests.** The flow gets the asker's email from their sign-in (`System.User.Email`), never from the chat, and compares it with the request's requester email. Someone else's request comes back as `NotYours` with no details.
- **Handles the edges.** Unknown numbers get a "couldn't find it" reply that points to the confirmation email and the My Requests app. Lookup errors and anything the agent can't do (submit, change, approve, cancel) get the admin contact or a pointer to the right place. Off-topic questions are declined.

## How it's built

| Part | What it is |
|---|---|
| `RequestHelpAgent` solution | Unmanaged solution with the `ria` publisher. Holds the agent, its knowledge source and tool, the status flow, three environment variable definitions and the SharePoint connection reference |
| Request Help agent | Copilot Studio agent with Microsoft authentication, published to Teams. Built from instructions, one knowledge source and one tool |
| Request Help library | SharePoint document library on the requests-dev site, with versioning on |
| Request Help - Check Request Status | Agent flow (called by the agent) with Try and Catch scopes. Returns `Found`, `NotYours`, `NotFound` or `Error` |
| Environment variables | `ria_SiteUrl` and `ria_RequestsList` (reused from the intake solution), and `ria_HelpLibrary`, which records the help library's ID. Nothing reads `ria_HelpLibrary` yet |
| Connection reference | `ria_sharedsharepointonline` (reused from the intake solution) |

![The agent's setup in Copilot Studio](docs/images/agent-setup.png)

More detail:

- [Agent design](docs/agent-design.md): settings, instructions, how the email reaches the flow, and known limits
- [Flow design](docs/flow-design.md): the status lookup, its inputs and outputs, and error handling
- [Test log](docs/test-log.md): flow tests and six tests in Teams with two users
- [Deployment](docs/deployment.md): how to set it up in an environment
- [Decision record](docs/decisions/0001-build-on-the-intake-solution.md): why this solution reuses the intake solution's variables and connection reference

## Repo layout

```
knowledge/            Help articles as Word files (what's in the library)
knowledge/src/        The same articles in Markdown (the source)
scripts/              Build, provisioning and export scripts
solution/src/         The RequestHelpAgent solution, unpacked
solution/deployment-settings.template.json
docs/                 Design notes, test log, deployment steps, screenshots
```

## Scripts

| Script | What it does |
|---|---|
| `scripts/build_knowledge_docs.py` | Builds the Word files in `knowledge/` from the Markdown in `knowledge/src/` (needs `python-docx`) |
| `scripts/Provision-HelpLibrary.ps1` | Creates the Request Help library on a site and uploads the Word files (PnP.PowerShell). Supports `-WhatIf` |
| `scripts/Export-Solution.ps1` | Exports the solution (unmanaged and managed) with the Power Platform CLI and unpacks the unmanaged one into `solution/src`. Warns if environment variable values were exported |

## Environment

Built and tested in a Microsoft 365 trial tenant with sample data only, in one Dev environment. Copilot Studio here uses the tenant trial license (message capacity) and a user trial license for the maker. Each agent response and each agent flow run uses Copilot Credits.
