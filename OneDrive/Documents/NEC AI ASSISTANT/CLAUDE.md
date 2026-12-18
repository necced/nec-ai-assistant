# CLAUDE.md — NEC AI Assistant Project Instructions

> **Project-specific instructions** — Extends global `~/CLAUDE.md` with NEC AI Assistant specifics.

---

## 🎯 Project Context

**Project**: NEC AI Assistant — Multi-agent Windows AI Assistant  
**Path**: `C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT`  
**Git Remote**: `https://github.com/necced/nec-ai-assistant.git`  
**Methodology**: NCEW (6 phases) + claude-routine (weekly Sunday 08:00 Africa/Douala)  
**Quality Gate**: 95/100 (QA Engineer + Independent Auditor mandatory)

---

## 🏗️ Architecture Overview

```
src/
├── nec_core/          # Core orchestration (AgentExecutor, ApprovalGateway, RoutineManager, Logging, Resumption, Deduplication)
├── nec_backend/       # FastAPI backend (API, domain, persistence, services, auth, IPC)
├── nec_ai/            # AI Engineer (LLM abstraction, multi-agent orchestrator, RAG, evaluation)
├── nec_windows/       # Windows integration (filesystem, process, OS, COM/WinRT, installer, service)
├── nec_frontend/      # PySide6 GUI (UI, components, state, conversation)
├── nec_security/      # Security (crypto, auth, threat_model, audit)
└── nec_performance/   # Performance (benchmarks, profiling, optimization)
```

---

## 🤖 NEC Agent Team (Use PROACTIVELY)

| Agent | When to Use |
|-------|-------------|
| `nec-business-analyst` | Requirements, PRD, user stories, prioritization |
| `nec-system-architect` | Architecture decisions, C4 diagrams, ADR, tech selection |
| `nec-ai-engineer` | LLM integration, RAG, multi-agent orchestration, prompts |
| `nec-backend-developer` | FastAPI, SQLAlchemy, services, API contracts |
| `nec-frontend-developer` | PySide6 GUI, UX, accessibility WCAG 2.2 |
| `nec-windows-engineer` | Native Windows, installer, COM/WinRT, services |
| `nec-security-engineer` | Threat modeling, encryption, auth, compliance |
| `nec-performance-engineer` | Profiling, optimization, benchmarks |
| `nec-qa-engineer` | Test strategy, automation, quality gates (95/100) |
| `nec-independent-auditor` | Independent audit, veto power on critical deliverables |
| `nec-doc-specialist` | Technical docs, user guides, API reference |

**MANDATORY**: After writing/modifying code → `nec-qa-engineer` + `nec-code-reviewer` (or `ecc:code-reviewer`)  
**MANDATORY**: Security-sensitive code → `nec-security-engineer`  
**MANDATORY**: Critical deliverables → `nec-independent-auditor`

---

## 🔄 Workflow: NCEW (6 Phases)

```bash
# Full workflow
/ncew full --project .

# Specific phase
/ncew 2-audit --project . --severity high

# With MCP connectors
/ncew full --project . --mcp github,gdrive

# Dry run
/ncew --dry-run --project .
```

**Phase Outputs** (in `.ncew/phase_*/`):
1. `PHASE_1_COMPREHENSION.md`
2. `PHASE_2_AUDIT.md`
3. `PHASE_3_PLAN.md`
4. `PHASE_4_EXECUTION_LOG.md`
5. `PHASE_5_VALIDATION.md`
6. `PHASE_6_RAPPORT_FINAL.md`

**State**: `.ncew/state.json` (enables resumption)

---

## 📅 Autonomous Routine: claude-routine

**Schedule**: Weekly Sunday 08:00 Africa/Douala (UTC+1, no DST)  
**Workflow**: `.github/workflows/nec-weekly-ncew.yml`  
**Delivery**: GitHub Issues + Artifacts  
**Config**: `.claude/skills/claude-routine/routine_config.json`

```bash
# Manual run
python -m claude_routine.scripts.routine_runner --run

# Dry run
python -m claude_routine.scripts.routine_runner --run --dry-run

# Status
python -m claude_routine.scripts.routine_runner --status

# Generate GitHub Actions workflow
python -m claude_routine.scripts.routine_runner --gen-workflow
```

---

## 🛠️ Development Commands

```bash
# Install deps
pip install -r requirements.txt
pip install -e .[dev]

# Run backend
nec-backend          # or: python -m nec_backend.main

# Run frontend
nec-frontend         # or: python -m nec_frontend.main

# Run CLI
nec                  # or: python -m nec_core.cli

# Tests
pytest tests/ -v                    # All tests
pytest tests/unit -v                # Unit only
pytest tests/integration -v         # Integration only
pytest tests/e2e -v                 # E2E only
pytest tests/performance -v         # Performance only
pytest tests/security -v            # Security only
pytest --cov=src --cov-report=html  # Coverage

# Type checking
mypy src/

# Linting
ruff check src/ tests/
ruff check --fix src/ tests/        # Auto-fix

# Formatting
black src/ tests/

# Security
bandit -r src/
safety check

# Documentation
mkdocs serve                        # Live preview
mkdocs build                        # Build static site
```

---

## 📋 Quality Standards (Non-Negotiable)

### Code Quality
- **Functions**: < 50 lines
- **Files**: < 800 lines (soft ceiling)
- **Nesting**: ≤ 4 levels (early returns)
- **Types**: Full type hints (mypy strict)
- **Immutability**: Prefer new objects over mutation
- **Error Handling**: Explicit at every level, no silent swallows

### Test Requirements (MANDATORY)
- **Coverage**: > 85% unit, > 80% integration
- **Types**: Unit, Integration, E2E, Performance, Security
- **TDD**: Write tests FIRST (use `nec-qa-engineer` / `ecc:tdd-guide`)
- **Flaky Rate**: < 1%
- **CI Time**: < 15 min (parallel)

### Security (MANDATORY)
- **Zero hardcoded secrets** — Ever
- **Parameterized queries** — No string concatenation
- **Input validation** — At all boundaries
- **Encryption**: AES-256-GCM minimum
- **Auth**: OAuth2/OIDC, RBAC/ABAC
- **Audit logs**: Immutable, tamper-evident

### Documentation
- **API**: 100% public endpoints documented (auto-gen + curated)
- **Architecture**: C4 diagrams + ADR for decisions
- **Sync**: Code-doc lag < 1 release

---

## 🔒 Git Workflow

```bash
# Branch naming
feature/nec-<component>-<description>
fix/nec-<component>-<description>
refactor/nec-<component>-<description>
docs/nec-<component>-<description>

# Commit format (Conventional Commits)
<type>(<scope>): <description>

Types: feat, fix, refactor, docs, test, chore, perf, ci, security

# PR Requirements
- Detailed description + test plan
- All CI checks passing
- Quality gate 95/100 evidence
- Code review approved
- No merge conflicts
```

---

## 🎯 Current Implementation Phase

**Phase**: 0 → 1 (Preparation → Comprehension & Architecture)  
**Next Actions**:
1. ✅ Archive legacy PowerShell scripts → `legacy/`
2. ✅ Create project structure (`src/`, `tests/`, `docs/`, `.github/`)
3. ✅ Create `pyproject.toml`, `requirements.txt`, `README.md`, `IMPLEMENTATION_PLAN.md`
4. 🔄 **NEXT**: Launch `nec-business-analyst` for PRD
5. **THEN**: Launch `nec-system-architect` for C4 + ADR + Stack validation
6. **PARALLEL**: `nec-security-engineer` (Threat Modeling) + `nec-performance-engineer` (Budgets)

---

## 📁 Key Files Reference

| File | Purpose |
|------|---------|
| `IMPLEMENTATION_PLAN.md` | Complete 8-phase implementation plan |
| `pyproject.toml` | Build config, deps, tool config (ruff, mypy, pytest, bandit) |
| `requirements.txt` | Runtime dependencies |
| `.github/workflows/nec-weekly-ncew.yml` | Weekly autonomous routine |
| `.claude/skills/ncew/` | NCEW workflow skill |
| `.claude/skills/claude-routine/` | Autonomous routine skill |
| `.ncew/state.json` | NCEW state machine |
| `legacy/` | Archived PowerShell disk scripts |

---

## ⚠️ Project-Specific Rules

1. **NO legacy PowerShell** in `src/` — Archived in `legacy/`
2. **NO direct file edits** without NCEW phase validation
3. **NO skipping QA/Auditor** on critical deliverables
4. **NO hardcoded Windows paths** — Use `pathlib`, config, env vars
5. **NO blocking calls** in async code — Use `anyio`, `asyncio`
6. **NO mutable globals** — Use dependency injection
7. **ALWAYS validate** at system boundaries (Pydantic models)
8. **ALWAYS log** with correlation IDs (structlog)
9. **ALWAYS checkpoint** long-running operations (Resumption)
10. **ALWAYS deduplicate** agent tasks (Deduplication Engine)

---

## 🔗 Related Global Rules

- `~/.claude/rules/ecc/common/` — Coding style, git workflow, testing, security, agents
- `~/.claude/skills/ncew/` — NCEW workflow methodology
- `~/.claude/skills/claude-routine/` — Autonomous routine automation
- `~/CLAUDE.md` — Global preferences (voice, workflow, agents, memory)

---

*Project CLAUDE.md — Extends global preferences with NEC AI Assistant specifics*  
*Last updated: 2026-12-18*