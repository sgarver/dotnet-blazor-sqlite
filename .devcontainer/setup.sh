#!/usr/bin/env bash
set -euo pipefail

cd /workspace

echo "== .NET DevContainer bootstrap starting =="

# -----------------------------
# Detect non-interactive mode
# -----------------------------
NON_INTERACTIVE=false

if [ ! -t 0 ]; then
    NON_INTERACTIVE=true
fi

# -----------------------------
# App name
# -----------------------------
DEFAULT_APP="MyApp"

if [ "$NON_INTERACTIVE" = true ]; then
    APP_NAME="$DEFAULT_APP"
    echo "Non-interactive mode detected → using default app name: $APP_NAME"
else
    read -rp "Enter application name [MyApp]: " APP_NAME
    APP_NAME=${APP_NAME:-$DEFAULT_APP}
fi

echo "Using application name: $APP_NAME"

# -----------------------------
# Project layout flags
# -----------------------------
INCLUDE_API=true
INCLUDE_WORKER=true

SOLUTION_DIR="src"
SOLUTION_FILE="$SOLUTION_DIR/${APP_NAME}.sln"

# -----------------------------
# Bootstrap only once
# -----------------------------
if [ ! -f "$SOLUTION_FILE" ]; then
    echo "Creating solution structure..."

    mkdir -p "$SOLUTION_DIR"
    mkdir -p data

    cd "$SOLUTION_DIR"

    # -----------------------------
    # Solution
    # -----------------------------
    dotnet new sln -n "$APP_NAME"

    # -----------------------------
    # Core projects
    # -----------------------------
    dotnet new blazor -n "${APP_NAME}.Web"
    dotnet new classlib -n "${APP_NAME}.Data"
    dotnet new classlib -n "${APP_NAME}.Services"

    # -----------------------------
    # Optional API project
    # -----------------------------
    if [ "$INCLUDE_API" = true ]; then
        dotnet new webapi -n "${APP_NAME}.Api"
    fi

    # -----------------------------
    # Optional Worker project
    # -----------------------------
    if [ "$INCLUDE_WORKER" = true ]; then
        dotnet new worker -n "${APP_NAME}.Worker"
    fi

    # -----------------------------
    # Add to solution
    # -----------------------------
    dotnet sln add "${APP_NAME}.Web/${APP_NAME}.Web.csproj"
    dotnet sln add "${APP_NAME}.Data/${APP_NAME}.Data.csproj"
    dotnet sln add "${APP_NAME}.Services/${APP_NAME}.Services.csproj"

    if [ "$INCLUDE_API" = true ]; then
        dotnet sln add "${APP_NAME}.Api/${APP_NAME}.Api.csproj"
    fi

    if [ "$INCLUDE_WORKER" = true ]; then
        dotnet sln add "${APP_NAME}.Worker/${APP_NAME}.Worker.csproj"
    fi

    # -----------------------------
    # Project references (clean architecture)
    # -----------------------------
    echo "Adding project references..."

    dotnet add "${APP_NAME}.Web" reference "${APP_NAME}.Services"
    dotnet add "${APP_NAME}.Web" reference "${APP_NAME}.Data"

    if [ "$INCLUDE_API" = true ]; then
        dotnet add "${APP_NAME}.Api" reference "${APP_NAME}.Services"
        dotnet add "${APP_NAME}.Api" reference "${APP_NAME}.Data"
    fi

    if [ "$INCLUDE_WORKER" = true ]; then
        dotnet add "${APP_NAME}.Worker" reference "${APP_NAME}.Services"
        dotnet add "${APP_NAME}.Worker" reference "${APP_NAME}.Data"
    fi

    # -----------------------------
    # SQLite ADO.NET only
    # -----------------------------
    echo "Installing SQLite provider..."

    dotnet add "${APP_NAME}.Data" package Microsoft.Data.Sqlite

    # -----------------------------
    # Folder structure
    # -----------------------------
    echo "Creating folder structure..."

    mkdir -p "${APP_NAME}.Data/Repositories"
    mkdir -p "${APP_NAME}.Data/Sql"

    mkdir -p "${APP_NAME}.Services/Users"

    mkdir -p "${APP_NAME}.Web/Components"
    mkdir -p "${APP_NAME}.Web/Pages"

    if [ "$INCLUDE_API" = true ]; then
        mkdir -p "${APP_NAME}.Api/Endpoints"
    fi

    if [ "$INCLUDE_WORKER" = true ]; then
        mkdir -p "${APP_NAME}.Worker/Jobs"
    fi

    # -----------------------------
    # SQLite schema bootstrap
    # -----------------------------
    echo "Creating SQLite schema..."

    cat > "${APP_NAME}.Data/Sql/001_schema.sql" <<'EOF'
CREATE TABLE IF NOT EXISTS Users
(
    Id INTEGER PRIMARY KEY AUTOINCREMENT,
    Name TEXT NOT NULL
);
EOF

    # -----------------------------
    # Optional: auth-ready table scaffold (disabled by default)
    # -----------------------------
    cat > "${APP_NAME}.Data/Sql/002_auth.sql" <<'EOF'
-- Optional auth schema (enable when needed)

-- CREATE TABLE IF NOT EXISTS Users (
--     Id INTEGER PRIMARY KEY AUTOINCREMENT,
--     Email TEXT NOT NULL UNIQUE,
--     PasswordHash TEXT NOT NULL
-- );
EOF

    echo "Solution bootstrap complete."
else
    echo "Solution already exists - skipping scaffold."
fi

# -----------------------------
# Restore
# -----------------------------
echo "Restoring dependencies..."
dotnet restore "$SOLUTION_FILE"

echo "== Bootstrap finished =="
