# Handover Hub

**Take over a committee role without starting from scratch.**

Handover Hub is a web app that helps student societies keep their knowledge when committees change. For each role it brings together the role guide, an onboarding checklist, who owns each relationship, a shared task tracker, a decision log, a named buddy and handover notes from the previous holder, so a new member can find what they need without chasing the person who had the role before them.

**Live demo:** <https://handover-hub-lac.vercel.app>

It was built as the practical action for a Trinity College Dublin research project on knowledge transfer in student societies, and is set up for the Claude Builder Club's Partnerships & Outreach Lead role.

---

## Why it exists

Research for the project found three recurring problems when student committees hand over roles:

| Problem | What Handover Hub does about it |
|---|---|
| **Outdated documentation**: a shared contact sheet nobody kept current | Outreach contacts and the role guide are flagged **Stale** after 30 days; anyone can mark them as checked |
| **Unclear guidance and coordination**: two members emailing the same company | The task tracker warns when a task or contact is already owned by someone else |
| **Reliance on experienced members**: asking one senior person for everything | An onboarding checklist with direct links, a decision log that records *why*, handover notes, a named buddy with in-app messages, and an AI assistant that answers from the role's own content |

## Features

| Page | What it does |
|---|---|
| **Dashboard** | Handover completeness, onboarding progress and a "needs attention" list: stale contacts, due steps, unowned tasks, duplicate work. Shows a pulsing **Start onboarding** prompt to brand-new members. |
| **Role guide** | Responsibilities, a typical week, peak workload, and the role's **outreach contacts**: each company or partner, its CBC owner and what to ask them about. |
| **Onboarding** | Day-1 and week-1 checklist. Each member ticks their own steps; due dates count from when they joined. Steps link straight to the document (**Open ↗**) or app page (**Go →**) they refer to. |
| **Contacts** | The committee directory: everyone's role, email, and when they joined or left (**Current member** if still on the committee). |
| **Tasks** | Shared board (To do, In progress, Done). Warns about overlapping work before you save. |
| **Decision log** | What was decided, why, and what was tried before. Searchable. |
| **Buddy & check-in** | The new member's buddy, a bookable week-1 check-in (booking it messages the buddy) and private notes only the member can see. |
| **Messages** | Private messages between members, with an unread badge in the sidebar. |
| **Ask assistant** | Answers questions using only the role's content and lists the sources it used. Runs on Claude Haiku 5.5 on the server, so the API key never reaches the browser. |
| **Handover notes** | The role's handover in five numbered sections, written by the previous lead and kept current by whoever holds the role. Shows who last edited each section. |
| **Lead view** | For society leads: completeness, stale items and check-in status for every role, a CSV export, and recent assistant questions. |

Members can also change their name and password under **Account settings** in the sidebar menu.

## Demo data

This is a **demonstration workspace**. To make it realistic without exposing anything private:

- **Adapted from the Claude Builder Club's onboarding document (2 Oct 2026):** partner names, deals, outreach rules, decisions and lessons, and four committee members referred to by first name and initial (Adam B., Pavlo K., Brian W., Roman M.).
- **Removed:** every personal contact detail from that document: partner contacts' names, emails, phone numbers and handles. Each partner lists its CBC owner to ask instead.
- **Fictional:** all emails (`@cbc.example`), the other committee names, the test accounts, tasks, due dates, check-ins and messages.

The same notice is shown on the sign-in page and in the app's footer.

## Test accounts

All accounts share one password, provided separately (it is not stored in this repository).

| Email | Who | Shows |
|---|---|---|
| `tester@handoverhub.test` | A brand-new member | The first-day experience, from a clean start |
| `ambassador@handoverhub.test` | CBC Ambassador: buddy and society lead | Replying to messages and the Lead view |
| `roman.incoming@handoverhub.test` | Roman M., incoming Partnerships & Outreach Lead | The account used in the user test |
| `tester2@handoverhub.test` | A second new member | A spare clean account |

## How it's built

| Part | Technology |
|---|---|
| Front end | React 18, TypeScript, Vite, Tailwind CSS 4 |
| Accounts and database | Supabase: email/password sign-in, Postgres, row level security |
| Hosting | Vercel: the static site plus two serverless functions in `api/` |
| AI assistant | Claude Haiku 5.5 through the Anthropic SDK, called only from `api/ask.ts` |
| Keep-alive | A daily GitHub Action and a Vercel cron call `/api/keepalive`, which writes a heartbeat row so the free Supabase project never pauses |

Everything runs on free tiers. The only cost is the assistant: each question costs a fraction of a cent, and each member is limited to 40 questions a day.

```
api/
  ask.ts                 POST /api/ask: the assistant (server only)
  keepalive.ts           GET /api/keepalive: daily database heartbeat
.github/workflows/
  keepalive.yml          calls the keep-alive every day
scripts/
  seed.ts                npm run seed: demo content and test accounts
  seed-data.ts           the demo content
supabase/
  schema.sql             tables, triggers and row level security (fresh projects)
  migrations/            002–006, for projects created from an older schema
src/
  auth/                  sign-in, sign-up and session
  components/ui/         shared design pieces (Card, Pill, Button, forms, modal, menu, toast)
  components/layout/     sidebar shell, account settings, error boundary
  lib/                   types, Supabase queries, metrics, dates, navigation, config
  pages/                 one file per screen
  workspace/             loads the selected role and provides one way to save changes
```

## Privacy and security

- **Row level security** is on for every table. Signed-in members share the role's content; checklist ticks and private notes belong to their owner; messages are visible only to their sender and recipient; only leads can read everyone's assistant questions.
- **No secrets in the browser:** the Anthropic key and the Supabase secret key stay on the server or on the developer's machine. The publishable Supabase key in the page can't read any data without signing in.
- **Roles can't be self-promoted:** sign-up allows "incoming" or "outgoing" member, never "lead".
- **No password-reset emails:** Supabase's free mailer only delivers to the project team, so a lead resets passwords in the Supabase dashboard.

## Run it yourself

**1. Supabase.** Create a free project at [supabase.com](https://supabase.com). In the **SQL Editor**, run `supabase/schema.sql`; for a project created from an older version, run the files in `supabase/migrations/` in order instead. Under **Authentication → Sign In / Providers → Email**, turn off **Confirm email**.

**2. Environment.** Copy `.env.example` to `.env.local` and fill it in:

| Variable | Used by |
|---|---|
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` | Browser and server (safe to expose) |
| `SUPABASE_SECRET_KEY` | The seed script only, on your machine. Never add it to Vercel. |
| `TEST_USER_PASSWORD` | The password given to every test account |
| `ANTHROPIC_API_KEY` | The assistant, in `api/ask.ts` |

**3. Demo data.** Run `npm install`, then `npm run seed`.

> `npm run seed` resets the demo content, test-account passwords and checklist progress. `npm run seed:fresh` also clears test accounts' messages, notes and assistant questions. Neither should be run on a workspace with data you want to keep.

**4. Run locally.** `npm run dev`, then open <http://localhost:5173>. The assistant works locally too.

**5. Deploy.** Import the repository on [vercel.com](https://vercel.com), add `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` and `ANTHROPIC_API_KEY` as environment variables, and deploy. Redeploy whenever you change a variable.

| Command | Does |
|---|---|
| `npm run dev` | Local development server, including the API routes |
| `npm run build` | Type-check and build for production |
| `npm run seed` | Reset the demo content and test accounts |
| `npm run seed:fresh` | Same, and clear test accounts' messages, notes and questions |
