// All thirteen courses. Format: see Course.swift (one op per line).
let LEVEL_TEXT = """
level Practice Slope|meadow|65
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
level First Turns|meadow|65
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
level Rolling Hills|meadow|75
w 5.9
run 5 0.3
bend -40 11.3 0.7
bend 40 7.8 0.6
bend -40 7.8 0.6
check
run 3 0.2
pow shield 1
bend 50 11.4 0.5
bend 40 7.8 0.6
bend -40 7.8 0.6
check
bend -30 11.6 0.9
run 3 0.2
pow grip 0
bend -40 7.8 0.6
bend 40 7.8 0.6
run 6 0.5
w 6
run 3 0.2
goal
level Clover Run|meadow|85
w 5.9
run 5 0.3
bend -50 10.8 0.9
bend 40 7.7 0.6
bend -40 7.7 0.6
check
run 3 0.2
pow shield -1
stream 10 0.9
run 3 0.2
bend 50 10.5 1.0
check
pipe 10 1.6 1.3
run 3 0.2
run 3 0.2
pow slow 1
hills 16 1.1 0.49
check
bend -50 9.9 0.5
w 6
run 3 0.2
goal
level Brook Crossing|meadow|85
w 5.8
run 5 0.3
stream 6 1.0
run 3 0.2
pipe 10 1.2 1.5
run 3 0.2
check
run 3 0.2
pow slow 0
bend -50 10.1 0.6
pipe 12 1.3 1.3
run 3 0.2
check
run 5 0.6
run 3 0.2
pow shield 0
bend 50 7.7 0.6
bend -50 7.7 0.6
check
stream 10 0.8
run 3 0.2
run 6 0.4
w 6
run 3 0.2
goal
level Cascade Falls|meadow|85
w 5.8
run 5 0.3
run 3 0.2
river 3 1
run 3 0.2
run 8 0.7
check
run 3 0.2
pow slow 0
stream 10 0.8
run 3 0.2
run 5 2.5
run 4 0.2
check
pipe 12 1.5 1.4
run 3 0.2
run 3 0.2
pow shield -1
bend 50 7.6 0.6
bend -50 7.6 0.6
check
hills 10 1.4 0.31
stream 6 1.1
run 3 0.2
w 6
run 3 0.2
goal
level Pine Trail|forest|85
w 5.7
run 5 0.3
bend -50 9.3 1.0
pipe 12 1.4 1.5
run 3 0.2
check
run 3 0.2
pow shield 0
run 3 0.2
river 4 1
run 3 0.2
stream 6 1.1
run 3 0.2
check
pipe 8 1.2 1.5
run 3 0.2
run 3 0.2
pow slow 0
run 3 0.2
river 4 -1
run 3 0.2
check
stream 6 1.1
run 3 0.2
hills 14 1.0 0.44
w 6
run 3 0.2
goal
level Mossy Hollow|forest|90
w 5.7
run 5 0.3
hills 16 1.3 0.31
bend 50 9.2 0.5
check
run 3 0.2
pow time 0
run 5 0.5
bend -50 11.0 0.8
run 5 0.3
check
run 3 0.2
pow grip -1
bend -40 10.3 0.8
hills 16 1.5 0.33
check
run 7 0.7
run 3 0.2
pow slow -1
run 3 0.2
river 4 -1
run 3 0.2
w 6
run 3 0.2
goal
level Fern Gully|forest|85
w 5.6
run 5 0.3
bend 50 9.2 0.9
bend -40 7.3 0.6
bend 40 7.3 0.6
check
run 3 0.2
pow time -1
bend 40 10.9 0.9
run 4 0.4
pipe 10 1.3 1.6
run 3 0.2
check
run 3 0.2
pow grip -1
run 5 2.5
run 4 0.2
run 5 0.6
run 3 0.2
river 5 -1
run 3 0.2
check
run 3 0.2
pow slow 1
run 5 2.5
run 4 0.2
w 6
run 3 0.2
goal
level Timber Chute|forest|95
w 5.6
run 5 0.3
bend 70 10.0 0.8
w 3.2
run 5 0.5
w 5.6
run 3 0.2
check
run 3 0.2
pow time 1
bend -60 7.2 0.6
bend 60 7.2 0.6
w 3.4
run 3 0.2
tube 12 4 -120
w 5.6
run 4 0.2
check
w 3.2
run 7 0.5
w 5.6
run 3 0.2
run 3 0.2
pow shield -1
run 5 2.5
run 4 0.2
run 3 0.2
river 5 -1
run 3 0.2
check
w 3.2
run 6 0.5
w 5.6
run 3 0.2
run 3 0.2
pow grip 1
pipe 8 1.1 1.6
run 3 0.2
w 6
run 3 0.2
goal
level Creekside|forest|95
w 5.5
run 5 0.3
run 4 0.4
w 3.4
run 3 0.2
tube 10 3 90
w 5.5
run 4 0.2
check
run 3 0.2
pow grip 1
w 3.2
run 6 0.5
w 5.5
run 3 0.2
run 6 0.3
bend -40 7.1 0.6
bend 40 7.1 0.6
check
run 3 0.2
pow time 0
w 3.2
run 7 0.5
w 5.5
run 3 0.2
bend -60 7.1 0.6
bend 60 7.1 0.6
check
w 3.4
run 3 0.2
tube 14 3 -60
w 5.5
run 4 0.2
run 3 0.2
pow slow 1
bend -50 9.5 0.9
check
bend 40 7.1 0.6
bend -40 7.1 0.6
w 6
run 3 0.2
goal
level Old Growth|forest|90
w 5.5
run 5 0.3
run 5 2.5
run 4 0.2
w 3.4
run 3 0.2
tube 10 4 90
w 5.5
run 4 0.2
check
run 3 0.2
pow time -1
run 3 0.2
river 3 1
run 3 0.2
bend -40 10.5 1.0
run 8 0.4
check
run 3 0.2
pow grip 1
hills 14 1.1 0.47
stream 10 0.9
run 3 0.2
check
hills 14 1.3 0.49
run 3 0.2
pow shield -1
stream 6 0.9
run 3 0.2
check
run 3 0.2
river 5 1
run 3 0.2
w 6
run 3 0.2
goal
level Dusty Ridge|desert|100
w 5.5
run 5 0.3
pipe 8 1.5 1.3
run 3 0.2
w 3.1
run 6 0.5
w 5.5
run 3 0.2
check
run 3 0.2
pow shield 0
hills 16 1.2 0.53
bend 40 10.0 0.7
check
run 8 0.5
run 3 0.2
pow grip 1
bend 40 9.7 0.7
hills 12 1.4 0.48
check
run 5 2.5
run 4 0.2
run 3 0.2
pow time 0
pipe 10 1.5 1.6
run 3 0.2
check
hills 12 1.6 0.43
w 6
run 3 0.2
goal
level Red Rock|desert|110
w 5.4
run 5 0.3
bend 60 6.9 0.6
bend -60 6.9 0.6
w 3.1
run 5 0.5
w 5.4
run 3 0.2
check
run 3 0.2
pow shield 0
pipe 8 1.3 1.6
run 3 0.2
hills 14 1.6 0.42
check
bend 30 8.8 0.7
run 3 0.2
pow grip 0
w 3.1
run 6 0.5
w 5.4
run 3 0.2
hills 16 1.4 0.46
check
w 3.1
run 6 0.5
w 5.4
run 3 0.2
run 3 0.2
pow time 1
bend -40 6.9 0.6
bend 40 6.9 0.6
w 3.1
run 6 0.5
w 5.4
run 3 0.2
check
hills 14 1.6 0.41
w 6
run 3 0.2
goal
level Dry Wash|desert|110
w 5.4
run 5 0.3
pipe 8 1.5 1.3
run 3 0.2
run 8 0.6
check
run 3 0.2
pow time 0
bend -40 6.8 0.6
bend 40 6.8 0.6
hills 16 1.3 0.54
check
bend -60 6.8 0.6
bend 60 6.8 0.6
run 3 0.2
pow shield 1
w 3.4
run 3 0.2
tube 12 4 90
w 5.4
run 4 0.2
check
run 5 2.5
run 4 0.2
bend -40 6.8 0.6
bend 40 6.8 0.6
run 3 0.2
pow slow 0
bend -40 10.0 1.0
check
hills 12 1.4 0.49
bend -60 6.8 0.6
bend 60 6.8 0.6
w 6
run 3 0.2
goal
level Slot Canyon|desert|100
w 5.3
run 5 0.3
w 3.1
run 6 0.5
w 5.3
run 3 0.2
bend -50 6.7 0.6
bend 50 6.7 0.6
check
run 3 0.2
pow grip 0
w 3.4
run 3 0.2
tube 10 3 60
w 5.3
run 4 0.2
run 5 2.5
run 4 0.2
check
w 3.1
run 7 0.5
w 5.3
run 3 0.2
run 3 0.2
pow slow -1
hills 10 1.4 0.34
bend -60 8.7 1.0
check
hills 14 1.4 0.43
run 3 0.2
pow shield 0
run 5 2.5
run 4 0.2
check
bend 70 8.7 0.6
run 8 0.7
w 6
run 3 0.2
goal
level Mesa Drop|desert|115
w 5.3
run 5 0.3
w 3.0
run 6 0.5
w 5.3
run 3 0.2
bend 40 8.5 0.8
run 3 0.2
pow time 1
run 7 0.5
check
run 5 2.5
run 4 0.2
w 3.4
run 3 0.2
tube 14 3 -90
w 5.3
run 4 0.2
check
run 3 0.2
pow shield -1
w 3.0
run 5 0.5
w 5.3
run 3 0.2
bend 70 9.7 0.9
w 3.4
run 3 0.2
tube 14 4 -120
w 5.3
run 4 0.2
check
run 3 0.2
pow slow 0
hills 12 1.3 0.47
pipe 10 1.2 1.3
run 3 0.2
check
bend 70 8.5 0.6
run 3 0.2
pow grip 0
w 3.4
run 3 0.2
tube 10 3 60
w 5.3
run 4 0.2
w 6
run 3 0.2
goal
level Cactus Flats|desert|120
w 5.2
run 5 0.3
w 3.4
run 3 0.2
tube 10 4 60
w 5.2
run 4 0.2
run 5 2.5
run 4 0.2
check
run 3 0.2
pow shield 1
hills 16 1.2 0.49
bend -50 6.5 0.6
bend 50 6.5 0.6
check
w 3.0
run 7 0.5
w 5.2
run 3 0.2
run 3 0.2
pow slow 0
bend -60 8.1 1.0
hills 14 1.5 0.4
check
w 3.0
run 6 0.5
w 5.2
run 3 0.2
run 3 0.2
pow grip 1
bend -50 6.5 0.6
bend 50 6.5 0.6
w 3.4
run 3 0.2
tube 12 3 60
w 5.2
run 4 0.2
check
pipe 8 1.6 1.4
run 3 0.2
run 3 0.2
pow time -1
run 5 2.5
run 4 0.2
w 6
run 3 0.2
goal
level Boardwalk|coast|110
w 5.2
run 5 0.3
run 8 0.6
run 5 2.5
run 4 0.2
run 3 0.2
pow grip -1
hills 16 1.1 0.36
check
bend 40 6.5 0.6
bend -40 6.5 0.6
hills 12 1.2 0.46
run 3 0.2
pow time 0
run 5 2.5
run 4 0.2
check
pipe 12 1.4 1.4
run 3 0.2
w 3.0
run 5 0.5
w 5.2
run 3 0.2
run 3 0.2
pow slow 0
bend 70 8.0 0.7
check
run 5 2.5
run 4 0.2
bend -60 9.5 0.6
run 3 0.2
pow shield 1
run 3 0.2
river 4 -1
run 3 0.2
w 6
run 3 0.2
goal
level Tide Pools|coast|105
w 5.1
run 5 0.3
bend 40 6.4 0.6
bend -40 6.4 0.6
bend 30 8.6 0.7
run 3 0.2
pow grip 0
pipe 10 1.4 1.5
run 3 0.2
check
bend -50 6.4 0.6
bend 50 6.4 0.6
w 3.0
run 7 0.5
w 5.1
run 3 0.2
run 3 0.2
pow shield 0
run 3 0.2
river 5 1
run 3 0.2
check
w 3.0
run 7 0.5
w 5.1
run 3 0.2
bend -70 8.9 0.5
run 3 0.2
pow time 0
bend 50 6.4 0.6
bend -50 6.4 0.6
check
w 3.0
run 6 0.5
w 5.1
run 3 0.2
run 3 0.2
river 3 -1
run 3 0.2
run 3 0.2
pow slow 0
run 8 0.4
w 6
run 3 0.2
goal
level Driftwood|coast|125
w 5.1
run 5 0.3
bend 60 6.3 0.6
bend -60 6.3 0.6
bend -70 9.2 0.6
check
run 3 0.2
pow slow 0
w 3.4
run 3 0.2
tube 12 3 90
w 5.1
run 4 0.2
w 2.9
run 7 0.5
w 5.1
run 3 0.2
check
run 7 0.6
run 3 0.2
pow shield 1
bend 60 6.3 0.6
bend -60 6.3 0.6
w 2.9
run 7 0.5
w 5.1
run 3 0.2
check
run 5 2.5
run 4 0.2
run 3 0.2
pow grip -1
hills 14 1.6 0.38
check
w 3.4
run 3 0.2
tube 12 3 -90
w 5.1
run 4 0.2
pipe 12 1.6 1.4
run 3 0.2
check
run 3 0.2
pow time 0
w 2.9
run 6 0.5
w 5.1
run 3 0.2
bend 60 6.3 0.6
bend -60 6.3 0.6
w 6
run 3 0.2
goal
level Sea Cliff|coast|105
w 5.0
run 5 0.3
run 7 0.4
w 2.9
run 7 0.5
w 5.0
run 3 0.2
run 3 0.2
pow grip 0
bend 50 7.8 0.9
check
w 2.9
run 5 0.5
w 5.0
run 3 0.2
run 8 0.7
run 3 0.2
pow time 1
bend -50 9.2 0.8
check
run 6 0.6
bend -70 7.8 0.8
run 3 0.2
pow shield -1
run 3 0.2
river 3 1
run 3 0.2
check
bend 60 8.7 0.8
w 3.4
run 3 0.2
tube 12 3 60
w 5.0
run 4 0.2
check
run 3 0.2
pow slow 0
w 2.9
run 6 0.5
w 5.0
run 3 0.2
bend -50 6.2 0.6
bend 50 6.2 0.6
w 6
run 3 0.2
goal
level Lighthouse Run|coast|100
w 5.0
run 5 0.3
bend 40 6.1 0.6
bend -40 6.1 0.6
run 7 0.4
run 3 0.2
pow grip 0
hills 12 1.3 0.39
check
bend 30 8.1 0.6
w 3.4
run 3 0.2
tube 12 4 -60
w 5.0
run 4 0.2
run 3 0.2
pow slow -1
bend 50 8.9 0.5
check
run 5 2.5
run 4 0.2
hills 10 1.3 0.4
run 3 0.2
pow time 0
pipe 10 1.2 1.5
run 3 0.2
check
w 2.9
run 6 0.5
w 5.0
run 3 0.2
stream 10 1.1
run 3 0.2
run 3 0.2
pow shield 1
hills 12 1.4 0.53
check
bend 30 7.7 0.5
w 6
run 3 0.2
goal
level Breakwater|coast|115
w 4.9
run 5 0.3
bend -50 6.0 0.6
bend 50 6.0 0.6
pipe 8 1.5 1.6
run 3 0.2
check
run 3 0.2
pow time 1
bend -60 6.0 0.6
bend 60 6.0 0.6
run 5 2.5
run 4 0.2
bend 40 6.0 0.6
bend -40 6.0 0.6
check
run 3 0.2
pow shield 0
w 2.9
run 7 0.5
w 4.9
run 3 0.2
hills 14 1.2 0.31
check
run 5 2.5
run 4 0.2
run 3 0.2
pow slow 0
bend -60 6.0 0.6
bend 60 6.0 0.6
run 8 0.5
check
stream 8 0.9
run 3 0.2
run 3 0.2
pow grip -1
bend -80 8.0 0.5
stream 6 1.1
run 3 0.2
check
bend 40 6.0 0.6
bend -40 6.0 0.6
w 5.9
run 3 0.2
goal
level First Snow|ice|100
w 4.9
run 5 0.3
run 7 0.5
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow shield -1
bend 80 7.1 0.9
check
pipe 12 1.1 1.3
run 3 0.2
bend -40 5.9 0.6
bend 40 5.9 0.6
run 3 0.2
pow slow -1
w 2.9
run 6 0.5
w 4.9
run 3 0.2
check
bend -40 5.9 0.6
bend 40 5.9 0.6
stream 8 0.9
run 3 0.2
run 3 0.2
pow grip -1
bend -40 5.9 0.6
bend 40 5.9 0.6
check
surf ice
run 5 0.5
surf grass
run 3 0.2
w 2.9
run 5 0.5
w 4.9
run 3 0.2
run 3 0.2
pow time 1
run 4 0.6
bend -40 5.9 0.6
bend 40 5.9 0.6
check
surf ice
run 8 0.5
surf grass
run 3 0.2
w 5.9
run 3 0.2
goal
level Frozen Creek|ice|105
w 4.9
run 5 0.3
run 4 0.5
surf ice
run 8 0.5
surf grass
run 3 0.2
run 3 0.2
pow slow -1
run 5 0.5
check
w 3.4
run 3 0.2
tube 14 4 60
w 4.9
run 4 0.2
bend -40 5.9 0.6
bend 40 5.9 0.6
check
run 3 0.2
pow grip -1
w 2.8
run 5 0.5
w 4.9
run 3 0.2
hills 12 1.3 0.36
bend -70 6.9 0.8
check
run 3 0.2
pow shield 1
hills 14 1.5 0.32
bend -70 7.0 0.9
run 6 0.5
check
run 3 0.2
pow time -1
bend 60 5.9 0.6
bend -60 5.9 0.6
w 2.8
run 7 0.5
w 4.9
run 3 0.2
bend 70 7.7 0.8
w 5.9
run 3 0.2
goal
level Thin Ice|ice|110
w 4.8
run 5 0.3
bend 60 5.8 0.6
bend -60 5.8 0.6
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow time 1
stream 6 1.1
run 3 0.2
check
bend -60 5.8 0.6
bend 60 5.8 0.6
surf ice
run 8 0.5
surf grass
run 3 0.2
run 3 0.2
pow shield 0
run 3 0.2
river 5 1
run 3 0.2
check
w 2.8
run 7 0.5
w 4.8
run 3 0.2
bend -50 5.8 0.6
bend 50 5.8 0.6
run 3 0.2
pow slow 1
bend -40 7.2 0.7
check
run 5 2.5
run 4 0.2
stream 10 0.9
run 3 0.2
run 3 0.2
pow grip 1
run 3 0.2
river 5 -1
run 3 0.2
check
run 5 2.5
run 4 0.2
hills 10 1.2 0.47
pipe 12 1.3 1.4
run 3 0.2
w 5.8
run 3 0.2
goal
level Glacier Run|ice|115
w 4.8
run 5 0.3
w 2.8
run 6 0.5
w 4.8
run 3 0.2
hills 10 1.1 0.46
run 3 0.2
pow slow 1
bend 40 7.1 0.9
check
run 6 0.4
bend -90 7.6 0.9
run 3 0.2
pow shield 1
bend 50 5.7 0.6
bend -50 5.7 0.6
check
hills 10 1.5 0.46
w 2.8
run 6 0.5
w 4.8
run 3 0.2
run 3 0.2
pow time 1
surf ice
run 6 0.5
surf grass
run 3 0.2
check
bend 50 5.7 0.6
bend -50 5.7 0.6
w 2.8
run 7 0.5
w 4.8
run 3 0.2
run 3 0.2
pow grip 0
w 3.4
run 3 0.2
tube 14 3 60
w 4.8
run 4 0.2
check
w 2.8
run 5 0.5
w 4.8
run 3 0.2
bend -60 5.7 0.6
bend 60 5.7 0.6
hills 10 1.5 0.32
w 5.8
run 3 0.2
goal
level White Pass|ice|115
w 4.7
run 5 0.3
w 3.4
run 3 0.2
tube 14 3 60
w 4.7
run 4 0.2
run 7 0.7
check
run 3 0.2
pow slow -1
stream 10 1.1
run 3 0.2
hills 16 1.3 0.42
check
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
pow shield 1
hills 12 1.4 0.33
bend -90 7.1 1.0
check
w 2.8
run 5 0.5
w 4.7
run 3 0.2
run 3 0.2
pow grip -1
stream 6 0.8
run 3 0.2
w 2.8
run 7 0.5
w 4.7
run 3 0.2
check
surf ice
run 8 0.5
surf grass
run 3 0.2
run 3 0.2
pow time 1
hills 14 1.1 0.36
check
run 3 0.2
river 4 -1
run 3 0.2
w 2.8
run 7 0.5
w 4.7
run 3 0.2
run 3 0.2
river 3 1
run 3 0.2
w 5.7
run 3 0.2
goal
level Summit Drop|ice|110
w 4.7
run 5 0.3
bend -70 6.9 0.8
bend 60 5.5 0.6
bend -60 5.5 0.6
run 3 0.2
pow slow 0
w 2.7
run 7 0.5
w 4.7
run 3 0.2
check
stream 8 1.2
run 3 0.2
run 3 0.2
river 3 1
run 3 0.2
run 3 0.2
pow grip 1
stream 6 1.0
run 3 0.2
check
run 5 2.5
run 4 0.2
bend 50 6.4 0.6
run 3 0.2
pow shield 1
run 3 0.2
river 3 1
run 3 0.2
check
surf ice
run 5 0.5
surf grass
run 3 0.2
run 3 0.2
river 4 -1
run 3 0.2
run 3 0.2
pow time -1
surf ice
run 5 0.5
surf grass
run 3 0.2
check
pipe 8 1.2 1.3
run 3 0.2
bend 50 6.5 0.8
bend -50 5.5 0.6
bend 50 5.5 0.6
run 3 0.2
river 3 1
run 3 0.2
w 5.7
run 3 0.2
goal
level Black Sand|lava|115
w 4.6
run 5 0.3
bend -40 7.8 0.6
w 3.4
run 3 0.2
tube 12 3 90
w 4.6
run 4 0.2
check
run 3 0.2
pow shield -1
run 5 2.5
run 4 0.2
hills 10 1.5 0.37
w 2.7
run 5 0.5
w 4.6
run 3 0.2
check
run 3 0.2
pow time 0
bend -70 7.1 0.9
run 6 0.7
bend -40 5.4 0.6
bend 40 5.4 0.6
run 3 0.2
pow slow -1
run 5 2.5
run 4 0.2
check
pipe 10 1.2 1.4
run 3 0.2
run 4 0.5
run 3 0.2
pow grip -1
hills 10 1.3 0.53
check
pipe 8 1.1 1.5
run 3 0.2
w 3.4
run 3 0.2
tube 12 4 120
w 4.6
run 4 0.2
check
pipe 10 1.3 1.2
run 3 0.2
bend -80 7.7 1.0
w 5.6
run 3 0.2
goal
level Cinder Path|lava|125
w 4.6
run 5 0.3
w 2.7
run 7 0.5
w 4.6
run 3 0.2
bend -60 5.3 0.6
bend 60 5.3 0.6
run 3 0.2
pow slow -1
pipe 8 1.2 1.4
run 3 0.2
check
bend 60 5.3 0.6
bend -60 5.3 0.6
run 5 2.5
run 4 0.2
run 3 0.2
pow grip -1
hills 16 1.1 0.43
check
run 5 2.5
run 4 0.2
hills 16 1.3 0.34
run 3 0.2
pow shield 1
w 2.7
run 6 0.5
w 4.6
run 3 0.2
check
bend 50 5.3 0.6
bend -50 5.3 0.6
pipe 8 1.0 1.6
run 3 0.2
run 3 0.2
pow time -1
bend 50 5.3 0.6
bend -50 5.3 0.6
check
w 3.4
run 3 0.2
tube 14 3 60
w 4.6
run 4 0.2
bend -40 5.3 0.6
bend 40 5.3 0.6
check
w 2.7
run 6 0.5
w 4.6
run 3 0.2
run 7 0.6
w 5.6
run 3 0.2
goal
level Ember Creek|lava|120
w 4.5
run 5 0.3
w 3.4
run 3 0.2
tube 10 4 60
w 4.5
run 4 0.2
hills 12 1.0 0.31
check
run 3 0.2
pow grip 0
run 5 2.5
run 4 0.2
run 5 0.4
bend -40 5.3 0.6
bend 40 5.3 0.6
run 3 0.2
pow slow 1
w 2.7
run 7 0.5
w 4.5
run 3 0.2
check
pipe 12 1.2 1.3
run 3 0.2
run 5 2.5
run 4 0.2
run 3 0.2
pow time 1
bend -70 7.5 0.5
check
w 2.7
run 7 0.5
w 4.5
run 3 0.2
pipe 10 1.2 1.3
run 3 0.2
run 3 0.2
pow shield -1
run 4 0.7
check
pipe 8 1.3 1.3
run 3 0.2
w 2.7
run 7 0.5
w 4.5
run 3 0.2
w 3.4
run 3 0.2
tube 14 4 60
w 4.5
run 4 0.2
check
run 5 2.5
run 4 0.2
w 2.7
run 5 0.5
w 4.5
run 3 0.2
w 5.5
run 3 0.2
goal
level The Forge|lava|115
w 4.5
run 5 0.3
hills 10 1.2 0.51
w 2.6
run 5 0.5
w 4.5
run 3 0.2
run 3 0.2
pow shield 0
w 3.4
run 3 0.2
tube 14 4 90
w 4.5
run 4 0.2
check
bend -90 7.1 0.6
hills 10 1.6 0.31
run 3 0.2
pow time 1
pipe 8 1.1 1.5
run 3 0.2
check
hills 12 1.4 0.3
run 7 0.6
run 3 0.2
pow grip 1
w 2.6
run 5 0.5
w 4.5
run 3 0.2
check
hills 12 1.5 0.47
bend 50 6.4 0.8
run 3 0.2
pow slow 1
hills 14 1.2 0.34
check
run 5 2.5
run 4 0.2
bend -30 6.5 0.6
w 2.6
run 5 0.5
w 4.5
run 3 0.2
bend 50 5.2 0.6
bend -50 5.2 0.6
check
run 7 0.7
w 5.5
run 3 0.2
goal
level Caldera|lava|115
w 4.4
run 5 0.3
hills 14 1.3 0.33
bend 60 5.1 0.6
bend -60 5.1 0.6
check
run 3 0.2
pow grip 0
run 5 2.5
run 4 0.2
run 5 0.6
bend -50 5.1 0.6
bend 50 5.1 0.6
run 3 0.2
pow slow 1
run 5 2.5
run 4 0.2
check
hills 10 1.1 0.35
bend 50 5.1 0.6
bend -50 5.1 0.6
run 3 0.2
pow shield 1
run 4 0.4
w 2.6
run 6 0.5
w 4.4
run 3 0.2
check
hills 10 1.4 0.44
run 3 0.2
pow time 0
w 2.6
run 7 0.5
w 4.4
run 3 0.2
run 5 2.5
run 4 0.2
check
run 4 0.3
pipe 12 1.2 1.6
run 3 0.2
w 2.6
run 7 0.5
w 4.4
run 3 0.2
check
w 3.4
run 3 0.2
tube 14 4 60
w 4.4
run 4 0.2
w 5.4
run 3 0.2
goal
level Final Descent|lava|120
w 4.4
run 5 0.3
w 2.6
run 5 0.5
w 4.4
run 3 0.2
bend 40 5.6 0.8
run 3 0.2
pow slow 0
bend -50 5.0 0.6
bend 50 5.0 0.6
check
pipe 10 1.5 1.4
run 3 0.2
run 4 0.3
run 3 0.2
pow time 1
bend 40 5.6 0.7
run 5 2.5
run 4 0.2
check
hills 12 1.6 0.48
run 3 0.2
pow shield 0
bend -60 5.0 0.6
bend 60 5.0 0.6
pipe 12 1.5 1.4
run 3 0.2
check
run 5 2.5
run 4 0.2
run 3 0.2
pow grip 0
bend -60 5.0 0.6
bend 60 5.0 0.6
bend -60 7.3 0.8
check
run 5 2.5
run 4 0.2
bend -80 6.5 0.8
bend 50 5.0 0.6
bend -50 5.0 0.6
w 2.6
run 5 0.5
w 4.4
run 3 0.2
check
hills 14 1.5 0.47
w 5.4
run 3 0.2
goal
"""
