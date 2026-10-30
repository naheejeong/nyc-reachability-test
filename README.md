# nyc reachability test (throwaway)

Checks whether GitHub-hosted runners can reach nyc.cs.berkeley.edu.
It prints only HTTP status and timings, never response bodies.

1. Create a new PUBLIC repo under your personal account, push these files.
2. Actions tab -> "nyc reachability test" -> Run workflow.
3. Repeat a few times at different hours (morning, evening, night).
4. All green (HTTP 200, content-ok yes) every time = the plan works.
   Failures or timeouts = stop and rethink where the prober runs.
5. Delete the repo when done.
