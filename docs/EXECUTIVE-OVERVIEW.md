# AutoCanada Dealership Priority Dashboard — Executive Overview

Prepared for: Chief Operating Officer
Prepared by: Marketing (VP of Marketing)
Status as of: December 2, 2026

---

## 1. What it is, in one paragraph

A private web dashboard that ranks all 69 AutoCanada dealerships by how urgently they need marketing help. It compares each store's current period to its previous period on leads, sales, closing percentage and ad spend, rolls that into a single 0–100 priority score, explains why each store scored the way it did, and lets the team assign and track a follow-up plan per store. It sits alongside Tableau: Tableau remains the source of the numbers, and this tool turns those numbers into a ranked "fix these first" list.

## 2. The problem it solves

The Tableau report shows leads, sales and close rates store by store, in three separate ranked tables. Answering "which stores are in the most trouble, and why" means reading across those tables for 69 stores and holding the comparison in your head. This dashboard does that comparison automatically and produces one ordered list, with the reason attached to each store.

## 3. What it does

| Area | What the team can do |
| --- | --- |
| Overview | See network totals for leads, sales, close rate and ad spend against the previous period, the stores most in need of attention, and a searchable, sortable table of every store filtered by region and brand. |
| Priority ranking | See every store ranked by its 0–100 score, grouped into high, medium and low priority. Each store shows which factors drove its score. |
| Store detail | Open any store for trend charts, the period-to-period comparison behind its score, and its ad spend split across Google, Meta and Bing. |
| Ad channel view | Open Google, Meta or Bing at the network level to see spend, leads and sales for that channel and the stores dragging it down most. |
| Action plans | Assign an owner, add next steps and notes, and mark a store Not started, In progress or Addressed. Plans are saved centrally and update live for everyone on the team. |
| Data import | Upload one or many Tableau screenshots. The numbers are read automatically, grouped by report date, shown for review and correction, then published as a dated snapshot the dashboard can be switched to. |
| Data quality | See which store names are missing, duplicated or unmatched between sources, with suggested matches, and correct name mappings without a developer. |

## 4. How the priority score works

Each store gets a sub-score from 0 to 100 on four factors, then the four are combined with these weights:

| Factor | Weight | What raises the score |
| --- | --- | --- |
| Leads | 55% | Leads fell versus the previous period |
| Sales | 20% | Sales fell versus the previous period |
| Closing percentage | 15% | Close rate fell versus the previous period |
| Ad spend efficiency | 10% | Cost per lead went up |

Priority bands: 70 and above is high, 40 to 69 is medium, below 40 is low.

Two things to know when reading the score:

- It is relative, not absolute. Each factor is measured against the worst-performing store in the current set, so the score answers "who needs help most right now", not "is this store healthy in general". A store's score can change because other stores changed.
- Only declines count. A store that improved on a factor scores zero on that factor; improvement in one area does not offset a decline in another.

The weights are a judgment call made by Marketing and can be changed.

## 5. Where the numbers come from today

This is the most important section for judging how far to rely on the tool right now.

- **There is no live connection to Tableau yet.** Data arrives by uploading Tableau screenshots, which are read by an AI model and reviewed by a person before they are published. This was built as a bridge until a direct connection exists.
- **One snapshot has been published so far**, containing 60 store rows. When a snapshot is selected, the dashboard is labelled "Imported data".
- **When no snapshot is selected, the dashboard shows sample data**, labelled "Sample data". In that built-in set, 30 stores carry figures taken from the original Tableau screenshots; the other 39 carry generated placeholder figures so the full roster displays.
- **If a screenshot does not include a metric for a store** (for example, ad spend), the dashboard fills that gap from the built-in set so the store can still be ranked. Ad spend is the metric most likely to be affected, since the Tableau views used so far centre on leads, sales and close rate.
- **The Google / Meta / Bing split is an estimate.** No per-channel data is connected. The split is modelled from each store's total ad spend, so channel figures show how the view will work, not actual platform results.
- **Trend charts** use published snapshot history where at least three snapshots exist for a store; otherwise the line is drawn between the previous and current period.

Bottom line: the ranking logic, workflow and screens are complete. The leads, sales and close-rate figures are trustworthy to the extent a reviewed snapshot is loaded. Ad spend and channel figures should be treated as illustrative until real spend data is connected.

## 6. How screenshot import works

1. A team member drops one or more Tableau screenshots onto the Import page.
2. An AI model reads each table and returns the store name, current value and previous value for every row, plus the report date if one is printed.
3. Every row gets a confidence score from 0 to 100 and plain-English warnings (for example, "previous value partially cut off"). Rows below 70 are flagged for attention.
4. Store names are matched to the official roster. Where the match is uncertain, up to five likely stores are offered to pick from.
5. Duplicate rows for the same store are merged, keeping the most confident value for each metric.
6. A person reviews, corrects and publishes. Nothing reaches the dashboard without that step.

## 7. Who can access it

- The dashboard is behind a sign-in screen (email and password, with email confirmation).
- Only accounts on a confirmed `@autocan.ca` address are treated as team members. Anyone else who creates an account sees a "no access" screen and no data.
- That rule is enforced where the data is stored, not just on the screen, and it covers dashboard data, action plans, snapshots and uploaded screenshots.
- The screenshot reader, which has a per-use cost, is limited to team members and to image files under roughly 9 MB.
- Four team accounts exist today. The first account (VP of Marketing) is marked as administrator.
- All issues flagged by the platform's automated security scan to date have been fixed. That scan covers common problems; it is not a penetration test.

## 8. How it was built

- **Built in Lovable**, an AI-assisted app builder, by the VP of Marketing describing what was needed in plain language and refining it over successive rounds. Work started in late July 2026. No developer time has been used to date.
- **Hosted on Lovable Cloud**, which provides the database, file storage for screenshots, sign-in and the server-side screenshot reader.
- **Third-party services in use:** an AI model (Google Gemini, through Lovable's AI gateway) for reading screenshots, and Logo.dev for dealership logos. Where no logo is found, a brand monogram is shown instead.
- **Design:** AutoCanada red, deep blue and white, with the official logo.

### Handoff to the internal development team

The plan is for the internal dev team to rebuild the interface inside the company's own secure environment, connected to their own data.

- The code can be shared through GitHub.
- A full interface specification is included in the project at `docs/UI-SPEC.md`.
- Access rules are part of the code and travel with it.
- Data, sign-in accounts and service keys do not travel with the code; the dev team sets those up in their environment.

## 9. Known limitations

| Limitation | Effect | What closes it |
| --- | --- | --- |
| No live Tableau connection | Data is only as current as the last uploaded screenshot | Direct data connection in the dev team's environment |
| Ad spend partly filled from built-in figures | The 10% efficiency factor and cost-per-lead figures may not reflect real spend | Connect actual ad spend per store |
| Channel split is modelled | Google / Meta / Bing figures are not real platform results | Connect Google Ads, Meta Ads and Microsoft Advertising data |
| 39 stores use placeholder figures in sample mode | Sample-mode rankings for those stores are not meaningful | Publish snapshots covering the full roster |
| Store-name corrections are saved in each person's browser | A mapping fixed by one person is not seen by others unless exported and imported | Store mappings centrally |
| No screen for granting access to non-`@autocan.ca` addresses | Agencies or contractors cannot be let in without a change | Add an access-management screen |
| Score is relative to the current set of stores | Scores are not comparable across periods as an absolute health measure | Add fixed thresholds if an absolute measure is wanted |

## 10. Suggested next steps

1. Decide whether the 55 / 20 / 15 / 10 weighting matches how Operations would prioritise stores.
2. Connect real ad spend, starting with store totals and then by channel.
3. Have the dev team replace screenshot import with a direct data feed.
4. Agree who owns action plans at the store or regional level, so "Addressed" means the same thing to everyone.

---

## Appendix: technical summary

| Item | Detail |
| --- | --- |
| Application | React 19 with TypeScript, TanStack Start, Tailwind CSS v4, Recharts for charts |
| Hosting and backend | Lovable Cloud: database, file storage, sign-in, server functions |
| Saved data | Snapshots, per-store snapshot metrics, action plans, team roles; screenshots in private storage |
| Access control | Role-based; every data table and the screenshot store require the team-member role, checked in the database |
| Screens | Overview, Priority, Data validation and mapping, Import, Sign-in |
| Roster | 69 dealerships across West, Prairies, Ontario, Quebec and Atlantic |
| Current contents | 1 published snapshot (60 store rows), 4 action plans, 4 team accounts |
