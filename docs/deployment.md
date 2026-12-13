# Deployment

How to set up the Request Help agent in an environment. The project has only one environment (Request Intake Dev), where the agent was built by hand. The import steps below follow the standard solution import and have not been run against a second environment.

## Before you start

- The `RequestIntakeApproval` solution is installed in the target environment, with its SharePoint site, Requests list and connection set up. This solution reuses its `ria_SiteUrl` and `ria_RequestsList` variables and its `ria_sharedsharepointonline` connection reference, so it has to be there first.
- Copilot Studio licensing that allows publishing. An individual Copilot Studio trial can't publish agents. In Dev I used the tenant trial license (message capacity) plus a user license for the maker.
- The Power Platform CLI (`pac`) and PnP.PowerShell, with a PnP app registration for the tenant.

## 1. Create the help library

Build the Word files if the Markdown changed, then create the library and upload them:

```
python3 scripts/build_knowledge_docs.py
pwsh ./scripts/Provision-HelpLibrary.ps1 -SiteUrl https://<tenant>.sharepoint.com/sites/<site> -ClientId <PnP app ID>
```

Run it with `-WhatIf` first to see what it will do. Note the library's ID for the settings file.

## 2. Fill in the settings file

Copy `solution/deployment-settings.template.json` to `solution/deployment-settings.<env>.json` (ignored by git) and fill in:

- `ria_SiteUrl`: the site URL
- `ria_RequestsList`: the Requests list ID
- `ria_HelpLibrary`: the Request Help library ID. Nothing reads this yet (see step 4), but it records which library the environment uses
- the SharePoint connection ID for `ria_sharedsharepointonline`

If `RequestIntakeApproval` already set the first two in this environment, use the same values.

## 3. Import the solution

```
pac auth create --environment https://<org>.crm.dynamics.com
pac solution import --path out/RequestHelpAgent_managed.zip --settings-file solution/deployment-settings.<env>.json
```

`out/` comes from `scripts/Export-Solution.ps1`. It isn't committed, so run the export from Dev first, or pack `solution/src` with `pac solution pack`.

## 4. Point the knowledge at the new library

Copilot Studio's SharePoint knowledge stores the library address itself and doesn't take an environment variable. In Copilot Studio, open the agent, remove the Request Help library knowledge source and add the new library's URL (`https://<tenant>.sharepoint.com/sites/<site>/RequestHelp`). This is the one setting that isn't driven by the settings file.

## 5. Check the agent flow

Open Request Help - Check Request Status and make sure it's turned on and using the right connection. Then check the agent's Tools page still lists it. In Copilot Studio only flows that start with "When an agent calls the flow" can be added as tools.

## 6. Give requesters access

- **Site access.** Add requesters to the site's Visitors group (Read), or another group with read access to the Request Help library and the Requests list. The knowledge search only returns files the person can open, and the status tool runs in Invoker mode with the person's own access.
- **Give SharePoint a few minutes.** In testing, a knowledge question asked right after a permission change failed, and the same question worked about six minutes later.

## 7. Publish and share

1. The exported agent is set to publish on import. Check that it shows Published in Copilot Studio, and publish it if it doesn't.
2. Add the Teams and Microsoft 365 channel. In Dev the agent is available in Teams only, and that choice can't be changed after publishing.
3. Share the agent with the requesters (Can use). Publishing doesn't share it. Before sharing, other users got "Your organization has prevented this agent from being installed."
4. Requesters add the agent in Teams from the link in the channel settings.

## 8. Smoke test

Run the paths in [test-log.md](test-log.md) with two users: a knowledge question, your own request, an unknown number, someone else's request, and an off-topic question.

## Cost

Each agent response and each run of the agent flow uses Copilot Credits from the environment's capacity.
