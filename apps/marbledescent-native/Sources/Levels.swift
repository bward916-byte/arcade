// All thirteen courses. Format: see Course.swift (one op per line).
let LEVEL_TEXT = """
level Practice Slope|meadow|60
w 6
run 6 0.3
run 6 0.6
bend 40 9 0.8
run 5 0.6
pow slow 0
bend -50 9 0.9
hills 12 1.2 0.35
bend 30 10 0.6
run 6 0.5
goal
level First Turns|meadow|70
w 5
run 5 0.3
bend 70 6 0.8
run 4 0.5
pow grip 1
bend -80 6 0.9
check
w 4
run 5 0.6
bend 60 5 0.7
bend -60 5 0.7
pow time -1
run 4 0.4
check
w 5
bend 90 6 1.0
hills 10 1 0.3
goal
level Rolling Hills|meadow|120
w 6
run 5 0.3
hills 16 1.6 0.5
check
bend 45 10 0.8
pow grip 0
run 3 0.2
river 4 1
run 4 0.3
check
hills 14 1.4 0.6
bend -60 9 1.0
w 5
run 6 0.6
pow shield 1
bend 50 8 0.8
river 3 -1
run 2 0.1
check
w 6
hills 18 2 0.5
pow slow -1
bend -40 10 0.7
stream 8 1.0
run 4 0.4
check
bend 60 9 1
hills 12 1.2 0.45
pow time 0
goal
level Thin Ice|ice|130
w 6
run 5 0.3
pow grip 0
surf ice
run 8 0.6
surf grass
check
w 4
bend 60 7 0.8
surf ice
bend -60 7 0.8
surf grass
run 4 0.4
check
w 5
surf ice
hills 10 1.0 0.3
surf grass
pow shield 1
w 3
run 6 0.6
bend 45 8 0.6
check
w 6
surf ice
run 6 0.5
surf grass
pow time 0
bend -50 8 0.7
run 4 0.3
check
w 4
surf ice
bend 70 7 0.8
surf grass
w 6
hills 10 1 0.3
pow slow 0
w 3
bend -40 8 0.6
w 6
goal
level Toxic Leap|toxic|120
w 5
run 5 0.3
bend 40 8 0.6
pow slow 0
check
spd 11
surf boost
run 3 0.1
surf grass
kick
gap 4 0.8
spd 0
run 5 0.5
check
w 3
bend -60 7 0.8
w 5
river 4 1
run 2 0.1
check
spd 11
surf boost
run 3 0.1
surf grass
kick
gap 5 1
spd 0
w 6
run 6 0.4
pow shield 0
bend 50 8 0.7
run 3 0.2
check
w 4
bend -70 7 0.8
w 5
river 4 -1
run 2 0.1
pow time 0
hills 10 1 0.4
goal
level Crumble Run|desert|110
w 5
run 5 0.3
pow shield 0
check
w 3
surf crumble
run 7 0.5
surf grass
w 5
run 3 0.2
check
bend 60 7 0.7
wind 8 0.6 1
check
w 4
surf crumble
bend -50 8 0.7
surf grass
pow slow 0
w 6
run 4 0.3
check
w 3
surf crumble
run 8 0.6
surf grass
w 6
run 3 0.2
check
wind 8 0.5 -1
w 4
surf crumble
bend 60 8 0.8
surf grass
w 6
pow time 0
run 3 0.2
goal
level Gear Works|factory|130
w 5
run 5 0.3
surf conv
run 6 0.4
surf grass
run 2 0.1
check
run 5 2.5
run 4 0.2
check
pow slow 0
bend 60 7 0.5
side 6 0.3 1
run 2 0.1
check
run 5 2.5
run 4 0.2
w 4
bend -70 6 0.7
check
run 5 2.5
w 6
run 4 0.2
pow time 0
run 2 0.1
check
surf conv
bend 60 8 0.6
surf grass
side 6 0.3 -1
run 2 0.1
run 5 2.5
run 3 0.2
w 6
goal
level The Forge|lava|140
w 5
run 5 0.3
wind 6 0.4 -1
check
pow slow 0
run 2 0.1
spikes 4 2.4 0
run 2 0.1
spikes 4 2.4 0.5
run 2 0.1
check
w 4
run 8 0.6
ham 2.6 6
ham 3.2 2.5
check
w 3
surf crumble
bend 50 7 0.6
surf grass
w 5
surf boost
run 3 0.1
surf grass
check
bend -60 7 0.8
pow shield 0
run 2 0.1
spikes 5 2.6 0
run 2 0.1
check
wind 8 0.6 1
w 4
run 8 0.5
ham 2.8 5
w 6
pow time 0
bend 50 8 0.6
goal
level The Gauntlet|storm|140
w 5
run 4 0.3
check
surf ice
w 6
run 8 0.6
surf grass
check
w 3
bend 50 7 0.6
bend -50 7 0.6
pow grip 0
check
w 5
run 4 0.3
spd 11
surf boost
run 3 0.1
surf grass
kick
gap 4 0.8
spd 0
run 5 0.4
check
w 4
run 8 0.5
ham 2.4 5
pow shield 0
w 6
bend 60 8 0.7
run 3 0.2
check
surf ice
w 5
bend -60 8 0.8
surf grass
w 3
run 6 0.4
w 6
pow time 0
goal
level Tube Works|space|140
w 5
run 6 0.3
check
tube 22 5 270
w 5
run 4 0.2
check
pow grip 0
pipe 12 1.2 1.6
w 5
run 3 0.2
check
warp 5 1
run 4 0.3
check
spd 11
surf boost
run 3 0.1
surf grass
kick
gap 5 0.8
spd 0
w 6
run 5 0.3
pow time 0
run 3 0.2
check
w 5
run 2 0.1
tube 14 3 -180
run 4 0.2
w 6
goal
level Belt Line|factory|150
w 5
surf conv
run 8 0.4
surf grass
check
side 6 0.3 -1
w 7
run 3 0.1
check
run 10 0.5
bump 1.5 8
bump -1.6 6
bump 0.6 4
bump -0.8 2
w 5
run 2 0.1
check
mover 4
run 3 0.2
check
bend 60 7 0.6
run 2 0.1
mover 4
run 3 0.2
pow shield 0
surf conv
run 6 0.6
surf grass
w 6
run 2 0.1
check
w 7
run 10 0.5
bump -1.5 8
bump 1.6 6
bump -0.4 4
bump 1 2
w 5
side 6 0.3 1
run 2 0.1
goal
level Cascade Falls|meadow|200
w 6
stream 8 1.0
run 3 0.2
check
hills 12 1.4 0.5
bend 50 9 0.8
pow grip 0
river 4 1
run 3 0.2
check
w 4
bend -60 8 1.0
w 6
run 2 0.1
tube 12 4 120
run 4 0.2
check
w 3
surf crumble
run 6 0.4
surf grass
w 6
run 3 0.2
check
river 5 1
pow slow 0
run 3 0.2
check
hills 14 1.6 0.45
run 2 0.1
run 5 2.5
run 4 0.2
check
stream 10 1.2
bend 70 9 1
river 4 -1
pow time 0
w 7
run 4 0.3
goal
level Final Descent|void|180
w 5
run 3 0.2
wind 6 0.4 1
check
w 6
surf ice
run 7 0.6
surf grass
check
spd 11
surf boost
run 3 0.1
surf grass
kick
gap 4 0.8
spd 0
w 5
run 8 0.3
check
spikes 4 2.4 0
run 1 0.1
spikes 4 2.4 0.5
run 2 0.1
check
w 3
surf crumble
run 6 0.4
surf grass
w 5
run 2 0.1
acid 8 6
run 2 0.1
check
run 5 2.5
run 3 0.2
check
w 4
run 8 0.5
ham 2.6 6
ham 3.2 2.5
pow shield 0
w 6
bend 60 8 0.8
goal
"""
