@echo off
setlocal
cd /d "%~dp0"

if not exist "scripts" exit /b 0

for %%F in (
  main.luau
  dealership_runtime_coordinator.luau
  purchase_pipeline.luau
  buckme_runtime_bridge.luau
  dealership_locator_runtime.luau
  delivery_runtime_bridge.luau
  map_runtime_bridge.luau
  model_lookup_adapter.luau
  ownership_runtime_bridge.luau
  phone_runtime_bridge.luau
  showroom_runtime_bridge.luau
  vehicle_preview_runtime.luau
  runtime_diagnostics.luau
) do (
  if exist "scripts%%F" del /q "scripts%%F"
)

echo Old Better Vice City helper scripts removed.
echo Keep autolust_runtime.luau in the scripts folder.
pause
