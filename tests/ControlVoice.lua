-- Test-only control voice: plain English, no vocabulary, grammar or tone changes. It is NOT listed in
-- RPMaxxer.toc and tests/ is excluded from the release zip, so players never see it. The test
-- harnesses (selftest/probes) load it so the shared engine - Normalize, Lexicon, Azerothize, protected
-- names, Uncontract/Shield - can be compared against a voice that adds nothing of its own.
local _, ns = ...
ns.RegisterVoiceV2({
	meta = {
		id = "control",
		label = "Control (test only)",
		kind = "personality",
		raceTokens = {},
		levelOrder = { "light", "heavy" },
		levels = {
			light = { densityCap = 1000, randomFlavorChance = 0 },
			heavy = { densityCap = 1000, randomFlavorChance = 0 },
		},
	},
	morphology = {},
	semantics = {},
})
