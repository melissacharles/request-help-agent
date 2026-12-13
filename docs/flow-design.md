# Flow design

One agent flow, inside the `RequestHelpAgent` solution.

The agent can only call Copilot Studio agent flows, not Power Automate cloud flows. Both are stored as workflows in Dataverse, and the `modernflowtype` column tells them apart (0 for a Power Automate flow, 1 for a Copilot Studio flow). I first created this one as a Power Automate flow, the same way as the intake flows, and the agent's tool picker didn't list it. Setting `modernflowtype` to 1 on the existing flow fixed it, with no change to the definition.

Agent flow runs are billed against Copilot Studio capacity (Copilot Credits), not a Power Automate license. In my dev tenant that's the Copilot Studio trial.

## Request Help - Check Request Status

**Trigger:** *When an agent calls the flow*, with two inputs:

| Input | Type | Filled in by |
|---|---|---|
| RequestNumber | Number | The person, when the agent asks for it |
| RequesterEmail | Text | The agent, from the signed-in user. Never from what the person types |

```
Initialize lookup result                      starts as Error
Initialize request title / status / stage / current approver

Try (Scope)
  Get the request                             SharePoint Get item, ria_SiteUrl + ria_RequestsList, ID = RequestNumber
  Check the request belongs to the person asking
                                              RequesterEmail on the item = RequesterEmail input, trimmed, case ignored
    yes: Record the request as found
         Record the title / status / stage / current approver
    no:  Record the request as not yours      nothing else about the request is returned

Catch (Scope, runs after Try has failed or timed out)
  Check the request was not found             Get item returned 404 or 400
    yes: Record the request as not found
    no:  Record the lookup as failed          stays Error

Respond to the agent                          runs after Catch succeeded or was skipped
                                              result, title, status, stage, approver
```

**Outputs:**

| Output | Values |
|---|---|
| result | `Found`, `NotYours`, `NotFound` or `Error` |
| title | Request title, only when Found |
| status | Status choice value, only when Found |
| stage | For example `2 of 2`, or `Not started` when no stage has begun |
| approver | Current approver email, or `None` |

## Notes

- There is one response action at the end instead of one per branch. Every path sets the same variables, so the agent always gets the same shape back, and a failure inside Try still reaches the response through Catch.
- A request that belongs to someone else returns `NotYours` with every other field empty, so the flow never leaks a title or approver to the wrong person.
- SharePoint returns number columns such as `CurrentStage` as decimals. Functions like `empty()` only accept text, arrays and objects, so a missing stage is checked with `equals(..., null)`, and numbers are shown with `formatNumber(..., '0')` so they read `2`, not `2.0`. My first version used `empty()` on the stage number and failed on every found request. Catch turned that into an `Error` response, which is how I spotted it in testing.
- The flow runs under the SharePoint connection reference, not as the person asking. The email check is what limits each person to their own requests, which is why the agent has to supply the email from the sign-in.

## Tests

Run from the flow's manual test, before the agent existed:

| Input | Result |
|---|---|
| #3, the requester's own email | `Found`, Approved, `2 of 2`, the stage 2 approver |
| #3, a different user's email | `NotYours`, other fields empty |
| #999 | `NotFound` |
