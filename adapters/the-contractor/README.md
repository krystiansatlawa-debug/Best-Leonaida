# The Contractor phone adapter

This adapter is discovered by Best-Leonaida Phone Hub only when The Contractor is installed.

## Discovery

- Expected app id: `the_contractor`
- Expected source: `mods/the-contractor`
- Missing mod: ignored without errors
- Duplicate registration: rejected by app id

## Integration

- Registers the existing Contractor phone tile on phone page 2.
- Forwards open, back, close and controller input events.
- Does not replace the Contractor contract logic.
- Does not modify Contractor saves or payout handling.
- Keeps the original GPL-3.0 mod files outside this repository.

## Current status

Manifest and adapter contract prepared. Runtime bridge still needs to be compiled against the installed phone-kit SDK.
