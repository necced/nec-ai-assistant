# NEC AI Assistant - Plan d'Implémentation Complet

**Date** : 2026-12-18  
**Version** : 1.0  
**Orchestrateur** : NEC Orchestrator  
**Méthodologie** : NCEW (6 phases) + claude-routine (hebdomadaire)

---

## 1. VUE D'ENSEMBLE

### Objectif
Construire **NEC AI Assistant** : un assistant IA multi-agents natif Windows avec :
- Pipeline voix (STT → LLM → TTS)
- Orchestration multi-agents (AgentExecutor, ApprovalGateway, RoutineManager)
- RAG modulaire et évaluation continue
- Intégration Windows native (fichiers, processus, COM/WinRT, installateur)
- Qualité garantie 95/100 (QA Engineer + Independent Auditor)
- Exécution planifiée hebdomadaire (dimanche 08:00 Africa/Douala)

### État Actuel
- Workspace : `C:\Users\cedri\OneDrive\Documents\NEC AI ASSISTANT`
- Contenu : ~50 scripts PowerShell legacy (optimisation disque) — **À ARCHIVER**
- Git repo : `https://github.com/necced/nec-ai-assistant.git` (initialisé, premier commit fait)
- NCEW phases 1-6 : Templates générés (vides) dans `.ncew/`
- 12 agents NEC disponibles dans `~/.claude/agents/nec-*.md`
- Skills : NCEW, claude-routine configuré pour dimanche 08:00 Africa/Douala

### Contraintes Majeures
| Contrainte | Détail |
|------------|--------|
| **Seuil qualité** | 95/100 minimum (QA + Auditor), recalage automatique si < 95 |
| **Architecture** | Validée par System Architect (ADR obligatoires) |
| **Sécurité** | Threat modeling STRIDE, chiffrement AES-256-GCM, RGPD |
| **Performance** | Startup <3s, RAM idle <200MB, P95 latency <2s |
| **Tests** | Couverture >85% unit, >80% integration, E2E critiques |
| **Documentation** | 100% API publique, sync code-doc < 1 release |
| **Routine** | claude-routine hebdomadaire dimanche 08:00 Africa/Douala |

---

## 2. ARCHITECTURE CIBLE (Vue d'ensemble)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         NEC AI ASSISTANT (Windows Native)                   │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   FRONTEND   │  │   BACKEND    │  │     AI       │  │   WINDOWS    │   │
│  │   (GUI)      │◄─┤  (FastAPI)   │◄─┤  ENGINEER    │◄─┤  INTEGRATION │   │
│  │  WPF/WinUI   │  │  REST/gRPC   │  │  LLM/RAG/    │  │  Files/Proc/ │   │
│  │  PySide6     │  │  SQLAlchemy  │  │  Agents      │  │  COM/Install │   │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘   │
│         │                 │                 │                 │            │
│         └─────────────────┼─────────────────┼─────────────────┘            │
│                           ▼                 ▼                              │
│              ┌──────────────────────────────────────────────┐              │
│              │           CORE ORCHESTRATION                  │              │
│              │  ┌──────────┐ ┌──────────┐ ┌──────────────┐  │              │
│              │  │AgentExec │ │Approval  │ │  Routine     │  │              │
│              │  │  utor    │ │ Gateway  │ │  Manager     │  │              │
│              │  └──────────┘ └──────────┘ └──────────────┘  │              │
│              │  ┌──────────┐ ┌──────────┐ ┌──────────────┐  │              │
│              │  │ Logging  │ │Resumption│ │Deduplication │  │              │
│              │  └──────────┘ └──────────┘ └──────────────┘  │              │
│              └──────────────────────────────────────────────┘              │
│                                 │                                          │
│              ┌──────────────────┼──────────────────┐                      │
│              ▼                  ▼                  ▼                      │
│       ┌───────────┐     ┌───────────┐     ┌───────────┐                  │
│       │ Security  │     │Performance│     │   QA      │                  │
│       │ Engineer  │     │ Engineer  │     │ Engineer  │                  │
│       └───────────┘     └───────────┘     └───────────┘                  │
│                                 │                                          │
│                    ┌────────────┴────────────┐                           │
│                    ▼                         ▼                           │
│            ┌───────────┐              ┌───────────┐                      │
│            │Independent│              │  Doc      │                      │
│            │ Auditor   │              │ Specialist│                      │
│            └───────────┘              └───────────┘                      │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. PHASAGE D'EXÉCUTION (NCEW + Parallélisation)

### Phase 0 — PRÉPARATION (Cette session)
- [x] Analyser workspace existant
- [x] Lire specs des 12 agents NEC
- [x] Lire skills NCEW + claude-routine
- [ ] **Créer PRD** (Business Analyst)
- [ ] **Archiver scripts PowerShell legacy** (dans `legacy/`)

### Phase 1 — COMPRÉHENSION & ARCHITECTURE (Semaine 1)
| Ordre | Tâche | Agent(s) | Durée | Dépendances |
|-------|-------|----------|-------|-------------|
| 1 | PRD + Backlog priorisé | Business Analyst | 2j | — |
| 2 | Architecture C4 + ADR + Stack tech | System Architect | 3j | PRD |
| 3 | Threat Modeling STRIDE | Security Engineer | 2j | Arch (parallèle) |
| 4 | Performance Budgets + Baseline | Performance Engineer | 2j | Arch (parallèle) |

### Phase 2 — DÉVELOPPEMENT CORE (Semaines 2-4)
| Ordre | Composant | Agent(s) | Durée | Dépendances |
|-------|-----------|----------|-------|-------------|
| 1 | **AgentExecutor** | AI Engineer | 5j | Arch, Threat Model |
| 2 | **ApprovalGateway** | Backend + Security | 3j | AgentExecutor |
| 3 | **RoutineManager** | Backend + AI | 3j | AgentExecutor |
| 4 | **Logging System** | Backend | 2j | — (early) |
| 5 | **Resumption Engine** | AI + Backend | 3j | Logging, AgentExecutor |
| 6 | **Deduplication Engine** | AI + Backend | 2j | AgentExecutor, RoutineManager |
| 7 | LLM Abstraction Multi-provider | AI Engineer | 5j | Arch |
| 8 | Multi-Agent Orchestrator | AI Engineer | 5j | AgentExecutor, LLM Abstraction |
| 9 | RAG Pipeline Modulaire | AI Engineer | 5j | LLM Abstraction |
| 10 | Evaluation Framework | AI Engineer | 3j | RAG, Orchestrator |

### Phase 3 — BACKEND & SERVICES (Semaines 3-5, parallélisé)
| Composant | Agent | Durée |
|-----------|-------|-------|
| API REST FastAPI + OpenAPI | Backend | 5j |
| Domain Models + Services | Backend | 5j |
| SQLAlchemy + Migrations (Alembic) | Backend | 3j |
| Auth (OAuth2/OIDC) + RBAC | Backend + Security | 4j |
| Cache (Redis) + Queue (Celery/RQ) | Backend | 3j |
| WebSockets / SSE pour streaming | Backend + AI | 3j |
| IPC Windows (Named Pipes/Shared Memory) | Backend + Windows | 3j |

### Phase 4 — WINDOWS INTÉGRATION NATIVE (Semaines 4-6)
| Composant | Agent | Durée |
|-----------|-------|-------|
| File System Integration (pickers, watchers) | Windows | 4j |
| Process Management (launch, monitor, IPC) | Windows | 3j |
| OS Integration (Registry, notifications, jump lists) | Windows | 4j |
| COM/WinRT Interop | Windows | 3j |
| **Installer MSI/NSIS + Auto-update** | Windows | 5j |
| Windows Service (background, startup, recovery) | Windows | 3j |
| Code Signing + SmartScreen | Windows + Security | 2j |

### Phase 5 — FRONTEND GUI (Semaines 5-7)
| Composant | Agent | Durée |
|-----------|-------|-------|
| Framework Choice (WPF/WinUI 3/PySide6/Tauri) | Frontend + Arch | 2j |
| Design System + Composants | Frontend | 5j |
| Conversation UX (streaming, citations, thinking) | Frontend + AI | 5j |
| State Management + Offline-first | Frontend | 3j |
| Accessibilité WCAG 2.2 AA | Frontend | 3j |
| Tests E2E Playwright | Frontend + QA | 3j |

### Phase 6 — QUALITÉ & VALIDATION (Semaines 6-8)
| Activité | Agent(s) | Durée |
|----------|----------|-------|
| Test Strategy Document | QA Engineer | 2j |
| Suites tests automatisées (unit/int/E2E/perf/sec) | QA + All Dev | 10j |
| Quality Gates CI/CD (GitHub Actions) | QA + Backend | 3j |
| **Audit Indépendant livrables critiques** | Independent Auditor | 5j |
| Recalage si < 95/100 | All + Auditor | Variable |
| Performance Benchmarks + Regression | Performance + QA | 3j |
| Security Penetration Test | Security + Auditor | 3j |

### Phase 7 — DOCUMENTATION & ROUTINE (Semaine 8)
| Activité | Agent | Durée |
|----------|-------|-------|
| Site Documentation (MkDocs/Docusaurus) | Doc Specialist | 3j |
| User Guide + Admin Guide + Dev Guide | Doc Specialist | 3j |
| API Reference (auto-gen OpenAPI) | Doc + Backend | 2j |
| **claude-routine config + GitHub Actions workflow** | Orchestrator + QA | 2j |
| Changelog automatisé | Doc + Orchestrator | 1j |

### Phase 8 — CLÔTURE & LIVRAISON (Semaine 8-9)
| Activité | Responsable |
|----------|-------------|
| Rapport final NCEW Phase 6 | Orchestrator |
| Sign-off QA (95/100) | QA Engineer |
| Sign-off Auditor (95/100) | Independent Auditor |
| Release Candidate + Tag Git | Orchestrator |
| Déploiement staging/prod | Orchestrator + Backend |

---

## 4. COMPOSANTS CORE DÉTAILLÉS (Priorité Haute)

### 4.1 AgentExecutor
**Responsabilité** : Exécution et orchestration des agents spécialisés
- Interface unifiée pour invoquer n'importe quel agent NEC
- Gestion du cycle de vie (création, exécution, monitoring, terminaison)
- Partage de contexte/mémoire entre agents
- Gestion erreurs, timeouts, retries
- Métriques d'exécution (durée, tokens, coût, succès/échec)

**API** :
```python
class AgentExecutor:
    async def execute(agent_type: str, prompt: str, context: dict) -> AgentResult
    async def execute_parallel(tasks: list[AgentTask]) -> list[AgentResult]
    def get_agent_status(agent_id: str) -> AgentStatus
    def cancel(agent_id: str) -> bool
```

### 4.2 ApprovalGateway
**Responsabilité** : Portail d'approbation pour actions sensibles/destructives
- Workflow d'approbation humaine (UI + API)
- Classification actions : lecture / écriture / destructive / irréversible / sensible
- Audit trail complet (demandeur, action, approbateur, timestamp, justification)
- Intégration NCEW (règle : autorisation explicite pour modifications destructives)
- Notifications (console, email, Slack selon config)

**API** :
```python
class ApprovalGateway:
    async def request_approval(action: ActionRequest) -> ApprovalResult
    def get_pending_approvals() -> list[ApprovalRequest]
    def approve(request_id: str, approver: str, justification: str) -> bool
    def reject(request_id: str, reason: str) -> bool
```

### 4.3 RoutineManager
**Responsabilité** : Gestion des routines planifiées (intégration claude-routine)
- Planification cron-like avec fuseau horaire (Africa/Douala)
- Exécution, monitoring, reprise des routines
- Gestion de l'historique, déduplication
- Intégration NCEW (lancer workflow complet)
- Livraison résultats (GDrive, GitHub, local, Notion)

**API** :
```python
class RoutineManager:
    def schedule(routine: RoutineConfig) -> str  # routine_id
    async def execute_now(routine_id: str) -> ExecutionResult
    def get_history(routine_id: str) -> list[ExecutionRecord]
    def cancel(routine_id: str) -> bool
    def update_schedule(routine_id: str, new_config: RoutineConfig) -> bool
```

### 4.4 Logging System
**Responsabilité** : Logs structurés, traçabilité, observabilité
- Structured logging (JSON) avec correlation IDs
- Niveaux : DEBUG, INFO, WARN, ERROR, CRITICAL, AUDIT
- Sinks multiples : fichier (rotation), stdout, Elasticsearch/Seq, Windows Event Log
- Contexte enrichi : agent, session, user, request_id, trace_id
- Conformité RGPD (pas de PII dans logs, rétention configurable)

### 4.5 Resumption Engine
**Responsabilité** : Reprise après interruption/crash
- Checkpointing automatique d'état (tous les N steps ou temps)
- Persistance état : SQLite/JSON local + optionnel Redis
- Recovery algorithm : identifier last checkpoint, valider intégrité, reprendre
- Gestion transactions compensatrices pour actions non-idempotentes
- Intégration AgentExecutor + RoutineManager

### 4.6 Deduplication Engine
**Responsabilité** : Évitement doublons tâches/opérations
- Content-addressable storage pour tâches (hash prompt + contexte)
- Cache résultats avec TTL configurable
- Détection intentions similaires (embedding-based similarity)
- Coordination distribuée (si multi-instances) via lock Redis
- Métriques : taux déduplication, économies tokens/temps

---

## 5. CONFIGURATION CLAUDE-ROUTINE

### 5.1 Configuration Cible (`routine_config.json`)
```json
{
  "version": "1.0",
  "routine_name": "NEC Weekly NCEW Full Cycle",
  "agent_or_skill": "ncew",
  "schedule": {
    "frequency": "weekly",
    "day_of_week": "sunday",
    "hour": 8,
    "minute": 0,
    "timezone": "Africa/Douala"
  },
  "destination": {
    "type": "github",
    "folder_name": "nec-reports",
    "format": "markdown",
    "keep_history": true,
    "avoid_overwrite": true
  },
  "notifications": {
    "on_success": true,
    "on_failure": true,
    "channels": ["console", "github_issue"]
  },
  "execution": {
    "timeout_sec": 3600,
    "dry_run_default": false,
    "capture_artifacts": true
  },
  "quality_gate": {
    "enabled": true,
    "min_score": 95,
    "auto_recalage": true
  },
  "cloud_scheduling": {
    "available": true,
    "solution": "GitHub Actions",
    "workflow_file": ".github/workflows/nec-weekly-ncew.yml"
  }
}
```

### 5.2 GitHub Actions Workflow (`.github/workflows/nec-weekly-ncew.yml`)
```yaml
name: NEC Weekly NCEW
on:
  schedule:
    - cron: '0 7 * * 0'  # 08:00 Africa/Douala = 07:00 UTC (Pas d'heure d'été)
  workflow_dispatch:
    inputs:
      phase:
        description: 'Phase to run (default: full)'
        required: false
        default: 'full'
      dry_run:
        description: 'Dry run mode'
        required: false
        default: 'false'

jobs:
  ncew:
    runs-on: windows-latest
    timeout-minutes: 120
    steps:
      - uses: actions/checkout@v4
      - name: Setup Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: Install dependencies
        run: |
          pip install -r requirements.txt
          pip install -e .claude/skills/claude-routine
          pip install -e .claude/skills/ncew
      - name: Run NCEW via claude-routine
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
          GITHUB_REPO_ROUTINE: ${{ github.repository }}
        run: |
          python -m claude_routine.scripts.routine_runner --run --agent ncew
      - name: Upload reports
        uses: actions/upload-artifact@v4
        with:
          name: ncew-reports
          path: .ncew/
```

---

## 6. QUALITY GATE 95/100 - PROCÉDURE

### 6.1 Barème QA Engineer (Appliqué à CHAQUE livrable)
| Critère | Points | Seuil Minimum |
|---------|--------|---------------|
| Respect exigences | 25 | 22 |
| Exactitude fiabilité technique | 20 | 18 |
| Fonctionnalité intégration | 20 | 18 |
| Sécurité robustesse | 15 | 13 |
| Performance efficacité | 10 | 9 |
| Documentation maintenabilité | 10 | 9 |
| **TOTAL** | **100** | **95** |

### 6.2 Barème Independent Auditor (EN PLUS, sur livrables critiques)
| Critère | Points | Seuil Minimum |
|---------|--------|---------------|
| Respect exigences | 25 | 22 |
| Exactitude fiabilité technique | 20 | 18 |
| Fonctionnalité intégration | 20 | 18 |
| Sécurité robustesse | 15 | 13 |
| Performance efficacité | 10 | 9 |
| Documentation maintenabilité | 10 | 9 |
| **TOTAL** | **100** | **95** |

### 6.3 Livrables Critiques (Audit Obligatoire)
1. Architecture (C4 + ADR) — System Architect
2. Threat Model + Security Architecture — Security Engineer
3. AgentExecutor + ApprovalGateway + RoutineManager — AI/Backend
4. LLM Abstraction + Multi-Agent Orchestrator — AI Engineer
5. Windows Installer + Auto-update — Windows Engineer
6. API Contracts + OpenAPI Spec — Backend Developer
7. Release Candidate — Orchestrator

### 6.4 Procédure Recalage (Si < 95)
1. **QA Engineer** identifie insuffisances précises avec preuves
2. Retourne à l'agent responsable avec rapport détaillé
3. Agent corrige + soumet nouvelle version
4. QA re-valide (boucle jusqu'à ≥ 95)
5. **Independent Auditor** fait contre-expertise sur livrables critiques
6. Si Auditor < 95 : même boucle + escalation Orchestrator si blocage
7. **Veto Auditor** : pouvoir de bloquer release si < 95

---

## 7. STACK TECHNIQUE PROPOSÉE (À VALIDER PAR SYSTEM ARCHITECT)

| Couche | Technologie | Justification |
|--------|-------------|---------------|
| **Language Principal** | Python 3.11+ | Écosystème IA/ML, async, typing |
| **API Framework** | FastAPI | Performance, OpenAPI auto, async natif |
| **Database** | SQLite (dev) / PostgreSQL (prod) | Local-first, migration facile |
| **ORM** | SQLAlchemy 2.0 | Async, type-safe, mature |
| **Migrations** | Alembic | Versioning DB, rollback |
| **Cache/Queue** | Redis + Celery/RQ | Performance, fiabilité |
| **Vector DB** | Chroma / LanceDB | Local-first, pas de dépendance cloud |
| **LLM Providers** | Anthropic, OpenAI, Ollama (local) | Multi-provider, fallback |
| **Agent Framework** | Custom (sur LangGraph patterns) | Contrôle total, pas de vendor lock-in |
| **Frontend GUI** | **PySide6 (Qt for Python)** | Natif Windows, mature, licensing OK |
| **Alternative Frontend** | Tauri (Rust + Web) | Si performance critique |
| **Installer** | NSIS + WiX (MSI) | Standard Windows, signature code |
| **Auto-update** | Squirrel.Windows | Delta updates, rollback |
| **Testing** | pytest + Playwright + hypothesis | Complet, property-based |
| **CI/CD** | GitHub Actions | Gratuit, natif, Windows runners |
| **Observabilité** | structlog + OpenTelemetry | Standards, vendor-neutral |
| **Config** | Pydantic Settings | Type-safe, env-based |

---

## 8. STRUCTURE DE PROJET CIBLE

```
NEC AI ASSISTANT/
├── .github/
│   └── workflows/
│       └── nec-weekly-ncew.yml
├── .claude/
│   ├── skills/
│   │   ├── ncew/
│   │   └── claude-routine/
│   └── agents/ (nec-*.md)
├── .ncew/                    # État NCEW (généré)
├── legacy/                   # Scripts PowerShell archivés
├── src/
│   ├── nec_core/             # CORE ORCHESTRATION
│   │   ├── agent_executor/
│   │   ├── approval_gateway/
│   │   ├── routine_manager/
│   │   ├── logging/
│   │   ├── resumption/
│   │   └── deduplication/
│   ├── nec_backend/          # BACKEND
│   │   ├── api/
│   │   ├── domain/
│   │   ├── persistence/
│   │   ├── services/
│   │   ├── auth/
│   │   └── ipc/
│   ├── nec_ai/               # AI ENGINEER
│   │   ├── llm/
│   │   ├── agents/
│   │   ├── rag/
│   │   ├── prompts/
│   │   └── evaluation/
│   ├── nec_windows/          # WINDOWS INTEGRATION
│   │   ├── filesystem/
│   │   ├── process/
│   │   ├── os_integration/
│   │   ├── com_winrt/
│   │   ├── installer/
│   │   └── service/
│   ├── nec_frontend/         # FRONTEND (PySide6)
│   │   ├── ui/
│   │   ├── components/
│   │   ├── state/
│   │   └── conversation/
│   ├── nec_security/         # SECURITY
│   │   ├── crypto/
│   │   ├── auth/
│   │   ├── threat_model/
│   │   └── audit/
│   └── nec_performance/      # PERFORMANCE
│       ├── benchmarks/
│       ├── profiling/
│       └── optimization/
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── e2e/
│   ├── performance/
│   └── security/
├── docs/
│   ├── architecture/
│   ├── api/
│   ├── user_guide/
│   ├── admin_guide/
│   └── developer_guide/
├── scripts/
│   ├── build/
│   ├── deploy/
│   └── maintenance/
├── requirements.txt
├── pyproject.toml
├── README.md
├── CLAUDE.md (projet)
└── LICENSE
```

---

## 9. PREMIÈRES ACTIONS IMMÉDIATES (Cette session)

### Action 1 — Archiver Legacy PowerShell
```bash
mkdir legacy
mv *.ps1 *.txt legacy/
git add legacy/
git commit -m "chore: archive legacy PowerShell disk optimization scripts"
```

### Action 2 — Lancer Business Analyst pour PRD
> Déjà tenté (interrompu). Relancer avec prompt ciblé.

### Action 3 — Initialiser Structure Projet
```bash
mkdir -p src/nec_core src/nec_backend src/nec_ai src/nec_windows src/nec_frontend src/nec_security src/nec_performance
mkdir -p tests/unit tests/integration tests/e2e tests/performance tests/security
mkdir -p docs/architecture docs/api docs/user_guide docs/admin_guide docs/developer_guide
mkdir -p scripts/build scripts/deploy scripts/maintenance
```

### Action 4 — Créer Fichiers Base
- `pyproject.toml` (config build, deps, tools)
- `requirements.txt` (deps runtime)
- `requirements-dev.txt` (deps dev/test)
- `src/nec_core/__init__.py` + sous-modules
- `.github/workflows/nec-weekly-ncew.yml`

### Action 5 — Configurer claude-routine
```bash
cd .claude/skills/claude-routine
python -m scripts.routine_runner --init \
  --agent ncew \
  --frequency weekly \
  --day sunday \
  --hour 8 \
  --timezone Africa/Douala \
  --destination github \
  --folder nec-reports
```

---

## 10. MÉTRIQUES DE SUCCÈS GLOBALES

| Métrique | Cible | Mesure |
|----------|-------|--------|
| **Qualité globale** | ≥ 95/100 | QA + Auditor |
| **Couverture tests** | > 85% unit, > 80% int | pytest-cov |
| **Performance startup** | < 3s cold, < 1s warm | Benchmark CI |
| **RAM idle** | < 200MB | Profiling continu |
| **CPU idle** | < 1% | Profiling continu |
| **Latence P95 chat** | < 2s | Load test k6 |
| **First token streaming** | < 500ms | Benchmark CI |
| **Installation** | < 2min silencieuse | Test CI Windows |
| **Compatibilité** | Win10 1809+ / Win11 21H2+ | Matrix CI |
| **SmartScreen/Defender** | 0 faux positifs | Test réel |
| **Accessibilité** | WCAG 2.2 AA | axe + manuel |
| **Documentation** | 100% API publique | Link check + review |
| **Routine hebdo** | 100% succès (4/4 semaines) | GitHub Actions history |

---

## 11. GOUVERNANCE & RÈGLES NCEW (Rappel)

1. **Pas de modif sans comprendre** — Phase 1 obligatoire avant tout code
2. **Corrections ciblées > refontes** — Éviter big bang rewrites
3. **Pas tests redondants** — Un test par comportement
4. **Pas installations superflues** — Dépendances justifiées
5. **Pas dépendances payantes** sans autorisation Orchestrator
6. **Préservation existant** — Pas de régression non intentionnelle
7. **Preuve suffisante** pour toute affirmation — Pas de déclaration sans preuve
8. **Autorisation explicite** modifications destructives/irréversibles
9. **Agent dédié par spécialité** — Pas de full-stack par un seul agent
10. **QA + Auditor obligatoires** sur livrables critiques — Seuil 95/100 non négociable

---

## 12. PROCHAINES ÉTAPES (Ordre d'exécution)

1. **MAINTENANT** : Archiver legacy PowerShell + Initialiser structure projet
2. **APRÈS** : Lancer **Business Analyst** pour PRD complet
3. **SUITE** : Lancer **System Architect** pour Architecture C4 + ADR + Stack validation
4. **PARALLÈLE** : **Security Engineer** (Threat Modeling) + **Performance Engineer** (Budgets)
5. **PUIS** : Développement Core (AgentExecutor, ApprovalGateway, RoutineManager, Logging, Resumption, Deduplication)
6. **PUIS** : Parallélisation Backend + AI + Windows + Frontend
7. **FIN** : QA + Auditor + Documentation + Routine + Clôture

---

**Document généré par NEC Orchestrator — 2026-12-18**  
**Prochaine mise à jour** : Après validation PRD par Business Analyst