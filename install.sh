#!/usr/bin/env bash
# =============================================================================
#  Anubis Agent Suite — Global Installer v1.3
#  Installa Anubis, Anubis-devops, Anubis-Arch, Anubis-Runtime,
#  Anubis-GreenOps e Anubis-StateSpace per tutti i coding agent rilevati con frontmatter
#  nativo: OpenCode · Cursor · Windsurf · Codex
#  (Claude Code e Copilot CLI: installa il plugin dal marketplace)
#
#  Ogni installazione include gli agenti della suite (skill .md) più il
#  pacchetto runtime completo: references/ · schemas/ · examples/
#
#  Uso:
#    curl -fsSL https://raw.githubusercontent.com/LuPaLa-Coder/anubis/main/install.sh | bash
#    ./install.sh                                  # installa tutta la suite
#    ./install.sh --suite anubis                    # solo Anubis (.NET)
#    ./install.sh --suite devops                     # solo Anubis-devops
#    ./install.sh --suite arch                       # solo Anubis-Arch
#    ./install.sh --suite runtime                    # solo Anubis-Runtime
#    ./install.sh --suite greenops                   # solo Anubis-GreenOps
#    ./install.sh --suite statespace                 # solo Anubis-StateSpace
#    ./install.sh --suite sdd                        # solo skill SDD (OpenCode)
#    ./install.sh --agent opencode                  # solo per OpenCode
#    ./install.sh --dest DIR                       # installa in una directory specifica
#    ./install.sh --backup                         # backup dei file esistenti
#    ./install.sh --uninstall                      # rimuove tutta la suite
# =============================================================================

set -euo pipefail

# ── Colori ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'   GREEN='\033[0;32m'   YELLOW='\033[1;33m'
CYAN='\033[0;36m'  BOLD='\033[1m'      NC='\033[0m'

# ── Configurazione ───────────────────────────────────────────────────────────
ANUBIS_VERSION="1.4.0"
REPO_URL="https://raw.githubusercontent.com/LuPaLa-Coder/anubis/main"
REPO_TARBALL="https://github.com/LuPaLa-Coder/anubis/archive/refs/heads/main.tar.gz"

# Directory del pacchetto runtime copiate accanto agli agenti installati.
PACKAGE_ASSET_DIRS=("references" "schemas" "examples")

# File runtime la cui assenza è un errore fatale (installazione rotta).
REQUIRED_RUNTIME_FILES=(
    "references/review-protocol.md"
    "references/dotnet.md"
    "references/security.md"
    "references/architecture.md"
    "references/performance.md"
    "references/efcore.md"
    "references/testing.md"
    "references/msbuild.md"
    "references/azure-devops-rules.md"
    "references/architecture-governance.md"
    "references/netarchtest-rules.md"
    "references/sbom.md"
    "references/runtime-performance.md"
    "references/sustainability.md"
    "references/state-space.md"
    "schemas/finding.schema.json"
    "schemas/review.schema.json"
    "schemas/handoff.schema.json"
)

# Skill SDD (non agente): sorgente in root -> <config>/skills/<nome>/SKILL.md,
# accanto a <config>/agents/. Installata solo dove non c'è il plugin (OpenCode).
SKILL_SDD_SOURCE="Anubis.sdd.workflow.md"
SKILL_SDD_NAME="anubis-sdd-workflow"

# Marker che identifica una directory di pacchetto gestita da questo installer.
PACKAGE_MARKER=".anubis-package"

# Directory sorgente da cui copiare gli asset (checkout locale o tarball).
SOURCE_DIR=""
PACKAGE_TMP=""

# ── Cleanup ──────────────────────────────────────────────────────────────────
cleanup() {
    if [[ -n "${PACKAGE_TMP:-}" && -d "${PACKAGE_TMP:-}" ]]; then
        rm -rf "$PACKAGE_TMP"
    fi
}
trap cleanup EXIT

# ── Registro agenti della suite ──────────────────────────────────────────────
# Array paralleli indicizzati per posizione (compatibile bash 3.2 / macOS
# default): AGENT_IDS[i] descrive AGENT_FILE[i] / AGENT_SHORT_NAME[i] / ecc.
# Aggiungere un agente = aggiungere un elemento a ciascun array, nessun'altra
# modifica strutturale è richiesta altrove nello script.
AGENT_IDS=(anubis devops arch runtime greenops statespace)

AGENT_FILE=(
    "Anubis.agent.md"
    "Anubis.devops.md"
    "Anubis.Arch.md"
    "Anubis.Runtime.md"
    "Anubis.GreenOps.md"
    "Anubis.StateSpace.md"
)

AGENT_SHORT_NAME=(
    "Anubis"
    "Anubis-devops"
    "Anubis-Arch"
    "Anubis-Runtime"
    "Anubis-GreenOps"
    "Anubis-StateSpace"
)

# Nome file per OpenCode (lowercase, senza punti).
AGENT_OPENCODE_NAME=(
    "anubis"
    "anubis-devops"
    "anubis-arch"
    "anubis-runtime"
    "anubis-greenops"
    "anubis-statespace"
)

# Descrizione completa usata nel frontmatter dell'agente installato.
AGENT_DESCRIPTION=(
    'Anubis .NET Agent — review tecnica strutturata di codice .NET con severity condivisa, refactoring concreti e handoff verso DevSecOps e delivery'
    'Anubis-devops Agent — analisi security di pipeline YAML Azure DevOps con severity condivisa, mapping CWE, remediation concrete (split YAML/Infra/Code), Security Score formalizzato e handoff verso Anubis'
    'Anubis-Arch Agent — governance architetturale .NET con NetArchTest rule generation, dependency graph analysis, license compliance e SBOM generation'
    'Anubis-Runtime Agent — analisi performance .NET con OpenTelemetry, N+1 detection, CRAP-Performance correlation e thread analysis'
    'Anubis-GreenOps Agent — analisi sostenibilità cloud e cost optimization per Azure con carbon footprint estimation, resource over-provisioning detection, green patterns'
    'Anubis-StateSpace Agent — analisi dello spazio degli stati e della densità di regole: dimensioni di stato, transizioni, invarianti, hotspot combinatori, test mancanti e State-Space Risk Index'
)

# Cache del body per agente (indicizzata come AGENT_IDS).
_BODY_CACHE=()

# Risolve l'indice di un agent_type in AGENT_IDS. Stampa l'indice ed esce 0
# se trovato, altrimenti non stampa nulla ed esce 1.
agent_index() {
    local id="$1" i
    for i in "${!AGENT_IDS[@]}"; do
        if [[ "${AGENT_IDS[$i]}" == "$id" ]]; then
            echo "$i"
            return 0
        fi
    done
    return 1
}

# ── Banner ───────────────────────────────────────────────────────────────────
print_banner() {
    echo -e "${CYAN}${BOLD}"
    echo "  ⚖️  Anubis Agent Suite — Global Installer v${ANUBIS_VERSION}"
    echo -e "${NC}"
    echo "  ● Anubis          — Senior Code Reviewer .NET 8+"
    echo "  ● Anubis-devops   — Azure DevOps Pipeline Security"
    echo "  ● Anubis-Arch     — Architecture Governance & Dependencies"
    echo "  ● Anubis-Runtime  — Runtime Performance & OpenTelemetry"
    echo "  ● Anubis-GreenOps — Cloud Sustainability & Cost Optimization"
    echo "  ● Anubis-StateSpace — State Space & Rule Density Analysis"
    echo ""
}

# ── OS Detection ─────────────────────────────────────────────────────────────
detect_os() {
    case "$(uname -s)" in
        Darwin*)  OS="macos" ;;
        Linux*)   OS="linux" ;;
        MINGW*|MSYS*|CYGWIN*) OS="windows" ;;
        *)        OS="unknown" ;;
    esac
}

# ── Agent Body ──────────────────────────────────────────────────────────────
# Estrae il corpo dell'agente (tutto dopo il frontmatter YAML) dal file sorgente.
# Argomenti: uno degli id in AGENT_IDS (anubis | devops | arch | runtime | greenops | statespace)

get_agent_body() {
    local agent_type="${1:-anubis}"
    local idx
    idx=$(agent_index "$agent_type") || {
        echo -e "${RED}✗${NC} Agent sconosciuto: $agent_type" >&2
        return 1
    }

    # Cache lookup
    if [[ -n "${_BODY_CACHE[$idx]:-}" ]]; then
        echo "${_BODY_CACHE[$idx]}"
        return 0
    fi

    local agent_filename="${AGENT_FILE[$idx]}"

    local src=""
    if [[ -n "${SOURCE_DIR:-}" && -f "$SOURCE_DIR/$agent_filename" ]]; then
        src="$SOURCE_DIR/$agent_filename"
    elif [[ -f "$SCRIPT_DIR/$agent_filename" ]]; then
        src="$SCRIPT_DIR/$agent_filename"
    else
        src=$(mktemp)
        if command -v curl &>/dev/null; then
            curl -fsSL "${REPO_URL}/${agent_filename}" -o "$src" || {
                rm -f "$src"
                echo -e "${RED}✗${NC} Download fallito da ${REPO_URL}/${agent_filename}" >&2
                return 1
            }
        elif command -v wget &>/dev/null; then
            wget -q "${REPO_URL}/${agent_filename}" -O "$src" || {
                rm -f "$src"
                echo -e "${RED}✗${NC} Download fallito da ${REPO_URL}/${agent_filename}" >&2
                return 1
            }
        else
            echo -e "${RED}✗${NC} Nessuno tra curl o wget disponibile. Installa curl e riprova." >&2
            return 1
        fi
    fi

    # Estrai il corpo: salta tutto fino al secondo --- (fine frontmatter YAML)
    # Normalizza \r\n → \n per robustezza su file con CRLF
    local body
    body=$(tr -d '\r' < "$src" | awk '
      BEGIN { c = 0 }
      /^---$/ && c < 2 { c++; next }
      c >= 2 { print }
    ')

    # Salva in cache
    _BODY_CACHE[$idx]="$body"

    # Pulizia se è stato scaricato in tmp (non cancellare la sorgente locale).
    if [[ "$src" != "$SCRIPT_DIR/$agent_filename" ]] && \
       [[ -z "${SOURCE_DIR:-}" || "$src" != "$SOURCE_DIR/$agent_filename" ]]; then
        rm -f "$src"
    fi

    echo "$body"
}

# ── Sorgente del pacchetto (checkout locale o tarball) ───────────────────────
# Se lo script è eseguito da un checkout completo usa quello; altrimenti
# scarica il tarball del repository una sola volta e ne estrae gli asset.

fetch_package_source() {
    # Override esplicito (usato dai test per puntare a una sorgente controllata).
    if [[ -n "${ANUBIS_SOURCE_DIR:-}" ]]; then
        SOURCE_DIR="$ANUBIS_SOURCE_DIR"
        return 0
    fi

    if [[ -d "$SCRIPT_DIR/references" && -d "$SCRIPT_DIR/schemas" ]]; then
        SOURCE_DIR="$SCRIPT_DIR"
        return 0
    fi

    PACKAGE_TMP="$(mktemp -d)"
    local archive="$PACKAGE_TMP/anubis.tar.gz"

    if command -v curl &>/dev/null; then
        curl -fsSL "$REPO_TARBALL" -o "$archive" || {
            echo -e "${RED}✗${NC} Download del pacchetto fallito da ${REPO_TARBALL}" >&2
            return 1
        }
    elif command -v wget &>/dev/null; then
        wget -q "$REPO_TARBALL" -O "$archive" || {
            echo -e "${RED}✗${NC} Download del pacchetto fallito da ${REPO_TARBALL}" >&2
            return 1
        }
    else
        echo -e "${RED}✗${NC} Nessuno tra curl o wget disponibile. Installa curl e riprova." >&2
        return 1
    fi

    tar -xzf "$archive" -C "$PACKAGE_TMP" || {
        echo -e "${RED}✗${NC} Estrazione del pacchetto fallita" >&2
        return 1
    }

    local ref
    ref="$(find "$PACKAGE_TMP" -maxdepth 2 -type d -name references -print -quit 2>/dev/null)"
    if [[ -z "$ref" ]]; then
        echo -e "${RED}✗${NC} references/ non trovata nel pacchetto scaricato" >&2
        return 1
    fi
    SOURCE_DIR="$(dirname "$ref")"

    if [[ ! -d "$SOURCE_DIR/references" || ! -d "$SOURCE_DIR/schemas" ]]; then
        echo -e "${RED}✗${NC} Pacchetto scaricato incompleto" >&2
        return 1
    fi
    return 0
}

# ── Nome file agente per piattaforma ─────────────────────────────────────────

agent_dest_filename() {
    local idx="$1" platform="$2"
    if [[ "$platform" == "opencode" ]]; then
        echo "${AGENT_OPENCODE_NAME[$idx]}.md"
    else
        echo "${AGENT_FILE[$idx]}"
    fi
}

get_platform() {
    case "$1" in
        "OpenCode") echo "opencode" ;;
        *)          echo "generic" ;;
    esac
}

# ── Cartella del pacchetto runtime ───────────────────────────────────────────
# OpenCode carica ricorsivamente ogni .md sotto agents/: references/ verrebbe
# registrata come agenti. Per OpenCode gli asset vanno in una cartella sorella
# (<config>/anubis/) e i percorsi negli agenti installati vengono riscritti.

assets_dir_for() {
    local target_dir="$1" agent_name="$2"
    if [[ "$(get_platform "$agent_name")" == "opencode" ]]; then
        echo "$(dirname "$target_dir")/anubis"
    else
        echo "$target_dir"
    fi
}

# Riscrive references/ · schemas/ · examples/ nel corpo in percorsi assoluti.
rewrite_asset_paths() {
    local assets_dir="$1"
    sed -E "s#(^|[^A-Za-z0-9_./-])(references|schemas|examples)/#\1${assets_dir}/\2/#g"
}

# ── Installa il pacchetto runtime (references/schemas/examples) ──────────────
# Copia whitelist per directory: gli asset sono condivisi e idempotenti.
# directory non gestita da noi viene rifiutata invece che sovrascritta.

install_package_assets() {
    local target_dir="$1"

    if [[ -z "${SOURCE_DIR:-}" || ! -d "$SOURCE_DIR/references" ]]; then
        echo -e "${RED}✗${NC} Sorgente del pacchetto non disponibile" >&2
        return 1
    fi

    local asset
    for asset in "${PACKAGE_ASSET_DIRS[@]}"; do
        [[ -d "$SOURCE_DIR/$asset" ]] || continue
        if [[ -e "$target_dir/$asset" && ! -f "$target_dir/$PACKAGE_MARKER" ]]; then
            echo -e "${RED}✗${NC} Directory non gestita già presente: $target_dir/$asset" >&2
            return 1
        fi
        rm -rf "$target_dir/$asset"
        cp -R "$SOURCE_DIR/$asset" "$target_dir/$asset" || {
            echo -e "${RED}✗${NC} Copia di $asset fallita in $target_dir" >&2
            return 1
        }
    done

    printf 'anubis-package v%s\n' "$ANUBIS_VERSION" > "$target_dir/$PACKAGE_MARKER"
    return 0
}

# ── Verifica post-installazione ──────────────────────────────────────────────
# Elenca <target_dir> [dest_filename...]: verifica gli agenti attesi e tutti i
# file runtime obbligatori. Ritorna 1 (installazione rotta) se manca qualcosa.

verify_installation() {
    local target_dir="$1" assets_dir="$2"
    shift 2

    local missing=0 f
    for f in "$@"; do
        if [[ ! -s "$target_dir/$f" ]]; then
            echo -e "  ${RED}✗${NC} File agente mancante o vuoto: $f" >&2
            missing=1
        fi
    done
    for f in "${REQUIRED_RUNTIME_FILES[@]}"; do
        if [[ ! -s "$assets_dir/$f" ]]; then
            echo -e "  ${RED}✗${NC} File runtime mancante o vuoto: $f" >&2
            missing=1
        fi
    done

    if [[ "$missing" -ne 0 ]]; then
        echo -e "  ${RED}✗${NC} Verifica installazione fallita in $target_dir" >&2
        return 1
    fi
    return 0
}

# ── Skill SDD (OpenCode) ─────────────────────────────────────────────────────

supports_skills() {
    [[ "$1" == "OpenCode" ]]
}

install_sdd_skill() {
    local agents_dir="$1" agent_name="$2"
    local src="$SOURCE_DIR/$SKILL_SDD_SOURCE"
    local dest_dir
    dest_dir="$(dirname "$agents_dir")/skills/$SKILL_SDD_NAME"

    if [[ ! -s "$src" ]]; then
        echo -e "  ${RED}✗${NC} Sorgente skill mancante: $src" >&2
        return 1
    fi
    mkdir -p "$dest_dir"
    tr -d '\r' < "$src" > "$dest_dir/SKILL.md"
    if [[ ! -s "$dest_dir/SKILL.md" ]]; then
        echo -e "  ${RED}✗${NC} Installazione skill fallita: $dest_dir" >&2
        return 1
    fi
    echo -e "  ${GREEN}✓${NC} Skill ${SKILL_SDD_NAME} installata per ${BOLD}${agent_name}${NC}"
    echo -e "          → ${dest_dir}/SKILL.md"
}

# ── Installa agenti + pacchetto runtime in una directory ─────────────────────
# install_dir <dir> <agent_name> <filter>

install_dir() {
    local target_dir="$1"
    local agent_name="$2"
    local agent_filter="${3:-all}"

    mkdir -p "$target_dir"
    local platform assets_dir
    platform=$(get_platform "$agent_name")
    assets_dir=$(assets_dir_for "$target_dir" "$agent_name")

    if [[ "$agent_filter" == "sdd" ]]; then
        supports_skills "$agent_name" || { echo -e "  ${YELLOW}○${NC} Skill SDD non gestita per ${agent_name}: salto"; return 0; }
        install_sdd_skill "$target_dir" "$agent_name"
        return $?
    fi

    local expected=()
    local id idx
    for id in "${AGENT_IDS[@]}"; do
        [[ "$agent_filter" == "all" || "$agent_filter" == "$id" ]] || continue
        if install_one_agent "$target_dir" "$agent_name" "$id"; then
            idx=$(agent_index "$id")
            expected+=("$(agent_dest_filename "$idx" "$platform")")
        else
            return 1
        fi
    done

    mkdir -p "$assets_dir"
    install_package_assets "$assets_dir" || return 1
    verify_installation "$target_dir" "$assets_dir" "${expected[@]}" || return 1
    if [[ "$agent_filter" == "all" ]] && supports_skills "$agent_name"; then
        install_sdd_skill "$target_dir" "$agent_name" || return 1
    fi
    return 0
}


# ── Frontmatter ──────────────────────────────────────────────────────────────

get_frontmatter() {
    local platform="$1" short_name="$2" description="$3"
    echo "---"
    if [[ "$platform" == "opencode" ]]; then
        echo "description: \"${description}\""
        echo "mode: all"
        cat <<'EOF'
permission:
  read: allow
  edit: allow
  glob: allow
  grep: allow
  list: allow
  bash: allow
  task: allow
  webfetch: allow
  websearch: allow
  lsp: allow
  skill: allow
EOF
    else
        echo "name: ${short_name}"
        echo "description: \"${description}\""
    fi
    echo "---"
}

# ── Agent Directories ────────────────────────────────────────────────────────

get_agent_dirs() {
    local agent="$1"  # vuoto = tutti, oppure nome specifico

    local xdg_config="${XDG_CONFIG_HOME:-$HOME/.config}"

    case "$OS" in
        macos|linux)
            if [[ -z "$agent" || "$agent" == "opencode" ]]; then
                if [[ -d "$xdg_config/opencode" ]] || command -v opencode &>/dev/null; then
                    printf '%s|%s\n' "$xdg_config/opencode/agents" "OpenCode"
                fi
            fi

            if [[ -z "$agent" || "$agent" == "cursor" ]]; then
                if [[ -d "$HOME/.cursor" ]] && [[ -d "$HOME/.cursor/agents" ]]; then
                    printf '%s|%s\n' "$HOME/.cursor/agents" "Cursor"
                fi
            fi

            if [[ -z "$agent" || "$agent" == "windsurf" ]]; then
                if [[ -d "$HOME/.windsurf" ]] && [[ -d "$HOME/.windsurf/agents" ]]; then
                    printf '%s|%s\n' "$HOME/.windsurf/agents" "Windsurf"
                fi
            fi

            if [[ -z "$agent" || "$agent" == "codex" ]]; then
                if [[ -d "$HOME/.codex" ]] || command -v codex &>/dev/null; then
                    printf '%s|%s\n' "$HOME/.codex/agents" "OpenAI Codex"
                fi
            fi
            ;;

        windows)
            local appdata="${APPDATA:-$HOME/AppData/Roaming}"

            if [[ -z "$agent" || "$agent" == "opencode" ]]; then
                printf '%s|%s\n' "$appdata/opencode/agents" "OpenCode"
            fi

            if [[ -z "$agent" || "$agent" == "cursor" ]]; then
                printf '%s|%s\n' "$appdata/Cursor/agents" "Cursor"
            fi
            if [[ -z "$agent" || "$agent" == "windsurf" ]]; then
                printf '%s|%s\n' "$appdata/Windsurf/agents" "Windsurf"
            fi
            if [[ -z "$agent" || "$agent" == "codex" ]]; then
                printf '%s|%s\n' "$HOME/.codex/agents" "OpenAI Codex"
            fi
            ;;
    esac
}

# ── Installa un singolo agente ──────────────────────────────────────────────
# agent_type: uno degli id in AGENT_IDS (anubis | devops | arch | runtime | greenops | statespace)

install_one_agent() {
    local target_dir="$1"
    local agent_name="$2"       # es. "Cursor"
    local agent_type="${3:-anubis}"

    local platform
    platform=$(get_platform "$agent_name")

    local idx
    idx=$(agent_index "$agent_type") || {
        echo -e "${RED}✗${NC} Agent sconosciuto: $agent_type" >&2
        return 1
    }

    local short_name="${AGENT_SHORT_NAME[$idx]}"
    local description="${AGENT_DESCRIPTION[$idx]}"
    local filename="${AGENT_FILE[$idx]}"
    local body
    body=$(get_agent_body "$agent_type") || return 1

    mkdir -p "$target_dir"
    local dest="${target_dir}/$(agent_dest_filename "$idx" "$platform")"

    # Backup solo se richiesto esplicitamente con --backup
    if [[ "$DO_BACKUP" == "true" ]] && [[ -f "$dest" ]]; then
        local backup="${dest}.backup-$(date +%Y%m%d-%H%M%S)"
        cp "$dest" "$backup"
        echo -e "  ${YELLOW}↻${NC} Backup creato: ${backup}"
    fi

    # Genera il file con frontmatter specifico per la piattaforma + corpo
    {
        get_frontmatter "$platform" "$short_name" "$description"
        echo ""
        if [[ "$platform" == "opencode" ]]; then
            echo "$body" | rewrite_asset_paths "$(assets_dir_for "$target_dir" "$agent_name")"
        else
            echo "$body"
        fi
    } > "$dest"

    if [[ -s "$dest" ]]; then
        echo -e "  ${GREEN}✓${NC} ${short_name} installato per ${BOLD}${agent_name}${NC}"
        echo -e "          → ${dest}"
        return 0
    else
        echo -e "  ${RED}✗${NC} Generazione fallita per ${short_name} su ${agent_name}"
        return 1
    fi
}

# ── Uninstall ────────────────────────────────────────────────────────────────
uninstall_agent() {
    local target_dir="$1"
    local agent_name="$2"

    local platform
    platform=$(get_platform "$agent_name")

    local id idx short_name dest
    for id in "${AGENT_IDS[@]}"; do
        idx=$(agent_index "$id")
        short_name="${AGENT_SHORT_NAME[$idx]}"
        dest="${target_dir}/$(agent_dest_filename "$idx" "$platform")"
        if [[ -f "$dest" ]]; then
            rm "$dest"
            echo -e "  ${GREEN}✓${NC} ${short_name} rimosso da ${BOLD}${agent_name}${NC}"
        else
            echo -e "  ${YELLOW}○${NC} Nessun ${short_name} presente per ${agent_name}"
        fi
    done

    if supports_skills "$agent_name"; then
        local skill_dir
        skill_dir="$(dirname "$target_dir")/skills/$SKILL_SDD_NAME"
        if [[ -d "$skill_dir" ]]; then
            rm -rf "$skill_dir"
            echo -e "  ${GREEN}✓${NC} Skill ${SKILL_SDD_NAME} rimossa da ${BOLD}${agent_name}${NC}"
        fi
    fi

    # Rimuovi il pacchetto runtime, solo se è stato installato da noi (marker).
    # Include la posizione legacy (dentro agents/) usata dalle versioni precedenti.
    local pkg_dir asset
    for pkg_dir in "$(assets_dir_for "$target_dir" "$agent_name")" "$target_dir"; do
        [[ -f "$pkg_dir/$PACKAGE_MARKER" ]] || continue
        for asset in "${PACKAGE_ASSET_DIRS[@]}"; do
            if [[ -e "$pkg_dir/$asset" ]]; then
                rm -rf "$pkg_dir/$asset"
                echo -e "  ${GREEN}✓${NC} Pacchetto $asset/ rimosso da ${BOLD}${agent_name}${NC}"
            fi
        done
        rm -f "$pkg_dir/$PACKAGE_MARKER"
        [[ "$pkg_dir" != "$target_dir" ]] && rmdir "$pkg_dir" 2>/dev/null || true
    done
}

# ── Verifica connessione ─────────────────────────────────────────────────────
check_connectivity() {
    if get_agent_body "anubis" > /dev/null 2>&1; then
        return 0
    fi
    return 1
}

# ── Help ─────────────────────────────────────────────────────────────────────
print_help() {
    echo "Uso: $0 [--dest DIR] [--agent <name>] [--suite <type>] [--backup] [--uninstall] [--help]"
    echo ""
    echo "Opzioni:"
    echo "  --dest <dir>         Installa in una directory specifica (per test/automazione)"
    echo "  --agent <name>       Installa solo per un agent specifico (opencode, cursor, windsurf, codex)"
    echo "  --suite <type>       Installa un solo agente (anubis, devops, arch, runtime, greenops, statespace) o solo la skill SDD (sdd)"
    echo "  --backup             Crea backup dei file agent esistenti prima di sovrascrivere"
    echo "  --uninstall          Rimuove tutta la suite (agenti, skill SDD, pacchetto runtime) dagli agent rilevati"
    echo "  --help, -h           Mostra questo help"
    echo ""
    echo "Agent supportati:"
    echo "  opencode  — OpenCode (agenti + skill SDD)"
    echo "  cursor    — Cursor"
    echo "  windsurf  — Windsurf"
    echo "  codex     — OpenAI Codex"
    echo ""
    echo "Suite agenti:"
    echo "  anubis    — Anubis          — Senior Code Reviewer .NET 8+"
    echo "  devops    — Anubis-devops   — Azure DevOps Pipeline Security"
    echo "  arch      — Anubis-Arch     — Architecture Governance & Dependencies"
    echo "  runtime   — Anubis-Runtime  — Runtime Performance & OpenTelemetry"
    echo "  greenops  — Anubis-GreenOps — Cloud Sustainability & Cost Optimization"
    echo "  statespace — Anubis-StateSpace — State Space & Rule Density Analysis"
    echo ""
    echo "Esempi:"
    echo "  $0                                   # Installa tutta la suite"
    echo "  $0 --suite devops                    # Solo Anubis-devops"
    echo "  $0 --suite arch                      # Solo Anubis-Arch"
    echo "  $0 --agent cursor                    # Solo per Cursor"
    echo ""
    echo "Claude Code: /plugin marketplace add LuPaLa-Coder/anubis"
    echo "Copilot CLI: copilot plugin marketplace add LuPaLa-Coder/anubis"
}

# ── Main ─────────────────────────────────────────────────────────────────────
main() {
    print_banner

    detect_os
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd 2>/dev/null || pwd)"

    local mode="install"
    local target_agent=""
    local suite_filter="all"    # anubis | devops | all
    local dest_dir=""
    DO_BACKUP="false"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --uninstall)
                mode="uninstall"
                shift
                ;;
            --dest)
                dest_dir="${2:-}"
                if [[ -z "$dest_dir" ]]; then
                    echo -e "${RED}✗${NC} Specifica una directory: --dest <dir>"
                    exit 1
                fi
                mode="dest"
                shift 2
                ;;
            --backup)
                DO_BACKUP="true"
                shift
                ;;
            --suite)
                suite_filter="${2:-}"
                if [[ -z "$suite_filter" ]]; then
                    echo -e "${RED}✗${NC} Specifica: anubis o devops"
                    exit 1
                fi
                shift 2
                ;;
            --agent)
                target_agent="${2:-}"
                if [[ -z "$target_agent" ]]; then
                    echo -e "${RED}✗${NC} Specifica un agent: opencode, cursor, windsurf, codex"
                    exit 1
                fi
                case "$target_agent" in
                    opencode|cursor|windsurf|codex) ;;
                    claude|copilot)
                        echo -e "${RED}✗${NC} ${target_agent}: usa il plugin (docs/installation.md), non install.sh"
                        exit 1
                        ;;
                    *)
                        echo -e "${RED}✗${NC} Agent sconosciuto: ${target_agent} (supportati: opencode, cursor, windsurf, codex)"
                        exit 1
                        ;;
                esac
                shift 2
                ;;
            --help|-h)
                print_help
                exit 0
                ;;
            *)
                echo -e "${RED}✗${NC} Opzione sconosciuta: $1"
                echo "Usa --help per vedere le opzioni disponibili"
                exit 1
                ;;
        esac
    done

    # ── Sorgente del pacchetto runtime ───────────────────────────────────
    if [[ "$mode" == "dest" || "$mode" == "install" ]]; then
        if ! fetch_package_source; then
            echo -e "${RED}✗${NC} Impossibile preparare il pacchetto runtime (references/ · schemas/)."
            exit 1
        fi
    fi

    # ── Modalità: Dest (directory esplicita, per test/automazione) ───────
    if [[ "$mode" == "dest" ]]; then
        echo -e "${BOLD}Installazione in directory:${NC} ${dest_dir}"
        echo -e "  Sorgente pacchetto: ${SOURCE_DIR}"
        echo ""
        if install_dir "$dest_dir" "Generic" "$suite_filter"; then
            echo ""
            echo -e "${GREEN}${BOLD}✓${NC} Installazione completata e verificata in ${dest_dir}"
            exit 0
        else
            echo ""
            echo -e "${RED}${BOLD}✗${NC} Installazione fallita in ${dest_dir}"
            exit 1
        fi
    fi

    # ── Modalità: Uninstall ──────────────────────────────────────────────
    if [[ "$mode" == "uninstall" ]]; then
        echo -e "${BOLD}Disinstallazione di Anubis Suite${NC}"
        echo ""

        local removed=0
        while IFS='|' read -r dir name; do
            [[ -z "$dir" ]] && continue
            uninstall_agent "$dir" "$name"
            removed=$((removed + 1))
        done < <(get_agent_dirs "$target_agent")

        echo ""
        echo -e "${GREEN}${BOLD}✓${NC} Anubis Suite disinstallata da ${removed} agent directory."
        exit 0
    fi

    # ── Modalità: Install ────────────────────────────────────────────────
    echo -e "${BOLD}Installazione globale di Anubis Suite${NC}"
    echo -e "  OS rilevato: ${CYAN}${OS}${NC}"
    echo ""

    # Verifica connettività prima di procedere
    if ! check_connectivity; then
        echo -e "${RED}✗${NC} Impossibile accedere al file agente. Verifica la connessione."
        exit 1
    fi

    local installed=0
    local failed=0

    while IFS='|' read -r dir name; do
        [[ -z "$dir" ]] && continue
        if install_dir "$dir" "$name" "$suite_filter"; then
            installed=$((installed + 1))
        else
            failed=$((failed + 1))
        fi
    done < <(get_agent_dirs "$target_agent")

    echo ""
    if [[ "$failed" -eq 0 ]]; then
        echo -e "${GREEN}${BOLD}✓${NC} Completato: ${installed} directory installate e verificate, 0 fallite"
    else
        echo -e "${RED}${BOLD}✗${NC} Completato con errori: ${installed} installate, ${failed} fallite"
    fi

    if [[ -z "$target_agent" && $installed -eq 0 && $failed -eq 0 ]]; then
        echo ""
        echo -e "${YELLOW}${BOLD}⚠${NC} Nessun coding agent rilevato sul sistema."
        echo ""
        echo "  Installa uno dei seguenti e ri-esegui questo script:"
        echo "    • Cursor:        https://cursor.sh"
        echo "    • Windsurf:      https://codeium.com/windsurf"
        echo "    • Codex:         https://openai.com/codex"
        echo ""
    fi

    echo ""
    echo -e "${CYAN}${BOLD}Anubis Suite${NC} — Code Review · DevOps Security · Architecture · Runtime · GreenOps · StateSpace. ${BOLD}Ready.${NC}"

    if [[ "$failed" -ne 0 ]]; then
        exit 1
    fi
}

main "$@"
