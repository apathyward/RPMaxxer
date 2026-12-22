-- Typed shorthand and common typos, repaired before any voice sees the line.
-- Only forms that cannot be another real word are listed (so "ill", "id", "its" and "were" stay as typed).
local _, ns = ...

-- "lets" is only repaired when a verb clearly follows ("lets" alone could be a real word)
for _, v in ipairs({ "go", "do", "get", "see", "try", "start", "farm", "run", "wait", "kill", "fight", "head",
  "move", "pull", "hit", "begin", "make", "take", "meet", "stay", "leave", "rest", "eat", "drink", "hunt" }) do
  ns.AddFixes({ { "lets " .. v, "let's " .. v } })
end

-- "who's" before a noun is the possessive "whose", not "who is"
for _, n in ipairs({ "sword", "axe", "staff", "bow", "dagger", "shield", "armor", "armour", "house", "pet", "mount",
  "idea", "fault", "turn", "loot", "item", "name", "gear", "weapon", "wand", "horse", "guild", "team", "party",
  "problem", "plan", "job", "call", "move", "deal", "drop", "roll" }) do
  ns.AddFixes({ { "who's " .. n, "whose " .. n } })
end

ns.AddFixes({
  -- the lone "i"
  { "i", "I" },
  -- contractions typed without the apostrophe
  { "im", "I'm" }, { "ive", "I've" }, { "ima", "I'm going to" }, { "imma", "I'm going to" },
  { "dont no", "don't know" }, { "don't no", "don't know" }, { "dont know", "don't know" },
  { "dont", "don't" }, { "doesnt", "doesn't" }, { "didnt", "didn't" }, { "cant", "can't" },
  { "wont", "won't" }, { "isnt", "isn't" }, { "arent", "aren't" }, { "wasnt", "wasn't" },
  { "werent", "weren't" }, { "havent", "haven't" }, { "hasnt", "hasn't" }, { "hadnt", "hadn't" },
  { "shouldnt", "shouldn't" }, { "couldnt", "couldn't" }, { "wouldnt", "wouldn't" },
  { "mustnt", "mustn't" }, { "i'm", "I'm" }, { "i'll", "I'll" }, { "i've", "I've" }, { "i'd", "I'd" },
  { "thats", "that's" }, { "whats", "what's" }, { "whos", "who's" }, { "wheres", "where's" },
  { "hows", "how's" }, { "theres", "there's" }, { "heres", "here's" }, { "hes", "he's" }, { "shes", "she's" },
  { "youre", "you're" }, { "theyre", "they're" }, { "youve", "you've" }, { "theyve", "they've" },
  { "youll", "you'll" }, { "theyll", "they'll" }, { "weve", "we've" },
  -- "you all" in all its spellings; voices turn it into their own plural address
  { "yall", "you all" }, { "y'all", "you all" }, { "ya'll", "you all" }, { "yal", "you all" }, { "yalls", "your" },
  { "yall's", "your" }, { "y'all's", "your" }, { "youse", "you all" }, { "yous", "you all" }, { "yinz", "you all" },
  { "you guys", "you all" }, { "u guys", "you all" }, { "ya'll", "you all" }, { "all yall", "all of you" }, { "all y'all", "all of you" },
  { "wouldve", "would have" }, { "couldve", "could have" }, { "shouldve", "should have" },
  { "mightve", "might have" }, { "woulda", "would have" }, { "coulda", "could have" },
  { "shoulda", "should have" }, { "musta", "must have" },
  -- spoken shortcuts
  { "kinda", "somewhat" }, { "sorta", "somewhat" }, { "lotta", "lot of" }, { "lotsa", "lots of" },
  { "outta", "out of" }, { "gonna go", "about to go" }, { "gonna", "going to" }, { "gotta", "got to" }, { "wanna", "want to" },
  { "hafta", "have to" }, { "hasta", "has to" }, { "oughta", "ought to" }, { "gotcha", "I understand" },
  { "dunno", "do not know" }, { "lemme", "let me" }, { "gimme", "give me" }, { "ya", "you" },
  { "yer", "your" }, { "yea", "yes" }, { "yeh", "yes" }, { "yah", "yes" },
  { "alot", "a lot" }, { "abit", "a bit" }, { "aswell", "as well" },
  { "atleast", "at least" }, { "incase", "in case" }, { "infact", "in fact" }, { "eachother", "each other" },
  { "everytime", "every time" }, { "noone", "no one" }, { "thx", "thanks" }, { "thnx", "thanks" },
  { "thanx", "thanks" }, { "tnx", "thanks" }, { "ty", "thanks" }, { "tyvm", "thank you very much" },
  { "pls", "please" }, { "plz", "please" }, { "plss", "please" }, { "pleez", "please" },
  { "srry", "sorry" }, { "sry", "sorry" }, { "sorrt", "sorry" },
  -- shortened words
  { "cuz", "because" }, { "coz", "because" }, { "cos", "because" }, { "bcuz", "because" }, { "bc", "because" },
  { "becuz", "because" }, { "tho", "though" }, { "altho", "although" }, { "thru", "through" },
  { "abt", "about" }, { "bout", "about" }, { "rly", "really" }, { "rlly", "really" }, { "realy", "really" },
  { "prolly", "probably" }, { "probs", "probably" }, { "obvs", "obviously" }, { "totes", "totally" },
  { "def", "definitely" }, { "defo", "definitely" }, { "ppl", "people" }, { "peeps", "people" },
  { "wat", "what" }, { "wut", "what" }, { "wht", "what" }, { "wen", "when" }, { "whn", "when" },
  { "wich", "which" }, { "wif", "with" }, { "w/o", "without" },
  { "gud", "good" }, { "gd", "good" }, { "gr8", "great" }, { "luv", "love" }, { "lub", "love" },
  { "nite", "night" }, { "tonite", "tonight" }, { "tmrw", "tomorrow" }, { "tmw", "tomorrow" },
  { "tomorow", "tomorrow" }, { "tomoro", "tomorrow" }, { "yday", "yesterday" },
  { "msg", "message" }, { "msgs", "messages" }, { "convo", "conversation" }, { "info", "information" },
  { "pic", "picture" }, { "pics", "pictures" }, { "vid", "video" }, { "vids", "videos" },
  { "bday", "birthday" }, { "xmas", "Yule" }, { "fav", "favorite" }, { "faves", "favorites" },
  { "rn", "right now" }, { "atm", "at the moment" }, { "asap", "as soon as possible" },
  { "esp", "especially" }, { "approx", "approximately" }, { "min", "minute" }, { "mins", "minutes" },
  { "sec", "moment" }, { "secs", "moments" }, { "hr", "hour" }, { "hrs", "hours" },
  { "b4", "before" }, { "bfr", "before" }, { "gf", "sweetheart" }, { "bf", "sweetheart" },
  -- common misspellings
  { "teh", "the" }, { "hte", "the" }, { "taht", "that" }, { "thier", "their" }, { "theyre", "they're" },
  { "recieve", "receive" }, { "wierd", "weird" }, { "freind", "friend" }, { "freinds", "friends" },
  { "beleive", "believe" }, { "definately", "definitely" }, { "definatly", "definitely" },
  { "seperate", "separate" }, { "untill", "until" }, { "wich", "which" }, { "alright", "all right" },
  { "becouse", "because" }, { "becasue", "because" }, { "becuase", "because" }, { "recieved", "received" },
  { "tommorow", "tomorrow" }, { "tommorrow", "tomorrow" }, { "occured", "occurred" }, { "wanna", "want to" },
  { "mabye", "maybe" }, { "maybee", "maybe" }, { "somthing", "something" }, { "somethin", "something" },
  { "nothin", "nothing" }, { "anythin", "anything" }, { "everythin", "everything" },
  { "goin", "going" }, { "doin", "doing" }, { "comin", "coming" }, { "lookin", "looking" },
  { "waitin", "waiting" }, { "tryin", "trying" }, { "havin", "having" }, { "gettin", "getting" },
  { "makin", "making" }, { "talkin", "talking" }, { "thinkin", "thinking" }, { "playin", "playing" },
  { "fightin", "fighting" }, { "runnin", "running" }, { "workin", "working" }, { "sleepin", "sleeping" },
  { "killin", "killing" }, { "healin", "healing" }, { "tankin", "tanking" }, { "pullin", "pulling" },
  { "standin", "standing" }, { "sayin", "saying" }, { "feelin", "feeling" }, { "lovin", "loving" },
  { "movin", "moving" }, { "sittin", "sitting" }, { "eatin", "eating" }, { "drinkin", "drinking" },
  { "buyin", "buying" }, { "sellin", "selling" }, { "farmin", "farming" }, { "questin", "questing" },
  { "grindin", "grinding" }, { "levelin", "leveling" }, { "raidin", "raiding" }, { "dyin", "dying" },
  { "bein", "being" }, { "leavin", "leaving" }, { "startin", "starting" }, { "hittin", "hitting" },
  { "helpin", "helping" }, { "askin", "asking" }, { "tellin", "telling" }, { "watchin", "watching" },
  { "readin", "reading" }, { "walkin", "walking" }, { "ridin", "riding" }, { "flyin", "flying" },
  { "swimmin", "swimming" }, { "jumpin", "jumping" }, { "campin", "camping" }, { "chillin", "relaxing" },
  { "hangin", "hanging" }, { "messin", "messing" }, { "jokin", "joking" }, { "kiddin", "kidding" },
  { "laughin", "laughing" }, { "cryin", "crying" }, { "yellin", "yelling" }, { "listenin", "listening" },
  { "hearin", "hearing" }, { "seein", "seeing" }, { "wonderin", "wondering" }, { "hopin", "hoping" },
  { "needin", "needing" }, { "livin", "living" }, { "winnin", "winning" }, { "losin", "losing" },
  { "rollin", "rolling" }, { "dancin", "dancing" }, { "singin", "singing" }, { "cookin", "cooking" },
  { "callin", "calling" }, { "typin", "typing" }, { "lootin", "looting" }, { "wipin", "wiping" },
  { "headin", "heading" }, { "sendin", "sending" }, { "holdin", "holding" }, { "keepin", "keeping" },
  { "mornin", "morning" }, { "evenin", "evening" }, { "somethin", "something" }, { "anythin", "anything" },
  -- other spoken shortcuts and slang the voices should see in full
  { "cmon", "come on" }, { "c'mon", "come on" }, { "aint", "ain't" }, { "em", "them" }, { "ya know", "you know" },
  { "sup", "what's up" }, { "wassup", "what's up" }, { "whassup", "what's up" }, { "wazzup", "what's up" },
  { "fr", "for real" }, { "frfr", "for real" }, { "tbf", "to be fair" }, { "brt", "be right there" },
  { "no cap", "no lie" }, { "yup", "yes" }, { "yep", "yes" }, { "naw", "no" },
  { "lemme know", "let me know" }, { "lmk", "let me know" }, { "hbu", "how about you" }, { "wbu", "how about you" },
  { "wasnt", "wasn't" }, { "hav", "have" }, { "ur", "your" }, { "r", "are" }, { "n", "and" }, { "u", "you" },
  { "k", "okay" }, { "kk", "okay" }, { "okie", "okay" }, { "okey", "okay" }, { "oke", "okay" },
})
