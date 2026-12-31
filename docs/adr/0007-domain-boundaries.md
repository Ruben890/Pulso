# 0007. Domain boundaries and storage compatibility

## Context

Pulso reads existing controller profiles, shortcuts and motion settings. Changing a persisted enum value,
omitting a field or replacing a missing optional with a default can change how a controller behaves.

## Decision

Keep domain rules and runtime models independent of persistence. Swift infrastructure owns the private
storage DTOs and the mapping extensions that implement the existing encoding and decoding contracts.
Keep historical raw values when reading and writing data. Presentation resolves translated labels separately.
In the driver, gesture parameters and HID parser state are internal models. Neither requires a transport DTO.

## Consequences

A change to a stored model requires reviewing both mapping directions. Compile the Swift domain independently
and run the architecture checks and legacy storage fixtures before integration. The standalone check verifies
source dependencies within the existing application target. It does not introduce a new distributed module.
