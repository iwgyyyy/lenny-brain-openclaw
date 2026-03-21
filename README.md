# Lenny Brain

A cognitive twin agent for [OpenClaw](https://github.com/openclaw/openclaw), powered by [ITO Engine](https://github.com/froleaf/ito-engine).

Lenny Brain is a structured knowledge graph distilled from [Lenny's Newsletter](https://www.lennysnewsletter.com/) and [Lenny's Podcast](https://www.lennyspodcast.com/), packaged as a ready-to-use OpenClaw agent workspace. It contains 400+ knowledge nodes, 1200+ connections across 9 domains: Product Management, Growth, Startups, Leadership, Strategy, Marketplaces, AI Product, Go-to-Market, and Career.

This is not a generic AI assistant. It's a cognitive proxy — it carries the structured knowledge and thinking patterns extracted from one person's systematic study of product and growth topics. It knows where it has depth and where it doesn't, and it will tell you.

[![Knowledge Graph](assets/knowledge-graph.png)](https://brain-viz-deploy.vercel.app)

> [Interactive version](https://brain-viz-deploy.vercel.app) — zoom, filter by node type, click to explore.

## What's Inside

- **Knowledge Graph** (`ontology/ontology.jsonld`) — 335 knowledge nodes, 50 branch scaffolds, 9 domain roots, 7 cross-domain links, 5 thinking scripts
- **Knowledge Deposits** (`output/deposits/`) — 10 synthesized study notes across major topics
- **Skills** (`skills/`) — Chat, brain (default), content review, pass-note, write-note, compile-thinking, plan, and more
- **Thinking Scripts** (`scripts/thinking/`) — 5 compiled thinking frameworks for strategy, growth, marketplace, investment decisions, and crisis navigation
- **Templates** (`templates/`) — Record structure templates for all data types

## Quick Start

### Prerequisites

- [OpenClaw](https://github.com/openclaw/openclaw) installed and configured
- A Telegram bot token (for Telegram integration)

### Installation

**One-liner:**

```bash
bash <(curl -sL https://raw.githubusercontent.com/froleaf/lenny-brain-openclaw/main/install.sh)
```

**Or step by step:**

1. Clone this repository:
   ```bash
   git clone https://github.com/froleaf/lenny-brain-openclaw.git
   ```

2. Copy the workspace to your OpenClaw directory:
   ```bash
   cp -r lenny-brain-openclaw ~/.openclaw/workspace-lenny-brain
   ```

3. Add the agent to your OpenClaw config:
   ```bash
   openclaw agents add --id lenny-brain --name "Lenny Brain" --workspace ~/.openclaw/workspace-lenny-brain
   ```

4. Bind to your messaging platform:
   ```bash
   openclaw agents bind lenny-brain telegram --account <your-account-id>
   ```

5. Restart the gateway:
   ```bash
   openclaw gateway restart
   ```

### Usage

- **Ask questions**: @ the bot with product, growth, or strategy questions
- **Content review**: Send a link or paste content with "review this" or "help me evaluate"
- **Thinking frameworks**: Describe a decision scenario and the bot will apply compiled thinking frameworks

## Knowledge Domains

| Domain | Topics |
|--------|--------|
| Product Management | PRD, prioritization, product sense, PM skills, AI products |
| Growth | PMF testing, growth loops, retention, activation, PLG, SEO |
| Startups | Fundraising, PMF, MVP, cold start, B2B playbook |
| Leadership | Team management, scaling people, performance, culture |
| Strategy | 7 Powers, flywheels, category design, competitive strategy |
| Marketplaces | Two-sided markets, supply/demand, pricing, trust mechanisms |
| AI Product | Evals, model selection, AI product lifecycle, adoption strategy |
| Go-to-Market | Positioning, pricing, launch strategy, sales layering |
| Career | Career choices, negotiation, writing, influence |

## Built With

- [ITO Engine](https://github.com/froleaf/ito-engine) — Input-Think-Output cognitive engine, a file-system-driven personal knowledge management framework
- [OpenClaw](https://github.com/openclaw/openclaw) — Open-source AI agent platform

## Attribution

The knowledge graph and study notes in this repository are derived from personal study of:

- **[Lenny's Newsletter](https://www.lennysnewsletter.com/)** — Lenny Rachitsky's newsletter on product, growth, and career
- **[Lenny's Podcast](https://www.lennyspodcast.com/)** — Lenny Rachitsky's podcast featuring conversations with world-class product leaders

All original content copyright © Lenny Rachitsky. This repository contains structured study notes and knowledge graph nodes — not the original articles or transcripts. We strongly recommend subscribing to the original content for the full context.

## License

- **Code and configuration** (skills, scripts, templates, install.sh) — MIT License
- **Knowledge graph content** (ontology, deposits) — Non-commercial use only. Underlying content copyright © Lenny Rachitsky.

You can use this for personal/hobby projects and share publicly. You cannot use it commercially or redistribute the raw content. See [LICENSE](LICENSE) for full terms.
