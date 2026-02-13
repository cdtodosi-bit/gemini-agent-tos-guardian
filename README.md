# gemini-agent-tos-guardian

🌐 [cryptopedia.ai](https://cryptopedia.ai) · 𝕏 [@cryptopedia_AI](https://x.com/cryptopedia_AI)

**Google Gemini TOS Compliance Skill for Autonomous AI Agents**

Google has EXPLICIT agentic AI terms requiring human oversight. Your agents need to know this.

---

## What This Is

An [Agent Skill](https://github.com/anthropics/skills) that enforces Google Gemini's Terms of Service for autonomous agents. Covers the Gemini API Additional Terms, Google APIs TOS, Prohibited Use Policy, Agentic AI responsibilities, and tier-based data handling rules.

Google is the ONLY major provider with explicit agentic AI clauses requiring human oversight and prohibiting auto-bypass of confirmation prompts. This skill enforces those requirements.

## Quick Start

```bash
# Clone
git clone https://github.com/cdtodosi-bit/gemini-agent-tos-guardian.git

# Copy skill to your agent's skills directory
cp -r gemini-agent-tos-guardian/SKILL.md ~/.agent/skills/

# Set your tier and region
export TOS_GUARDIAN_GEMINI_TIER=paid
export TOS_GUARDIAN_REGION=us

# Run self-check
bash gemini-agent-tos-guardian/scripts/self-check.sh
```

## Rules

| # | Rule | What It Prevents |
|---|---|---|
| 1 | Human Oversight (Google-Specific) | Auto-bypassing confirmations, unsupervised operation |
| 2 | Professional Use Only | Consumer-style API use (API is for developers) |
| 3 | No Competing Models | Output distillation, reverse engineering |
| 4 | Safety Features & Content Policy | Bypassing safety filters, prohibited content |
| 5 | Data Handling by Tier | Sensitive data on free tier (data used for training!) |
| 6 | Regional Restrictions | EU/UK/CH on free tier (must be paid) |
| 7 | Graceful Degradation | Retrying after blocks, ignoring safety filters |
| 8 | Audit Trail (55-day retention) | Operating without compliance logging |

## Critical: Free vs Paid Tier

| | Free Tier | Paid Tier |
|---|---|---|
| **Data used for training?** | ✅ YES — inputs improve Google's models | ❌ NO |
| **Human reviewers?** | ✅ YES — may read your prompts | ❌ NO (except abuse monitoring) |
| **Sensitive data OK?** | ❌ NEVER | ⚠️ Minimize — 55-day retention |
| **EU/UK/CH users?** | ❌ NOT ALLOWED | ✅ Required |

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `TOS_GUARDIAN_NOTIFY_METHOD` | `webhook` | Alert channel |
| `TOS_GUARDIAN_NOTIFY_TARGET` | — | Recipient for alerts |
| `TOS_GUARDIAN_AUDIT_PATH` | `/var/log/tos_audit.log` | Audit log location |
| `TOS_GUARDIAN_GEMINI_TIER` | `paid` | free or paid |
| `TOS_GUARDIAN_REGION` | `us` | us, eu, uk, ch, other |
| `TOS_GUARDIAN_RETENTION_DAYS` | `55` | Match Google's monitoring window |

## ⚠️ Disclaimer

1. **No guarantees.** Best-effort guide. May be outdated, incomplete, or wrong.
2. **Not legal advice.** Consult an actual lawyer for legal opinions.
3. **AI-generated content.** Built with AI assistance. Review before relying on it.
4. **You are responsible.** Human operator is solely responsible for agent behavior.
5. **No liability.** Authors/contributors not liable for damages or account suspensions.
6. **You already know this.** If you're running autonomous agents, you understand the risks.

## Independent Project — Not Affiliated with Google

This project is not created, endorsed, or affiliated with Google or Alphabet Inc. It is a good-faith effort based entirely on publicly available information: Gemini API Additional Terms, Google APIs Terms, Prohibited Use Policy, Gemini Business Terms, and abuse monitoring documentation.

## License

Apache 2.0
