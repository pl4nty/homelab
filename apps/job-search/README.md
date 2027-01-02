# job-search

MCP server that searches open jobs from official public APIs:

- Company job boards on Greenhouse, Lever, Ashby and SmartRecruiters. The default list in `index.ts` is companies that hire in Australia.
- [Himalayas](https://himalayas.app/api) for remote jobs.
- [Adzuna](https://developer.adzuna.com/) for Australian jobs, when `ADZUNA_APP_ID` and `ADZUNA_APP_KEY` are set.

|Tool|Description|
|---|---|
|`search_jobs`|Search by title, location, age, remote or company board|
|`get_job`|Get the full description of a company board job|
|`find_board`|Find the board of a company that isn't in the default list|

## Limits

- SEEK and LinkedIn have no public search API and forbid automated access, so they aren't covered.
- Companies on Workday, PageUp or their own careers site aren't covered.
- Titles are searched, descriptions aren't.
- Board results are cached for 30 minutes.
