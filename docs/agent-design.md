# Agent design

The **Request Help** agent is built in Copilot Studio, in the Request Intake Dev environment, inside the `RequestHelpAgent` solution.

## Settings

| Setting | Value | Why |
|---|---|---|
| Authentication | Authenticate with Microsoft | The agent needs to know who is asking, so it can pass their email to the status lookup, and SharePoint knowledge only works for signed-in users |
| Knowledge | Request Help library on the requests-dev site | The only source the agent answers from |
| Tools | Request Help - Check Request Status (agent flow) | Looks up one request for the signed-in person |
| Web search | Off | The default "Search all websites" knowledge was removed, so answers can't come from the public web |
| Work IQ | Off | The default Work IQ tool was removed. The agent doesn't need anyone's Microsoft 365 data |

## Instructions

The instructions tell the agent to:

- answer only from the Request Help knowledge, and give the platform admin contact when it can't,
- use the status tool when someone asks about a specific request, ask for the number if it's missing, and never ask for an email address,
- share only what the tool returns, with a clear reply for `NotYours`, `NotFound` and `Error`,
- point to the Request form or the My Requests app for anything it can't do (submit, change, approve, cancel),
- decline anything unrelated to requests.

## How the status lookup gets the person's email

The tool has two inputs. `RequestNumber` is filled by the agent from the conversation. `RequesterEmail` is set to the formula `=System.User.Email`, so it always comes from the sign-in and the person can't type someone else's address.

In the tool settings, the Custom value option only lets you pick a variable. My first attempt created an agent variable with the default value `=System.User.Email`. That value was passed to the flow as the literal text `=System.User.Email`, so every lookup came back `NotYours`. The check failed safely, but nobody could see their own requests. Binding the tool input straight to the formula in the tool's definition (`value: =System.User.Email`) fixed it.

## Topics and handoff

This version of Copilot Studio builds agents from instructions, tools and knowledge, and has no separate topic canvas. The status check is the tool plus the instructions above, not a hand-built topic. Handoff is a message with the platform admin contact. A live handoff to a person would need Dynamics 365 Contact Center, which this project doesn't use.

## Known limits

- The knowledge source is the library's URL. Copilot Studio's SharePoint knowledge doesn't take an environment variable, so this is the one address that has to be changed by hand in each environment. The solution's `ria_HelpLibrary` variable records the library's ID, but nothing reads it.
- The tool runs in Invoker connection mode, so the SharePoint lookup may run with the asking person's own access. Requesters already need read access to the Requests list for the My Requests app.
