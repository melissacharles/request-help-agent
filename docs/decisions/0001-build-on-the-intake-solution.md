# 0001. Build on the intake solution instead of copying it

**Status:** Accepted

## Context

The agent needs the same SharePoint site and Requests list as the request intake platform ([request-intake-approval](https://github.com/melissacharles/request-intake-approval)), and the same SharePoint connection. I could either give this solution its own copies of those variables and the connection reference, or reuse the ones the intake solution already has.

## Decision

- The `RequestHelpAgent` solution reuses `ria_SiteUrl`, `ria_RequestsList` and `ria_sharedsharepointonline` from `RequestIntakeApproval`, under the same `ria` publisher.
- It adds one variable of its own, `ria_HelpLibrary`, which records the Request Help library's ID. It sits under `ria_SiteUrl`, like the intake list variables.

  Update: nothing reads `ria_HelpLibrary` yet. The agent's SharePoint knowledge stores the library URL and doesn't take an environment variable, and the provision script takes the library name as a parameter. I kept the variable so each environment still records which library it uses.
- Only the variable definitions are in the solution. Their values stay in each environment and come from the deployment settings file.

## Consequences

- `RequestIntakeApproval` has to be installed first. The agent can't do anything useful without the intake platform anyway.
- A site or list change is made once and both solutions pick it up.
- Adding an existing variable to a second solution also adds its current value unless subcomponents are left out. I hit this when I set the solution up and took the Dev values back out. When adding existing variables, set `DoNotIncludeSubcomponents` to true, then check the solution has no variable values before exporting.
