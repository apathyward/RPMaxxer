# Queued: New Personality Voices

These have no V1 file; they must be created from scratch (not migrated), after the existing unmigrated
voices (see `docs/STATUS.md`), unless reprioritized.

- **Gangster/rapper** — braggadocio, boastful, rhythmic slang register.
- **Corporate** — board-meeting speak, buzzword-heavy, overly formal business jargon.
- **Noble** — condescending, overly formal, aristocratic disdain.
- **Prophet** — cryptic, mystic, speaks in omens/prophecies/metaphors.
- **Veteran** — grizzled, short clipped sentences, world-weary, constantly compares the current fight to past wars.
- **Actor** — over-the-top theatrical, turns every minor trash pull into a five-act tragedy,
  Shakespearean/archaic language, dramatic asides.
- **Detached Scholar** — treats every situation as an experiment, clinical/academic observations,
  analytical and emotionally detached register.

Each needs a full personality spec (voice/tone, sample everyday replies, greetings, flavor flourishes)
before a background agent builds it; the agent prompt must supply the whole brief since there is no old
file to read. Also give the agent the WoW-chat angle: combat, group and world chatter (see
`tests/probes.lua` categories) is what players actually type.

Wiring a new personality: (1) create `Voices/<Name>.lua` with
`ns.RegisterVoiceV2({ meta = { kind = "personality", ... } })`; (2) add one `Voices\<Name>.lua` line to
`RPMaxxer.toc`. The dropdown in `Interface/Panel.lua` iterates `ns.voices` by `kind == "personality"`,
so no other code changes are needed.
