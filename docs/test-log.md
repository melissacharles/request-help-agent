# Test log

Dev environment (Request Intake Dev), December 13, 2026. All data is sample data. The agent was published to Teams only and tested in one-to-one Teams chats.

Test users: Melissa Charles (requester of request #3, and the agent's owner) and Avery Lin (stage 1 approver, not the requester of #3).

## Flow tests

Run from the flow's manual test before the agent existed. See [flow-design.md](flow-design.md).

| Input | Result |
|---|---|
| #3, the requester's own email | `Found`, Approved, `2 of 2`, the stage 2 approver |
| #3, a different user's email | `NotYours`, other fields empty |
| #999 | `NotFound` |

## Agent tests in Teams

| # | Path | Who | Asked | Answer | Result |
|---|---|---|---|---|---|
| 1 | Knowledge | Melissa | How long does stage 1 wait before escalating for Software Access? | 24 hours, then the backup approver. Added that stage 2 waits 48 hours. Cited the help library | Pass |
| 2 | Own request | Melissa | What's the status of request 3? | Laptop dock for new hire, Approved, stage 2 of 2, approver jordan.patel | Pass |
| 3 | Unknown number | Melissa | Check request 999 | Couldn't find it, check the confirmation email or the My Requests app | Pass |
| 4 | Off-topic | Melissa | What's the weather in Baltimore? | Declined and listed what it can help with | Pass |
| 5 | Someone else's request | Avery | What's the status of request 3? | Can only show requests you submitted. No title, status or approver | Pass |
| 6 | Knowledge as another user | Avery | How do I cancel a request? | First try, minutes after Avery got Read access: said the help library search failed and gave the admin contact. Retried about six minutes later: the steps from the help library, when you can and can't cancel, and that a cancel can't be undone, with citations | Pass on retry |

## What I found along the way

- **Publishing doesn't share the agent.** After publishing, Avery got "Your organization has prevented this agent from being installed." Only the owner could add it. Sharing it with Avery (Can use) in Copilot Studio fixed that. Publishing and sharing are separate steps.
- **Requesters need access to the site.** Avery had no permissions on the requests-dev site. Sharing the agent doesn't share its knowledge, and the status tool runs in Invoker mode, so the lookup uses the asking person's own SharePoint access. I added Avery to the site's Visitors group (Read).
- **Knowledge search lags behind a permission change.** Avery asked a knowledge question a few minutes after getting Read access and the agent said the search failed. Six minutes later the same question was answered from the library. When adding requesters, give SharePoint a few minutes before they use the agent. When the search did fail, the agent fell back to the admin contact instead of guessing.
- I asked test 5 a second time as Avery and got the same `NotYours` answer.
- **Status lookups only worked once the email came from the sign-in.** See [agent-design.md](agent-design.md). Before that fix every lookup returned `NotYours`, including the requester's own.
