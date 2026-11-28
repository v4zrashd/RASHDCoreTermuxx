#!/data/data/com.termux/files/usr/bin/bash
# v4zcore pg — PostgreSQL helper (wraps initdb / pg_ctl).
#   v4zcore pg init     create the data directory (once)
#   v4zcore pg start    start the server
#   v4zcore pg stop     stop the server
#   v4zcore pg status   show whether the server is running

import "@/utils/log"
import "@/utils/colors"

PGDATA_DIR="$HOME/.v4zcore/pgdata"
PGLOG_FILE="$HOME/.v4zcore/pg.log"

_pg_missing() {
  log_error "PostgreSQL is not installed on this system."
  echo "Install it with:  v4zcore install db --postgresql"
  echo "Then run:         v4zcore pg init"
  return 1
}

_pg_have() {
  command -v initdb >/dev/null 2>&1 && command -v pg_ctl >/dev/null 2>&1
}

pg_main() {
  local sub="${1:-}"
  case "$sub" in
    status|start|stop|init) ;;
    *)
      echo "Usage: v4zcore pg <status|start|stop|init>"
      echo "  init    create the data directory (once)"
      echo "  start   start the PostgreSQL server"
      echo "  stop    stop the PostgreSQL server"
      echo "  status  show whether the server is running"
      return 0
      ;;
  esac
  _pg_have || { _pg_missing; return 1; }
  case "$sub" in
    init)
      if [ -d "$PGDATA_DIR" ]; then
        log_warn "Data directory already exists: $PGDATA_DIR"
        return 0
      fi
      mkdir -p "$(dirname "$PGDATA_DIR")"
      run initdb -D "$PGDATA_DIR" && log_success "PostgreSQL data directory created: $PGDATA_DIR"
      ;;
    start)
      if [ ! -d "$PGDATA_DIR" ]; then
        log_error "No data directory yet. Run:  v4zcore pg init"
        return 1
      fi
      run pg_ctl -D "$PGDATA_DIR" -l "$PGLOG_FILE" start \
        && log_success "PostgreSQL started. Connect with:  psql -h 127.0.0.1"
      ;;
    stop)
      if [ ! -d "$PGDATA_DIR" ]; then
        log_error "No data directory yet. Run:  v4zcore pg init"
        return 1
      fi
      run pg_ctl -D "$PGDATA_DIR" stop && log_success "PostgreSQL stopped."
      ;;
    status)
      if [ ! -d "$PGDATA_DIR" ]; then
        log_warn "PostgreSQL is installed but not initialised yet. Run:  v4zcore pg init"
        return 0
      fi
      if pg_isready -h 127.0.0.1 >/dev/null 2>&1 || pg_ctl -D "$PGDATA_DIR" status >/dev/null 2>&1; then
        log_success "PostgreSQL is running (data: $PGDATA_DIR)."
      else
        log_warn "PostgreSQL is not running. Start it with:  v4zcore pg start"
      fi
      ;;
  esac
}
