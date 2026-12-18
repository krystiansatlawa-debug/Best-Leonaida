@echo off
setlocal
cd /d "%~dp0"

if exist "scripts" (
  for %%F in (
    main.luau
    autolust_runtime.luau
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
    if exist "scripts\%%F" del /q "scripts\%%F"
  )
  if exist "scripts\phone_kit\apps\autolust" rmdir /s /q "scripts\phone_kit\apps\autolust"
)

echo Old Better Vice City files removed.
echo Install the new package after this cleanup.
pause
