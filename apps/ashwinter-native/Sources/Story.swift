import Foundation

// The wider story of each campaign, told a morning at a time. One line on each of these days, in order, in the morning report.
// These say what is seen and heard on the row. None of them is a rule of the game, and none promises anything the game does not do.
// The ordinary "how the world looks" lines fall on even days, so these sit on the odd ones. Asteroid Impact has its own lines on days 5 and 10.
let STORY: [String: [Int: String]] = [
  "storm": [
    3: "Word on the row: it is not just Harrow Vale. A man walked in from two towns over and it is the same there.",
    5: "A neighbour with a wind-up set says the whole night side of the world went at once. All he gets now is static, and once, a voice.",
    7: "The shops are empty. What is left is in houses now, and people have started to count it.",
    9: "They buried the first ones from the hospital today. The machines stopped on the first night and nobody could start them.",
    11: "Somebody says there is a relay station out past the town with a set that still works. Somebody always says something.",
    13: "The council met by candle in the church and voted to ration the water tower. Nobody knows who will make it stick.",
    15: "A rider came through on a bicycle with a message for anyone: engineers are rebuilding a transformer by hand, somewhere east. It will take weeks.",
    17: "The lights in the sky are fading. Nobody will miss them. Everybody looks up anyway."],
  "heat": [
    3: "The last forecast anyone heard said the high would hold. It did not say for how long.",
    5: "The reservoir is a cracked plain. People walk out on it looking for whatever the water left.",
    7: "The hospital moved everyone down to the basement. Then the basement got warm.",
    9: "Whole streets have gone north on foot, at night, pushing prams full of bottles. Nobody has come back to say what is there.",
    11: "They say there is a relay station on high ground, with people and a deep well. They say a lot of things at night.",
    13: "A fire took the east side in an afternoon. No engines came. There was nothing to put in them.",
    15: "The old people on the row have stopped coming to their doors in the evening.",
    17: "Clouds stood on the horizon at dusk, tall and dark. They came no closer. Everyone watched until it was too dark to see."],
  "outbreak": [
    3: "The last broadcast said to stay indoors and gave a number to ring. The number only rings out.",
    5: "They are burning something behind the hospital. The smoke goes straight up all day.",
    7: "A soldier at the wire took off his mask to shout at someone. He looked about nineteen.",
    9: "The loudspeaker van has stopped coming. Nobody can say which day it stopped.",
    11: "People say some come through the fever. They say those ones are gathering at the relay station.",
    13: "The house at the end of the row opened its door today. A woman walked out, thin as a rail, and stood in the sun.",
    15: "The soldiers at the wire have stopped answering when people shout to them. They still stand there.",
    17: "Someone has started writing on doors in chalk: how many inside, and how many of them well."],
  "impact": [
    3: "The fires on the ridge joined up in the night. The whole eastern sky is one colour.",
    7: "They say the coast is gone for fifty miles in. Nobody who says it has been to look.",
    9: "The smoke in the east has thinned. Behind it the sky is the wrong colour: brown, and lower every day.",
    11: "Noon, and it looks like dusk. Somebody lit a lamp in the street out of habit and nobody told them to save it.",
    13: "The first hard frost, in what the calendar says is summer. The gardens went black overnight.",
    15: "Word is there is a relay station still sending, with people and a stove. The ones who set out for it left their doors open.",
    17: "A child on the row asked when the sky would be blue again. Nobody lied to her. Nobody answered either."],
  "ash": [
    3: "Nobody has come from the city. Not ambulances, not soldiers, not people walking out. Nobody.",
    5: "The ones who were outdoors that evening are sick now. Their neighbours leave water on the step, knock, and go.",
    7: "A man came up the row asking at every house for his wife. He had a photograph. He had been to every other row already.",
    9: "No aircraft. No sirens. If there is still a government, it has not said so.",
    11: "They say there is a relay station that still sends, and people round it. A woman on the row left for it this morning with a pram.",
    13: "The river has frozen grey. People walk across it now to see who is left on the other side.",
    15: "Somebody rang the church bell at noon, one stroke for each house on the row still showing smoke. It did not take long.",
    17: "It was dark by three in the afternoon. People have stopped saying it will lift."]
]

// The last line when nobody is left, in each campaign's own weather
let LOST: [String: String] = [
  "storm": "The house on the row stands open. Frost has grown across the inside of the glass.",
  "heat": "The house on the row stands open. Dust comes in at the door and lies where it falls.",
  "outbreak": "The house on the row stands shut. Someone has chalked a cross on the door.",
  "impact": "The house on the row stands open, under a sky the wrong colour.",
  "ash": "The house on the row stands open. Ash comes in at the door, and then snow."
]
