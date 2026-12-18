# NEC AI Assistant

> **Multi-agent Windows AI Assistant with voice pipeline, native integration, and autonomous routines**

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://python.org)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109+-green.svg)](https://fastapi.tiangolo.com)
[![PySide6](https://img.shields.io/badge/PySide6-6.7+-orange.svg)](https://wiki.qt.io/Qt_for_Python)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Quality Gate](https://img.shields.io/badge/Quality-95%2F100-brightgreen.svg)](#quality-gate)

## Overview

NEC AI Assistant is a **native Windows application** that brings multi-agent AI capabilities to your desktop. Built with a modular architecture following the **NCEW (NEC Controlled Engineering Workflow)** methodology, it ensures 95/100 quality gates through automated QA and independent audit.

### Key Features

| Feature | Description |
|---------|-------------|
| 🤖 **Multi-Agent Orchestration** | AgentExecutor, ApprovalGateway, RoutineManager for autonomous agent coordination |
| 🧠 **LLM Abstraction** | Multi-provider support (Anthropic, OpenAI, Ollama local) with fallback |
| 🔍 **RAG Pipeline** | Modular retrieval-augmented generation with evaluation framework |
| 🪟 **Native Windows Integration** | File system, processes, COM/WinRT, notifications, MSI/NSIS installer |
| 🎙️ **Voice Pipeline** | STT → LLM → TTS for hands-free interaction |
| 🔒 **Security First** | Threat modeling (STRIDE), AES-256-GCM encryption, OAuth2/OIDC, RGPD |
| ⚡ **Performance Optimized** | Startup <3s, RAM idle <200MB, P95 latency <2s |
| 📅 **Autonomous Routines** | Weekly NCEW execution via GitHub Actions (Sunday 08:00 Africa/Douala) |
| ✅ **Quality Gate 95/100** | QA Engineer + Independent Auditor validation on all critical deliverables |

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      NEC AI ASSISTANT                           │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐   │
│  │ Frontend │ │ Backend  │ │   AI     │ │    Windows       │   │
│  │ (PySide6)│ │(FastAPI) │ │ Engineer │ │  Integration     │   │
│  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────────┬─────────┘   │
│       │            │            │                 │              │
│       └────────────┼────────────┼─────────────────┘              │
│                    ▼            ▼                                │
│         ┌─────────────────────────────────────┐                  │
│         │       CORE ORCHESTRATION            │                  │
│         │  AgentExecutor │ ApprovalGateway    │                  │
│         │  RoutineManager │ Logging          │                  │
│         │  Resumption │ Deduplication        │                  │
│         └─────────────────────────────────────┘                  │
└─────────────────────────────────────────────────────────────────┘
```

## Quick Start

### Prerequisites

- **Windows 10 1809+** or **Windows 11 21H2+**
- **Python 3.11+**
- **Git**
- **Visual Studio Build Tools** (for PySide6 compilation)

### Installation

```bash
# Clone repository
git clone https://github.com/necced/nec-ai-assistant.git
cd nec-ai-assistant

# Create virtual environment
python -m venv .venv
.venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt
pip install -e .[dev]

# Install pre-commit hooks
pre-commit install
```

### Development

```bash
# Run backend API
nec-backend

# Run frontend GUI
nec-frontend

# Run tests
pytest tests/ -v

# Type checking
mypy src/

# Linting
ruff check src/ tests/

# Format
black src/ tests/
```

## NCEW Workflow

This project follows the **NEC Controlled Engineering Workflow (NCEW)** - a 6-phase methodology:

| Phase | Description | Output |
|-------|-------------|--------|
| **1. Comprehension** | Understand project, architecture, constraints | `PHASE_1_COMPREHENSION.md` |
| **2. Audit** | Diagnose issues, classify severity | `PHASE_2_AUDIT.md` |
| **3. Strategy** | Plan corrections, dependencies, order | `PHASE_3_PLAN.md` |
| **4. Execution** | Controlled modifications, decisions log | `PHASE_4_EXECUTION_LOG.md` |
| **5. Validation** | Proofs: syntax, deps, integrity, function | `PHASE_5_VALIDATION.md` |
| **6. Closure** | Final report, lessons learned | `PHASE_6_RAPPORT_FINAL.md` |

### Running NCEW

```bash
# Full workflow
python -m ncew.scripts.ncew_runner --phase full --project .

# Specific phase
python -m ncew.scripts.ncew_runner --phase 2-audit --project .

# Dry run
python -m ncew.scripts.ncew_runner --phase full --project . --dry-run
```

## Autonomous Routine (claude-routine)

Weekly automated execution every **Sunday 08:00 Africa/Douala** via GitHub Actions:

- **Workflow**: `.github/workflows/nec-weekly-ncew.yml`
- **Delivery**: GitHub Issues + Artifacts
- **Quality Gate**: 95/100 minimum (auto-recall if below)
- **Reports**: Archived in `.ncew/` and GitHub Actions artifacts

### Manual Trigger

```bash
# Run routine now
python -m claude_routine.scripts.routine_runner --run

# Dry run
python -m claude_routine.scripts.routine_runner --run --dry-run

# Specific agent
python -m claude_routine.scripts.routine_runner --run --agent nec-qa-engineer
```

## Project Structure

```
nec-ai-assistant/
├── .github/workflows/           # CI/CD + Weekly routine
├── .claude/skills/              # NCEW, claude-routine skills
├── .ncew/                       # NCEW state & phase outputs
├── legacy/                      # Archived PowerShell scripts
├── src/
│   ├── nec_core/                # Core orchestration (AgentExecutor, etc.)
│   ├── nec_backend/             # FastAPI backend
│   ├── nec_ai/                  # AI Engineer components
│   ├── nec_windows/             # Windows native integration
│   ├── nec_frontend/            # PySide6 GUI
│   ├── nec_security/            # Security engineering
│   └── nec_performance/         # Performance engineering
├── tests/                       # Unit, integration, E2E, perf, security
├── docs/                        # Documentation (MkDocs)
├── scripts/                     # Build, deploy, maintenance
├── pyproject.toml               # Project config
├── requirements.txt             # Runtime dependencies
└── IMPLEMENTATION_PLAN.md       # Detailed implementation plan
```

## Quality Gate (95/100)

All critical deliverables must pass **dual validation**:

| Validator | Scope | Threshold |
|-----------|-------|-----------|
| **QA Engineer** | All deliverables | ≥ 95/100 |
| **Independent Auditor** | Critical deliverables | ≥ 95/100 (veto power) |

### Quality Criteria

| Criterion | Weight |
|-----------|--------|
| Requirements Compliance | 25% |
| Technical Correctness & Reliability | 20% |
| Functional Integration | 20% |
| Security & Robustness | 15% |
| Performance & Efficiency | 10% |
| Documentation & Maintainability | 10% |

**Recalibration**: Automatic if score < 95 — returned to responsible agent until threshold met.

## NEC Agent Team

| Agent | Role | Specialization |
|-------|------|----------------|
| `nec-orchestrator` | Coordination | Multi-agent orchestration, planning |
| `nec-business-analyst` | Requirements | PRD, user stories, prioritization |
| `nec-system-architect` | Architecture | C4, ADR, technology selection |
| `nec-ai-engineer` | AI/ML | LLM, RAG, multi-agents, evaluation |
| `nec-backend-developer` | Backend | FastAPI, SQLAlchemy, services |
| `nec-frontend-developer` | Frontend | PySide6, UX, accessibility |
| `nec-windows-engineer` | Windows | Native integration, installer |
| `nec-security-engineer` | Security | Threat modeling, crypto, compliance |
| `nec-performance-engineer` | Performance | Profiling, optimization, benchmarks |
| `nec-qa-engineer` | Quality | Test strategy, automation, gates |
| `nec-independent-auditor` | Audit | Independent review, veto power |
| `nec-doc-specialist` | Documentation | Technical, user, API docs |

## Documentation

- **Architecture**: `docs/architecture/`
- **API Reference**: `docs/api/` (auto-generated from OpenAPI)
- **User Guide**: `docs/user_guide/`
- **Admin Guide**: `docs/admin_guide/`
- **Developer Guide**: `docs/developer_guide/`

```bash
# Build and serve docs locally
mkdocs serve
```

## Contributing

1. Follow **NCEW** methodology for all changes
2. All code must pass **Quality Gate 95/100**
3. Use **Conventional Commits**: `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`
4. Run pre-commit hooks: `pre-commit run --all-files`
5. Open PR with detailed description and test plan

## License

MIT License - see [LICENSE](LICENSE) for details.

## Links

- **Repository**: https://github.com/necced/nec-ai-assistant
- **Issues**: https://github.com/necced/nec-ai-assistant/issues
- **NCEW Skill**: `.claude/skills/ncew/`
- **claude-routine Skill**: `.claude/skills/claude-routine/`

---

*Built with NCEW methodology • Quality Gate 95/100 • Autonomous Weekly Routines*