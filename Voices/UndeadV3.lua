local _, ns = ...
local E = ns.Loom

-- Forsaken voice, rewritten on the declarative Pipeline engine (see Loom/Pipeline.lua).
-- Five ways of speaking (level ids are the engine's; see levelNotes at the bottom):
--   light       - locked jaw: a stiff, rasping voice where some longer words come out squeezed
--                 ("Thenks for the help. Nngh."): a->e, o->u, ou->uu, igh->ey, the odd stammer.
--   heavy       - Gutterspeak: no tongue to shape a sound.
--                 Short, clipped, readable: articles and linking verbs drop, bone-dry words replace living ones.
--   apothecary  - Royal Apothecary Society: precise, courteous, faintly sinister; the s hisses.
--   scourge     - thrall-speech: the hive-mind "we/our/us", cold commands, no sound-shifts.
--   lich        - haughty overlord: singular, proud "I", condescending toward mortals, no sound-shifts.
-- Gutterspeak is this addon's own invention, not official lore.
-- Level-gating note: phonology/syntax `minLevel` is a rank filter (everything at or above it), which
-- cannot single out one level in a five-level voice, so level-specific rules carry a per-level
-- `replace` ("%0" = leave the match as is) instead.

local LEVELS = { "light", "heavy", "apothecary", "scourge", "lich" }

-- One value per level, in levelOrder; omitted levels reuse the light value.
local function L(light, heavy, apothecary, scourge, lich)
	return { light = light, heavy = heavy or light, apothecary = apothecary or light, scourge = scourge or light, lich = lich or light }
end

-- A rule that only fires at the named level(s); every other level gets the no-op "%0".
local function only(levels, repl)
	if type(levels) == "string" then levels = { levels } end
	local t = {}
	for _, id in ipairs(LEVELS) do t[id] = "%0" end
	for _, id in ipairs(levels) do t[id] = repl end
	return t
end

---------------------------------------------------------------------------
-- Greetings and partings per level.
---------------------------------------------------------------------------
local HELLO = L(
	{ "ah, hello", "greetings, still-breathing one", "hello, hello", "well, well. hello", "ah, a visitor. how nice", "hello, friend", "hey there, breather", "good to see you", "well met", "hello again", "hello. do not mind the smell", "hey, you made it" },
	{ "tk, hello", "hello, tk", "tk, you", "nngh, hello", "tk, visitor", "tk, hey", "hello, friend", "tk, good to see you", "hey, breather", "nngh, well met", "hello again, tk" },
	{ "ah, welcome", "ah, a new patient", "welcome, colleague", "ah, a fresh specimen", "good day, colleague", "ah, dear subject", "ah, hello" },
	{ "you stand before the will", "a vessel appears", "we see you, flesh", "approach. you are seen", "the will acknowledges you", "hello. state your purpose", "the will greets you" },
	{ "ah, a mortal approaches", "rise. I permit this audience", "you stand before me", "well. someone still breathes", "kneel not. I indulge you" })
local BYE = L(
	{ "farewell, for now", "until we meet again... if you live", "do not die before I return", "farewell", "go on, then, before you rot here", "see you around", "bye for now", "take care, try not to die", "until next time", "see you later", "good night, sleep well", "go safely, breather" },
	{ "farewell, tk", "tk, gone", "do not die, tk", "tk, go", "bye, tk", "see you, tk", "tk, take care", "later, breather", "until next time, tk", "tk, good night" },
	{ "do try not to expire before we meet again", "until our next consultation", "do mind the fumes on your way out", "do write if you survive the week", "goodbye, colleague", "take care, colleague", "good night, and do rest", "until we meet again, colleague" },
	{ "return to your place", "the will releases you for now", "go. the will may call again", "until the will calls again", "depart. you remain claimed", "you are dismissed", "go. we will meet again" },
	{ "go. immortality does not wait on farewells", "flee back to your short little life", "until I will it otherwise, you are dismissed", "run along. eternity has no patience for goodbyes", "depart. I have conquered more pressing matters" })
local MORNING = L(
	{ "morning. not that it matters to the dead", "good morning, such as it is" },
	{ "tk, morning", "morning, tk" },
	{ "good morning. the specimens are fresh" },
	{ "another day in service to the will", "morning changes nothing. proceed" },
	{ "another dawn you were fortunate to see", "morning again. I have not slept in centuries, nor needed to" })
local EVENING = L(
	{ "good evening. my favorite hour" },
	{ "tk, evening" },
	{ "good evening. the laboratory is quiet at this hour" },
	{ "the hour turns. the will does not", "evening. the work continues" },
	{ "the evening suits me. darkness flatters the deathless", "evening falls. I merely allow it" })
local NIGHT = L(
	{ "good night. sleep is for the living", "rest, breather" },
	{ "tk, night", "night, tk. rest" },
	{ "good night. do try to keep breathing", "rest well, colleague. I shall be working" },
	{ "rest, if your flesh requires it", "sleep. we do not", "night. the will keeps watch" },
	{ "sleep well, mortal. I remain", "rest. I shall outlast the night" })
local WHATNEWS = L(
	{ "what news from the grave", "what stirs the dust", "nngh, what is it", "what troubles the dead", "what brings you here" },
	{ "what news", "tk, what is it", "what stirs", "what troubles you", "speak" },
	{ "what experiments occupy you", "what research troubles you", "what have you discovered", "what business brings you", "what have you found" },
	{ "what does the will need", "report", "speak. what has changed", "what has the flesh seen", "what disturbs the quiet" },
	{ "report to me", "speak your news", "speak, if worthy", "what troubles you", "speak, and be brief" })
local HOWARE = L(
	{ "still standing, and you", "nngh, still upright", "no worse than yesterday", "the flesh holds, for now", "still shambling along" },
	{ "still standing", "nngh, upright", "no worse", "tk, holding together", "still here" },
	{ "and how are your humors today", "I trust you are in good health", "how fare your specimens", "are you keeping well, colleague", "how progresses your research" },
	{ "this vessel endures", "we endure as commanded", "our service continues", "unbroken for now", "the will sustains us" },
	{ "magnificent as ever. And you", "I have never been better", "death agreed with me centuries ago", "flawless, as always. your turn, mortal", "eternal, as I intend to remain" })
local HOWARE_TODAY = L(
	{ "still standing today", "nngh, still upright today", "no worse than yesterday", "the flesh holds today", "still shambling along today" },
	{ "still standing", "nngh, upright today", "no worse today", "tk, holding together today", "still here today" },
	{ "I trust you are in good health today", "and how are your humors this day", "how fare your specimens today", "are you keeping well today, colleague", "how progresses your research today" },
	HOWARE.scourge, HOWARE.lich)
local HOWARE_DOING = L(
	{ "still standing", "nngh, still upright", "no worse than yesterday", "the flesh holds, for now", "still shambling along" },
	HOWARE.heavy,
	{ "how fare your humors", "I trust you are in good health", "how fare your specimens", "are you keeping well, colleague", "how progresses your research" },
	HOWARE.scourge, HOWARE.lich)
local NICE_MEET = L(
	{ "welcome to the ranks of the dead", "nngh, another soul", "a cold welcome to you", "welcome, newly risen", "glad to add you to our number" },
	{ "welcome, tk", "tk, another soul", "welcome to the dead", "glad for you", "tk, well met" },
	{ "a pleasure, colleague", "how fascinating, a new acquaintance", "splendid, a new colleague", "ah, a fresh mind to study", "delighted, truly" },
	{ "you are noted", "another vessel is accounted for", "welcome to the fold", "you have been seen", "the will takes note of you" },
	{ "a new mortal to remember, however briefly", "how charming. I shall try to recall your name", "noted. you are now acquainted with greatness", "delighted, in the manner the deathless allow themselves", "welcome. you may admire me now" })
local MY_NAME = L(
	{ "they used to call me", "in life I was called", "my name once was", "they knew me as", "I was called" },
	{ "they called me", "once named", "tk, called me", "known as", "they knew me as" },
	{ "I go by the name", "you may address me as", "my designation is", "I am known in the Society as", "call me" },
	{ "we are called", "our name is", "we bear the name", "we answer to", "we are known as" },
	{ "they once called me", "in my former life I answered to", "history remembers me as", "I permit you to call me", "lesser tongues once knew me as" })

---------------------------------------------------------------------------
-- Everyday replies per level (the short things players actually type). Light, heavy and apothecary
-- share one table; scourge and lich each have their own.
---------------------------------------------------------------------------
local everyday = {
	_tails = { ", living one" },
	yes = { "yes", "yesss", "it is so", "yeah", "that is right", "you are right", "true enough", "indeed" },
	no = { "no", "never", "the dead say no", "nope", "not happening", "i do not think so", "no, and that is final" },
	ok = { "okay", "all right", "fine by me", "sounds good", "if you say so", "that works", "deal", "fair enough" },
	nice = { "how delightful", "splendid, in a rotting sort of way", "most pleasing", "good, good" },
	laugh = { "heh heh", "*rattling laugh*", "hah, how droll" },
	careful = { "mind yourself, breather", "careful, the dead are watching", "watch your step" },
	behind = { "behind you, breather" },
	heal = { "mend me, if the dead can be mended", "i am coming apart, heal me", "stitch me back together" },
	mana = { "my power ebbs", "i run dry" },
	back = { "i have returned", "back from the grave, again" },
	brb = { "back shortly, do not rot while i am gone", "a moment, the grave calls" },
	afk = { "stepping away, do not touch my bones", "away a moment" },
	wp = { "well done, for the living", "well fought", "you did not die, impressive", "nice work, breather", "good fight", "not bad at all", "that was a good one", "we did well", "solid work", "that was clean" },
	yw = { "think nothing of it", "the dead ask nothing", "you are welcome", "any time", "no problem", "glad to help", "do not mention it", "it was nothing", "happy to help", "the dead are always glad to serve", "no trouble at all" },
	idk = { "i do not know", "the grave tells me nothing" },
	agree = { "agreed", "the dead concur", "as do i", "i agree", "you are right", "same here", "that is fair", "exactly", "no argument from me", "true enough" },
	maybe = { "perhaps", "who can say" },
	ofcourse = { "of course", "naturally" },
	noway = { "never", "not in this unlife" },
	really = { "is that so?", "truly?" },
	wow = { "my, my", "how... unexpected" },
	damn = { "curses", "rot and ruin", "nngh" },
	ohno = { "oh dear", "this bodes ill" },
	stop = { "stop", "hold, breather" },
	go = { "come along", "move, the dead do not wait", "onward" },
	attack = { "kill them", "tear them apart", "for the dark lady" },
	run = { "flee", "run, living one", "fall back" },
	whatever = { "it matters little to the dead", "as you like" },
	friend = { "friend", "breather", "kinsman", "kinswoman" },
	friends = { "everyone", "the living and the dead" },
	please = { "please", "if you can", "would you", "please, living one" },
	wait = { "wait", "patience, the dead have time", "a moment" },
	help = { "aid me", "help, if you have a heart" },
	ready = { "ready", "the dead are ready", "i am prepared" },
	where = { "where are you?", "where have you all gone?" },
	follow = { "follow me, if you dare", "this way" },
	omw = { "i am coming", "shambling your way" },
	inc = { "they come", "incoming, breathers" },
	sorry = { "sorry", "sorry about that", "my bad", "that was my mistake", "i am sorry, breather", "my fault, sorry", "i messed up, sorry", "sorry, i am falling apart a bit today", "that one is on me", "i did not mean to, sorry", "sorry. it will not happen again" },
	wb = { "welcome back to the land of the dead", "you return", "welcome back", "good to have you back", "there you are" },
	welcome = { "welcome, breather", "welcome to the forsaken", "welcome", "glad you are here", "good to see you", "come in, sit, do not mind the smell" },
	goodluck = { "good luck", "good luck, you will need it", "may the shadow keep you", "good luck out there", "you can do it", "stay alive, if you can", "knock them dead, or us", "go get them", "watch your back", "good luck, try not to join us yet" },
	gtg = { "i must go", "the dark lady calls" },
	fight = { "to battle", "let us fight" },
	why = { "why?", "why is that?", "and why would that be?" },
	what = { "what?", "what now?", "what is it, living one?" },
	howlong = { "how long?", "how long? i have all eternity, but still" },
	who = { "who is that?", "who disturbs me?" },
	anyone = { "anyone there?", "is anyone there, living or otherwise?" },
	thanks = { "thanks", "thank you", "thanks a lot", "thank you, friend", "i appreciate it", "that was kind of you", "thanks, that helped", "i owe you one", "thanks, truly", "cheers", "thank you. the dead remember favors", "much appreciated" },
}
-- Apothecary keeps the polished bedside manner for the lines where courtesy is the whole point.
local everydayApothecary = {
	yes = { "yes", "quite so", "correct", "precisely", "yes, that is right" },
	no = { "no", "I am afraid not", "certainly not", "no, I do not think so" },
	ok = { "very well", "that will do", "an acceptable arrangement", "agreed" },
	please = { "please", "if you would", "if you would be so kind" },
	sorry = { "my apologies", "I do apologize", "forgive me, an oversight on my part", "sorry, colleague, that was careless of me", "my mistake, and I do not make many" },
	welcome = { "welcome, colleague", "do come in", "a pleasure to have you", "welcome to the laboratory", "welcome. mind the vials" },
	goodluck = { "good luck, colleague", "may your experiments succeed", "do take care out there", "good luck. try to keep your samples intact", "I wish you every success" },
	wp = { "well done, colleague", "an excellent result", "splendid work", "a fine result indeed", "most satisfactory work" },
	yw = { "you are welcome", "not at all", "a pleasure", "happy to be of service", "think nothing of it, colleague" },
	agree = { "I agree", "quite right", "my findings agree", "I concur", "precisely my conclusion" },
	thanks = { "thank you, colleague", "my thanks", "I am grateful", "thank you, that was most helpful", "much obliged" },
}
local everydayScourge = {
	yes = { "it is so", "the will agrees", "yes. it is decided" },
	no = { "it is refused", "the will says no", "no" },
	ok = { "so it shall be", "acceptable", "the command is received" },
	nice = { "satisfactory", "pleasing to the will", "the work is satisfactory" },
	laugh = { "*a dry rattle, many throats*", "briefly amusing", "*the chorus stirs*" },
	careful = { "caution serves the vessel well", "tread with care, flesh", "mind yourself" },
	behind = { "watch behind you", "behind. it is seen" },
	heal = { "this vessel requires mending", "mend the flesh", "healing is required" },
	mana = { "the well runs dry", "our power ebbs", "more is required" },
	back = { "we have returned", "the body returns" },
	brb = { "a pause. the will does not end", "we withdraw briefly" },
	afk = { "this vessel steps away", "the vessel will be unattended briefly" },
	wp = { "acceptable work", "the flesh performed adequately", "well executed", "the task is done well", "satisfactory. continue", "the will is pleased" },
	yw = { "it required nothing", "service needs no thanks", "it was our duty", "no thanks are required", "the will provides" },
	idk = { "it is not known to us", "the answer is not yet claimed" },
	agree = { "the will agrees", "so it is", "agreed" },
	maybe = { "perhaps. the will has not decided", "uncertain" },
	ofcourse = { "naturally", "it was always so" },
	noway = { "it will not be", "utterly refused" },
	really = { "is that so", "truly" },
	wow = { "...", "noted", "the will has witnessed this" },
	damn = { "a flaw", "a vexing setback" },
	ohno = { "this is ill-favored", "a complication" },
	stop = { "cease", "halt, vessel" },
	go = { "advance", "move, all of you", "no further delay" },
	attack = { "claim them", "take them, flesh and all", "destroy, then reclaim" },
	run = { "retreat, if you must", "flee, if you can" },
	whatever = { "it is of no consequence", "as it pleases you" },
	friend = { "vessel", "thrall", "kin-in-waiting" },
	friends = { "all present", "the gathered flesh", "every vessel here" },
	please = { "it is requested", "so it is asked" },
	wait = { "patience is required", "wait" },
	help = { "aid is required", "lend your service" },
	ready = { "we are prepared", "ready" },
	where = { "where do you stand", "report your position" },
	follow = { "follow. we lead", "come" },
	omw = { "we approach", "the body moves toward you" },
	inc = { "they come. prepare", "incoming, flesh" },
	sorry = { "an error is noted", "the fault is acknowledged", "this vessel erred", "the mistake is mine", "correction will follow", "the error is regretted" },
	wb = { "the vessel returns", "welcome back to service", "you have returned to the fold", "the will notes your return" },
	welcome = { "welcome to the fold", "you are received", "you are welcome here", "enter. you are expected", "the will welcomes you" },
	goodluck = { "the will does not deal in luck. proceed", "fortune changes nothing. proceed", "go. succeed for the will", "the will watches your steps", "return with the task done", "do not fall. the will dislikes waste" },
	gtg = { "we are called elsewhere", "this vessel is needed elsewhere" },
	fight = { "to battle", "fight, and be of use" },
	why = { "why is asked", "state the reason" },
	what = { "speak", "what is it" },
	howlong = { "how long is required", "state how long this will take" },
	who = { "identify the one in question", "state the name" },
	anyone = { "is anyone present", "who remains" },
	thanks = { "your service is acknowledged", "we acknowledge your aid", "the aid is noted", "your help is recorded", "the will notes your aid", "gratitude is registered" },
}
local everydayLich = {
	yes = { "indeed", "obviously, yes", "it is as I say" },
	no = { "no. I have decided", "certainly not", "I think not, mortal" },
	ok = { "very well. I allow it", "so be it, as it must be", "granted" },
	nice = { "how charming", "delightful, by mortal standards", "acceptable, I admit" },
	laugh = { "*a low, amused laugh*", "how amusing you are", "*I permit myself a smile*" },
	careful = { "do be careful, little mortal", "mind yourself. I would hate to lose an audience", "tread carefully. I am watching" },
	behind = { "something stands behind you", "turn around, mortal" },
	heal = { "mend me, and be quick about it", "I require healing. See to it", "tend to me, if you would be so devoted" },
	mana = { "my power wanes. Attend to it", "I am momentarily diminished" },
	back = { "I have returned, as I always do", "behold, I am back" },
	brb = { "I shall return. I always do", "a brief absence. do not grow comfortable" },
	afk = { "I am stepping away. Mortal matters can wait", "attend yourselves a moment. I shall return" },
	wp = { "adequately done", "well fought, for a mortal", "passable, truly", "impressive, for your kind", "that pleased me, briefly", "not entirely disappointing" },
	yw = { "you are welcome, as expected", "of course I helped. I am magnificent", "do not thank me. simply be grateful", "it was trivial", "you are welcome. remember who helped you" },
	idk = { "even I do not trouble myself with that", "a trivial question, and I have no answer" },
	agree = { "naturally, I agree", "as I already knew", "correct, as ever", "you are right, for once", "I concur, as I usually do" },
	maybe = { "perhaps, if it amuses me", "I shall decide in time" },
	ofcourse = { "as I would expect", "naturally, as always" },
	noway = { "never. I forbid it", "absolutely not" },
	really = { "is that so", "truly? how quaint" },
	wow = { "how unexpectedly grand", "how delightfully surprising" },
	damn = { "how irritating, briefly", "a minor inconvenience" },
	ohno = { "how unfortunate for you", "this bodes poorly, for someone" },
	stop = { "cease, mortal", "enough of that" },
	go = { "proceed. I am watching", "onward. I shall observe" },
	attack = { "destroy them. I shall watch with interest", "strike. I find this entertaining" },
	run = { "flee, mortal", "run along" },
	whatever = { "it hardly concerns me", "as you like. It changes nothing" },
	friend = { "supplicant", "loyal mortal", "favored one" },
	friends = { "my chosen few", "those I tolerate", "the gathered mortals" },
	please = { "I request it", "do this at my request" },
	wait = { "patience, mortal. I have eternity", "wait. I seldom do" },
	help = { "assist me, and be grateful for the opportunity", "lend aid. I shall remember it" },
	ready = { "I am always ready", "prepared, as ever" },
	where = { "where have you wandered", "where do you stand, mortal" },
	follow = { "follow, if you can keep pace", "walk behind me" },
	omw = { "I am coming. Patience, mortal", "I approach, as befits royalty" },
	inc = { "they come. how exciting", "incoming. finally, some entertainment" },
	sorry = { "I rarely apologize, but very well", "an oversight, nothing more", "my error. it will not recur", "a regrettable lapse, briefly", "I concede the mistake, once", "the fault was mine. do not repeat that" },
	wb = { "welcome back to my presence", "ah, you return", "you have returned. I noticed your absence", "back already, mortal" },
	welcome = { "welcome to my domain, mortal", "enter. I allow it", "you may approach", "you are permitted to stay", "welcome. do not waste my time" },
	goodluck = { "may fortune favor you, mortal", "I wish you the fortune you require", "go, and do not disappoint me", "you will need luck. I need none", "succeed, for my amusement", "go. I expect results" },
	gtg = { "I am needed elsewhere, as always", "duties call, even for the deathless" },
	fight = { "to battle. I shall enjoy this", "fight. I will be watching closely" },
	why = { "why indeed", "a fair question, for a mortal" },
	what = { "what is it now", "speak plainly, mortal" },
	howlong = { "how long must I wait", "how much longer must I wait, mortal" },
	who = { "who is the one in question", "name the one in question" },
	anyone = { "is anyone else present", "who else dares approach" },
	thanks = { "you have earned my regard", "a rare acknowledgment from me", "you have my rare gratitude", "that was useful. thank you", "I do not say this often: thank you", "I am pleased with your service" },
}

-- Plain replies pick up the voice's own tag-ons (", living one"), emotes and finished lines do not.
local function withTails(list, tails)
	if not tails then return list end
	local out = {}
	for _, r in ipairs(list) do
		out[#out + 1] = r
		if not r:find("^%*") and not r:find("[%*%?!%.]$") then
			for _, t in ipairs(tails) do out[#out + 1] = r .. t end
		end
	end
	return out
end

local function levelReplies(key)
	local function pick(src, tails)
		local r = src[key]
		if r and tails and key ~= "friend" and key ~= "friends" then r = withTails(r, tails) end
		return r
	end
	local jaw = pick(everyday, everyday._tails)
	local apo = everydayApothecary[key] or jaw
	return L(jaw, jaw, apo, pick(everydayScourge), pick(everydayLich))
end

---------------------------------------------------------------------------
-- Whole-remark replies (pragmatics) and the same lines as whole-clause phrase swaps, both
-- generated from the one list below so a standalone "hello" and "hello, friend" agree.
---------------------------------------------------------------------------
local intents, clausePhrases, seenTrigger = {}, {}, {}

local function clause(name, triggers, replies)
	local list = {}
	for _, t in ipairs(triggers) do
		if not seenTrigger[t] then
			seenTrigger[t] = true
			list[#list + 1] = t
			clausePhrases[#clausePhrases + 1] = { t, replies, whole = true }
		end
	end
	intents[name] = { mode = "replace", triggers = list, phrases = replies }
end

-- Voice-specific lines that must win over the generic everyday group for the same trigger.
clause("whoAreYou", { "who are you" }, L(everyday.who, everyday.who, everyday.who, everydayScourge.who, { "who stands before me", "give me your name" }))
clause("areWeReady", { "are we ready" }, L({ "are the dead ready?", "are we prepared?" }, { "ready?", "we ready?" }, { "are we prepared?", "is everything in order?" }, { "are we prepared?" }, { "are you prepared to proceed?", "is everything prepared?" }))

clause("greeting", { "hello there", "hello", "hi there", "hi", "hiya", "hey there", "hey", "howdy", "yo", "greetings", "hail", "ho", "well met", "hello everyone", "hi all", "hello all", "hey everyone", "hi guys", "hey guys" }, HELLO)
clause("parting", { "goodbye", "bye", "farewell", "see you later", "see you", "see ya", "until next time", "until we speak again", "cya", "ttyl", "bye bye", "take care", "see you soon", "see you tomorrow", "gotta go", "got to go" }, BYE)
clause("congrats", { "gz", "grats", "gratz", "congrats", "congratulations", "gj", "nice one" }, L(
	{ "congratulations, breather", "well done", "nice one, friend", "grats, that was well earned", "good work", "you earned that", "i am happy for you, in my way", "congratulations. the dead approve", "nicely done", "that was a good one", "congrats, living one", "well earned" },
	{ "tk, well done", "congrats, tk", "nice, breather", "tk, good work", "you earned it", "nngh, well done", "congratulations, tk", "tk, nicely done" },
	{ "congratulations, colleague", "splendid result, well done", "an excellent outcome", "my congratulations", "well deserved, colleague", "a fine achievement" },
	{ "achievement is noted", "the vessel performed well", "the will is pleased", "acceptable result, well done", "you are commended" },
	{ "congratulations. I permit you pride", "well done, for a mortal", "an achievement. I noticed", "you have pleased me", "a worthy result, mortal" }))
clause("morning", { "good morning", "good day" }, MORNING)
clause("evening", { "good evening", "good afternoon" }, EVENING)
clause("night", { "good night" }, NIGHT)
clause("whatNews", { "what news", "how fare you", "what's up", "what is up", "whats up", "sup" }, WHATNEWS)
clause("howAreYouToday", { "how are you today" }, HOWARE_TODAY)
clause("howAreYouDoing", { "how are you doing", "how's it going", "how is it going", "hows it going" }, HOWARE_DOING)
clause("howAreYou", { "how are you" }, HOWARE)
clause("niceToMeet", { "nice to meet you", "pleased to meet you" }, NICE_MEET)

-- Triggers the whole-remark reply would answer wrongly: "ready?" must stay a question and
-- "why not" is not a plain "why".
local SKIP_TRIGGERS = { ["ready"] = true, ["why not"] = true }
for _, g in ipairs(E.EverydayGroups) do
	if everyday[g[1]] then
		local triggers = {}
		for _, t in ipairs(g[2]) do
			if not SKIP_TRIGGERS[t] then triggers[#triggers + 1] = t end
		end
		clause("everyday_" .. g[1], triggers, levelReplies(g[1]))
	end
end

---------------------------------------------------------------------------
-- Collision restores. The shared Lexicon pre-renames farm->gather, mount->steed, loot->spoils,
-- park->glade, carried->"bore the burden", mounted->astride before any voice rule runs, so the
-- original sense is restored with deterministic phrase swaps (guards below back them up).
---------------------------------------------------------------------------
local VERB_MARKERS = { "will", "shall", "can", "could", "should", "would", "must", "may", "might", "to", "us", "i", "we", "you", "they", "me", "please", "gonna", "not", "never", "cannot" }
local DETERMINERS = { "a", "an", "the", "my", "our", "your", "his", "her", "their", "its", "this", "that" }
local POSSESSIVES = { "his", "her", "my", "your", "their", "our", "its", "the" }
local LOOT_VERB = L("loot", "loot", "harvest", "claim", "plunder")
local LOOT_VERB_ED = L("looted", "looted", "harvested", "claimed", "plundered")

local restores = {}
for _, m in ipairs(VERB_MARKERS) do
	restores[#restores + 1] = { m .. " steed", m .. " mount" }
	restores[#restores + 1] = { m .. " glade", m .. " park" }
	restores[#restores + 1] = { m .. " spoils", L(m .. " loot", m .. " loot", m .. " harvest", m .. " claim", m .. " plunder") }
	for _, o in ipairs({ "it", "them" }) do restores[#restores + 1] = { m .. " gather " .. o, m .. " farm " .. o } end
end
for _, d in ipairs(DETERMINERS) do restores[#restores + 1] = { d .. " gather", d .. " farm" } end
for _, d in ipairs(POSSESSIVES) do restores[#restores + 1] = { "astride " .. d, "mounted " .. d } end
for _, d in ipairs({ "the", "my", "your", "our", "his", "her" }) do
	for _, v in ipairs({ "wagon", "cart", "car", "truck", "carriage", "horse", "steed", "wyvern", "gryphon", "bike", "boat", "ship", "zeppelin", "chariot" }) do
		restores[#restores + 1] = { "leave " .. d .. " " .. v, "park " .. d .. " " .. v }
	end
end
restores[#restores + 1] = { "bore the burden of", "carried" }
restores[#restores + 1] = { "bore the burden", "carried" }

local VERBAL = { "will", "shall", "to", "can", "could", "should", "would", "must", "may", "might", "let's", "us", "i", "we", "you", "they", "me", "please", "gonna", "not", "never" }
local OBJECT_STARTS = { "the", "him", "her", "them", "me", "you", "us", "it", "a", "an", "this", "that", "my", "your", "his", "their", "our" }

-- The shared Lexicon turns the verb "tank" into "shield-bearer"; "-" splits phrase tokens, so the
-- restore is a syntax pattern keyed on the verb markers instead of a phrase swap.
local function withTankFixes(rules)
	local fixed = {}
	for _, m in ipairs({ "will", "shall", "to", "can", "could", "should", "would", "must", "may", "might", "cannot", "not", "gonna", "let us", "me", "i", "we", "you", "they", "he", "she" }) do
		local first, rest = m:sub(1, 1), m:sub(2)
		fixed[#fixed + 1] = { pattern = "(%f[%a][" .. first:upper() .. first .. "]" .. rest .. ") shield%-bearer%f[%A]", replace = "%1 tank" }
	end
	for _, r in ipairs(rules) do fixed[#fixed + 1] = r end
	return fixed
end

---------------------------------------------------------------------------
-- Verbs that are also common nouns ("a drink", "the rest", "keep watch", "a break") are swapped
-- by neighbour guards instead of plain verb rules, so the noun sense is never touched.
---------------------------------------------------------------------------
local EXTRA_GUARDS = {}
local AFTER_BASE = { "will", "shall", "to", "can", "could", "should", "would", "must", "may", "might", "cannot", "not", "never", "let's", "please", "gonna", "i", "we", "you", "they", "me", "and", "then", "just", "also", "always", "really", "still", "who" }
local AFTER_S = { "he", "she", "it", "who", "everyone", "nobody", "someone" }
local AFTER_ING = { "is", "are", "was", "were", "am", "been", "being", "be", "keep", "keeps", "kept", "stop", "stops", "stopped", "start", "starts", "started", "still", "he", "she", "it", "we", "you", "they", "i", "me" }
local AFTER_ED = { "i", "we", "you", "they", "he", "she", "it", "who", "has", "have", "had", "me", "also", "just", "already", "then" }
local AFTER_MODAL = { "will", "shall", "to", "can", "could", "should", "would", "must", "may", "might", "cannot", "not", "gonna", "let's", "please" }

local function perLevel(f)
	local t = {}
	for _, id in ipairs(LEVELS) do t[id] = f(id) end
	return t
end

-- opts: src (irregular source forms), forms ({ s, ing, ed } level tables), before / notBefore,
-- afterBase (replaces the default base-form context), noPast (skip the -ed form).
local function verbGuards(root, to, opts)
	opts = opts or {}
	local changed = false
	for _, id in ipairs(LEVELS) do if to[id] ~= root then changed = true end end
	if not changed then return end
	local src = opts.src or E.RegularVerbForms(root)
	local dst = opts.forms or {}
	local function form(kind)
		return perLevel(function(id) return dst[kind] and dst[kind][id] or E.RegularVerbForms(to[id])[kind] end)
	end
	local specs = { { root, to, opts.afterBase or AFTER_BASE }, { src.s, form("s"), AFTER_S }, { src.ing, form("ing"), AFTER_ING } }
	if not opts.noPast then specs[#specs + 1] = { src.ed, form("ed"), AFTER_ED } end
	for _, sp in ipairs(specs) do
		EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = sp[1], to = sp[2], after = sp[3], before = opts.before, notBefore = opts.notBefore }
	end
end

local function withExtraGuards(list)
	for _, g in ipairs(EXTRA_GUARDS) do list[#list + 1] = g end
	return list
end

local NEED_BEFORE = { "a", "an", "the", "some", "more", "your", "my", "his", "her", "their", "another", "two", "three", "one", "healing", "help", "heals", "mana", "food", "water", "rest", "gold", "coin", "aid", "support", "backup" }
local TAKE_BEFORE = { "the", "them", "this", "that", "these", "those", "all" }
local USE_BEFORE = { "the", "a", "an", "your", "my", "this", "that", "it", "them", "some", "his", "her", "all", "any", "these", "those" }
local CALL_BEFORE = { "the", "a", "an", "them", "everyone", "all", "my", "your", "his", "her" }
local LEAVE_BEFORE = { "now", "soon", "early", "here", "already", "and", "at", "for", "in", "tomorrow", "tonight", "today", "without", "before", "after", "when", "if", "first" }

verbGuards("talk", L("talk", "talk", "converse", "speak", "speak"), { forms = { ed = L("talked", "talked", "conversed", "spoke", "spoke") } })
verbGuards("chat", L("chat", "chat", "converse", "speak", "speak"), { forms = { ed = L("chatted", "chatted", "conversed", "spoke", "spoke") }, src = { s = "chats", ing = "chatting", ed = "chatted" } })
verbGuards("rest", L("rest", "rest", "recuperate", "rest", "rest"))
verbGuards("break", L("break", "break", "fracture", "break", "shatter"), { src = { s = "breaks", ing = "breaking", ed = "broke" }, forms = { ed = L("broke", "broke", "fractured", "broke", "shattered") } })
verbGuards("repair", L("repair", "mend", "mend", "repair", "restore"))
verbGuards("love", L("love", "love", "adore", "love", "love"))
verbGuards("watch", L("watch", "watch", "observe", "watch", "observe"))
verbGuards("drink", L("drink", "drink", "imbibe", "drink", "sip"), { src = { s = "drinks", ing = "drinking", ed = "drank" }, forms = { ed = L("drank", "drank", "imbibed", "drank", "sipped") } })
verbGuards("fight", L("fight", "fight", "engage", "battle", "duel"), { src = { s = "fights", ing = "fighting", ed = "fought" }, forms = { ed = L("fought", "fought", "engaged", "battled", "dueled") } })
verbGuards("hurry", L("hurry", "hurry", "make haste", "make haste", "make haste"), { forms = {
	s = L("hurries", "hurries", "makes haste", "makes haste", "makes haste"),
	ing = L("hurrying", "hurrying", "making haste", "making haste", "making haste"),
	ed = L("hurried", "hurried", "made haste", "made haste", "made haste"),
} })
verbGuards("run", L("run", "run", "hasten", "march", "stride"), { src = { s = "runs", ing = "running", ed = "ran" }, notBefore = { "out", "into", "low", "dry", "through", "away", "off" }, forms = { ed = L("ran", "ran", "hastened", "marched", "strode") } })
verbGuards("cast", L("cast", "cast", "weave", "channel", "unleash"), { afterBase = AFTER_MODAL, noPast = true })
verbGuards("need", L("need", "need", "require", "require", "require"), { before = NEED_BEFORE })
verbGuards("take", L("take", "take", "collect", "claim", "seize"), { src = { s = "takes", ing = "taking", ed = "took" }, before = TAKE_BEFORE, forms = { ed = L("took", "took", "collected", "claimed", "seized") } })
verbGuards("use", L("use", "use", "employ", "employ", "employ"), { before = USE_BEFORE })
verbGuards("call", L("call", "call", "summon", "summon", "summon"), { before = CALL_BEFORE })
verbGuards("defeat", L("defeat", "defeat", "vanquish", "vanquish", "vanquish"))
verbGuards("make", L("make", "make", "concoct", "craft", "craft"), { src = { s = "makes", ing = "making", ed = "made" }, before = { "potions", "potion", "food", "bandages", "bandage", "elixirs", "elixir", "poison", "poisons", "tonic", "tonics", "flasks" }, forms = { ed = L("made", "made", "concocted", "crafted", "crafted") } })
verbGuards("leave", L("leave", "leave", "leave", "withdraw", "depart"), { src = { s = "leaves", ing = "leaving", ed = "left" }, before = LEAVE_BEFORE, forms = { ed = L("left", "left", "left", "withdrew", "departed") } })
-- nouns sharing the word
local DRINK_NOUN_AFTER = { "a", "the", "some", "my", "your", "another", "free", "cold", "good", "quick", "this", "that", "any", "no", "stiff", "hot", "one" }
local DRINK_NOUNS_AFTER = { "the", "some", "my", "your", "free", "cold", "few", "more", "two", "three", "those", "these", "all", "any", "buy", "bring" }
EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = "drink", to = L("drink", "drink", "draught", "draught", "libation"), after = DRINK_NOUN_AFTER }
EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = "drinks", to = L("drinks", "drinks", "draughts", "draughts", "libations"), after = DRINK_NOUNS_AFTER }
EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = "fight", to = L("fight", "fight", "skirmish", "battle", "contest"), after = { "a", "the", "this", "that", "boss", "champion", "abomination", "dungeon", "crypt", "catacomb", "tomb", "big", "tough", "hard", "long", "good", "great", "final", "first", "next", "last", "another" } }
EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = "fights", to = L("fights", "fights", "skirmishes", "battles", "contests"), after = { "the", "some", "my", "your", "two", "three", "many", "more", "boss", "these", "those", "all" } }
EXTRA_GUARDS[#EXTRA_GUARDS + 1] = { word = "hard", to = L("hard", "hard", "arduous", "arduous", "grueling"), after = { "is", "was", "are", "were", "be", "very", "too", "so", "quite", "pretty", "extremely", "not", "a", "it", "this", "that" } }

local PHRASES = {
	{ "you all", L({ "all of you", "you living", "the lot of you" }, "all you", "all of you, colleagues", "all of you, vessels", "all of you, mortals") },
	{ "my name is", MY_NAME },
	{ "i am my apologies", L("I am sorry", "me sorry", "I am sorry", "we are sorry", "I am sorry") },
	{ "me my apologies", "me sorry" },
	{ "coin coin", "gold coin" },
	{ "thank you", L("thank you", "thanks", "most kind", "thank you", "thank you") },
	{ "no problem", L("no problem", "no problem", "no trouble at all", "no problem", "no problem") },
	{ "good luck", L("may the shadow keep you", "good luck", "good fortune", "good luck", "good fortune") },
	{ "dear friend", L("dear kinsman", "friend", "dear colleague", "dear vessel", "loyal mortal") },
	{ "excuse me", L("pardon the intrusion", "pardon", "pardon me", "pardon", "pardon me") },
	{ "very well", L("okay", "okay", "very well", "so it shall be", "so be it") },
	{ "for example", L("for example", "for example", "for instance", "for example", "for example") },
	{ "watch out", L("watch out", "watch out", "mind yourself", "watch out", "mind yourself") },
	{ "an idea", L("an idea", "an idea", "a hypothesis", "a notion", "an idea") },
	{ "an enemy", L("an enemy", "a breather", "a test subject", "an enemy", "a rival") },
	{ "the enemy", L("the enemy", "the breather", "the test subject", "the enemy", "the rival") },
	{ "enemies", L("enemies", "breathers", "test subjects", "enemies", "rivals") },
	{ "enemy", L("enemy", "breather", "test subject", "enemy", "rival") },
	{ "thief", L("thief", "grave thief", "subject", "thief", "lesser thief") },
	{ "rogue", L("rogue", "rogue", "rogue subject", "rogue", "lesser rogue") },
	{ "mages", L("mages", "grave mages", "mage subjects", "mages", "lesser mages") },
	{ "priest", L("priest", "priest", "priest subject", "priest", "lesser priest") },
	{ "guy", L("guy", "guy", "subject", "guy", "mortal") },
	{ "guys", L("guys", "guys", "subjects", "guys", "mortals") },
	{ "flasks", L("flasks", "flasks", "remedy flasks", "flasks", "flasks") },
	{ "bandages", L("bandages", "bandages", "remedial bandages", "bandages", "bandages") },
	{ "trash", L("trash", "trash", "refuse", "trash", "lesser rabble") },
	-- the Lexicon pre-renames boss -> champion and tank -> shield-bearer
	{ "champions", L("bosses", "bone lords", "prime specimens", "abominations", "abominations") },
	{ "champion", L("boss", "bone lord", "prime specimen", "abomination", "abomination") },
	{ "shield-bearers", L("tanks", "tanks", "bulwarks", "bulwarks", "bulwarks") },
	{ "shield-bearer", L("tank", "tank", "bulwark", "bulwark", "bulwark") },
	{ "weapons", L("weapons", "bone weapons", "instruments", "weapons", "blades") },
	{ "weapon", L("weapon", "bone weapon", "instrument", "weapon", "blade") },
	{ "group", L("group", "group", "cohort", "host", "court") },
	{ "money", L("money", "bone coin", "funds", "tribute", "tribute") },
	{ "town", L("town", "ruined town", "hamlet", "settlement", "township") },
	{ "spoils", L("spoils", "spoils", "spoils", "plunder", "tribute") },
	{ "friends", L({ "friends", "kinsmen" }, "kinsmen", "colleagues", "vessels", "mortals") },
	{ "friend", L({ "friend", "kinsman" }, "kinsman", "colleague", "vessel", "mortal") },
	{ "tomorrow", L("tomorrow, if the grave allows", "tomorrow", "tomorrow, barring expiry", "tomorrow", "tomorrow") },
	{ "tired", L("bone-tired", "bone-tired", "fatigued", "spent", "weary") },
	{ "forever", L("beyond the grave", "beyond the grave", "indefinitely", "for eternity", "for all eternity") },
	{ "hurry up", L("hurry, the grave is patient", "hurry", "make haste", "move, flesh", "hasten") },
	{ "life", L("life", "breath", "vital function", "mortal life", "fleeting life") },
	{ "secret", L("buried truth", "secret", "classified finding", "secret", "secret") },
	{ "rumor", L("whisper from the grave", "rumor", "rumor", "rumor", "rumor") },
	{ "idea", L("idea", "idea", "hypothesis", "notion", "idea") },
	{ "corpse", L("corpse", "rotting corpse", "specimen", "corpse", "husk") },
	{ "corpses", L("corpses", "rotting corpses", "specimens", "corpses", "husks") },
	{ "medicine", L("medicine", "grave tonic", "remedy", "medicine", "medicine") },
	{ "disease", L("disease", "rot", "affliction", "disease", "disease") },
	{ "plague", L("plague", "blight", "blight", "plague", "plague") },
	{ "humans", L("humans", "humans", "humans", "flesh", "mortals") },
	{ "human", L("human", "human", "human", "flesh", "mortal") },
	{ "people", L("people", "breathers", { "people", "subjects" }, "vessels", "mortals") },
	{ "everyone", L("everyone", "every breather", "all subjects", "all vessels", "all mortals") },
	{ "king", L("king", "king", "king", "king", "king") },
	{ "herbs", L("moss", "moss", "remedies", "moss", "moss") },
	{ "chest", L("coffin", "coffin", "chest", "chest", "chest") },
	{ "nobody", L("nobody", "no living soul", "nobody", "no vessel", "no mortal") },
	{ "best", L("best", "best", "best", "best", "superior") },
	{ "better", L("better", "better", "better", "better", "superior") },
	{ "worse", L("worse", "worse", "worse", "worse", "inferior") },
	{ "team", L("team", "team", "cohort", "team", "court") },
	{ "teams", L("teams", "teams", "cohorts", "teams", "courts") },
	{ "animals", L("animals", "animals", "specimens", "animals", "animals") },
	{ "animal", L("animal", "animal", "specimen", "animal", "animal") },
	{ "anyone", L("anyone", "any breather", "any subject", "any vessel", "any mortal") },
	{ "anybody", L("anybody", "any breather", "any subject", "any vessel", "any mortal") },
	{ "someone", L("someone", "some breather", "some subject", "some vessel", "some mortal") },
	{ "somebody", L("somebody", "some breather", "some subject", "some vessel", "some mortal") },
	{ "bandits", L("bandits", "bandits", "criminal subjects", "bandits", "lesser thieves") },
	{ "bandit", L("bandit", "bandit", "criminal subject", "bandit", "lesser thief") },
	{ "risky", L("risky", "deadly", "risky", "risky", "risky") },
	{ "weak", L("weak", "bone-frail", "weak", "weak", "weak") },
	{ "awful", L("awful", "rotten", "awful", "awful", "awful") },
	{ "terrible", L("terrible", "rotten", "terrible", "terrible", "terrible") },
	{ "bad", L("bad", "rotten", "bad", "bad", "inferior") },
	{ "junk", L("junk", "grave-rubbish", "refuse", "junk", "refuse") },
	{ "city", L("city", "dead city", "city", "city", "domain") },
	{ "cave", L("cave", "bone cave", "cave", "cave", "cave") },
	{ "caves", L("caves", "bone caves", "caves", "caves", "caves") },
	{ "dark", L("dark", "grave-dark", "dark", "dark", "dark") },
	{ "cold", L("cold", "grave-cold", "cold", "cold", "cold") },
	{ "creatures", L("creatures", "rotting creatures", "specimens", "creatures", "lesser creatures") },
	{ "creature", L("creature", "rotting creature", "specimen", "creature", "lesser creature") },
	{ "monsters", L("monsters", "monsters", "specimens", "monsters", "monsters") },
	{ "monster", L("monster", "monster", "specimen", "monster", "monster") },
	{ "potions", L("potions", "potions", "remedies", "potions", "potions") },
	{ "potion", L("potion", "potion", "remedy", "potion", "potion") },
	{ "debuffs", L("debuffs", "debuffs", "afflictions", "debuffs", "debuffs") },
	{ "debuff", L("debuff", "debuff", "affliction", "debuff", "debuff") },
	{ "elite", L("elite", "elite", "elite subject", "elite", "elite") },
	{ "pack", L("pack", "pack", "cohort", "pack", "pack") },
	{ "poison", L("poison", "poison", "blight", "poison", "poison") },
	{ "inn", L("inn", "inn", "inn", "inn", "inn") },
	{ "mender", L("apothecary", "bone mender", "physician", "mender", "mender") },
	{ "menders", L("menders", "bone menders", "physicians", "menders", "menders") },
	{ "steed", L("steed", "bone steed", "steed", "steed", "steed") },
	{ "water", L("water", "grave water", "water", "water", "water") },
	{ "tips", L("tips", "grave tips", "tips", "tips", "tips") },
	{ "mountains", L("mountains", "mountains of bone", "mountains", "mountains", "mountains") },
	{ "battleground", L("battleground", "grave battleground", "battleground", "battleground", "battleground") },
	{ "hound", L("hound", "rotting hound", "hound", "hound", "hound") },
	{ "healers", L("healers", "healers", "physicians", "menders", "healers") },
	{ "tavern", L("tavern", "tavern", "tavern", "tavern", "tavern") },
	{ "food", L("food", "carrion", "sustenance", "sustenance", "offerings") },
	{ "ale", L("ale", "rotgut", "tonic", "ale", "wine") },
	{ "gold", L("gold", "bone coin", "coin", "coin", "tribute") },
	{ "yes", L("yes", "yes", "yesss", "yes", "indeed") },
	{ "no", L("no", "no", "I think not", "no", "I think not"), whole = true },
	{ "ha ha", L("heh heh", "heh", "a delighted cackle", "ha", "ha ha") },
	{ "ha", L("heh", "heh", "heh", "ha", "ha") },
	{ "see you later", L("until we meet again", "tk, later", "until our next consultation", "you will be called", "begone") },

	-- groups and places (the Lexicon pre-renames group -> band, raid -> war party, quest -> task, house -> hut)
	{ "bands", L("bands", "bands", "cohorts", "hosts", "legions") },
	{ "band", L("band", "band", "cohort", "host", "legion") },
	{ "band up", L("band up", "band up", "assemble", "assemble", "assemble") },
	{ "party up", L("party up", "party up", "assemble", "assemble", "assemble") },
	{ "parties", L("parties", "parties", "companies", "hosts", "retinues") },
	{ "party", L("party", "party", "company", "host", "retinue") },
	{ "war parties", L("war parties", "war parties", "expeditions", "legions", "legions") },
	{ "war party", L("war party", "war party", "expedition", "legion", "legion") },
	{ "tasks", L("tasks", "tasks", "assignments", "directives", "errands") },
	{ "task", L("task", "task", "assignment", "directive", "errand") },
	{ "dungeons", L("crypts", "crypts", "catacombs", "crypts", "tombs") },
	{ "dungeon", L("crypt", "crypt", "catacomb", "crypt", "tomb") },
	{ "guilds", L("guilds", "guilds", "societies", "hosts", "orders") },
	{ "guild", L("guild", "guild", "society", "host", "order") },
	{ "leaders", L("leaders", "bone chiefs", "directors", "overseers", "masters") },
	{ "leader", L("leader", "bone chief", "director", "overseer", "master") },
	{ "players", L("players", "breathers", "patients", "vessels", "mortals") },
	{ "player", L("player", "breather", "patient", "vessel", "mortal") },
	{ "pets", L("pets", "pets", "companions", "thralls", "minions") },
	{ "pet", L("pet", "pet", "companion", "thrall", "minion") },
	{ "swords", L("swords", "bone blades", "blades", "blades", "blades") },
	{ "sword", L("sword", "bone blade", "blade", "blade", "blade") },
	{ "armor", L("armor", "bone plate", "protective garb", "plating", "plate") },
	{ "huts", L("crypts", "crypts", "dwellings", "hovels", "keeps") },
	{ "hut", L("crypt", "crypt", "dwelling", "hovel", "keep") },
	{ "kids", L("kids", "kids", "juveniles", "fledglings", "younglings") },
	{ "kid", L("kid", "kid", "juvenile", "fledgling", "youngling") },
	{ "younglings", L("younglings", "younglings", "juveniles", "fledglings", "younglings") },
	{ "youngling", L("youngling", "youngling", "juvenile", "fledgling", "youngling") },

	-- sayings the Lexicon pre-renames from texting shorthand
	{ "by the ancestors", L("by my bones", "bones", "good heavens", "by the will", "by my own power") },
	{ "great spirits", L("by my bones", "bones", "good heavens", "by the will", "by my own power") },
	{ "what in the nether", L("what in the grave", "what the grave", "what in the blazes", "what in the void", "what in the void") },
	{ "away from my post", L("away from my post", "away from post", "away from the laboratory", "away from my post", "away from my throne") },
	{ "in the waking world", L("among the living", "among living", "among the living", "among the flesh", "among the mortals") },

	{ "no good", "no good" },
	{ "for good", "for good" },
	{ "take it easy", "take it easy" },
	{ "go easy", "go easy" },
	{ "easy on", "easy on" },
	{ "good night", "good night" },
	{ "good morning", "good morning" },
	{ "good evening", "good evening" },
	{ "good afternoon", "good afternoon" },
	{ "good day", "good day" },
	{ "good game", "good game" },

	-- verb collocations
	{ "hurry up", L("hurry along", "hurry", "make haste", "make haste", "make haste") },
	{ "run away", L("run away", "run away", "flee", "retreat", "flee") },
	{ "running away", L("running away", "running away", "fleeing", "retreating", "fleeing") },
	{ "ran away", L("ran away", "ran away", "fled", "retreated", "fled") },
	{ "stay safe", L("keep safe", "stay safe", "remain unharmed", "remain intact", "remain unharmed") },
	{ "stay alive", L("hold together", "stay alive", "remain among the living", "remain functional", "endure") },
	{ "stay calm", L("keep calm", "stay calm", "remain calm", "remain calm", "remain calm") },
	{ "stay away", L("keep away", "stay away", "keep away", "keep away", "keep away") },
	{ "stay out", L("keep out", "stay out", "keep out", "keep out", "keep out") },
	{ "stay put", L("hold fast", "stay put", "remain here", "remain here", "remain here") },
	{ "find out", L("find out", "find out", "ascertain", "ascertain", "learn") },
	{ "found out", L("found out", "found out", "ascertained", "ascertained", "learned") },
	{ "finding out", L("finding out", "finding out", "ascertaining", "ascertaining", "learning") },
	{ "look at", L("peer at", "look at", "observe", "regard", "behold") },
	{ "looked at", L("peered at", "looked at", "observed", "regarded", "beheld") },
	{ "looking at", L("peering at", "looking at", "observing", "regarding", "beholding") },
	{ "look for", L("look for", "look for", "search for", "seek", "seek") },
	{ "looking for", L("seeking", "seeking", "searching for", "seeking", "seeking") },
	{ "looked for", L("sought", "sought", "searched for", "sought", "sought") },
	{ "meet up", L("meet up", "meet up", "convene", "assemble", "convene") },
	{ "a break", L("a break", "a break", "a respite", "a pause", "a respite") },
	{ "a heal", L("a mend", "a mend", "a treatment", "a mending", "a restoration") },
}
for _, r in ipairs(restores) do PHRASES[#PHRASES + 1] = r end
for _, r in ipairs(clausePhrases) do PHRASES[#PHRASES + 1] = r end

local function mergeIntents(extra)
	for name, intent in pairs(intents) do extra[name] = intent end
	return extra
end

ns.RegisterVoiceV2({
	meta = {
		id = "undead",
		label = "Undead",
		kind = "race",
		raceTokens = { "Scourge", "Undead" },
		faction = "Horde",
		allLower = false,
		levelNotes = {
			light = "Locked jaw",
			heavy = "Gutterspeak (clicks and clacks)",
			apothecary = "Royal Apothecary Society",
			scourge = "Scourge thrall-speech (hive-mind)",
			lich = "Lich: haughty overlord",
		},
		levelOrder = LEVELS,
		syntaxClauses = true,
		generation = 3,
		levels = {
			light = { densityCap = 0.60, randomFlavorChance = 0.10 },
			heavy = { densityCap = 0.65, randomFlavorChance = 0.05 },
			apothecary = { densityCap = 0.55, randomFlavorChance = 0.02 },
			scourge = { densityCap = 1.0, randomFlavorChance = 0.015 },
			lich = { densityCap = 0.55, randomFlavorChance = 0.02 },
		},
	},

	-- ===================================================================
	-- MORPHOLOGY -- function words. Gutterspeak drops articles and linking verbs; the Scourge
	-- thinks as one body ("I" -> "we"); everyone else keeps standard grammar.
	-- ===================================================================
	morphology = {
		pronouns = {
			["i"] = L("I", "me", "I", "we", "I"),
			me = L("me", "me", "me", "us", "me"),
			my = L("my", "me", "my", "our", "my"),
			mine = L("mine", "mine", "mine", "ours", "mine"),
			myself = L("myself", "meself", "myself", "ourselves", "myself"),
		},
		auxiliaries = {
			["i am"] = L("I am", "me", "I am", "we are", "I am"),
			["i was"] = L("I was", "me", "I was", "we were", "I was"),
			["we are"] = L("we are", "we", "we are", "we are", "we are"),
			["is"] = L("is", "", "is", "is", "is"),
			["are"] = L("are", "", "are", "are", "are"),
			["am"] = L("am", "", "am", "am", "am"),
			["was"] = L("was", "", "was", "was", "was"),
			["were"] = L("were", "", "were", "were", "were"),
		},
		modals = {},
		negatives = {
			["never"] = L("never", "never", "never", "never", "never"),
			["not"] = L("not", "not", "not", "not", "not"),
			["nothing"] = L("nothing", "naught", "nothing", "nothing", "nothing"),
		},
		articles = {
			the = L("the", "", "the", "the", "the"),
			a = L("a", "", "a", "a", "a"),
			an = L("an", "", "an", "an", "an"),
		},
		prepositions = {
			of = L("of", "", "of", "of", "of"),
		},
		determiners = {
			["to"] = L("to", "", "to", "to", "to"),
		},
	},

	-- ===================================================================
	-- SEMANTICS: VERBS -- movement, combat, healing, social, trade, callouts, undead life.
	-- Light keeps plain English (its accent is the jaw); gutter/apothecary/scourge/lich colour
	-- the verb where a natural swap exists. `to` values with several words carry explicit forms.
	-- ===================================================================
	semantics = {
		verbs = {
			-- movement
			{ root = "go", to = L("go", "go", "proceed", "go", "proceed"), sourceForms = { s = "goes", ing = "going", ed = "went" }, forms = { s = L("goes", "goes", "proceeds", "goes", "proceeds"), ing = L("going", "going", "proceeding", "going", "proceeding"), ed = L("went", "went", "proceeded", "went", "proceeded") } },
			{ root = "find", to = L("find", "find", "locate", "locate", "uncover"), sourceForms = { s = "finds", ing = "finding", ed = "found" }, forms = { s = L("finds", "finds", "locates", "locates", "uncovers"), ing = L("finding", "finding", "locating", "locating", "uncovering"), ed = L("found", "found", "located", "located", "uncovered") } },
			{ root = "give", to = L("give", "give", "provide", "grant", "bestow"), obj = true, sourceForms = { s = "gives", ing = "giving", ed = "gave" }, forms = { s = L("gives", "gives", "provides", "grants", "bestows"), ing = L("giving", "giving", "providing", "granting", "bestowing"), ed = L("gave", "gave", "provided", "granted", "bestowed") } },
			{ root = "want", to = L("want", "want", "desire", "require", "desire"), regular = true },
			{ root = "climb", to = "climb", regular = true },
			{ root = "jump", to = "jump", regular = true },
			{ root = "move", to = L("move", "move", "move", "advance", "move"), regular = true },
			{ root = "follow", to = L("follow", "follow", "follow", "heed", "follow"), regular = true },
			{ root = "wait", to = L("wait", "wait", "wait", "wait", "wait"), forms = {
				s = L("waits", "waits", "waits", "waits", "waits"),
				ing = L("waiting", "waiting", "waiting", "waiting", "waiting"),
				ed = L("waited", "waited", "waited", "waited", "waited"),
			} },
			{ root = "stop", to = "stop", regular = true },
			{ root = "stay", to = L("linger", "stay", "remain", "remain", "remain"), forms = {
				s = L("lingers", "stays", "remains", "remains", "remains"),
				ing = L("lingering", "staying", "remaining", "remaining", "remaining"),
				ed = L("lingered", "stayed", "remained", "remained", "remained"),
			} },
			{ root = "arrive", to = "arrive", regular = true },
			{ root = "return", to = "return", regular = true },
			{ root = "enter", to = "enter", regular = true },
			{ root = "hide", to = L("hide", "hide", "conceal", "lurk", "hide"), sourceForms = { s = "hides", ing = "hiding", ed = "hid" }, forms = { ed = L("hid", "hid", "concealed", "lurked", "hid") } },
			{ root = "sneak", to = L("creep", "creep", "slink", "creep", "slink"), forms = { s = L("creeps", "creeps", "slinks", "creeps", "slinks"), ing = L("creeping", "creeping", "slinking", "creeping", "slinking"), ed = L("crept", "crept", "slunk", "crept", "slunk") } },
			{ root = "mount", to = "mount", regular = true },
			{ root = "dismount", to = "dismount", regular = true },
			{ root = "swim", to = "swim", sourceForms = { s = "swims", ing = "swimming", ed = "swam" }, forms = { ed = "swam" } },
			{ root = "fly", to = "fly", sourceForms = { s = "flies", ing = "flying", ed = "flew" }, forms = { s = "flies", ing = "flying", ed = "flew" } },
			{ root = "fall", to = "fall", sourceForms = { s = "falls", ing = "falling", ed = "fell" }, forms = { s = "falls", ing = "falling", ed = "fell" } },
			{ root = "turn", to = "turn", regular = true },
			{ root = "lead", to = "lead", sourceForms = { s = "leads", ing = "leading", ed = "led" }, forms = { s = "leads", ing = "leading", ed = "led" } },
			{ root = "rise", to = "rise", sourceForms = { s = "rises", ing = "rising", ed = "rose" }, forms = { s = "rises", ing = "rising", ed = "rose" } },
			{ root = "bury", to = "bury", regular = true },

			-- combat
			{ root = "attack", to = L("attack", "attack", "attack", "assail", "smite"), regular = true },
			{ root = "kill", to = L("kill", "kill", "dispatch", "claim", "destroy"), regular = true },
			{ root = "die", to = L("die", "die", "expire", "fall silent", "perish"), forms = {
				s = L("dies", "dies", "expires", "falls silent", "perishes"),
				ing = L("dying", "dying", "expiring", "falling silent", "perishing"),
				ed = L("died", "died", "expired", "fell silent", "perished"),
			} },
			{ root = "block", to = "block", regular = true },
			{ root = "dodge", to = "dodge", regular = true },
			{ root = "parry", to = "parry", regular = true },
			{ root = "charge", to = "charge", regular = true },
			{ root = "retreat", to = L("retreat", "retreat", "withdraw", "withdraw", "retreat"), regular = true },
			{ root = "defend", to = L("defend", "defend", "defend", "shield", "defend"), obj = true, regular = true },
			{ root = "guard", to = "guard", regular = true },
			{ root = "shoot", to = "shoot", sourceForms = { s = "shoots", ing = "shooting", ed = "shot" }, forms = { s = "shoots", ing = "shooting", ed = "shot" } },
			{ root = "throw", to = "throw", sourceForms = { s = "throws", ing = "throwing", ed = "threw" }, forms = { s = "throws", ing = "throwing", ed = "threw" } },
			{ root = "hit", to = L("hit", "hit", "strike", "strike", "strike"), sourceForms = { s = "hits", ing = "hitting", ed = "hit" }, forms = { s = L("hits", "hits", "strikes", "strikes", "strikes"), ing = L("hitting", "hitting", "striking", "striking", "striking"), ed = L("hit", "hit", "struck", "struck", "struck") } },
			{ root = "punch", to = "punch", regular = true },
			{ root = "smash", to = L("smash", "smash", "shatter", "break", "shatter"), regular = true },
			{ root = "crush", to = "crush", regular = true },
			{ root = "chop", to = "chop", regular = true },
			{ root = "stab", to = L("stab", "stab", "puncture", "pierce", "impale"), regular = true },
			{ root = "shield", to = "shield", regular = true },
			{ root = "daze", to = "daze", regular = true },
			{ root = "silence", to = "silence", regular = true },
			{ root = "provoke", to = "provoke", regular = true },
			{ root = "weaken", to = "weaken", regular = true },
			{ root = "revive", to = L("revive", "revive", "reanimate", "raise", "raise"), regular = true },
			{ root = "explode", to = "explode", regular = true },
			{ root = "ambush", to = "ambush", regular = true },
			{ root = "surrender", to = L("surrender", "surrender", "surrender", "yield", "kneel"), regular = true },
			{ root = "win", to = "win", sourceForms = { s = "wins", ing = "winning", ed = "won" }, forms = { s = "wins", ing = "winning", ed = "won" } },
			{ root = "lose", to = "lose", sourceForms = { s = "loses", ing = "losing", ed = "lost" }, forms = { s = "loses", ing = "losing", ed = "lost" } },

			-- healing / support: mending bones and stitching flesh, a physician's care for the Society
			{ root = "heal", to = L("mend", "mend", "treat", "mend", "restore"), obj = true, regular = true },
			{ root = "cure", to = L("cure", "cure", "remedy", "purge", "cure"), obj = true, regular = true },
			{ root = "bandage", to = L("bandage", "stitch", "dress", "stitch", "bandage"), obj = true, regular = true },
			{ root = "protect", to = L("protect", "guard", "safeguard", "shield", "shelter"), regular = true },
			{ root = "rescue", to = L("rescue", "rescue", "recover", "reclaim", "rescue"), regular = true },
			{ root = "save", to = L("save", "save", "preserve", "spare", "spare"), regular = true },
			{ root = "comfort", to = L("comfort", "comfort", "soothe", "comfort", "console"), regular = true },
			{ root = "calm", to = L("calm", "calm", "sedate", "quiet", "calm"), regular = true },

			-- social
			{ root = "say", to = L("say", "say", "say", "state", "declare"), sourceForms = { s = "says", ing = "saying", ed = "said" }, forms = { ed = L("said", "said", "said", "stated", "declared") } },
			{ root = "tell", to = L("tell", "tell", "inform", "inform", "inform"), sourceForms = { s = "tells", ing = "telling", ed = "told" }, forms = { ed = L("told", "told", "informed", "informed", "informed") } },
			{ root = "ask", to = "ask", regular = true },
			{ root = "shout", to = "shout", regular = true },
			{ root = "whisper", to = "whisper", regular = true },
			{ root = "laugh", to = L("laugh", "laugh", "cackle", "laugh", "laugh"), regular = true },
			{ root = "cry", to = "cry", sourceForms = { s = "cries", ing = "crying", ed = "cried" }, regular = true },
			{ root = "smile", to = "smile", regular = true },
			{ root = "greet", to = "greet", regular = true },
			{ root = "thank", to = "thank", regular = true },
			{ root = "apologize", to = "apologize", regular = true },
			{ root = "warn", to = "warn", regular = true },
			{ root = "agree", to = "agree", regular = true },
			{ root = "disagree", to = "disagree", regular = true },
			{ root = "argue", to = "argue", regular = true },
			{ root = "joke", to = "joke", regular = true },
			{ root = "trust", to = "trust", regular = true },
			{ root = "promise", to = "promise", regular = true },
			{ root = "lie", to = "lie", regular = true },
			{ root = "boast", to = "boast", regular = true },
			{ root = "complain", to = "complain", regular = true },
			{ root = "welcome", to = "welcome", regular = true },
			{ root = "hug", to = "hug", regular = true },
			{ root = "kiss", to = "kiss", regular = true },
			{ root = "wave", to = "wave", regular = true },
			{ root = "remember", to = L("remember", "remember", "recall", "recall", "recall"), regular = true },
			{ root = "forget", to = "forget", sourceForms = { s = "forgets", ing = "forgetting", ed = "forgot" }, forms = { s = "forgets", ing = "forgetting", ed = "forgot" } },

			-- trade / crafting
			{ root = "buy", to = L("buy", "buy", "acquire", "buy", "acquire"), sourceForms = { s = "buys", ing = "buying", ed = "bought" }, forms = { ed = L("bought", "bought", "acquired", "bought", "acquired") } },
			{ root = "sell", to = "sell", sourceForms = { s = "sells", ing = "selling", ed = "sold" }, forms = { s = "sells", ing = "selling", ed = "sold" } },
			{ root = "trade", to = "trade", regular = true },
			{ root = "barter", to = "barter", regular = true },
			{ root = "mine", to = "mine", regular = true },
			{ root = "smith", to = "smith", regular = true },
			{ root = "forge", to = "forge", regular = true },
			{ root = "build", to = "build", sourceForms = { s = "builds", ing = "building", ed = "built" }, forms = { s = "builds", ing = "building", ed = "built" } },
			{ root = "brew", to = L("brew", "brew", "distill", "brew", "brew"), regular = true },
			{ root = "cook", to = L("cook", "cook", "prepare", "cook", "cook"), regular = true },
			{ root = "scrounge", to = "scrounge", regular = true },
			{ root = "collect", to = L("collect", "collect", "harvest", "claim", "collect"), regular = true },
			{ root = "carry", to = L("carry", "haul", "convey", "bear", "bear"), sourceForms = { s = "carries", ing = "carrying", ed = "carried" }, forms = { ed = L("carried", "hauled", "conveyed", "bore", "bore") } },
			{ root = "drag", to = "drag", regular = true },
			{ root = "lift", to = "lift", regular = true },
			{ root = "pay", to = "pay", sourceForms = { s = "pays", ing = "paying", ed = "paid" }, forms = { s = "pays", ing = "paying", ed = "paid" } },
			{ root = "cheat", to = "cheat", regular = true },
			{ root = "steal", to = L("steal", "steal", "pilfer", "claim", "pilfer"), sourceForms = { s = "steals", ing = "stealing", ed = "stole" }, forms = { ed = L("stole", "stole", "pilfered", "claimed", "pilfered") } },

			-- dungeon / raid callouts ("pull"/"mark"/"focus"/"roll"/"queue" are guard words below)
			{ root = "gather", to = "gather", regular = true },
			{ root = "spread", to = "spread", regular = true },
			{ root = "position", to = "position", regular = true },
			{ root = "loot", to = "loot", regular = true },
			{ root = "interrupt", to = "interrupt", regular = true },
			{ root = "count", to = "count", regular = true },
			{ root = "signal", to = "signal", regular = true },

			-- miscellaneous useful
			{ root = "think", to = L("think", "think", "surmise", "calculate", "suppose"), regular = true },
			{ root = "know", to = "know", sourceForms = { s = "knows", ing = "knowing", ed = "knew" }, forms = { s = "knows", ing = "knowing", ed = "knew" } },
			{ root = "believe", to = "believe", regular = true },
			{ root = "understand", to = "understand", sourceForms = { s = "understands", ing = "understanding", ed = "understood" }, forms = { s = "understands", ing = "understanding", ed = "understood" } },
			{ root = "learn", to = L("learn", "learn", "study", "learn", "learn"), regular = true },
			{ root = "teach", to = "teach", sourceForms = { s = "teaches", ing = "teaching", ed = "taught" }, forms = { s = "teaches", ing = "teaching", ed = "taught" } },
			{ root = "hate", to = L("hate", "hate", "abhor", "despise", "despise"), regular = true },
			{ root = "try", to = L("try", "try", "attempt", "attempt", "endeavor"), sourceForms = { s = "tries", ing = "trying", ed = "tried" }, regular = true },
			{ root = "help", to = L("help", "help", "assist", "aid", "aid"), regular = true },
			{ root = "eat", to = L("eat", "eat", "sample", "consume", "feast on"), obj = true, sourceForms = { s = "eats", ing = "eating", ed = "ate" }, forms = {
				s = L("eats", "eats", "samples", "consumes", "feasts on"),
				ing = L("eating", "eating", "sampling", "consuming", "feasting on"),
				ed = L("ate", "ate", "sampled", "consumed", "feasted on"),
			} },
			{ root = "pray", to = "pray", regular = true },
			{ root = "sing", to = L("sing", "sing", "sing", "chant", "sing"), sourceForms = { s = "sings", ing = "singing", ed = "sang" }, forms = { ed = L("sang", "sang", "sang", "chanted", "sang") } },
			{ root = "dance", to = "dance", regular = true },
			{ root = "sleep", to = L("rest", "rest", "rest", "idle", "slumber"), sourceForms = { s = "sleeps", ing = "sleeping", ed = "slept" } },
			{ root = "wake", to = "wake", sourceForms = { s = "wakes", ing = "waking", ed = "woke" }, forms = { s = "wakes", ing = "waking", ed = "woke" } },
			{ root = "see", to = L("see", "see", "observe", "see", "behold"), sourceForms = { s = "sees", ing = "seeing", ed = "saw" }, forms = {
				s = L("sees", "sees", "observes", "sees", "beholds"),
				ing = L("seeing", "seeing", "observing", "seeing", "beholding"),
				ed = L("saw", "saw", "observed", "saw", "beheld"),
			} },
			{ root = "look", to = "look", regular = true },
			{ root = "start", to = "start", regular = true },
			{ root = "finish", to = "finish", regular = true },
			{ root = "worry", to = "worry", regular = true },
			{ root = "decide", to = "decide", regular = true },
			{ root = "plan", to = "plan", regular = true },
			{ root = "change", to = "change", regular = true },
			{ root = "fix", to = L("fix", "fix", "mend", "fix", "restore"), regular = true },
			{ root = "open", to = "open", regular = true },
			{ root = "close", to = "close", regular = true },
			{ root = "push", to = "push", regular = true },
			{ root = "hold", to = "hold", sourceForms = { s = "holds", ing = "holding", ed = "held" }, forms = { s = "holds", ing = "holding", ed = "held" } },
			{ root = "pick", to = "pick", regular = true },
			{ root = "take", to = "take", sourceForms = { s = "takes", ing = "taking", ed = "took" }, forms = { s = "takes", ing = "taking", ed = "took" } },
			{ root = "bring", to = L("bring", "bring", "bring", "fetch", "bring"), sourceForms = { s = "brings", ing = "bringing", ed = "brought" }, forms = { s = L("brings", "brings", "brings", "fetches", "brings"), ing = L("bringing", "bringing", "bringing", "fetching", "bringing"), ed = L("brought", "brought", "brought", "fetched", "brought") } },
			{ root = "send", to = "send", sourceForms = { s = "sends", ing = "sending", ed = "sent" }, forms = { s = "sends", ing = "sending", ed = "sent" } },
			{ root = "listen", to = "listen", regular = true },
			{ root = "read", to = "read", regular = true },
			{ root = "write", to = "write", sourceForms = { s = "writes", ing = "writing", ed = "wrote" }, forms = { s = "writes", ing = "writing", ed = "wrote" } },
			{ root = "measure", to = L("measure", "measure", "gauge", "measure", "measure"), regular = true },
			{ root = "guess", to = L("guess", "guess", "hypothesize", "calculate", "suppose"), regular = true },
			{ root = "explain", to = "explain", regular = true },
			{ root = "suggest", to = L("suggest", "suggest", "propose", "suggest", "suggest"), regular = true },
			{ root = "suppose", to = "suppose", regular = true },
			{ root = "mean", to = "mean", sourceForms = { s = "means", ing = "meaning", ed = "meant" }, forms = { s = "means", ing = "meaning", ed = "meant" } },
			{ root = "matter", to = "matter", regular = true },
			{ root = "deserve", to = "deserve", regular = true },
			{ root = "respect", to = "respect", regular = true },
			{ root = "insult", to = "insult", regular = true },
			{ root = "forgive", to = "forgive", sourceForms = { s = "forgives", ing = "forgiving", ed = "forgave" }, forms = { s = "forgives", ing = "forgiving", ed = "forgave" } },

			-- undead life
			{ root = "worship", to = L("worship", "worship", "worship", "serve", "worship"), regular = true },
			{ root = "curse", to = "curse", regular = true },
			{ root = "scout", to = "scout", regular = true },
			{ root = "march", to = "march", regular = true },
			{ root = "celebrate", to = "celebrate", regular = true },
			{ root = "visit", to = "visit", regular = true },
			{ root = "negotiate", to = "negotiate", regular = true },
			{ root = "camp", to = "camp", regular = true },
			{ root = "hunt", to = "hunt", regular = true },
			{ root = "explore", to = L("explore", "explore", "survey", "survey", "explore"), regular = true },
			{ root = "trek", to = "trek", regular = true },
			{ root = "wander", to = L("wander", "wander", "wander", "shamble", "wander"), regular = true },
			{ root = "cheer", to = "cheer", regular = true },
			{ root = "mourn", to = "mourn", regular = true },
			{ root = "bless", to = L("bless", "bless", "bless", "bless", "bless"), regular = true },
			{ root = "fear", to = L("fear", "fear", "dread", "dread", "dread"), regular = true },
			{ root = "survive", to = L("survive", "survive", "endure", "endure", "endure"), regular = true },
			{ root = "resurrect", to = L("resurrect", "resurrect", "reanimate", "raise", "raise"), regular = true },
		},

		-- ===================================================================
		-- MODIFIERS -- adjectives/adverbs. Rot, bone and chill colour the plain ones.
		-- ===================================================================
		modifiers = {
			little = L("little", "small", "little", "small", "small"),
			old = L("old", "old", "aged", "aged", "ancient"),
			great = L("great", "great", "splendid", "great", "magnificent"),
			awesome = L("awesome", "great", "marvelous", "satisfactory", "grand"),
			cool = L("cool", "cool", "marvelous", "satisfactory", "acceptable"),
			beautiful = L("beautiful", "pretty", "exquisite", "beautiful", "magnificent"),
			ugly = L("ugly", "ugly", "unrefined", "ugly", "unworthy"),
			strong = L("strong", "strong", "robust", "strong", "mighty"),
			weak = L("weak", "frail", "frail", "weak", "feeble"),
			stupid = L("stupid", "dumb", "foolish", "inefficient", "witless"),
			crazy = L("crazy", "mad", "unhinged", "irrational", "mad"),
			angry = L("angry", "angry", "irritated", "angry", "wrathful"),
			tired = L("worn to the bone", "tired", "fatigued", "depleted", "weary"),
			cold = L("cold", "cold", "cold", "cold", "frigid"),
			happy = L("content", "happy", "delighted", "satisfied", "pleased"),
			sad = L("mournful", "sad", "melancholy", "sad", "sorrowful"),
			hungry = L("famished", "hungry", "famished", "hungry", "ravenous"),
			thirsty = L("parched", "dry", "parched", "dry", "parched"),
			drunk = L("drunk", "drunk", "intoxicated", "drunk", "intoxicated"),
			rich = L("rich", "rich", "affluent", "rich", "opulent"),
			poor = L("poor", "poor", "impoverished", "poor", "wretched"),
			filthy = L("filthy", "filthy", "unsanitary", "filthy", "squalid"),
			clean = L("clean", "clean", "sterile", "clean", "pristine"),
			afraid = L("afraid", "afraid", "apprehensive", "afraid", "afraid"),
			scared = L("scared", "scared", "apprehensive", "scared", "cowed"),
			quiet = L("quiet", "quiet", "hushed", "silent", "quiet"),
			dangerous = L("dangerous", "deadly", "hazardous", "dangerous", "perilous"),
			smart = L("smart", "smart", "brilliant", "efficient", "shrewd"),
			clever = L("clever", "clever", "ingenious", "efficient", "cunning"),
			dumb = L("dumb", "dumb", "obtuse", "inefficient", "witless"),
			silly = L("silly", "silly", "frivolous", "inefficient", "absurd"),
			funny = L("funny", "funny", "amusing", "amusing", "amusing"),
			boring = L("boring", "boring", "tedious", "tedious", "tedious"),
			interesting = L("interesting", "interesting", "fascinating", "notable", "worthy"),
			lucky = L("lucky", "lucky", "fortunate", "lucky", "favored"),
			unlucky = L("unlucky", "unlucky", "ill-fated", "unlucky", "doomed"),
			strange = L("unnatural", "strange", "curious", "anomalous", "peculiar"),
			weird = L("unnatural", "weird", "peculiar", "anomalous", "peculiar"),
			scary = L("ghastly", "scary", "alarming", "scary", "dreadful"),
			creepy = L("eerie", "creepy", "unsettling", "unsettling", "eerie"),
			wise = L("wise", "wise", "learned", "wise", "learned"),
			foolish = L("foolish", "foolish", "unwise", "inefficient", "foolish"),
			ancient = L("ancient", "ancient", "ancient", "ancient", "ancient"),
			alive = L("still breathing", "breathing", "living", "living", "mortal"),
			dead = L("dead", "dead", "deceased", "inert", "departed"),
			sick = L("sick", "sick", "afflicted", "sick", "ailing"),
			wounded = L("wounded", "wounded", "injured", "damaged", "wounded"),
			broken = L("broken", "broken", "fractured", "broken", "shattered"),
			healthy = L("healthy", "healthy", "robust", "functional", "hale"),
			friendly = L("friendly", "friendly", "cordial", "compliant", "gracious"),
			hostile = L("hostile", "hostile", "hostile", "hostile", "defiant"),
			polite = L("polite", "polite", "courteous", "obedient", "gracious"),
			rude = L("rude", "rude", "discourteous", "insubordinate", "insolent"),
			careful = L("careful", "careful", "meticulous", "careful", "careful"),
			sneaky = L("sneaky", "sneaky", "furtive", "sneaky", "cunning"),
			ready = L("ready", "ready", "prepared", "prepared", "prepared"),
			good = L("good", "good", "excellent", "acceptable", "worthy"),
			bad = L("rotten", "rotten", "unfortunate", "flawed", "pitiful"),
			big = L("big", "big", "sizable", "large", "grand"),
			small = L("small", "small", "modest", "small", "meager"),
			easy = L("easy", "easy", "elementary", "elementary", "effortless"),
			wrathful = L("wrathful", "angry", "irritated", "wrathful", "wrathful"),
			maybe = L("perhaps", "maybe", "perhaps", "possibly", "perhaps"),
			nay = L("no", "no", "I think not", "no", "I think not"),
			aye = L("yes", "yes", "yesss", "yes", "indeed"),
			annoying = L("annoying", "annoying", "tiresome", "inefficient", "tiresome"),
			soon = L("soon", "soon", "shortly", "soon", "presently"),
			very = L("very", "", "most", "very", "most"),
			really = L("really", "", "truly", "truly", "truly"),
			brave = L("brave", "brave", "bold", "obedient", "valiant"),
			fast = L("fast", "fast", "swift", "swift", "swift"),
			slow = L("slow", "slow", "unhurried", "slow", "unhurried"),
			dark = L("dark", "dark", "shadowed", "dark", "shadowed"),
			new = L("new", "new", "fresh", "new", "fresh"),
			lazy = L("lazy", "lazy", "indolent", "idle", "indolent"),
			probably = L("probably", "likely", "presumably", "probably", "doubtless"),
		},

		-- ===================================================================
		-- PHRASES -- greetings, whole-clause replies, idioms and the Lexicon pre-rename restores.
		-- ===================================================================
		phrases = PHRASES,

		-- ===================================================================
		-- GUARDS -- single ambiguous words, resolved by immediate neighbour. `after` = the word
		-- before, `before` = the word that follows. Guards are subject to the density budget and
		-- can be skipped on short sentences, so the restores above are phrase swaps first.
		-- ===================================================================
		guards = withExtraGuards({
			-- Lexicon pre-renames: the verb sense reaches here as the renamed noun.
			{ word = "steed", to = "mount", after = VERBAL },
			{ word = "steed", to = "mount", before = { "up", "my", "your", "his", "her", "their", "our", "the", "a" }, notAfter = { "a", "an", "the", "my", "your", "his", "her", "their", "our", "this", "that", "noble", "fine", "swift", "trusty", "black", "pale", "bone" } },
			{ word = "steeds", to = "mounts", after = { "he", "she", "it" } },
			{ word = "astride", to = "mounted", before = { "his", "her", "my", "your", "their", "our", "its", "the", "a", "an", "up" } },
			{ word = "spoils", to = LOOT_VERB, after = VERBAL },
			{ word = "spoils", to = LOOT_VERB, before = { "the", "it", "them", "this", "that", "all", "my", "your", "his", "her", "their" }, atStart = true },
			{ word = "glade", to = "park", after = VERBAL },
			{ word = "glade", to = "park", before = { "the", "my", "your", "our", "it", "here", "there", "outside", "behind" }, notAfter = { "a", "an", "the", "my", "your", "our", "his", "her", "their", "this", "that", "its", "old", "quiet", "small", "dark", "shady", "pale", "sunlit", "mossy" } },
			{ word = "gather", to = "farm", after = { "a", "an", "the", "my", "our", "your", "his", "her", "its", "their", "this", "that", "old", "big", "small", "little", "new", "family", "whole", "local", "nearby", "own", "another", "no" } },
			{ word = "gather", to = "farm", before = { "is", "was", "are", "were", "has", "had", "yields", "produces", "grows" }, notAfter = { "i", "we", "you", "they", "to", "will", "shall", "can", "must", "let's", "me" } },
			{ word = "gathering", to = "farming", after = { "is", "are", "was", "were", "of", "for" }, before = { "the", "it", "this", "gold", "herbs" } },

			-- shared MMO-slang words
			{ word = "pull", to = L("pull", "pull", "draw", "draw", "summon"), before = { "the", "it", "them" } },
			{ word = "split", to = L("split", "split", "divide", "divide", "divide"), before = { "loot", "spoils", "it", "the" } },
			{ word = "run", to = L("run", "run", "operate", "operate", "govern"), before = { "the", "this", "that" } },
			{ word = "well", to = L("well", "well", "hale", "functional", "magnificent"), after = { "doing", "feeling", "looking" } },
			{ word = "check", to = L("check", "check", "inspect", "inspect", "inspect"), before = { "it", "this", "that" } },
			{ word = "spot", to = L("spot", "spot", "observe", "mark", "observe"), before = { "the", "a" } },
			{ word = "need", to = L("need", "need", "require", "require", "require"), before = { "it", "that", "this" } },
			{ word = "mark", to = L("mark", "mark", "tag", "mark", "mark"), before = { "it", "them", "the" } },
			{ word = "kite", to = L("kite", "kite", "lead astray", "lead astray", "lead astray"), before = { "it", "them" } },
			{ word = "wipe", to = L("wipe", "wipe", "wipe", "fall as one", "fall"), after = { "we", "that's", "thats" } },
			{ word = "back", to = L("back", "back", "away", "back", "back"), after = { "get", "go", "come", "head", "turn", "step", "fall", "sit", "stand", "move", "pull" }, before = { "off", "away", "up", "down" } },
		}),
	},

	-- ===================================================================
	-- SYNTAX -- clause / sentence-structure reshaping, gated per level with `only`.
	-- ===================================================================
	syntax = withTankFixes({
		-- Gutterspeak: short and clipped, "I" is "me", no future/linking words.
		{ pattern = "(%f[%a][Hh]eal me) ([Ii] am)", replace = only("heavy", "%1, %2") },
		{ pattern = "^(.-%f[%a]me) [Ii] am (.+)", replace = only("heavy", "%1, me %2") },
		{ pattern = "^[Ii] will not (.+)", replace = only("heavy", "me no %1") },
		{ pattern = "^[Ii] will (.+)", replace = only("heavy", "me %1") },
		{ pattern = "^[Ii] am not (.+)", replace = only("heavy", "me not %1") },
		{ pattern = "^[Ii] am (.+)", replace = only("heavy", "me %1") },
		{ pattern = "^[Ii] cannot (.+)", replace = only("heavy", "me no can %1") },
		{ pattern = "^[Ii] do not know (.+)", replace = only("heavy", "me no know %1") },
		{ pattern = "^[Ii] want to (.+)", replace = only("heavy", "me want %1") },
		{ pattern = "^[Ww]e will (.+)", replace = only("heavy", "we %1") },
		{ pattern = "^[Dd]o you (.+)%?$", replace = only("heavy", "you %1?") },
		{ pattern = "^[Aa]re you (.+)%?$", replace = only("heavy", "you %1?") },
		{ pattern = "^[Ll]et us (.+)", replace = only("heavy", "tk, we %1"), chance = 0.3 },

		-- Locked jaw: suggestions are floated plainly.
		{ pattern = "^[Ll]et us (.+)", replace = only("light", "perhaps we %1"), chance = 0.06 },
		{ pattern = "^[Ww]e should (.+)", replace = only("light", "perhaps we should %1"), chance = 0.06 },

		-- Apothecary and lich: the formal "shall".
		{ pattern = "^[Ii] will not (.+)", replace = only({ "apothecary", "lich" }, "I shall not %1") },
		{ pattern = "^[Ii] will (.+)", replace = only({ "apothecary", "lich" }, "I shall %1") },
		{ pattern = "^[Ww]e will not (.+)", replace = only({ "apothecary", "lich" }, "we shall not %1") },
		{ pattern = "^[Ww]e will (.+)", replace = only({ "apothecary", "lich" }, "we shall %1") },
		{ pattern = "^[Yy]ou will (.+)", replace = only({ "apothecary", "lich" }, "you shall %1") },

		-- Apothecary: precise, courteous, faintly sinister.
		{ pattern = "^[Ii] think (.+)", replace = only("apothecary", "I surmise %1"), chance = 0.6 },
		{ pattern = "^[Ii] want to (.+)", replace = only("apothecary", "I wish to %1") },
		{ pattern = "^[Ii] need to (.+)", replace = only("apothecary", "I must %1") },
		{ pattern = "^[Yy]ou need to (.+)", replace = only("apothecary", "you must %1") },
		{ pattern = "^[Ii] do not know (.+)", replace = only("apothecary", "I confess I do not know %1"), chance = 0.5 },
		{ pattern = "^[Cc]an you please (.+)%?$", replace = only("apothecary", "would you be so kind as to %1?") },
		{ pattern = "^[Cc]an you (.+)%?$", replace = only("apothecary", "would you be so kind as to %1?") },
		{ pattern = "^[Cc]ould you (.+)%?$", replace = only("apothecary", "would you be so kind as to %1?") },
		{ pattern = "^[Ww]ill you (.+)%?$", replace = only("apothecary", "would you kindly %1?") },
		{ pattern = "^[Ww]hat do you think about (.+)%?$", replace = only("apothecary", "what are your findings on %1?") },
		{ pattern = "^[Pp]lease (.+)", replace = only("apothecary", "do %1"), chance = 0.5 },
		{ pattern = "^[Ww]e should (.+)", replace = only("apothecary", "we ought to %1"), chance = 0.5 },
		{ pattern = "^[Ll]et us (.+)", replace = only("apothecary", "let us, for science, %1"), chance = 0.06 },

		-- Scourge: the hive-mind speaks in commands.
		{ pattern = "^[Ii] think (.+)", replace = only("scourge", "we calculate %1"), chance = 0.6 },
		{ pattern = "^[Ii] want to (.+)", replace = only("scourge", "we will %1") },
		{ pattern = "^[Ii] need to (.+)", replace = only("scourge", "we must %1") },
		{ pattern = "^[Yy]ou should (.+)", replace = only("scourge", "you will %1") },
		{ pattern = "^[Yy]ou need to (.+)", replace = only("scourge", "you will %1") },
		{ pattern = "^[Ww]e should (.+)", replace = only("scourge", "the will commands that we %1"), chance = 0.6 },
		{ pattern = "^[Ll]et us (.+)", replace = only("scourge", "the will directs us to %1"), chance = 0.5 },
		{ pattern = "^[Pp]lease (.+)", replace = only("scourge", "it is requested that you %1"), chance = 0.5 },
		{ pattern = "^[Cc]an you (.+)%?$", replace = only("scourge", "state whether you can %1?") },

		-- Lich: grandiose and condescending.
		{ pattern = "^[Ii] think (.+)", replace = only("lich", "I know %1"), chance = 0.5 },
		{ pattern = "^[Ii] want to (.+)", replace = only("lich", "I intend to %1") },
		{ pattern = "^[Ii] need to (.+)", replace = only("lich", "I must %1") },
		{ pattern = "^[Yy]ou should (.+)", replace = only("lich", "you would do well to %1") },
		{ pattern = "^[Ii] do not know (.+)", replace = only("lich", "even I do not know %1"), chance = 0.5 },
		{ pattern = "^[Cc]an you please (.+)%?$", replace = only("lich", "will you deign to %1?") },
		{ pattern = "^[Cc]an you (.+)%?$", replace = only("lich", "will you deign to %1?") },
		{ pattern = "^[Cc]an anyone (.+)%?$", replace = only("lich", "will any mortal deign to %1?") },
		{ pattern = "^[Cc]an someone (.+)%?$", replace = only("lich", "will some mortal deign to %1?") },
		{ pattern = "^[Cc]ould you (.+)%?$", replace = only("lich", "will you deign to %1?") },
		{ pattern = "^[Ww]ill you (.+)%?$", replace = only("lich", "will you deign to %1?") },
		{ pattern = "^[Pp]lease (.+)", replace = only("lich", "I require that you %1"), chance = 0.5 },

		-- the Lexicon's tank noun that the verb fixes above did not claim
		{ pattern = "shield%-bearers", replace = L("tanks", "tanks", "bulwarks", "bulwarks", "bulwarks") },
		{ pattern = "shield%-bearer", replace = L("tank", "tank", "bulwark", "bulwark", "bulwark") },
		{ pattern = "Shield%-bearer", replace = L("Tank", "Tank", "Bulwark", "Bulwark", "Bulwark") },
	}),

	-- ===================================================================
	-- PHONOLOGY -- per-word sound shifts, first matching rule wins per word. Light and heavy
	-- squeeze vowels; heavy squeezes harder; apothecary hisses; scourge and lich
	-- keep plain words (their voice is word choice, not sound).
	-- ===================================================================
	phonology = {
		rules = {
			-- Gutterspeak: the bone click hangs off the front or back of a random word (a few per sentence at most, most sentences none).
			{ match = "^(%l%l%l+)$", replace = only("heavy", "tk-%1"), minWordLen = 4, chance = 0.06 },
			{ match = "^(%l%l%l+)$", replace = only("heavy", "%1-clk"), minWordLen = 4, chance = 0.06 },

			-- Locked jaw (also flattens some heavy words the clicks missed): a->e, o->u, ou->uu, igh->ey.
			{ match = "[iI][gG][hH]", replace = L("%0", "ey", "%0", "%0", "%0"), minWordLen = 4, chance = 0.3 },
			{ match = "[oO][uU]", replace = L("%0", "uu", "%0", "%0", "%0"), minWordLen = 4, chance = 0.3 },
			{ match = "[aA]", replace = L("%0", "e", "%0", "%0", "%0"), minWordLen = 4, chance = 0.25 },
			{ match = "[oO]", replace = L("%0", "u", "%0", "%0", "%0"), minWordLen = 4, chance = 0.22 },

			-- Locked jaw: the odd stammer on a longer lowercase word.
			{ match = "^([b-df-hj-np-tv-z])(%a%a%a+)$", replace = only("light", "%1-%1%2"), minWordLen = 4, chance = 0.05 },

			-- Apothecary: the final s hisses.
			{ match = "^(.-[^sS])[sS]([^sS]*)$", replace = only("apothecary", "%1ss%2"), minWordLen = 4, chance = 0.18 },
		},
		exclude = {
			-- words the vowel squeeze would turn into a different real word, or that must stay legible
			"you", "your", "yours", "would", "could", "should", "four", "hour", "hours",
			"undead", "head", "read", "lead", "heal", "heals", "healed", "healer", "healers", "healing",
			"fall", "falls", "mount", "mounted", "mounts", "loot", "park", "farm", "naught", "band", "bands",
			"nobody", "nowhere", "none", "know", "tank", "tanks", "tanking", "boss", "bosses", "gold", "home", "cannot",
		},
	},

	-- ===================================================================
	-- CADENCE -- no softener or punctuation shaping: rasps, clicks and hisses carry the rhythm.
	-- ===================================================================
	cadence = {
		stripSofteners = {},
		punctuation = {},
	},

	-- ===================================================================
	-- PRAGMATICS -- whole-remark replies (generated above: greetings, partings, small talk and
	-- every everyday group, per level) plus cooldown-gated flavor: strains, clicks, openers, closers.
	-- ===================================================================
	pragmatics = {
		cooldownMessages = 15,
		cooldownSeconds = 300,
		intents = mergeIntents({
			flavorOpener = {
				mode = "prefix",
				sentenceTypes = { statement = true },
				phrases = L(
					{ "Nngh,", "Hmm," },
					{ "Tk,", "Nngh," },
					{ "Ah,", "Mmm,", "Fascinating,", "Splendid,", "Oh, how delicious,", "*gleeful cackle*" },
					{ "Hear,", "Attend,", "The will speaks,", "Mark this," },
					{ "Behold,", "Attend me,", "I speak, mortal,", "Hear this, and be grateful," }),
			},
			flavorCloser = {
				mode = "suffix",
				sentenceTypes = { statement = true },
				phrases = L(
					{ "Nngh.", "Mmf.", "Hkk.", "Tss.", "Hmmf.", "Grrk.", "Nngh-nngh.", "Kkh." },
					{ "*click*", "*clack*", "*clickety-clack*", "*tk-clack*", "*rattle*", "*clack-clack*" },
					{ "How fascinating.", "For science.", "Marvelous.", "The Dark Lady watches.", "The possibilities are endless.", "Simply delightful work." },
					{ "The will is one.", "Service is eternal.", "Flesh is temporary.", "So it is commanded." },
					{ "I am magnificent after all.", "Such is the nature of the deathless.", "Mortality is such a limitation.", "I remain superior as ever." }),
			},
			questionTail = {
				mode = "suffix",
				sentenceTypes = { question = true },
				phrases = L({ "Nngh?" }, { "*tk-clack?*" }, { "Pray, do answer." }, { "Answer, vessel.", "Speak plainly." }, { "Answer, mortal." }),
			},
			exclamationTail = {
				mode = "suffix",
				sentenceTypes = { exclamation = true },
				phrases = L({ "Nngh!" }, { "*clack!*" }, { "How fascinating.", "For science." }, { "So the will commands.", "It is already done." }, { "How magnificent of me.", "I do so enjoy this." }),
			},
		}),
	},

	-- ===================================================================
	-- HOOKS -- kinsman/kinswoman follows the listener's gender.
	-- ===================================================================
	hooks = {
		addressForTarget = {
			female = { kinsman = "kinswoman" },
			male = { kinswoman = "kinsman" },
		},
	},
})

