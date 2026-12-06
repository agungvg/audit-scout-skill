# Pattern library — vulnerability chains (condensed)

Twenty-two chain patterns, condensed to one line each: entry position →
bridge → impact, plus the test angle. A single finding is one step; a chain
is what that step's **position** makes reachable. Every time you find
something, stop and map what new position it gives you, and what is reachable
from there. Report the full attack scenario, not two bugs side by side.

Sources: the bug-bounty playbook's chain catalogue and public write-ups
(PortSwigger labs, HackerOne disclosures). Each pattern below is a summary
in our own words.

## How to use this file

For each lead you already have, ask: "if this were true, what position would
it give me?" Then scan this list for a bridge from that position. If one
exists, the lead's priority goes up — and the first-pass worker's proof must
show the **whole chain**, not just the first step.

## The chains

1. **Open Redirect → OAuth account takeover.** Loose `redirect_uri`
   validation accepts your redirect; the auth code ships to you. Test:
   `redirect_uri=https://victim.com/page?redirect=https://attacker.com`.
2. **SSRF → cloud metadata → RCE.** Any SSRF on a cloud-hosted app: hit the
   metadata endpoint, grab IAM credentials, enumerate, escalate.
3. **XSS → admin action → privilege escalation.** Stored XSS firing in a
   privileged context; use the admin's session to perform admin actions.
4. **IDOR → PII leak → account takeover.** IDOR leaks enough data to enable
   password reset, security-question bypass, or API-key theft.
5. **IDOR + mass assignment → privilege escalation.** Write IDOR on a
   user-update endpoint plus mass assignment on role fields → self-promote.
6. **XSS → account takeover.** Stored XSS steals the session cookie or
   storage token and replays it; when HttpOnly blocks cookies, the payload
   acts as the victim directly.
7. **CSRF → account takeover.** CSRF on the email-change endpoint swaps the
   victim's recovery address; trigger password reset to your own inbox.
8. **OAuth misconfiguration → account takeover.** Weak `redirect_uri`
   validation, missing `state` (CSRF on the OAuth flow), or token leakage.
9. **Subdomain takeover → OAuth account takeover.** Claim an abandoned
   subdomain that is still a trusted OAuth redirect target.
10. **File upload → RCE.** Extension blacklist, MIME, or content-sniffing
    bypass on an upload that lands somewhere executable.
11. **Prototype pollution → DOM XSS / RCE.** Client-side pollution reaching
    a sink, or server-side pollution reaching a template or eval.
12. **SSTI → RCE.** Jinja2 / Twig / Freemarker / Handlebars / ERB template
    injection escaping to code execution.
13. **XXE → SSRF → cloud RCE.** XXE in a SOAP/XML endpoint reaching the
    metadata service.
14. **SQLi → RCE.** `sqlmap --os-cmd` / `--os-shell` when the DB user has
    file or command privileges.
15. **Race condition → financial impact.** Race on payment, refund, coupon,
    or balance update; double-spend the same state.
16. **Info disclosure → full exploitation.** The "low" that hands you the
    missing link: a token, a path, an internal URL, a version.
17. **Self-XSS → exploitable via login CSRF / clickjacking.** A self-XSS
    becomes real when another flaw delivers it to the victim.
18. **Host header injection → password-reset account takeover.** Host header
    builds the reset link; poison it and the reset token goes to you.
19. **LFI + log poisoning → RCE.** Inject code into a log (e.g. User-Agent)
    and include the log file.
20. **Clickjacking + DOM XSS.** Frame the page so the victim's click lands
    on the attacker-controlled element that triggers the XSS.
21. **GraphQL introspection → broken access control + bulk exfiltration.**
    Introspection reveals hidden fields and mutations; test each for auth.
22. **Prompt injection → data exfiltration.** Indirect injection through
    tool output, documents, or retrieved content steering the agent.

## The rule behind all of them

A standalone Medium earns a Medium payout. The same Medium chained into a
complete attack scenario earns an order of magnitude more — because the
chain proves impact the single bug only suggests. Never report a chain you
have not executed end to end: the proof must show the final impact, not
just the first hop.
