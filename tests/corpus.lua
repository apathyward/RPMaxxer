-- Shared test corpus: the sentences every themed voice is scored against (accentcheck.lua, charter.lua).

local CORPUS = {
  -- combat / groups
  "Can anyone help me kill the boss in the cave?",
  "Watch out, there are three enemies behind you!",
  "Did you see that? He is running away with our gold!",
  "Please don't pull the next pack until I drink.",
  "Focus the healer first, then the mage.",
  "We wiped because nobody was watching the adds.",
  "I will tank, you heal, and the rest of you just keep the damage up.",
  "I need a healer for the dungeon tonight, we leave in ten minutes.",
  "Who wants to join my group for the raid tonight?",
  "Let's run a dungeon, I want to loot the chest.",
  "Roll on the sword, I already have a better one.",
  "Summon me please, I am at the inn.",
  -- social
  "Hello friend, how are you today?",
  "Good morning everyone, ready for another day?",
  "gg that was a good fight, see you later",
  "Thanks for the help, I really appreciate it.",
  "Sorry, I can't make it, I have to go to work.",
  "Good luck with the boss, you are going to do great.",
  "Wait for me at the gate, I will be right back.",
  "Congrats on the new mount, you earned it!",
  "Welcome back, we missed you.",
  "No problem, happy to help anytime.",
  -- trade / world
  "Where is the auction house? I want to sell this sword.",
  "Do you want to trade? I have a lot of herbs and gold.",
  "I am running low on mana, can we rest for a minute?",
  "That quest was too hard but the reward was great.",
  "How do I get to the city from here?",
  "I found a rare drop but the vendor only paid me five silver.",
  "The road to the next town is dangerous at night.",
  "Meet me at the inn at 5pm, bring 100 gold.",
  -- reasoning / opinions
  "I don't know what to do, can you show me the way?",
  "I think we should look for another group, this one is not working.",
  "We should go now, they are coming and I am not ready!",
  "Honestly I do not like this plan, it is too risky.",
  "What are you doing with that thing?",
  "You are the best healer I have ever played with.",
  "I have been waiting for an hour and nobody showed up.",
  "Can you repeat that? I did not understand.",
  -- edge / short
  "lol",
  "brb",
  "ty",
  "Yes.",
  "No way!",
  "Is anyone here?",
  -- integrity (numbers / links)
  "The price is 1500 gold for 20 herbs, deal?",
  "Check out |cff0070dd|Hitem:19019::::::::60:::::::|h[Thunderfury, Blessed Blade of the Windseeker]|h|r before you sell it.",
}

return CORPUS
