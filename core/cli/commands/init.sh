#!/data/data/com.termux/files/usr/bin/bash
# v4zcore init — small starter projects.
#   v4zcore init python [dir]
#   v4zcore init node [dir]
#   v4zcore init react [dir]
#   v4zcore init express [dir]

import "@/utils/log"
import "@/utils/colors"

init_main() {
  local kind="${1:-}" dir="${2:-}"
  case "$kind" in
    python)  dir="${dir:-python-app}" ;;
    node)    dir="${dir:-node-app}" ;;
    react)   dir="${dir:-react-app}" ;;
    express) dir="${dir:-express-app}" ;;
    *)
      log_error "Usage: v4zcore init <python|node|react|express> [directory]"
      return 1
      ;;
  esac
  if [ -e "$dir" ]; then
    log_error "Directory already exists: $dir"
    return 1
  fi
  mkdir -p "$dir"
  log_info "Creating $kind starter project in ./$dir"
  case "$kind" in
    python)  _init_python "$dir" ;;
    node)    _init_node "$dir" ;;
    react)   _init_react "$dir" ;;
    express) _init_express "$dir" ;;
  esac
  log_success "Done. cd $dir to start working."
}

_init_python() {
  local dir="$1"
  cat > "$dir/main.py" <<'EOF'
#!/usr/bin/env python3
"""Starter project created with V4Z Core."""


def main():
    print("Hello from your new Python project!")


if __name__ == "__main__":
    main()
EOF
  cat > "$dir/README.md" <<EOF
# $dir

Python starter created with V4Z Core.

    python main.py
EOF
  cat > "$dir/.gitignore" <<'EOF'
__pycache__/
*.pyc
.venv/
EOF
}

_init_node() {
  local dir="$1"
  cat > "$dir/package.json" <<EOF
{
  "name": "$dir",
  "version": "1.0.0",
  "private": true,
  "description": "Node starter created with V4Z Core",
  "main": "index.js",
  "scripts": {
    "start": "node index.js"
  },
  "license": "MIT"
}
EOF
  cat > "$dir/index.js" <<'EOF'
// Node starter - edit me.
console.log("Hello from your new Node project!");
EOF
  cat > "$dir/README.md" <<EOF
# $dir

Node starter created with V4Z Core.

    npm install
    npm start
EOF
}

_init_react() {
  local dir="$1"
  mkdir -p "$dir/src"
  cat > "$dir/package.json" <<EOF
{
  "name": "$dir",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "description": "React starter created with V4Z Core",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.1",
    "vite": "^5.4.0"
  },
  "license": "MIT"
}
EOF
  cat > "$dir/index.html" <<'EOF'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>React App</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
EOF
  cat > "$dir/src/main.jsx" <<'EOF'
import React from "react";
import { createRoot } from "react-dom/client";

function App() {
  return <h1>Hello from your new React project!</h1>;
}

createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF
  cat > "$dir/.gitignore" <<'EOF'
node_modules/
dist/
EOF
  cat > "$dir/README.md" <<EOF
# $dir

React (Vite) starter created with V4Z Core.

    npm install
    npm run dev
EOF
}

_init_express() {
  local dir="$1"
  cat > "$dir/package.json" <<EOF
{
  "name": "$dir",
  "version": "1.0.0",
  "description": "Express starter created with V4Z Core",
  "main": "index.js",
  "scripts": {
    "start": "node index.js"
  },
  "dependencies": {
    "express": "^4.19.2"
  },
  "license": "MIT"
}
EOF
  cat > "$dir/index.js" <<'EOF'
// Express starter - edit me.
const express = require("express");

const app = express();
const PORT = process.env.PORT || 3000;

app.get("/", (req, res) => {
  res.send("Hello from your new Express project!");
});

app.listen(PORT, () => {
  console.log(`Listening on http://localhost:${PORT}`);
});
EOF
  cat > "$dir/README.md" <<EOF
# $dir

Express starter created with V4Z Core.

    npm install
    npm start
EOF
}
