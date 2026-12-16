# FixVScriptArrayNetProps (SM 1.12 / SourceScramble)

Restores VScript `NetProps` access to array send props (`m_hMyWeapons`, `m_iAmmo`, ...) on
Team Fortress 2 (`linux64`, `linux`, `windows64`, `windows`) for **SourceMod 1.12** servers using
[SourceScramble](https://github.com/nosoop/SMExt-SourceScramble).

> For **SourceMod 1.13** servers (which support `LoadAddressFromAddress` and clear stale `m_pExtraData`
> directly without patching `IsSendPropDirectlyAddressable`), use the `tf2-sm1.13` branch instead.

## The problem

Valve's TF2/CS:S update changed `CNetPropManager` so every VScript `NetProps` lookup goes through
`IsSendPropDirectlyAddressable()`, which refuses any `SendProp` whose `m_pExtraData` is not `NULL`.
`SendPropArray3()` copies an uninitialised stack `m_pExtraData` into element props, breaking
`NetProps.GetPropArraySize`, `NetProps.GetPropEntityArray`, `NetProps.GetPropIntArray`, etc.

## The fix (SM 1.12)

Because SourceMod 1.12 does not have `LoadAddressFromAddress()` for 64-bit pointer traversal in
SourcePawn, this branch uses SourceScramble `MemPatches` to bypass the `m_pExtraData != NULL` check in
`IsSendPropDirectlyAddressable()` (and its inlined copies on Windows). Original bytes are restored
automatically when the plugin is unloaded.

## Requirements

- Team Fortress 2 (`linux64`, `linux`, `windows64`, or `windows`)
- SourceMod 1.12
- [SourceScramble](https://github.com/nosoop/SMExt-SourceScramble) extension
