# .NET 10 Blazor + SQLite Dev Container Template

This project is a fully containerized .NET 10 development environment designed for:

- Blazor Web App (full-stack UI)
- ASP.NET Core services (optional API + worker support)
- SQLite persistence
- Raw ADO.NET (no Entity Framework)
- JetBrains Rider Dev Containers workflow

---

## 🚀 What this setup gives you

When you open this project in Rider (via Dev Container), it automatically:

- Builds a .NET 10 SDK environment
- Prompts for an application name (or defaults to `MyApp`)
- Generates a full solution structure
- Creates Blazor + Services + Data + optional API/Worker projects
- Installs SQLite ADO.NET provider
- Wires all project references
- Creates a baseline SQLite schema
- Restores all dependencies

No manual setup required.

---

## 📁 Project Structure

After bootstrap, the solution becomes:
```text
src/
└── <AppName>.sln
    ├── <AppName>.Web        # Blazor UI
    ├── <AppName>.Api        # Optional REST API
    ├── <AppName>.Worker     # Background services
    ├── <AppName>.Services   # Business logic layer
    └── <AppName>.Data       # SQLite + repositories
```

Database file:
```text
data/app.db
```

---

## 🧰 Tech Stack

- .NET 10 SDK (latest feature band via `10.0`)
- Blazor Web App
- ASP.NET Core (optional API layer)
- SQLite
- Microsoft.Data.Sqlite (ADO.NET)
- No Entity Framework

---

## 🐳 Dev Container Setup

```text
.devcontainer/
├── Dockerfile
├── devcontainer.json
└── setup.sh
```

Responsibilities:
- Dockerfile → .NET 10 SDK environment
- devcontainer.json → Rider container configuration
- setup.sh → Solution scaffolding + bootstrap

---

## ▶️ Getting Started

### Open in Rider
File → Open (project root)

### Reopen in Dev Container
Click: Reopen in Dev Container

### First Run Prompt
Enter application name [MyApp]

Then everything is generated automatically.

---

## ▶️ Run

dotnet run --project src/<AppName>.Web

Hot reload:
dotnet watch --project src/<AppName>.Web

---

## 🗄️ Database

Location:
/data/app.db

Connection:
Data Source=/workspace/data/app.db

---

## 🧱 Architecture

UI → Services → Data → SQLite

No ORM. No EF Core. Explicit SQL only.

SQL location:
MyApp.Data/Sql/

---

## 🔁 Reset

rm -rf src data/*.db

---

## 📄 License
MIT
