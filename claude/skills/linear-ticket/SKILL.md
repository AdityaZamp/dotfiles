---
name: linear-ticket
description: Keep a Linear ticket in step with my coding work. Use when starting work on a feature, bug fix or change, when a PR is raised for it, when I say a PR merged, or when asked which ticket the work belongs to.
---

Every piece of code work I do has one Linear ticket in the **Product** team (key `PRO`), assigned to me, in the current cycle, whose status moves as the work moves. Use the Linear MCP tools (`mcp__linear__*`). Call `GetCurrentUser` once for my user id. The calls below use these exact shapes, and the server rejects others:

| Need | Call |
| --- | --- |
| My open tickets | `ListIssues` with `view: {type: "User", userId: <me>, facet: "assigned"}`, `filter: {status: {$is: ["In Progress", "In Review", "Todo", "Backlog"]}}`, `limit: 50` |
| Ones I created lately | `ListIssues` with `view: {type: "User", userId: <me>, facet: "created"}`, `filter: {createdAt: {$after: "-P14D"}}`, `limit: 50` |
| Search | `SearchEntities` with `entityType: "Issue"`, `queries: ["<2 to 4 words>", "<other wording>"]` |
| Create | `CreateIssue`, step 2 |
| Change status | `UpdateIssue` with `issue: {id: <the ticket's UUID, not PRO-123>}`, `state: {name: "In Progress"}` |

Skip this for work that changes no code: answering questions, reviewing someone else's PR, exploring.

## 1. Find the ticket

A duplicate ticket is worse than asking me, so a new ticket is the last resort. Run these in order and stop at the first hit. A ticket id from any team counts (`PRO-`, `FRO-`, `MAC-`, ...): use the ticket the work already has rather than adding a Product one beside it.

1. **This session.** If the skill already ran in this conversation, reuse that ticket id.
2. **This branch.** `git config --get branch.$(git branch --show-current).linearTicket`. Step 2 writes it, so a branch I came back to in a new session still knows its ticket.
3. **Ids in plain sight.** A ticket id in what I said, the branch name, the commit messages since the base branch, or the open PR's title or body (`gh pr view --json title,body`).
4. **My open tickets.** I have more than 50, so while the result says `hasMore: true`, call again with `skip` raised by 50. Read every title. Reading them is more reliable than search.
5. **Recent creations.** This catches a ticket an earlier session created under different wording.
6. **Search.** One call with two or three wordings: the key words from the work, a synonym, and the component or route name. It covers every team and assignee. Skip results that are `Canceled` or `Duplicate`.

Judge each result by whether its title or description describes the same change, not by shared words alone. Then:

- **Exactly one match** that is open and assigned to me or unassigned: use it.
- **A match assigned to someone else**: they may already be on it. Show me its id, title, status and assignee, and ask me to confirm with that person whether to share it, take it over, or open a separate ticket. Ask once per piece of work, and create or reassign nothing until I answer.
- **A match that is `Done`**: ask me whether this is a follow-up (new ticket, with `relationships: [{isRelatedTo: <old UUID>}]`) or a reopen.
- **Several plausible matches, or one you are unsure of**: list them with id, title and status, and ask me which. Create nothing until I answer.
- **Nothing plausible after all six checks**: go to step 2.

Done when you hold one ticket id, or have run all six checks and found nothing.

## 2. Create it when missing

1. `CreateIssue` with `team: {key: "PRO"}`, `assignee: {id: <me>}`, `cycle: {type: "current"}`, `state: {name: "Todo"}`, a title naming the user-visible change, and a two or three sentence description: the problem and the intended change.
2. Record it on the branch: `git config branch.$(git branch --show-current).linearTicket PRO-<n>`. This is local git config, so it never reaches the remote.

Done when the ticket exists and the branch records it. Tell me its id and URL in one line.

When step 1 found an existing ticket, record it on the branch the same way (step 2.2), so the next session hits check 2.

## 3. Move the status with the work

| Moment                                            | Status        |
| ------------------------------------------------- | ------------- |
| Ticket just created, nothing written yet          | `Todo`        |
| First code edit for this work                     | `In Progress` |
| PR raised (`gh pr create` succeeded)              | `In Review`   |
| PR merged, confirmed on GitHub                    | `Done`        |

Statuses only move forward along that table. A ticket already `In Review` stays there while I address review comments. Merging does not move the ticket by itself. When I say a PR merged, confirm it with `gh pr view <n> --json state,mergedAt,baseRefName`, then move every ticket it closes to `Done`. Leave a ticket `In Review`, and tell me why, while another PR for it is open or while the PR has only merged into another feature branch.

When the PR is raised:

- Put the ticket id in the PR template's "Closes Issue" field (`Closes PRO-<n>`), so the PR and ticket link.
- `UpdateIssue` with `links: [{url: <PR url>, title: "PR #<n>"}]` alongside the status change.

A ticket in another team uses that team's matching status name, so read the status names on its other tickets first. Mention each change in one line ("PRO-123 → In Progress").
