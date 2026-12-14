---
name: install-databases
description: Set up and verify the DemoDatabases PostgreSQL and DbGate teaching lab from its local checkout. Use when asked to install_databases, start the student lab, or load its SQL demos into Docker.
metadata:
  display-name: install_databases
---

# install_databases

Open the DemoDatabases-PotgreS checkout that contains `compose.yaml`, `build.ps1`, and `build.sh`. Start with its [README](../../../README.md).

1. Run the prerequisite check on the host. On Windows use `powershell -NoProfile -ExecutionPolicy RemoteSigned -File .\build.ps1 -CheckOnly`. On macOS or Linux use `bash ./build.sh --check`. When inside WSL without a working Docker engine, use the Windows entry point from Windows PowerShell.
2. For an authorized installation, run the same platform build without the check flag. Any WSL restart, host package escalation, or Docker first-run prompt must complete before rerunning. Use the local Docker context.
3. Confirm the build reported each database as loaded or already loaded. Confirm PostgreSQL and DbGate are healthy and report the printed SQL Lab URL. If Docker is down or a database import fails, report the exact failing stage.
4. Preserve completed imports, volumes, and the generated `.env`. Do not show credentials in logs or answers. A rerun resumes unfinished imports and leaves student changes in completed databases intact.
